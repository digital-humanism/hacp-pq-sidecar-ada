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

--  Hacp.Jcs — body.

package body Hacp.Jcs is

   function Canonicalize (V : JSON_Value_Access) return String is
   begin
      return Serialize (V);
   end Canonicalize;

   function Canonicalize (Text : String) return String is
      V : constant JSON_Value_Access := Parse (Text);
   begin
      return Serialize (V);
   end Canonicalize;

end Hacp.Jcs;