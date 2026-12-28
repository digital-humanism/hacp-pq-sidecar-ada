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

--  Hacp.Http — managed HTTP server using Ada Web Server (AWS).
--  Fail-closed. Same HACP evaluator as runner.
--
--  IMPORTANT:
--  HACP source does not manage sockets directly.
--  HTTP connection lifecycle is owned by AWS.Server.

package Hacp.Http is

   --  Run the HTTP proxy server on loopback at the given port.
   --  Never returns normally.
   procedure Run_Server (Port : Natural; PK_Hex : String);

end Hacp.Http;