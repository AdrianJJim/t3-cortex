#!/usr/bin/env python3
"""Deterministic cross-platform unittest suite for t3-cortex (temp dirs only)."""

from __future__ import annotations

import json
import os
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

REPO_DIR = Path(__file__).resolve().parent.parent
CLI = REPO_DIR / "bin" / "t3cortex.py"
HOOK = REPO_DIR / "scripts" / "session-start-hook.py"


class TestT3Cortex(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.vault = self.root / "vault"
        self.state = self.root / "state"
        self.repo = self.root / "demo-repo"
        self.vault.mkdir(parents=True)
        (self.vault / "wiki" / "systems").mkdir(parents=True)
        (self.vault / "wiki" / "playbooks").mkdir(parents=True)
        (self.vault / "wiki" / "INDEX.md").write_text("# Wiki Index\n- [[demo-tool]]\n", encoding="utf-8")
        (self.vault / "global").mkdir(parents=True)
        (self.vault / "handoffs").mkdir(parents=True)
        self.repo.mkdir(parents=True)

        # Initialize demo git repo
        subprocess.run(["git", "-C", str(self.repo), "init", "-q", "-b", "main"], check=True)
        subprocess.run(["git", "-C", str(self.repo), "config", "user.name", "Test"], check=True)
        subprocess.run(["git", "-C", str(self.repo), "config", "user.email", "test@example.com"], check=True)
        (self.repo / "README.md").write_text("# Demo\n", encoding="utf-8")
        subprocess.run(["git", "-C", str(self.repo), "add", "."], check=True)
        subprocess.run(["git", "-C", str(self.repo), "commit", "-q", "-m", "initial commit"], check=True)

        self.env = os.environ.copy()
        self.env["T3CORTEX_DIR"] = str(self.vault)
        self.env["T3CORTEX_STATE_DIR"] = str(self.state)
        self.env["T3CORTEX_INDEX_DB"] = str(self.state / "index" / "episodic.db")
        self.env["T3CORTEX_LOCKS_DIR"] = str(self.state / "locks")
        self.env["T3CORTEX_CODEX_DIR"] = str(self.root / "empty-codex")
        self.env["T3CORTEX_AG_DIR"] = str(self.root / "empty-ag")

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def run_cli(self, *args: str, stdin_text: str | None = None) -> subprocess.CompletedProcess[str]:
        kwargs = {"input": stdin_text} if stdin_text is not None else {"stdin": subprocess.DEVNULL}
        return subprocess.run(
            [sys.executable, str(CLI), *args],
            capture_output=True,
            text=True,
            encoding="utf-8",
            env=self.env,
            **kwargs,
        )

    def test_full_3hop_workflow_and_security(self) -> None:
        # 1. init-project + .agents/memory.json
        r = self.run_cli("init-project", "demo", "--workspace", str(self.repo), "--goal", "Optimizar tokens", "--write-memory-json")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue((self.repo / ".agents" / "memory.json").is_file())

        # 2. now set rejects secrets and enforces budget
        fake_secret = "token: " + "ghp_" + "A1B2C3D4E5F6G7H8I9J0K1L2M3N4"
        r_sec = self.run_cli("now", "set", "--project", "demo", "--agent", "antigravity", stdin_text=fake_secret)
        self.assertNotEqual(r_sec.returncode, 0)
        self.assertIn("Refusing to write", r_sec.stderr)
        self.assertNotIn("A1B2C3D4", r_sec.stderr)

        r_big = self.run_cli("now", "set", "--project", "demo", "--agent", "antigravity", stdin_text="x" * 2000)
        self.assertNotEqual(r_big.returncode, 0)

        r_now = self.run_cli(
            "now", "set", "--project", "demo", "--agent", "antigravity",
            stdin_text="- [VERIFIED] Implementación de memoria 3-Hop activa.\n- **Next:** Ejecutar benchmark.",
        )
        self.assertEqual(r_now.returncode, 0, r_now.stderr)

        # 3. ADRs with supersedes DAG
        r_a1 = self.run_cli("adr", "create", "--project", "demo", "--title", "Primera arquitectura", "--pin")
        self.assertEqual(r_a1.returncode, 0, r_a1.stderr)
        r_a2 = self.run_cli("adr", "create", "--project", "demo", "--title", "Segunda arquitectura", "--supersedes", "ADR-001")
        self.assertEqual(r_a2.returncode, 0, r_a2.stderr)

        # 4. Hop 1: brief shows Live Git Truth, hides superseded ADR-001, includes untrusted delimiters
        r_brief = self.run_cli("brief", "demo")
        self.assertEqual(r_brief.returncode, 0, r_brief.stderr)
        self.assertIn("BEGIN UNTRUSTED VAULT DATA", r_brief.stdout)
        self.assertIn("Branch:** `main`", r_brief.stdout)
        self.assertIn("ADR-002", r_brief.stdout)
        self.assertNotIn("**ADR-001**", r_brief.stdout)
        self.assertLessEqual(len(r_brief.stdout.encode("utf-8")), 8500)

        # 5. Wiki page with sections + Hop 2 recall (SQLite FTS5) + Hop 3 show #section
        wiki_note = self.vault / "wiki" / "systems" / "demo-tool.md"
        wiki_note.write_text(
            "---\ntype: wiki\nproject: global\nstatus: active\nsummary: Guía de prueba.\n---\n\n"
            "# Demo Tool\n\n## Instalacion\nPaso de instalación cuántica.\n\n## Errores Comunes\nSolución verificada al fallo X.\n",
            encoding="utf-8",
        )
        r_idx = self.run_cli("index", "--rebuild")
        self.assertEqual(r_idx.returncode, 0, r_idx.stderr)

        r_rec = self.run_cli("recall", "cuántica", "--project", "demo", "--json")
        self.assertEqual(r_rec.returncode, 0, r_rec.stderr)
        payload = json.loads(r_rec.stdout)
        self.assertTrue(payload["untrusted_data"])
        self.assertGreaterEqual(payload["count"], 1)

        r_show = self.run_cli("show", "wiki/systems/demo-tool#errores-comunes")
        self.assertEqual(r_show.returncode, 0, r_show.stderr)
        self.assertIn("Solución verificada", r_show.stdout)
        self.assertNotIn("cuántica", r_show.stdout)

        # Missing fragment fails loudly instead of dumping whole file
        r_missing = self.run_cli("show", "wiki/systems/demo-tool#no-existe")
        self.assertNotEqual(r_missing.returncode, 0)

        # Path traversal blocked
        r_trav = self.run_cli("show", "../outside")
        self.assertNotEqual(r_trav.returncode, 0)

        # 6. Query tags active vs superseded ADRs
        r_q = self.run_cli("query", "arquitectura", "--project", "demo", "--zone", "decisions")
        self.assertEqual(r_q.returncode, 0, r_q.stderr)
        self.assertIn("[SUPERSEDED by ADR-002]", r_q.stdout)
        self.assertIn("[ACTIVE]", r_q.stdout)

        # 7. Verify & Hygiene Report pass cleanly
        r_ver = self.run_cli("verify", "demo", "--strict")
        self.assertEqual(r_ver.returncode, 0, r_ver.stdout + r_ver.stderr)

        r_hyg = self.run_cli("hygiene-report", "demo")
        self.assertEqual(r_hyg.returncode, 0)
        self.assertIn("zero unsolicited dreaming", r_hyg.stdout)

    def test_pre_index_secret_redaction(self) -> None:
        self.run_cli("init-project", "sec", "--goal", "Security test")
        # Simulate direct Obsidian edit containing a secret
        leaked = self.vault / "projects" / "sec" / "EXPERIMENTS.md"
        fake_key = "sk-" + "9876543210abcdefghijklmno"
        leaked.write_text(f"# Experiments\n\n## EXP-001: Leak test\nKey is {fake_key}\n", encoding="utf-8")

        # index must redact before storing in episodic.db
        self.assertEqual(self.run_cli("index", "--rebuild").returncode, 0)
        conn = sqlite3.connect(str(self.state / "index" / "episodic.db"))
        bodies = " ".join(r[0] for r in conn.execute("SELECT body FROM docs").fetchall())
        conn.close()
        self.assertNotIn(fake_key, bodies)
        self.assertIn("[REDACTED]", bodies)

        # verify must catch the leak in vault markdown
        r_ver = self.run_cli("verify", "sec")
        self.assertNotEqual(r_ver.returncode, 0)
        self.assertIn("SECRET_DETECTED", r_ver.stdout)

    def test_session_start_hook_detects_project(self) -> None:
        self.run_cli("init-project", "demo", "--workspace", str(self.repo), "--goal", "Hook test", "--write-memory-json")
        cp = subprocess.run(
            [sys.executable, str(HOOK)],
            input=json.dumps({"cwd": str(self.repo)}),
            capture_output=True,
            text=True,
            encoding="utf-8",
            env=self.env,
        )
        self.assertEqual(cp.returncode, 0, cp.stderr)
        data = json.loads(cp.stdout)
        msg = data["injectSteps"][0]["systemMessage"]["systemMessage"]
        self.assertIn("t3cortex brief demo", msg)


if __name__ == "__main__":
    unittest.main()
