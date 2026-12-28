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
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
from cryptography.hazmat.primitives.asymmetric.mldsa import (
    MLDSA87PrivateKey,
    MLDSA87PublicKey,
)

REPO = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(REPO / "harness"))
import harness  # noqa: E402

OLD_KEY_ID = "key-ed25519-test-001"
NEW_KEY_ID = "key-ml-dsa-87-test-001"
GENESIS = "0" * 64


def b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def git_blob(data: bytes) -> str:
    return hashlib.sha1(f"blob {len(data)}\0".encode() + data).hexdigest()


def replace_ids(value):
    if isinstance(value, dict):
        return {key: replace_ids(item) for key, item in value.items()}
    if isinstance(value, list):
        return [replace_ids(item) for item in value]
    if isinstance(value, str):
        if value == OLD_KEY_ID:
            return NEW_KEY_ID
        return value.replace("ed25519", "ml-dsa-87")
    return value


def original_signature_valid(value, old_public_key) -> bool:
    try:
        signature = value["signature"]
        if len(signature) != 86 or any(
            c not in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
            for c in signature
        ):
            return False
        raw = base64.urlsafe_b64decode(signature + "==")
        unsigned = {k: v for k, v in value.items() if k != "signature"}
        old_public_key.verify(raw, harness.canonicalize(unsigned))
        return True
    except Exception:
        return False


def original_ed25519_encoding(value) -> bool:
    try:
        signature = value.get("signature", "")
        return (
            len(signature) == 86
            and all(
                c in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
                for c in signature
            )
            and len(base64.urlsafe_b64decode(signature + "==")) == 64
        )
    except Exception:
        return False


class Migrator:
    def __init__(self, private_key, old_public_key):
        self.private_key = private_key
        self.public_key = private_key.public_key()
        self.old_public_key = old_public_key

    def migrate(self, value, path="inputs", prior=None):
        if not isinstance(value, dict):
            return replace_ids(value), []
        original = copy.deepcopy(value)
        migrated = {}
        records = []
        for key, item in value.items():
            if isinstance(item, dict):
                migrated_item, nested = self.migrate(item, f"{path}.{key}")
                migrated[key] = migrated_item
                records.extend(nested)
            else:
                migrated[key] = replace_ids(item)

        if "payload" in original and "payload_hash" in original:
            original_hash = harness.compute_sha256(harness.canonicalize(original["payload"]))
            if original["payload_hash"] == original_hash:
                migrated["payload_hash"] = harness.compute_sha256(
                    harness.canonicalize(migrated["payload"])
                )
        if "prev_event_hash" in original:
            if prior is None:
                original_previous = GENESIS
                migrated_previous = GENESIS
            else:
                original_previous = harness.compute_sha256(
                    harness.canonicalize(prior["original"])
                )
                migrated_previous = harness.compute_sha256(
                    harness.canonicalize(prior["migrated"])
                )
            if original["prev_event_hash"] == original_previous:
                migrated["prev_event_hash"] = migrated_previous

        if "signature" not in original:
            return migrated, records

        was_valid = original_signature_valid(original, self.old_public_key)
        unsigned = {k: v for k, v in migrated.items() if k != "signature"}
        message = harness.canonicalize(unsigned)
        signature = self.private_key.sign(message, b"")
        self.public_key.verify(signature, message, b"")
        if was_valid:
            disposition = "VALID_RESIGN"
        elif original_ed25519_encoding(original):
            damaged = bytearray(signature)
            damaged[0] ^= 1
            signature = bytes(damaged)
            disposition = "INVALID_CRYPTO_RESIGN_AND_TAMPER"
        else:
            migrated["signature"] = original["signature"]
            disposition = "INVALID_REPRESENTATION_PRESERVE"
            signature = None
        if signature is not None:
            migrated["signature"] = b64url(signature)
        records.append({
            "path": path,
            "original_signature_valid": was_valid,
            "disposition": disposition,
            "signing_message_bytes": len(message),
            "signing_message_sha256": hashlib.sha256(message).hexdigest(),
            "pq_signature_bytes": 4627 if signature is not None else None,
            "pq_signature_base64url_chars": 6170 if signature is not None else None,
            "pq_signature_sha256": hashlib.sha256(signature).hexdigest() if signature is not None else None,
        })
        return migrated, records


