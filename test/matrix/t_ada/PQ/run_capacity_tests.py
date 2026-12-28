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
import os
from pathlib import Path
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--driver", type=Path, required=True)
    parser.add_argument("--repo", type=Path, required=True)
    parser.add_argument("--evidence", type=Path, required=True)
    args = parser.parse_args()
    args.evidence.mkdir(parents=True, exist_ok=True)
    sys.path.insert(0, str(args.repo / "harness"))
    import harness
    env = os.environ.copy()
    env["PATH"] = ";".join([
        str(Path(os.environ["LOCALAPPDATA"]) / "alire/cache/toolchains/gnat_native_14.2.1_2540cccb/bin"),
        str(Path(os.environ["LOCALAPPDATA"]) / "alire/cache/msys64/mingw64/bin"),
        env["PATH"],
    ])
    inputs = {}
    overhead = len(b'{"pad":""}')
    for size in (32767, 32768, 32769):
        inputs[f"VALID_JSON_{size}"] = b'{"pad":"' + b"x" * (size - overhead) + b'"}'
    inputs["VALID_UTF8"] = '{"pad":"\u0451"}'.encode("utf-8")
    vector = json.loads(
        (args.repo / "vectors-pq/core/core_inv1_001_golden.json").read_text(encoding="utf-8")
    )
    request = {
        "protocol_version": "1",
        "operation": "evaluate",
        "vector_id": vector["test_id"],
        "input": vector["inputs"],
        "policy_context": vector["policy_context"],
    }
    inputs["REAL_PQ_REQUEST"] = json.dumps(
        request, ensure_ascii=False, separators=(",", ":")
    ).encode("utf-8")
    records = []
    for name, data in inputs.items():
        result = subprocess.run(
            [str(args.driver)], input=data + b"\n", capture_output=True,
            env=env, timeout=15,
        )
        text = result.stdout.decode("utf-8", "replace")
        expected = "PARSE_RESULT=REJECTED" if len(data) > 32768 else "PARSE_RESULT=OK"
        observed_ok = expected in text and f"INPUT_BYTES={len(data)}" in text
        input_hash = hashlib.sha256(data).hexdigest()
        hash_ok = f"INPUT_SHA256={input_hash}" in text
        if expected == "PARSE_RESULT=OK":
            canonical = harness.canonicalize(json.loads(data.decode("utf-8")))
            canonical_hash = hashlib.sha256(canonical).hexdigest()
            hash_ok = hash_ok and f"CANONICAL_SHA256={canonical_hash}" in text
        record = {
            "id": name,
            "input_bytes": len(data),
            "input_sha256": input_hash,
            "expected": expected,
            "exit_code": result.returncode,
            "output": text.strip(),
            "passed": result.returncode == 0 and observed_ok and hash_ok,
        }
        records.append(record)
        print(json.dumps({k: record[k] for k in ("id", "input_bytes", "expected", "exit_code", "passed")}, sort_keys=True))
    summary = {"total": len(records), "passed": sum(r["passed"] for r in records), "results": records}
    (args.evidence / "capacity-results.json").write_text(
        json.dumps(summary, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    if not all(r["passed"] for r in records):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
