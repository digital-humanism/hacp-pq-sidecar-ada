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

--  Hacp.Crypto — high-level ML-DSA-87 + SHA-256 + hex + base64url.

with Interfaces;

package Hacp.Crypto is

   subtype Byte is Interfaces.Unsigned_8;
   type Byte_Array is array (Natural range <>) of Byte;

   --  SHA-256 → lowercase hex
   function SHA256_Hex (Data : String) return String;
   function SHA256_Hex (Data : Byte_Array) return String;

   ML_DSA_87_PK_Bytes            : constant := 2592;
   ML_DSA_87_Signature_Bytes     : constant := 4627;
   ML_DSA_87_PK_Hex_Chars        : constant := 5184;
   ML_DSA_87_Signature_B64_Chars : constant := 6170;

   type ML_DSA_87_PK is
     array (1 .. ML_DSA_87_PK_Bytes) of Byte;

   function Load_Public_Key (Hex : String) return ML_DSA_87_PK;

   function Verify_Signature
     (PK       : ML_DSA_87_PK;
      Payload  : String;
      Sig_B64  : String) return Boolean;

   --  Decode base64url (no padding) to byte array
   function Base64url_Decode (S : String) return Byte_Array;

   --  Encode bytes to lowercase hex
   function Hex_Encode (Data : Byte_Array) return String;

   --  Decode hex string to bytes
   function Hex_Decode (S : String) return Byte_Array;

   --  Convert String to byte array (Latin-1)
   function To_Bytes (S : String) return Byte_Array;

end Hacp.Crypto;