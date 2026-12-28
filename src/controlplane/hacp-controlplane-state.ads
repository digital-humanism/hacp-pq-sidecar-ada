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

with Hacp.Json;
with Hacp.Controlplane.Journal;

package Hacp.Controlplane.State is

   function To_Policy_Context
     (S     : Hacp.Controlplane.Journal.Revocation_Snapshot;
      Clock : Long_Long_Integer)
      return Hacp.Json.JSON_Value_Access;

end Hacp.Controlplane.State;
