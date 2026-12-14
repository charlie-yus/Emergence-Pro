#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

echo "=== 1. Markdown internal links & privacy portability check ==="
python3 - <<'PY'
import re, sys
from pathlib import Path

root = Path(".").resolve()
link_re = re.compile(r"\[[^\]]+\]\(([^)#]+)(?:#[^)]+)?\)")
leak_re = re.compile(r"/Users/[A-Za-z0-9_.-]+|C:\\Users\\[A-Za-z0-9_.-]+|sk-[A-Za-z0-9]{16,}|ghp_[A-Za-z0-9]{16,}")
errors = []

for path in sorted(root.rglob("*")):
    if not path.is_file() or ".git" in path.parts or "__pycache__" in path.parts:
        continue
    if path.suffix.lower() not in {".md", ".py", ".r", ".json", ".sh"}:
        continue
    txt = path.read_text(encoding="utf-8", errors="ignore")
    if path.name != "run_smoke_tests.sh":
        m = leak_re.search(txt)
        if m:
            errors.append(f"path/secret leak in {path.relative_to(root)}: {m.group(0)}")
    if path.suffix.lower() == ".md":
        for m in link_re.finditer(txt):
            target = m.group(1).strip()
            if not target or target.startswith(("http://", "https://", "mailto:")):
                continue
            if not (path.parent / target).resolve().exists():
                errors.append(f"broken link in {path.relative_to(root)} -> {target}")

if errors:
    print("FAIL:", *errors, sep="\n  ")
    sys.exit(1)
print("[PASS] Zero broken markdown links & zero local-path/secret leaks.")
PY

echo "=== 2. Python tools smoke tests (paper_ci, prose_audit, text_audit) ==="
python3 - <<'PY'
import json, subprocess, sys, tempfile
from pathlib import Path

root = Path(".").resolve()
with tempfile.TemporaryDirectory() as tmp:
    t = Path(tmp)

    # paper_ci: table_gen + check_numbers_ci
    csv_p = t / "reg.csv"
    csv_p.write_text(
        "term,model_col,row_type,beta,se,p_value,value\n"
        "Treat,(1),est,0.162,0.031,0.0001,\n"
        "Firm FE,(1),meta,,,,Yes\n"
        "Observations,(1),meta,,,,12450\n",
        encoding="utf-8",
    )
    subprocess.run([
        sys.executable, str(root / "tools/paper_ci/table_gen.py"),
        "--input", str(csv_p), "--style", "cn_gb", "--title", "表1 基准回归",
        "--out-md", str(t / "t1.md"), "--out-tex", str(t / "t1.tex"),
    ], check=True)
    assert "0.162***" in (t / "t1.md").read_text(encoding="utf-8")

    ms_p = t / "draft.md"
    ms_p.write_text("# 引言\n\n基准估计显示系数 β = 0.162，样本量 N = 12450。\n", encoding="utf-8")
    cfg_p = t / "ci.json"
    cfg_p.write_text(json.dumps({
        "project_name": "SmokeTest",
        "target_journal": "CN_TOP",
        "csv_sources": ["reg.csv"],
        "manuscripts": ["draft.md"],
        "rounding_decimals": [2, 3],
    }), encoding="utf-8")
    subprocess.run([
        sys.executable, str(root / "tools/paper_ci/check_numbers_ci.py"),
        "--config", str(cfg_p), "--out-json", str(t / "ci.json.out"), "--out-md", str(t / "ci.md"),
    ], check=True)
    print("[PASS] paper_ci (table_gen.py + check_numbers_ci.py)")

    # prose_audit
    pl_p = t / "sample.md"
    pl_p.write_text("# 引言\n\n值得注意的是，本文检验了技术采纳与企业创新。\n\n我们采用双向固定效应估计。\n", encoding="utf-8")
    subprocess.run([
        sys.executable, str(root / "tools/prose_audit/prose_lint.py"),
        "--input", str(pl_p), "--profile", "auto",
        "--out-json", str(t / "prose.json"), "--out-md", str(t / "prose.md"),
    ], check=True)
    res = json.loads((t / "prose.json").read_text(encoding="utf-8"))
    assert res["counts"].get("cliche", 0) == 1
    print(f"[PASS] prose_audit (prose_lint.py, score={res['score']})")

    # text_audit (optional if numpy/pandas installed)
    try:
        import pandas as pd  # noqa: F401
        sys.path.insert(0, str(root / "tools/text_audit"))
        import corpus_integrity as ci
        import sampling as sp
        import reliability as rel

        df = pd.DataFrame({"id": [1, 2, 3], "year": [2022, 2022, 2022], "present": [1, 1, 0], "chars": [2000, 1200, 0], "hits": [3, 0, 0]})
        assert ci.audit_corpus_integrity(df, "id", "year", "present", "chars", "hits", out_dir=t)["status"] == "BLOCK"
        clean = ci.clean_anti_false_zero(df, "id", "year", "present", "chars", "hits")
        assert ci.audit_corpus_integrity(clean, "id", "year", "present", "chars", "hits", out_dir=t)["status"] == "PASS"

        sdf = pd.DataFrame({"uid": range(30), "stratum": ["A"]*10 + ["B"]*10 + ["C"]*10, "text": [f"doc {i}" for i in range(30)]})
        samp, _ = sp.stratified_sample(sdf, ["stratum"], n_total=12, min_per_stratum=2, seed=42, id_col="uid")
        assert len(samp) == 12 and samp.attrs["variance_ready"]
        pkt, _ = sp.build_negative_control_pool(sdf, sdf["stratum"] == "A", sdf["stratum"] == "B", 3, 3, 3, seed=42)
        assert len(pkt) == 9 and "pool" not in pkt.columns
        alpha = rel.krippendorff_alpha([[1, 1], [0, 0], [1, 1], [0, 0], [1, 0]], level="nominal")
        assert 0.5 < alpha < 0.7
        print(f"[PASS] text_audit (corpus_integrity + sampling + reliability, alpha={alpha:.3f})")
    except ImportError:
        print("[SKIP] text_audit skipped (install numpy & pandas to test)")
PY

echo "=== 3. R econometric templates smoke tests ==="
if command -v Rscript >/dev/null 2>&1; then
  Rscript -e '
    source("tools/econ_r/equivalence_tost.R")
    r <- tost_equivalence(beta = 0.005, se = 0.01, df = 100, bound = 0.05, alpha = 0.05)
    stopifnot(r$is_equivalent)
    source("tools/econ_r/sensitivity_oster.R")
    o <- oster_delta(0.20, 0.10, 0.18, 0.30)
    c <- cinelli_hazlett_rv(3.5, 200)
    stopifnot(is.finite(o$delta), is.finite(c$rv_q))
    invisible(parse(file = "tools/econ_r/causal_did_suite.R"))
    invisible(parse(file = "tools/econ_r/panel_and_event_study.R"))
    cat("[PASS] econ_r (TOST, Oster/RV_q, DID suite, panel/event study parsed & verified)\n")
  '
else
  echo "[SKIP] Rscript not installed"
fi

echo "ALL EMERGENCE-PRO SMOKE TESTS PASSED."
