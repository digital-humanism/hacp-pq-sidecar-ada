#!/usr/bin/env python3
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
import copy
import hashlib
import json
import os
import sys
from pathlib import Path

from cryptography.hazmat.primitives import serialization


THIS_FILE = Path(__file__).resolve()
T_ADA = THIS_FILE.parents[1]
MATRIX = T_ADA.parent
REPO_ROOT = MATRIX.parent.parent
HARNESS_DIR = REPO_ROOT / "harness"
CORE_DIR = REPO_ROOT / "vectors-pq" / "core"
KEYS_DIR = HARNESS_DIR / "keys"

sys.path.insert(0, str(HARNESS_DIR))

import harness  # noqa: E402


BASE_VECTOR = CORE_DIR / "core_inv1_001_golden.json"
EXPECTED_PUBLIC_KEY_SHA256 = (
    "0d97648cb1e359170437c354adc9f60414643b6f43c5102eaefbbaeefc6517e4"
)


def load_base() -> dict:
    with BASE_VECTOR.open("r", encoding="utf-8") as handle:
        return json.load(handle)


def private_key():
    if not harness.HAS_CRYPTO or harness.MLDSA87PrivateKey is None:
        raise RuntimeError("cryptography ML-DSA-87 support is required")

    key_path = os.environ.get("HACP_PQ_TEST_PRIVATE_KEY")
    if not key_path:
        raise RuntimeError("HACP_PQ_TEST_PRIVATE_KEY is required for TEST ONLY signing")
    key = serialization.load_pem_private_key(
        Path(key_path).read_bytes(), password=None
    )
    if not isinstance(key, harness.MLDSA87PrivateKey):
        raise RuntimeError("ML-DSA-87 private key required")

    key_loader = harness.KeyLoader()
    public_raw = key_loader.public_key.public_bytes_raw()
    if hashlib.sha256(public_raw).hexdigest() != EXPECTED_PUBLIC_KEY_SHA256:
        raise RuntimeError("PQ public key mismatch")
    if key.public_key().public_bytes_raw() != public_raw:
        raise RuntimeError("TEST ONLY private/public key mismatch")
    return key


def resign(obj: dict, key) -> dict:
    unsigned = dict(obj)
    unsigned.pop("signature", None)

    signed = dict(unsigned)
    signed["signature"] = harness.sign_payload(
        harness.canonicalize(unsigned),
        key,
    )

    return signed


def as_public_witness(base: dict, name: str) -> dict:
    return {
        "witness_id": name,
        "input": copy.deepcopy(base["inputs"]),
        "policy_context": copy.deepcopy(
            base.get("policy_context", {})
        ),
    }


def write_json(path: Path, value: dict) -> None:
    path.write_text(
        json.dumps(
            value,
            ensure_ascii=False,
            indent=2,
        )
        + "\n",
        encoding="utf-8",
        newline="\n",
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--out",
        type=Path,
        required=True,
    )
    args = parser.parse_args()

    args.out.mkdir(parents=True, exist_ok=True)

    base = load_base()
    key = private_key()

    # ------------------------------------------------------------
    # Witness 1:
    # presented ProposedAction changes after token issuance.
    # Existing signed DecisionToken is intentionally preserved.
    # ------------------------------------------------------------

    action_hash = as_public_witness(
        base,
        "ACTION_HASH_WITNESS",
    )

    action_hash["input"]["proposed_action"]["resource_id"] = (
        "db://prod/changed-after-token-issuance"
    )

    # ------------------------------------------------------------
    # Witness 2:
    # invalid IntentEnvelope signature.
    # Historical reproduction used 64 zero bytes encoded as hex.
    # ------------------------------------------------------------

    bad_envelope = as_public_witness(
        base,
        "ENVELOPE_SIGNATURE_WITNESS",
    )

    bad_envelope["input"]["intent_envelope"]["signature"] = (
        "00" * 64
    )

    # ------------------------------------------------------------
    # Witness 3:
    # authenticated signed DENY.
    # DecisionToken must be re-signed after decision mutation.
    # ------------------------------------------------------------

    signed_deny = as_public_witness(
        base,
        "SIGNED_DENY_WITNESS",
    )

    token = signed_deny["input"]["decision_token"]
    token["decision"] = "DENY"

    signed_deny["input"]["decision_token"] = resign(
        token,
        key,
    )

    witnesses = {
        "ACTION_HASH_WITNESS": action_hash,
        "ENVELOPE_SIGNATURE_WITNESS": bad_envelope,
        "SIGNED_DENY_WITNESS": signed_deny,
    }

    for name, witness in witnesses.items():
        path = args.out / f"{name.lower()}.json"
        write_json(path, witness)
        print(f"WITNESS={name} | FILE={path}")

    print("AUTH_V2_WITNESS_GENERATION=PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
