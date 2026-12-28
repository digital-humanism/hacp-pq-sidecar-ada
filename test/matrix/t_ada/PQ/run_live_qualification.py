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
import http.client
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import queue
import socket
import subprocess
import threading
import time

from cryptography.hazmat.primitives.asymmetric.mldsa import MLDSA87PrivateKey


def compact(value) -> bytes:
    return json.dumps(value, ensure_ascii=False, separators=(",", ":")).encode("utf-8")


def b64(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode("ascii")


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


class Upstream:
    def __init__(self):
        self.calls = 0
        outer = self

        class Handler(BaseHTTPRequestHandler):
            def do_GET(self):
                outer.calls += 1
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                self.wfile.write(b'{"protected_execution":true}')

            def log_message(self, *args):
                pass

        self.server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        self.port = self.server.server_port
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()

    def close(self):
        self.server.shutdown()
        self.server.server_close()
        self.thread.join(timeout=5)


class MCPProcess:
    def __init__(self, path: Path, env, stderr_path: Path):
        self.stderr_file = stderr_path.open("wb")
        self.process = subprocess.Popen(
            [str(path)], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=self.stderr_file, env=env,
        )
        self.lines = queue.Queue()
        self.thread = threading.Thread(target=self.read_lines, daemon=True)
        self.thread.start()

    def read_lines(self):
        while True:
            line = self.process.stdout.readline()
            if not line:
                return
            self.lines.put(line)

    def call(self, request):
        self.process.stdin.write(compact(request) + b"\n")
        self.process.stdin.flush()
        line = self.lines.get(timeout=15)
        return json.loads(line)

    def close(self):
        if self.process.poll() is None:
            self.process.stdin.close()
            try:
                self.process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                self.process.terminate()
                self.process.wait(timeout=5)
        self.thread.join(timeout=5)
        self.stderr_file.close()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--repo", type=Path, required=True)
    parser.add_argument("--evidence", type=Path, required=True)
    args = parser.parse_args()
    args.evidence.mkdir(parents=True, exist_ok=True)
    import sys
    sys.path.insert(0, str(args.repo / "harness"))
    import harness

    wrong_private = MLDSA87PrivateKey.generate()

    def sign(value, key):
        unsigned = {k: v for k, v in value.items() if k != "signature"}
        value = copy.deepcopy(unsigned)
        value["signature"] = b64(key.sign(harness.canonicalize(unsigned), b""))
        return value

    def damage(value, field="decision_token"):
        result = copy.deepcopy(value)
        target = result[field]
        raw = bytearray(base64.urlsafe_b64decode(target["signature"] + "=="))
        raw[0] ^= 1
        target["signature"] = b64(bytes(raw))
        return result

    env = os.environ.copy()
    env["PATH"] = ";".join([
        str(Path(os.environ["LOCALAPPDATA"]) / "alire/cache/toolchains/gnat_native_14.2.1_2540cccb/bin"),
        str(Path(os.environ["LOCALAPPDATA"]) / "alire/cache/toolchains/gprbuild_22.0.1_c842bbc5/bin"),
        str(Path(os.environ["LOCALAPPDATA"]) / "alire/cache/msys64/mingw64/bin"),
        env["PATH"],
    ])
    fixture_dir = args.repo / "test/matrix/t_ada/fixtures"
    http_base = json.loads((fixture_dir / "http-allow-pq.json").read_text(encoding="utf-8"))
    http_old = json.loads((fixture_dir / "http-allow.json").read_text(encoding="utf-8"))
    mcp_base = json.loads((fixture_dir / "mcp-allow-pq.json").read_text(encoding="utf-8"))
    mcp_old = json.loads((fixture_dir / "mcp-allow.json").read_text(encoding="utf-8"))

    http_wrong = copy.deepcopy(http_base)
    http_wrong["intent_envelope"] = sign(http_wrong["intent_envelope"], wrong_private)
    http_wrong["decision_token"] = sign(http_wrong["decision_token"], wrong_private)
    http_unauthorized = json.loads(
        (fixture_dir / "http-unauthorized-pq.json").read_text(encoding="utf-8")
    )
    http_oversize = json.loads(
        (fixture_dir / "http-oversize-pq.json").read_text(encoding="utf-8")
    )

    upstream = Upstream()
    proxy_stdout = (args.evidence / "proxy-stdout.log").open("wb")
    proxy_stderr = (args.evidence / "proxy-stderr.log").open("wb")
    sock = socket.socket()
    sock.bind(("127.0.0.1", 0))
    proxy_port = sock.getsockname()[1]
    sock.close()
    proxy = subprocess.Popen(
        [str(args.repo / "bin/hacp_ada_proxy.exe"), str(proxy_port)],
        stdout=proxy_stdout, stderr=proxy_stderr, env=env,
    )
    http_records = []
    mcp_records = []
    listener_owner = None
    try:
        for _ in range(100):
            if proxy.poll() is not None:
                raise RuntimeError("HTTP proxy exited during startup")
            query = subprocess.run(
                ["pwsh", "-NoLogo", "-NoProfile", "-Command",
                 f"@(Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort {proxy_port} -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess) | ConvertTo-Json -Compress"],
                capture_output=True, text=True, timeout=5,
            )
            try:
                listener_owner = json.loads(query.stdout.strip() or "null")
            except json.JSONDecodeError:
                listener_owner = None
            if listener_owner is not None:
                break
            time.sleep(0.1)
        if listener_owner != proxy.pid:
            raise RuntimeError(f"Listener PID mismatch: listener={listener_owner}, proxy={proxy.pid}")

        def http_case(name, fixture, expected_status, expected_decision, expected_reason=None, malformed=False, path=None):
            before = upstream.calls
            env_header = b64(compact(fixture["intent_envelope"]))
            token_header = b64(compact(fixture["decision_token"]))
            if malformed:
                env_header = "%" + env_header[1:]
            connection = http.client.HTTPConnection("127.0.0.1", proxy_port, timeout=15)
            status = None
            decision = None
            reason = None
            body = b""
            transport_error = None
            try:
                connection.request(
                    "GET", path or fixture["http_request"]["request_target"],
                    headers={"X-HACP-Intent-Envelope": env_header, "X-HACP-Decision-Token": token_header},
                )
                response = connection.getresponse()
                status = response.status
                decision = response.getheader("X-HACP-Decision")
                body = response.read()
                try:
                    body_json = json.loads(body)
                except json.JSONDecodeError:
                    body_json = {}
                reason = response.getheader("X-HACP-Reason") or body_json.get("reason")
            except (ConnectionResetError, http.client.HTTPException) as error:
                transport_error = type(error).__name__
            finally:
                connection.close()
            after_before_gate = upstream.calls
            gate_result = None
            if (expected_status is None or status == expected_status) and expected_decision == "ALLOW":
                gate = http.client.HTTPConnection("127.0.0.1", upstream.port, timeout=5)
                gate.request("GET", "/protected-test-action")
                gate_response = gate.getresponse()
                gate_result = gate_response.status
                gate_response.read()
                gate.close()
            after = upstream.calls
            expected_delta = 1 if expected_decision == "ALLOW" else 0
            record = {
                "id": name,
                "binary_sha256": sha((args.repo / "bin/hacp_ada_proxy.exe").read_bytes()),
                "proxy_pid": proxy.pid,
                "listener_owner_pid": listener_owner,
                "envelope_json_bytes": len(compact(fixture["intent_envelope"])),
                "token_json_bytes": len(compact(fixture["decision_token"])),
                "envelope_header_chars": len(env_header),
                "token_header_chars": len(token_header),
                "input_sha256": sha(compact(fixture)),
                "status": status,
                "decision": decision,
                "reason": reason,
                "transport_error": transport_error,
                "body_sha256": sha(body),
                "upstream_before": before,
                "upstream_after_sidecar": after_before_gate,
                "upstream_after_gate": after,
                "gate_status": gate_result,
                "passed": (
                    (expected_status == status if expected_status is not None else status is None or 400 <= status < 500)
                    and (decision == expected_decision if expected_decision is not None else decision in (None, "DENY"))
                    and (expected_reason is None or reason == expected_reason)
                    and after_before_gate == before
                    and after - before == expected_delta
                ),
            }
            http_records.append(record)
            print(json.dumps(record, sort_keys=True))

        http_case("HTTP_VALID_ALLOW", http_base, 200, "ALLOW")
        http_case("HTTP_VALID_UNAUTHORIZED_ACTION", http_unauthorized, 403, "DENY", "SCOPE_EXCEEDED")
        http_case("HTTP_ACTION_MISMATCH", http_base, 403, "DENY", "HASH_MISMATCH", path="/changed-after-signature")
        http_case("HTTP_TAMPERED_SIGNATURE", damage(http_base), 403, "DENY", "SIGNATURE_FAILURE")
        http_case("HTTP_WRONG_SIGNING_KEY", http_wrong, 403, "DENY", "SIGNATURE_FAILURE")
        http_case("HTTP_OLD_ED25519", http_old, 403, "DENY", "SIGNATURE_FAILURE")
        http_case("HTTP_MALFORMED_BASE64", http_base, 403, "DENY", "SIGNATURE_FAILURE", malformed=True)
        http_case("HTTP_OVERSIZE", http_oversize, None, None)
        http_case("HTTP_VALID_AFTER_NEGATIVES", http_base, 200, "ALLOW")

        mcp = MCPProcess(
            args.repo / "bin/hacp_ada_mcp.exe", env,
            args.evidence / "mcp-stderr.log",
        )
        dispatch_calls = 0
        try:
            def mcp_case(name, request, expected_allow, expected_reason=None):
                nonlocal dispatch_calls
                before = dispatch_calls
                raw = compact(request)
                response = mcp.call(request)
                is_allow = response.get("result", {}).get("content", [{}])[0].get("text") == "HACP ALLOW"
                if is_allow:
                    dispatch_calls += 1
                message = response.get("error", {}).get("message")
                record = {
                    "id": name,
                    "binary_sha256": sha((args.repo / "bin/hacp_ada_mcp.exe").read_bytes()),
                    "mcp_pid": mcp.process.pid,
                    "request_bytes": len(raw),
                    "request_sha256": sha(raw),
                    "allow": is_allow,
                    "error_message": message,
                    "dispatch_before": before,
                    "dispatch_after": dispatch_calls,
                    "passed": is_allow == expected_allow
                    and dispatch_calls - before == (1 if expected_allow else 0)
                    and (expected_reason is None or message == expected_reason),
                }
                mcp_records.append(record)
                print(json.dumps(record, sort_keys=True))

            mcp_case("MCP_OBJECT_ALLOW", mcp_base, True)
            mcp_encoded = copy.deepcopy(mcp_base)
            for field in ("hacp_intent_envelope", "hacp_decision_token"):
                mcp_encoded["params"][field] = b64(compact(mcp_encoded["params"][field]))
            if len(compact(mcp_encoded)) <= 16384:
                raise RuntimeError("Encoded MCP request did not exceed 16 KiB")
            mcp_case("MCP_ENCODED_OVER_16K_ALLOW", mcp_encoded, True)

            mcp_unauthorized = json.loads(
                (fixture_dir / "mcp-unauthorized-pq.json").read_text(encoding="utf-8")
            )
            mcp_case("MCP_VALID_UNAUTHORIZED_ACTION", mcp_unauthorized, False, "HACP DENY: BOUNDARY_CROSSING")

            mcp_mismatch = copy.deepcopy(mcp_base)
            mcp_mismatch["params"]["name"] = "changed.after.signature"
            mcp_case("MCP_ACTION_MISMATCH", mcp_mismatch, False, "HACP DENY: HASH_MISMATCH")
            mcp_tampered = copy.deepcopy(mcp_base)
            mcp_token = mcp_tampered["params"]["hacp_decision_token"]
            damaged = bytearray(base64.urlsafe_b64decode(mcp_token["signature"] + "=="))
            damaged[0] ^= 1
            mcp_token["signature"] = b64(bytes(damaged))
            mcp_case("MCP_TAMPERED_SIGNATURE", mcp_tampered, False, "HACP DENY: SIGNATURE_FAILURE")
            mcp_wrong = copy.deepcopy(mcp_base)
            mcp_wrong["params"]["hacp_intent_envelope"] = sign(
                mcp_wrong["params"]["hacp_intent_envelope"], wrong_private
            )
            mcp_wrong["params"]["hacp_decision_token"] = sign(
                mcp_wrong["params"]["hacp_decision_token"], wrong_private
            )
            mcp_case("MCP_WRONG_SIGNING_KEY", mcp_wrong, False, "HACP DENY: SIGNATURE_FAILURE")
            mcp_case("MCP_OLD_ED25519", mcp_old, False, "HACP DENY: SIGNATURE_FAILURE")

            mcp_oversize = json.loads(
                (fixture_dir / "mcp-oversize-pq.json").read_text(encoding="utf-8")
            )
            mcp_case("MCP_OBJECT_OVERSIZE", mcp_oversize, False)
            mcp_encoded_oversize = copy.deepcopy(mcp_oversize)
            for field in ("hacp_intent_envelope", "hacp_decision_token"):
                mcp_encoded_oversize["params"][field] = b64(
                    compact(mcp_encoded_oversize["params"][field])
                )
            mcp_case("MCP_ENCODED_OVERSIZE", mcp_encoded_oversize, False)
            mcp_malformed = copy.deepcopy(mcp_base)
            mcp_malformed["params"]["hacp_intent_envelope"] = "%not-base64url"
            mcp_case("MCP_ENCODED_MALFORMED", mcp_malformed, False)
            mcp_case("MCP_VALID_AFTER_NEGATIVES", mcp_base, True)
        finally:
            mcp.close()
    finally:
        if proxy.poll() is None:
            proxy.terminate()
            try:
                proxy.wait(timeout=5)
            except subprocess.TimeoutExpired:
                proxy.kill()
                proxy.wait(timeout=5)
        proxy_stdout.close()
        proxy_stderr.close()
        upstream.close()

    summary = {
        "profile": "HACP-PQ-ADA-EX1",
        "http_total": len(http_records),
        "http_passed": sum(r["passed"] for r in http_records),
        "mcp_total": len(mcp_records),
        "mcp_passed": sum(r["passed"] for r in mcp_records),
        "checkpoint_live": "NOT APPLICABLE ON LEGACY HTTP/MCP ADAPTERS; EVALUATOR/PARITY COVERED",
        "replay_revocation_time_live": "INTEGRATED REVOKE COVERED; STATEFUL HTTP/MCP SURFACE NOT PRESENT",
        "wrong_public_key_sha256": sha(wrong_private.public_key().public_bytes_raw()),
        "http_results": http_records,
        "mcp_results": mcp_records,
    }
    (args.evidence / "live-results.json").write_text(
        json.dumps(summary, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    print(json.dumps({k: v for k, v in summary.items() if k not in ("http_results", "mcp_results")}, sort_keys=True))
    if not all(r["passed"] for r in http_records + mcp_records):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
