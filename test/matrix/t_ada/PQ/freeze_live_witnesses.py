# SPDX-License-Identifier: AGPL-3.0-or-later
#
# HUMANIST / HACP
# Component: hacp-pq-sidecar-ada
#
# This file is available under two licensing paths:
#   1. GNU Affero General Public License v3.0 or later.
#   2. A separate commercial license.
#
# See LICENSE.md and COMMERCIAL.md for details.
#
# Commercial licensing inquiries:
# digital.humanism.collective@protonmail.com

from __future__ import annotations

import argparse
import base64
import copy
import hashlib
import json
from pathlib import Path
import sys

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.mldsa import MLDSA87PrivateKey


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--private-key", type=Path, required=True)
    parser.add_argument("--repo", type=Path, required=True)
    args = parser.parse_args()
    repo = args.repo.resolve()
    sys.path.insert(0, str(repo / "harness"))
    import harness
    private_key = serialization.load_pem_private_key(
        args.private_key.read_bytes(), password=None
    )
    if not isinstance(private_key, MLDSA87PrivateKey):
        raise TypeError("ML-DSA-87 private key required")
    if private_key.public_key().public_bytes_raw() != bytes.fromhex(
        (repo / "harness/keys/test-ml-dsa-87-001.pub").read_text().strip()
    ):
        raise ValueError("private/public key mismatch")

    def sign(value):
        unsigned = {k: v for k, v in value.items() if k != "signature"}
        result = copy.deepcopy(unsigned)
        signature = private_key.sign(harness.canonicalize(unsigned), b"")
        private_key.public_key().verify(signature, harness.canonicalize(unsigned), b"")
        result["signature"] = base64.urlsafe_b64encode(signature).rstrip(b"=").decode("ascii")
        return result

    fixtures = repo / "test/matrix/t_ada/fixtures"
    http = json.loads((fixtures / "http-allow-pq.json").read_text(encoding="utf-8"))
    http_unauthorized = copy.deepcopy(http)
    http_unauthorized["decision_token"].setdefault("constraints", {})["path"] = "/forbidden"
    http_unauthorized["decision_token"] = sign(http_unauthorized["decision_token"])
    http_oversize = copy.deepcopy(http)
    http_oversize["intent_envelope"]["intent_statement"] = "x" * 32768
    http_oversize["intent_envelope"] = sign(http_oversize["intent_envelope"])

    mcp = json.loads((fixtures / "mcp-allow-pq.json").read_text(encoding="utf-8"))
    mcp_unauthorized = copy.deepcopy(mcp)
    envelope = mcp_unauthorized["params"]["hacp_intent_envelope"]
    envelope["scope"]["verbs"] = ["read"]
    mcp_unauthorized["params"]["hacp_intent_envelope"] = sign(envelope)
    mcp_oversize = copy.deepcopy(mcp)
    mcp_oversize["params"]["hacp_intent_envelope"]["intent_statement"] = "x" * 32768
    mcp_oversize["params"]["hacp_intent_envelope"] = sign(
        mcp_oversize["params"]["hacp_intent_envelope"]
    )

    records = []
    for name, value in (
        ("http-unauthorized-pq.json", http_unauthorized),
        ("http-oversize-pq.json", http_oversize),
        ("mcp-unauthorized-pq.json", mcp_unauthorized),
        ("mcp-oversize-pq.json", mcp_oversize),
    ):
        path = fixtures / name
        path.write_text(
            json.dumps(value, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8", newline="\n",
        )
        records.append({
            "path": name,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
            "public_key_sha256": hashlib.sha256(
                private_key.public_key().public_bytes_raw()
            ).hexdigest(),
        })
    (fixtures / "live-fixture-manifest.json").write_text(
        json.dumps({"profile": "HACP-PQ-ADA-EX1", "fixtures": records}, indent=2) + "\n",
        encoding="utf-8", newline="\n",
    )
    print(json.dumps(records))
    print("PRIVATE_MATERIAL_IN_TARGET=NO")


if __name__ == "__main__":
    main()
