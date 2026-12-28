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

--  Hacp.Runner — Protocol v1 stdin/stdout JSON lines.

with Hacp.Json;     use Hacp.Json;
with Hacp.Evaluate; use Hacp.Evaluate;

package Hacp.Runner is

   --  Process one request line, return response JSON line.
   function Handle_Line (Line : String; PK_Hex : String) return String;

   --  Run the main loop (never returns normally).
   procedure Run (PK_Hex : String);

end Hacp.Runner;