-- SPDX-License-Identifier: AGPL-3.0-or-later
--
-- HUMANIST / HACP
-- Component: hacp-pq-sidecar-ada
--
-- This file is available under two licensing paths:
--   1. GNU Affero General Public License v3.0 or later.
--   2. A separate commercial license.
--
-- See LICENSE.md and COMMERCIAL.md for details.
--
-- Commercial licensing inquiries:
-- digital.humanism.collective@protonmail.com

with Ada.Command_Line; use Ada.Command_Line;
with Ada.Streams; use Ada.Streams;
with Ada.Streams.Stream_IO;
with Ada.Text_IO; use Ada.Text_IO;
with Interfaces.C; use Interfaces.C;
with Interfaces.C.Strings; use Interfaces.C.Strings;
with System;
with Hacp.Crypto; use Hacp.Crypto;
with Hacp.OpenSSL; use Hacp.OpenSSL;

procedure PQ_Verifier_Driver is

   function Read_Text (Path : String) return String is
      F : File_Type;
   begin
      Open (F, In_File, Path);
      declare
         S : constant String := Get_Line (F);
      begin
         Close (F);
         return S;
      end;
   end Read_Text;

   function Read_Bytes (Path : String) return Byte_Array is
      F : Ada.Streams.Stream_IO.File_Type;
   begin
      Ada.Streams.Stream_IO.Open (F, Ada.Streams.Stream_IO.In_File, Path);
      declare
         Size : constant Stream_Element_Count :=
           Stream_Element_Count (Ada.Streams.Stream_IO.Size (F));
         Raw : Stream_Element_Array (1 .. Size);
         Last : Stream_Element_Offset;
      begin
         Ada.Streams.Stream_IO.Read (F, Raw, Last);
         Ada.Streams.Stream_IO.Close (F);
         if Last /= Size then
            raise Program_Error with "short input read";
         end if;
         declare
            Result : Byte_Array (0 .. Natural (Size) - 1);
         begin
            for I in Raw'Range loop
               Result (Natural (I - 1)) := Byte (Raw (I));
            end loop;
            return Result;
         end;
      end;
   end Read_Bytes;

   function As_String (Data : Byte_Array) return String is
      Result : String (1 .. Data'Length);
   begin
      for I in Data'Range loop
         Result (I - Data'First + 1) := Character'Val (Data (I));
      end loop;
      return Result;
   end As_String;

   function Verify_With_Context
     (PK       : ML_DSA_87_PK;
      Payload  : Byte_Array;
      Sig_B64  : String;
      Context  : Byte_Array) return Boolean
   is
      use type System.Address;
      Key_Ctx    : System.Address := System.Null_Address;
      Verify_Ctx : System.Address := System.Null_Address;
      PKey       : System.Address := System.Null_Address;
      Algo       : System.Address := System.Null_Address;
      Key_Name   : chars_ptr := New_String ("ML-DSA-87");
      Pub_Name   : chars_ptr := New_String ("pub");
      Algo_Name  : chars_ptr := New_String ("ML-DSA-87");
      Ctx_Name   : chars_ptr := New_String ("context-string");
      Key_Params : aliased OSSL_PARAM_Array (0 .. 1);
      Sig_Params : aliased OSSL_PARAM_Array (0 .. 1);
      Dummy      : aliased Byte := 0;
      Sig        : constant Byte_Array := Base64url_Decode (Sig_B64);
      Result     : int := 0;

      procedure Cleanup is
      begin
         if Algo /= System.Null_Address then
            EVP_SIGNATURE_free (Algo);
         end if;
         if Verify_Ctx /= System.Null_Address then
            EVP_PKEY_CTX_free (Verify_Ctx);
         end if;
         if PKey /= System.Null_Address then
            EVP_PKEY_free (PKey);
         end if;
         if Key_Ctx /= System.Null_Address then
            EVP_PKEY_CTX_free (Key_Ctx);
         end if;
         Free (Key_Name);
         Free (Pub_Name);
         Free (Algo_Name);
         Free (Ctx_Name);
      end Cleanup;
   begin
      if Sig'Length /= ML_DSA_87_Signature_Bytes then
         Cleanup;
         return False;
      end if;
      Key_Params (0) :=
        (Pub_Name, OSSL_PARAM_OCTET_STRING, PK (PK'First)'Address,
         size_t (PK'Length), size_t'Last);
      Key_Params (1) :=
        (Null_Ptr, 0, System.Null_Address, 0, 0);
      Sig_Params (0) :=
        (Ctx_Name, OSSL_PARAM_OCTET_STRING,
         (if Context'Length = 0 then Dummy'Address
          else Context (Context'First)'Address),
         size_t (Context'Length), size_t'Last);
      Sig_Params (1) :=
        (Null_Ptr, 0, System.Null_Address, 0, 0);
      Key_Ctx := EVP_PKEY_CTX_new_from_name
        (System.Null_Address, Key_Name, Null_Ptr);
      if Key_Ctx = System.Null_Address or else
        EVP_PKEY_fromdata_init (Key_Ctx) <= 0 or else
        EVP_PKEY_fromdata
          (Key_Ctx, PKey, EVP_PKEY_PUBLIC_KEY, Key_Params (0)'Address) <= 0
      then
         Cleanup;
         return False;
      end if;
      Verify_Ctx := EVP_PKEY_CTX_new_from_pkey
        (System.Null_Address, PKey, Null_Ptr);
      Algo := EVP_SIGNATURE_fetch
        (System.Null_Address, Algo_Name, Null_Ptr);
      if Verify_Ctx = System.Null_Address or else
        Algo = System.Null_Address or else
        EVP_PKEY_verify_message_init
          (Verify_Ctx, Algo, Sig_Params (0)'Address) <= 0
      then
         Cleanup;
         return False;
      end if;
      Result := EVP_PKEY_verify
        (Verify_Ctx, Sig (Sig'First)'Address, size_t (Sig'Length),
         (if Payload'Length = 0 then Dummy'Address
          else Payload (Payload'First)'Address),
         size_t (Payload'Length));
      Cleanup;
      return Result = 1;
   exception
      when others =>
         Cleanup;
         return False;
   end Verify_With_Context;

begin
   declare
      PK      : constant ML_DSA_87_PK := Load_Public_Key (Read_Text (Argument (1)));
      Message : constant Byte_Array := Read_Bytes (Argument (2));
      Sig_B64 : constant String := Read_Text (Argument (3));
      Context : constant Byte_Array :=
        (if Argument_Count >= 4 then Hex_Decode (Read_Text (Argument (4)))
         else (1 .. 0 => 0));
      Accepted : Boolean;
   begin
      if Context'Length = 0 then
         Accepted := Verify_Signature (PK, As_String (Message), Sig_B64);
      else
         Accepted := Verify_With_Context (PK, Message, Sig_B64, Context);
      end if;
      Put_Line ("VERIFY_RESULT=" & (if Accepted then "VALID" else "INVALID"));
   end;
exception
   when others =>
      Put_Line ("VERIFY_RESULT=INVALID");
end PQ_Verifier_Driver;
