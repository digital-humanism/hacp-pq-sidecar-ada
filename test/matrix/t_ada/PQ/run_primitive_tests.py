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
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

from cryptography.hazmat.primitives.asymmetric.mldsa import (
    MLDSA65PrivateKey,
    MLDSA87PrivateKey,
)

ACVP_COMMIT = "c719d09ba78c58c8a2083f0967c23fafb2e088bc"
PROMPT_SHA256 = "c079f98addbde09bb8a577fa37683fa592a32e82ea116f1de21c91eda8c8c9bb"
EXPECTED_SHA256 = "09404115e6ae01df4d7da39d26923f5e7d0f4f4aa8337968e06151ec322e4013"
ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"


def b64(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--driver", type=Path, required=True)
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--repo", type=Path, required=True)
    args = parser.parse_args()
    args.repo = args.repo.resolve()
    args.evidence.mkdir(parents=True, exist_ok=True)
    sys.path.insert(0, str(args.repo / "harness"))
    import harness
    vector_dir = args.evidence / "acvp"
    vector_dir.mkdir(exist_ok=True)
    acvp_source = Path(__file__).resolve().parent / "acvp"
    raw = {}
    for name, expected_hash in (
        ("prompt.json", PROMPT_SHA256),
        ("expectedResults.json", EXPECTED_SHA256),
    ):
        data = (acvp_source / name).read_bytes()
        if hashlib.sha256(data).hexdigest() != expected_hash:
            raise RuntimeError(f"{name} hash mismatch")
        (vector_dir / name).write_bytes(data)
        raw[name] = data
    prompt = json.loads(raw["prompt.json"])
    expected = json.loads(raw["expectedResults.json"])
    expected_by_group = {
        group["tgId"]: {case["tcId"]: case["testPassed"] for case in group["tests"]}
        for group in expected["testGroups"]
    }
    public_raw = bytes.fromhex(
        (args.repo / "harness/keys/test-ml-dsa-87-001.pub").read_text().strip()
    )
    frozen_vector = json.loads(
        (args.repo / "vectors-pq/core/core_inv1_001_golden.json").read_text(encoding="utf-8")
    )
    frozen_envelope = frozen_vector["inputs"]["intent_envelope"]
    unsigned_envelope = {
        key: value for key, value in frozen_envelope.items() if key != "signature"
    }
    message = harness.canonicalize(unsigned_envelope)
    signature = base64.urlsafe_b64decode(frozen_envelope["signature"] + "==")
    old_vector = json.loads(
        (args.repo / "vectors/core/core_inv1_001_golden.json").read_text(encoding="utf-8")
    )
    old_signature = old_vector["inputs"]["intent_envelope"]["signature"]
    env = os.environ.copy()
    env["PATH"] = ";".join([
        str(Path(os.environ["LOCALAPPDATA"]) / "alire/cache/toolchains/gnat_native_14.2.1_2540cccb/bin"),
        str(Path(os.environ["LOCALAPPDATA"]) / "alire/cache/toolchains/gprbuild_22.0.1_c842bbc5/bin"),
        str(Path(os.environ["LOCALAPPDATA"]) / "alire/cache/msys64/mingw64/bin"),
        env["PATH"],
    ])
    records = []

    def run_case(name, expected_valid, pk=public_raw, msg=message, sig=b64(signature), context=b"", family="ADAPTER", pk_hex=None):
        case_dir = args.evidence / "inputs" / name
        case_dir.mkdir(parents=True, exist_ok=True)
        pk_path = case_dir / "public.hex"
        msg_path = case_dir / "message.bin"
        sig_path = case_dir / "signature.b64"
        ctx_path = case_dir / "context.hex"
        pk_path.write_text((pk_hex if pk_hex is not None else pk.hex()) + "\n", encoding="ascii", newline="\n")
        msg_path.write_bytes(msg)
        sig_path.write_text(sig + "\n", encoding="ascii", newline="\n")
        ctx_path.write_text(context.hex() + "\n", encoding="ascii", newline="\n")
        result = subprocess.run(
            [str(args.driver), str(pk_path), str(msg_path), str(sig_path), str(ctx_path)],
            capture_output=True,
            env=env,
            timeout=15,
        )
        observed = result.stdout.decode("ascii", "replace").strip()
        expected_text = "VERIFY_RESULT=VALID" if expected_valid else "VERIFY_RESULT=INVALID"
        record = {
            "id": name,
            "family": family,
            "expected": expected_text,
            "observed": observed,
            "exit_code": result.returncode,
            "message_bytes": len(msg),
            "message_sha256": hashlib.sha256(msg).hexdigest(),
            "public_key_bytes": len(pk),
            "public_key_sha256": hashlib.sha256(pk).hexdigest(),
            "context_bytes": len(context),
            "signature_chars": len(sig),
            "passed": result.returncode == 0 and observed == expected_text,
        }
        records.append(record)
        print(json.dumps({k: record[k] for k in ("id", "family", "expected", "observed", "exit_code", "passed")}, sort_keys=True))

    group = next(g for g in prompt["testGroups"] if g["tgId"] == 5)
    for case in group["tests"]:
        run_case(
            f"ACVP_G5_TC{case['tcId']}",
            expected_by_group[5][case["tcId"]],
            pk=bytes.fromhex(case["pk"]),
            msg=bytes.fromhex(case["message"]),
            sig=b64(bytes.fromhex(case["signature"])),
            context=bytes.fromhex(case["context"]),
            family="ACVP_FIPS204_GROUP5",
        )

    run_case("EMPTY_CONTEXT_VALID", True)
    run_case(
        "EMPTY_CONTEXT_VALID_UPPERCASE_PK", True,
        pk_hex=public_raw.hex().upper(),
    )

    changed_message = bytearray(message)
    changed_message[0] ^= 1
    run_case("MESSAGE_TAMPER", False, msg=bytes(changed_message))
    changed_signature = bytearray(signature)
    changed_signature[0] ^= 1
    run_case("SIGNATURE_TAMPER", False, sig=b64(bytes(changed_signature)))
    wrong_public = MLDSA87PrivateKey.generate().public_key().public_bytes_raw()
    run_case("WRONG_PUBLIC_KEY", False, pk=wrong_public)
    run_case("PK_2591", False, pk=public_raw[:-1])
    run_case("PK_2592_MALFORMED_CONTENT", False, pk=bytes(2592))
    run_case("PK_2593", False, pk=public_raw + b"\0")
    run_case("SIG_4626", False, sig=b64(signature[:-1]))
    run_case("SIG_4628", False, sig=b64(signature + b"\0"))
    valid_b64 = b64(signature)
    run_case("SIG_INVALID_ALPHABET", False, sig="+" + valid_b64[1:])
    run_case("SIG_PADDING", False, sig=valid_b64 + "=")
    run_case("SIG_WHITESPACE", False, sig=valid_b64 + " ")
    bad_tail = ALPHABET[ALPHABET.index(valid_b64[-1]) | 1]
    run_case("SIG_NONCANONICAL_TAIL", False, sig=valid_b64[:-1] + bad_tail)
    other_signature = MLDSA65PrivateKey.generate().sign(message, b"")
    run_case("ML_DSA_65_SIGNATURE", False, sig=b64(other_signature))
    run_case("OLD_ED25519_SIGNATURE", False, sig=old_signature)

    bad_hex_dir = args.evidence / "inputs/PK_NON_HEX"
    bad_hex_dir.mkdir(parents=True, exist_ok=True)
    (bad_hex_dir / "public.hex").write_text("g" + public_raw.hex()[1:] + "\n", encoding="ascii")
    for filename, data in (("message.bin", message), ("signature.b64", valid_b64 + "\n"), ("context.hex", "\n")):
        mode = "wb" if filename == "message.bin" else "w"
        with (bad_hex_dir / filename).open(mode) as handle:
            handle.write(data)
    bad_hex = subprocess.run(
        [str(args.driver), str(bad_hex_dir / "public.hex"), str(bad_hex_dir / "message.bin"),
         str(bad_hex_dir / "signature.b64"), str(bad_hex_dir / "context.hex")],
        capture_output=True, env=env, timeout=15,
    )
    records.append({
        "id": "PK_NON_HEX", "family": "ADAPTER", "expected": "VERIFY_RESULT=INVALID",
        "observed": bad_hex.stdout.decode("ascii", "replace").strip(),
        "exit_code": bad_hex.returncode,
        "passed": bad_hex.returncode == 0 and bad_hex.stdout.strip() == b"VERIFY_RESULT=INVALID",
    })

    startup_env = os.environ.copy()
    startup_env["PATH"] = os.path.join(os.environ["SystemRoot"], "System32")
    startup = subprocess.run(
        [str(args.driver), str(args.evidence / "inputs/EMPTY_CONTEXT_VALID/public.hex"),
         str(args.evidence / "inputs/EMPTY_CONTEXT_VALID/message.bin"),
         str(args.evidence / "inputs/EMPTY_CONTEXT_VALID/signature.b64"),
         str(args.evidence / "inputs/EMPTY_CONTEXT_VALID/context.hex")],
        capture_output=True, env=startup_env, timeout=15,
    )
    startup_record = {
        "id": "BACKEND_LOADER_UNAVAILABLE",
        "family": "STARTUP_FAILURE",
        "exit_code": startup.returncode,
        "stdout": startup.stdout.decode("utf-8", "replace"),
        "passed": startup.returncode != 0 and not startup.stdout,
    }
    (args.evidence / "startup-unavailable.json").write_text(
        json.dumps(startup_record, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    summary = {
        "acvp_commit": ACVP_COMMIT,
        "acvp_prompt_sha256": PROMPT_SHA256,
        "acvp_expected_results_sha256": EXPECTED_SHA256,
        "acvp_group": 5,
        "acvp_total": sum(r["family"] == "ACVP_FIPS204_GROUP5" for r in records),
        "acvp_passed": sum(r["family"] == "ACVP_FIPS204_GROUP5" and r["passed"] for r in records),
        "adapter_total": sum(r["family"] == "ADAPTER" for r in records),
        "adapter_passed": sum(r["family"] == "ADAPTER" and r["passed"] for r in records),
        "startup_failure": startup_record,
        "results": records,
    }
    (args.evidence / "primitive-results.json").write_text(
        json.dumps(summary, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    print(json.dumps({k: v for k, v in summary.items() if k != "results"}, sort_keys=True))
    if not all(r["passed"] for r in records) or not startup_record["passed"]:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
