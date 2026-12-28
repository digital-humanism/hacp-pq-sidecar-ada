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

--  Hacp.Crypto — body.

with Interfaces;          use Interfaces;
with Interfaces.C;        use Interfaces.C;
with Interfaces.C.Strings; use Interfaces.C.Strings;
with System;
with Hacp.Libsodium;      use Hacp.Libsodium;
with Hacp.OpenSSL;       use Hacp.OpenSSL;

package body Hacp.Crypto is

   Initialized : Boolean := False;

   procedure Ensure_Init is
   begin
      if not Initialized then
         if Sodium_Init < 0 then
            raise Program_Error with "sodium_init failed";
         end if;
         Initialized := True;
      end if;
   end Ensure_Init;

   Hex_Chars : constant String := "0123456789abcdef";

   function Hex_Encode (Data : Byte_Array) return String is
      Result : String (1 .. Data'Length * 2);
      J      : Positive := 1;
   begin
      for I in Data'Range loop
         Result (J)     := Hex_Chars (Natural (Data (I) / 16) + 1);
         Result (J + 1) := Hex_Chars (Natural (Data (I) mod 16) + 1);
         J := J + 2;
      end loop;
      return Result;
   end Hex_Encode;

   function Hex_Val (C : Character) return Byte is
   begin
      case C is
         when '0' .. '9' =>
            return Byte (Character'Pos (C) - Character'Pos ('0'));
         when 'a' .. 'f' =>
            return Byte (Character'Pos (C) - Character'Pos ('a') + 10);
         when 'A' .. 'F' =>
            return Byte (Character'Pos (C) - Character'Pos ('A') + 10);
         when others => return 0;
      end case;
   end Hex_Val;

   function Hex_Decode (S : String) return Byte_Array is
      Len : constant Natural := S'Length / 2;
      Result : Byte_Array (0 .. Len - 1);
   begin
      for I in 0 .. Len - 1 loop
         Result (I) :=
           Hex_Val (S (S'First + I * 2)) * 16 +
           Hex_Val (S (S'First + I * 2 + 1));
      end loop;
      return Result;
   end Hex_Decode;

   function To_Bytes (S : String) return Byte_Array is
      Result : Byte_Array (0 .. S'Length - 1);
   begin
      for I in S'Range loop
         Result (I - S'First) := Byte (Character'Pos (S (I)));
      end loop;
      return Result;
   end To_Bytes;

   function SHA256_Hex (Data : String) return String is
   begin
      return SHA256_Hex (To_Bytes (Data));
   end SHA256_Hex;

   function SHA256_Hex (Data : Byte_Array) return String is
      Dgst  : SHA256_Digest;
      Dummy : int;
   begin
      Ensure_Init;
      if Data'Length = 0 then
         declare
            Empty : aliased Byte_Array (0 .. 0) := (others => 0);
         begin
            Dummy := Crypto_Hash_SHA256 (Dgst, Empty (0)'Address, 0);
         end;
      else
         declare
            Tmp : aliased Byte_Array (Data'Range) := Data;
         begin
            Dummy := Crypto_Hash_SHA256
              (Dgst, Tmp (Tmp'First)'Address,
               Unsigned_64 (Data'Length));
         end;
      end if;
      declare
         Raw : Byte_Array (0 .. 31);
      begin
         for I in 0 .. 31 loop
            Raw (I) := Dgst (I + 1);
         end loop;
         return Hex_Encode (Raw);
      end;
   end SHA256_Hex;

   function B64_Val (C : Character) return Byte is
   begin
      case C is
         when 'A' .. 'Z' =>
            return Byte (Character'Pos (C) - Character'Pos ('A'));
         when 'a' .. 'z' =>
            return Byte (Character'Pos (C) - Character'Pos ('a') + 26);
         when '0' .. '9' =>
            return Byte (Character'Pos (C) - Character'Pos ('0') + 52);
         when '+' | '-'  => return 62;
         when '/' | '_'  => return 63;
         when '='        => return 0;
         when others     => return 0;
      end case;
   end B64_Val;

   function Base64url_Decode (S : String) return Byte_Array is
      Len : constant Natural := S'Length;
      --  Precise output length for no-padding base64url
      Out_Len : Natural;
   begin
      --  Standard formula, adjusted for no-padding
      case Len mod 4 is
         when 0      => Out_Len := (Len / 4) * 3;
         when 2      => Out_Len := (Len / 4) * 3 + 1;
         when 3      => Out_Len := (Len / 4) * 3 + 2;
         when others => Out_Len := (Len / 4) * 3;  --  1: invalid, treat as 0
      end case;

      --  Subtract for explicit '=' padding (unusual in base64url but possible)
      if Len >= 1 and then S (S'Last) = '=' then
         Out_Len := Out_Len - 1;
      end if;
      if Len >= 2 and then S (S'Last - 1) = '=' then
         Out_Len := Out_Len - 1;
      end if;

      if Out_Len <= 0 then
         return (1 .. 0 => 0);
      end if;

      declare
         Result : Byte_Array (0 .. Out_Len - 1);
         J      : Natural := 0;
         I      : Natural := S'First;
      begin
         --  Process full groups of 4
         while I + 3 <= Len + S'First - 1 and then J < Out_Len loop
            declare
               A : constant Byte := B64_Val (S (I));
               B : constant Byte := B64_Val (S (I + 1));
               C : constant Byte := B64_Val (S (I + 2));
               D : constant Byte := B64_Val (S (I + 3));
            begin
               if J < Out_Len then
                  Result (J) := A * 4 + B / 16;
                  J := J + 1;
               end if;
               if J < Out_Len then
                  Result (J) := (B mod 16) * 16 + C / 4;
                  J := J + 1;
               end if;
               if J < Out_Len then
                  Result (J) := (C mod 4) * 64 + D;
                  J := J + 1;
               end if;
            end;
            I := I + 4;
         end loop;

         --  Handle remaining 2 or 3 chars (no-padding)
         if I < Len + S'First and then J < Out_Len then
            declare
               A : constant Byte := B64_Val (S (I));
               B : constant Byte :=
                 (if I + 1 <= Len + S'First - 1
                  then B64_Val (S (I + 1)) else 0);
               C : constant Byte :=
                 (if I + 2 <= Len + S'First - 1
                  then B64_Val (S (I + 2)) else 0);
            begin
               if J < Out_Len then
                  Result (J) := A * 4 + B / 16;
                  J := J + 1;
               end if;
               if J < Out_Len and then Len mod 4 = 3 then
                  Result (J) := (B mod 16) * 16 + C / 4;
                  J := J + 1;
               end if;
            end;
         end if;

         return Result (0 .. J - 1);
      end;
   end Base64url_Decode;

   function Is_Canonical_Signature (S : String) return Boolean is
   begin
      if S'Length /= ML_DSA_87_Signature_B64_Chars then
         return False;
      end if;
      for C of S loop
         if not
           (C in 'A' .. 'Z' or else C in 'a' .. 'z' or else
            C in '0' .. '9' or else C = '-' or else C = '_')
         then
            return False;
         end if;
      end loop;
      return B64_Val (S (S'Last)) mod 16 = 0;
   end Is_Canonical_Signature;

   function Load_Public_Key (Hex : String) return ML_DSA_87_PK is
      PK : ML_DSA_87_PK;
   begin
      if Hex'Length /= ML_DSA_87_PK_Hex_Chars then
         raise Constraint_Error with "ML-DSA-87 key must be 5184 hex chars";
      end if;
      for C of Hex loop
         if not
           (C in '0' .. '9' or else C in 'a' .. 'f' or else
            C in 'A' .. 'F')
         then
            raise Constraint_Error with "Invalid ML-DSA-87 public key hex";
         end if;
      end loop;
      declare
         Bytes : constant Byte_Array := Hex_Decode (Hex);
      begin
         if Bytes'Length /= ML_DSA_87_PK_Bytes then
            raise Constraint_Error with "ML-DSA-87 key must be 2592 bytes";
         end if;
         for I in 1 .. ML_DSA_87_PK_Bytes loop
            PK (I) := Bytes (Bytes'First + I - 1);
         end loop;
      end;
      return PK;
   end Load_Public_Key;

   function Import_Public_Key (PK : ML_DSA_87_PK) return System.Address is
      use type System.Address;
      Key_Ctx  : System.Address := System.Null_Address;
      PKey     : System.Address := System.Null_Address;
      Key_Name : chars_ptr := New_String ("ML-DSA-87");
      Pub_Name : chars_ptr := New_String ("pub");
      Params   : aliased OSSL_PARAM_Array (0 .. 1);

      procedure Cleanup is
      begin
         if Key_Ctx /= System.Null_Address then
            EVP_PKEY_CTX_free (Key_Ctx);
         end if;
         Free (Key_Name);
         Free (Pub_Name);
      end Cleanup;
   begin
      Params (0) :=
        (Key         => Pub_Name,
         Data_Type   => OSSL_PARAM_OCTET_STRING,
         Data        => PK (PK'First)'Address,
         Data_Size   => size_t (PK'Length),
         Return_Size => size_t'Last);
      Params (1) :=
        (Key         => Null_Ptr,
         Data_Type   => 0,
         Data        => System.Null_Address,
         Data_Size   => 0,
         Return_Size => 0);

      Key_Ctx := EVP_PKEY_CTX_new_from_name
        (System.Null_Address, Key_Name, Null_Ptr);
      if Key_Ctx = System.Null_Address or else
        EVP_PKEY_fromdata_init (Key_Ctx) <= 0 or else
        EVP_PKEY_fromdata
          (Key_Ctx, PKey, EVP_PKEY_PUBLIC_KEY, Params (0)'Address) <= 0
      then
         Cleanup;
         return System.Null_Address;
      end if;
      Cleanup;
      return PKey;
   exception
      when others =>
         if PKey /= System.Null_Address then
            EVP_PKEY_free (PKey);
         end if;
         Cleanup;
         return System.Null_Address;
   end Import_Public_Key;

   function Verify_Signature
     (PK       : ML_DSA_87_PK;
      Payload  : String;
      Sig_B64  : String) return Boolean
   is
      use type System.Address;
      Sig_Bytes  : constant Byte_Array := Base64url_Decode (Sig_B64);
      Msg_Bytes  : constant Byte_Array := To_Bytes (Payload);
      PKey       : System.Address := System.Null_Address;
      Verify_Ctx : System.Address := System.Null_Address;
      Algo       : System.Address := System.Null_Address;
      Algo_Name  : chars_ptr := New_String ("ML-DSA-87");
      Dummy      : aliased Byte := 0;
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
         Free (Algo_Name);
      end Cleanup;
   begin
      if not Is_Canonical_Signature (Sig_B64) or else
        Sig_Bytes'Length /= ML_DSA_87_Signature_Bytes
      then
         Free (Algo_Name);
         return False;
      end if;

      PKey := Import_Public_Key (PK);
      if PKey = System.Null_Address then
         Free (Algo_Name);
         return False;
      end if;
      Verify_Ctx := EVP_PKEY_CTX_new_from_pkey
        (System.Null_Address, PKey, Null_Ptr);
      if Verify_Ctx = System.Null_Address then
         Cleanup;
         return False;
      end if;
      Algo := EVP_SIGNATURE_fetch
        (System.Null_Address, Algo_Name, Null_Ptr);
      if Algo = System.Null_Address or else
        EVP_PKEY_verify_message_init
          (Verify_Ctx, Algo, System.Null_Address) <= 0
      then
         Cleanup;
         return False;
      end if;

      if Msg_Bytes'Length = 0 then
         Result := EVP_PKEY_verify
           (Verify_Ctx,
            Sig_Bytes (Sig_Bytes'First)'Address,
            size_t (Sig_Bytes'Length), Dummy'Address, 0);
      else
         Result := EVP_PKEY_verify
           (Verify_Ctx,
            Sig_Bytes (Sig_Bytes'First)'Address,
            size_t (Sig_Bytes'Length),
            Msg_Bytes (Msg_Bytes'First)'Address,
            size_t (Msg_Bytes'Length));
      end if;
      Cleanup;
      return Result = 1;
   exception
      when others =>
         Cleanup;
         return False;
   end Verify_Signature;

end Hacp.Crypto;