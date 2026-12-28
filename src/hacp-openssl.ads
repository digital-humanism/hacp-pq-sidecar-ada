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

with Interfaces.C;
with Interfaces.C.Strings;
with System;

package Hacp.OpenSSL is

   OSSL_PARAM_OCTET_STRING : constant Interfaces.C.unsigned := 5;
   EVP_PKEY_PUBLIC_KEY     : constant Interfaces.C.int := 16#86#;

   type OSSL_PARAM is record
      Key         : Interfaces.C.Strings.chars_ptr;
      Data_Type   : Interfaces.C.unsigned;
      Data        : System.Address;
      Data_Size   : Interfaces.C.size_t;
      Return_Size : Interfaces.C.size_t;
   end record with Convention => C;

   type OSSL_PARAM_Array is array (Natural range <>) of OSSL_PARAM
     with Convention => C;

   function EVP_PKEY_CTX_new_from_name
     (Libctx    : System.Address;
      Name      : Interfaces.C.Strings.chars_ptr;
      Propquery : Interfaces.C.Strings.chars_ptr) return System.Address
     with Import => True, Convention => C,
          External_Name => "EVP_PKEY_CTX_new_from_name";

   function EVP_PKEY_fromdata_init
     (Ctx : System.Address) return Interfaces.C.int
     with Import => True, Convention => C,
          External_Name => "EVP_PKEY_fromdata_init";

   function EVP_PKEY_fromdata
     (Ctx       : System.Address;
      PKey      : in out System.Address;
      Selection : Interfaces.C.int;
      Params    : System.Address) return Interfaces.C.int
     with Import => True, Convention => C,
          External_Name => "EVP_PKEY_fromdata";

   function EVP_PKEY_CTX_new_from_pkey
     (Libctx    : System.Address;
      PKey      : System.Address;
      Propquery : Interfaces.C.Strings.chars_ptr) return System.Address
     with Import => True, Convention => C,
          External_Name => "EVP_PKEY_CTX_new_from_pkey";

   function EVP_SIGNATURE_fetch
     (Libctx     : System.Address;
      Algorithm  : Interfaces.C.Strings.chars_ptr;
      Properties : Interfaces.C.Strings.chars_ptr) return System.Address
     with Import => True, Convention => C,
          External_Name => "EVP_SIGNATURE_fetch";

   function EVP_PKEY_verify_message_init
     (Ctx    : System.Address;
      Algo   : System.Address;
      Params : System.Address) return Interfaces.C.int
     with Import => True, Convention => C,
          External_Name => "EVP_PKEY_verify_message_init";

   function EVP_PKEY_verify
     (Ctx    : System.Address;
      Sig    : System.Address;
      Siglen : Interfaces.C.size_t;
      Tbs    : System.Address;
      Tbslen : Interfaces.C.size_t) return Interfaces.C.int
     with Import => True, Convention => C,
          External_Name => "EVP_PKEY_verify";

   procedure EVP_PKEY_free (PKey : System.Address)
     with Import => True, Convention => C,
          External_Name => "EVP_PKEY_free";

   procedure EVP_PKEY_CTX_free (Ctx : System.Address)
     with Import => True, Convention => C,
          External_Name => "EVP_PKEY_CTX_free";

   procedure EVP_SIGNATURE_free (Algo : System.Address)
     with Import => True, Convention => C,
          External_Name => "EVP_SIGNATURE_free";

end Hacp.OpenSSL;
