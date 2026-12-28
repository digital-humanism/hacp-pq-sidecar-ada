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

--  Hacp.Jcs — JSON Canonicalization Scheme (RFC 8785).
--  Wraps Hacp.Json.Serialize which already produces sorted-key,
--  no-whitespace output.

with Hacp.Json;  use Hacp.Json;

package Hacp.Jcs is

   --  Canonicalize a JSON value to RFC 8785 bytes.
   --  Returns the compact serialization with sorted object keys.
   function Canonicalize (V : JSON_Value_Access) return String;

   --  Canonicalize raw JSON text.
   function Canonicalize (Text : String) return String;

end Hacp.Jcs;