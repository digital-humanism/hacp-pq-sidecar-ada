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

with Ada.Strings.Fixed;
with Ada.Text_IO; use Ada.Text_IO;
with Hacp.Crypto; use Hacp.Crypto;
with Hacp.Json; use Hacp.Json;

procedure PQ_Parser_Driver is
   Input : constant String := Get_Line;
   Input_Hash : constant String := SHA256_Hex (Input);
begin
   Put_Line ("INPUT_BYTES=" & Ada.Strings.Fixed.Trim
     (Natural'Image (Input'Length), Ada.Strings.Both));
   Put_Line ("INPUT_SHA256=" & Input_Hash);
   declare
      Value : constant JSON_Value_Access := Parse (Input);
      Canonical : constant String := Serialize (Value);
   begin
      Put_Line ("PARSE_RESULT=OK");
      Put_Line ("CANONICAL_SHA256=" & SHA256_Hex (Canonical));
   end;
exception
   when others =>
      Put_Line ("PARSE_RESULT=REJECTED");
end PQ_Parser_Driver;
