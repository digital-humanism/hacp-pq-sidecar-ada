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

--  hacp-ada-controlplane — Gate E control plane (JSON-RPC over stdio).

with Hacp.Controlplane.Journal; use Hacp.Controlplane.Journal;
with Hacp.Controlplane.Server;  use Hacp.Controlplane.Server;

procedure Hacp_Ada_Controlplane is
   J    : Journal_Type := Create;
   Dummy : Boolean;
begin
   --  Seed with test revocation for demonstration
   Dummy := Revoke (J, Key, "test-revoked-key-001");
   Run (J);
end Hacp_Ada_Controlplane;