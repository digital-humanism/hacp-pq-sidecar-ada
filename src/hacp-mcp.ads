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

--  Hacp.Mcp — MCP transport adapter (JSON-RPC 2.0 over stdio).
--  Same evaluate as runner and proxy. Fail-closed.

with Hacp.Json;    use Hacp.Json;
with Hacp.Evaluate; use Hacp.Evaluate;

package Hacp.Mcp is

   --  Process a single MCP JSON-RPC request, return response JSON.
   function Handle_Request
     (Request  : JSON_Value_Access;
      PK_Hex   : String;
      Clock    : Long_Long_Integer)
     return JSON_Value_Access;

   --  Run the MCP server loop (JSON-RPC over stdin/stdout).
   procedure Run (PK_Hex : String);

end Hacp.Mcp;