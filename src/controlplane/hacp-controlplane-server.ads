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

--  Hacp.Controlplane.Server — JSON-RPC stdio server for control plane.

with Hacp.Controlplane.Journal; use Hacp.Controlplane.Journal;

package Hacp.Controlplane.Server is

   --  Run the control plane JSON-RPC server over stdio.
   procedure Run (J : in out Journal_Type);

end Hacp.Controlplane.Server;