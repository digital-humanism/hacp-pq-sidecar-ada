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
import hashlib
import json
from pathlib import Path

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
from cryptography.hazmat.primitives.asymmetric.mldsa import MLDSA87PrivateKey

from generate_pq_corpus import Migrator, REPO


def write_json(path: Path, value) -> None:
    path.write_text(
        json.dumps(value, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
        newline="\n",
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--private-key", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    private_key = serialization.load_pem_private_key(
        args.private_key.read_bytes(), password=None
    )
    if not isinstance(private_key, MLDSA87PrivateKey):
        raise TypeError("ML-DSA-87 private key required")
    old_public = Ed25519PublicKey.from_public_bytes(
        bytes.fromhex((REPO / "harness/keys/test-ed25519-001.pub").read_text().strip())
    )
    migrator = Migrator(private_key, old_public)
    args.out.mkdir(parents=True, exist_ok=True)

    http = json.loads(
        (REPO / "test/matrix/t_ada/fixtures/http-allow.json").read_text(encoding="utf-8")
    )
    http["intent_envelope"], env_records = migrator.migrate(
        http["intent_envelope"], "intent_envelope"
    )
    http["decision_token"], token_records = migrator.migrate(
        http["decision_token"], "decision_token"
    )
    http["experimental_profile"] = "HACP-PQ-ADA-EX1"
    http["derivation"]["pq_source_fixture"] = "http-allow.json"
    http["derivation"]["pq_signature_algorithm"] = "ML-DSA-87"
    http_out = args.out / "http-allow-pq.json"
    write_json(http_out, http)

    mcp = json.loads(
        (REPO / "test/matrix/t_ada/fixtures/mcp-allow.json").read_text(encoding="utf-8")
    )
    mcp["params"]["hacp_intent_envelope"], mcp_env_records = migrator.migrate(
        mcp["params"]["hacp_intent_envelope"], "params.hacp_intent_envelope"
    )
    mcp["params"]["hacp_decision_token"], mcp_token_records = migrator.migrate(
        mcp["params"]["hacp_decision_token"], "params.hacp_decision_token"
    )
    mcp_out = args.out / "mcp-allow-pq.json"
    mcp_out.write_text(
        json.dumps(mcp, ensure_ascii=False, separators=(",", ":")) + "\n",
        encoding="utf-8",
        newline="\n",
    )
    manifest = {
        "profile": "HACP-PQ-ADA-EX1",
        "fixtures": [
            {
                "path": http_out.name,
                "sha256": hashlib.sha256(http_out.read_bytes()).hexdigest(),
                "signatures": env_records + token_records,
            },
            {
                "path": mcp_out.name,
                "sha256": hashlib.sha256(mcp_out.read_bytes()).hexdigest(),
                "signatures": mcp_env_records + mcp_token_records,
            },
        ],
    }
    (args.out / "transport-fixture-manifest.json").write_text(
        json.dumps(manifest, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    print(json.dumps(manifest))
    print("PRIVATE_MATERIAL_IN_TARGET=NO")


if __name__ == "__main__":
    main()
