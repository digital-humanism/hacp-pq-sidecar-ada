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

--  Hacp.Libsodium — thin Ada binding to libsodium SHA-256.

with Interfaces.C;
with System;

package Hacp.Libsodium is

   use type Interfaces.C.int;

   SHA256_Bytes : constant := 32;

   type SHA256_Digest is
     array (1 .. SHA256_Bytes) of Interfaces.Unsigned_8;

   function Crypto_Hash_SHA256
     (Output : out SHA256_Digest;
      Input  : System.Address;
      Len    : Interfaces.Unsigned_64) return Interfaces.C.int
     with Import => True,
          Convention => C,
          External_Name => "crypto_hash_sha256";

   function Sodium_Init return Interfaces.C.int
     with Import => True,
          Convention => C,
          External_Name => "sodium_init";

end Hacp.Libsodium;