def has_duplicate_pairs(raw: str) -> bool:
    def reject(pairs):
        keys = [key for key, _ in pairs]
        if len(keys) != len(set(keys)):
            raise ValueError("duplicate")
        return dict(pairs)
    try:
        json.loads(raw, object_pairs_hook=reject)
        return False
    except ValueError as error:
        return str(error) == "duplicate"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--private-key", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    args.out = args.out.resolve()
    private_key = serialization.load_pem_private_key(
        args.private_key.read_bytes(), password=None
    )
    if not isinstance(private_key, MLDSA87PrivateKey):
        raise TypeError("ML-DSA-87 private key required")
    public_raw = private_key.public_key().public_bytes_raw()
    if len(public_raw) != 2592:
        raise ValueError("ML-DSA-87 public key length mismatch")
    if not isinstance(private_key.public_key(), MLDSA87PublicKey):
        raise TypeError("ML-DSA-87 public key required")
    old_public_key = Ed25519PublicKey.from_public_bytes(
        bytes.fromhex((REPO / "harness/keys/test-ed25519-001.pub").read_text().strip())
    )
    migrator = Migrator(private_key, old_public_key)
    manifest = []
    for family, expected_count in (("core", 38), ("enforcement-v2", 55)):
        source_dir = REPO / "vectors" / family
        out_dir = args.out / family
        out_dir.mkdir(parents=True, exist_ok=True)
        files = sorted(source_dir.glob("*.json"))
        if len(files) != expected_count:
            raise ValueError(f"{family}: expected {expected_count}, got {len(files)}")
        for source in files:
            raw_bytes = source.read_bytes()
            raw = raw_bytes.decode("utf-8")
            source_info = {
                "source_path": str(source.relative_to(REPO)).replace("\\", "/"),
                "source_sha256": hashlib.sha256(raw_bytes).hexdigest(),
                "source_git_blob": git_blob(raw_bytes),
            }
            if has_duplicate_pairs(raw):
                output = raw_bytes
                vector = json.loads(raw)
                signature_records = []
                disposition = "DUPLICATE_KEY_PREFLIGHT_COPY_UNCHANGED"
            else:
                vector = json.loads(raw)
                migrated = copy.deepcopy(vector)
                inputs = migrated["inputs"]
                original_inputs = vector["inputs"]
                prior_record = None
                all_records = []
                if isinstance(original_inputs.get("prior_provenance_event"), dict):
                    migrated_prior, prior_records = migrator.migrate(
                        original_inputs["prior_provenance_event"],
                        "inputs.prior_provenance_event",
                    )
                    inputs["prior_provenance_event"] = migrated_prior
                    prior_record = {
                        "original": original_inputs["prior_provenance_event"],
                        "migrated": migrated_prior,
                    }
                    all_records.extend(prior_records)
                for key, original_item in original_inputs.items():
                    if key == "prior_provenance_event":
                        continue
                    if isinstance(original_item, dict):
                        migrated_item, records = migrator.migrate(
                            original_item,
                            f"inputs.{key}",
                            prior=prior_record if key == "provenance_event" else None,
                        )
                        inputs[key] = migrated_item
                        all_records.extend(records)
                migrated = replace_ids(migrated)
                output = (json.dumps(migrated, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
                signature_records = all_records
                disposition = "PQ_CORPUS_MIGRATED"
            destination = out_dir / source.name
            destination.write_bytes(output)
            manifest.append({
                **source_info,
                "pq_path": str(destination.relative_to(REPO)).replace("\\", "/"),
                "pq_sha256": hashlib.sha256(output).hexdigest(),
                "test_id": vector.get("test_id"),
                "expected": vector.get("expected"),
                "disposition": disposition,
                "signatures": signature_records,
            })
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "fixture-manifest.json").write_text(
        json.dumps({
            "profile": "HACP-PQ-ADA-EX1",
            "algorithm": "ML-DSA-87",
            "mode": "pure",
            "context": "empty",
            "source_baseline": "dd80737668578bebb9e550f76aed34680d57f00e",
            "public_key_bytes": len(public_raw),
            "public_key_sha256": hashlib.sha256(public_raw).hexdigest(),
            "cases": manifest,
        }, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    public_out = REPO / "harness/keys/test-ml-dsa-87-001.pub"
    public_out.write_text(public_raw.hex() + "\n", encoding="ascii", newline="\n")
    core_files = sorted((args.out / "core").glob("*.json"))
    digest = hashlib.sha256()
    for path in core_files:
        vector = json.loads(path.read_text(encoding="utf-8"))
        digest.update(harness.canonicalize(vector))
    (REPO / "harness/pq_conformance_manifest.json").write_text(
        json.dumps({
            "spec_version": "0.9.2",
            "profile": "HACP-PQ-ADA-EX1",
            "vector_set": "core-0.9.2-pq-ml-dsa-87",
            "canonicalization": "JCS-RFC8785",
            "digest_algorithm": "SHA-256",
            "signature_algorithm": "ML-DSA-87",
            "signature_mode": "pure-empty-context",
            "source_baseline": "dd80737668578bebb9e550f76aed34680d57f00e",
            "vector_digest": f"sha256:{digest.hexdigest()}",
            "total_vectors": 38,
        }, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    counts = {}
    for case in manifest:
        for signature in case["signatures"]:
            key = signature["disposition"]
            counts[key] = counts.get(key, 0) + 1
        if case["disposition"].startswith("DUPLICATE"):
            counts[case["disposition"]] = counts.get(case["disposition"], 0) + 1
    print(f"PQ_CASES={len(manifest)}")
    print("SIGNATURE_DISPOSITIONS=" + json.dumps(counts, sort_keys=True))
    print(f"PUBLIC_KEY_SHA256={hashlib.sha256(public_raw).hexdigest()}")
    print("PRIVATE_MATERIAL_IN_TARGET=NO")


if __name__ == "__main__":
    main()
