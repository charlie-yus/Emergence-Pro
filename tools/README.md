# `tools/` — 科研自动化质检与实证脚手架

全部脚本均为**独立、零私有路径依赖**的开源工具，支持 Mac / Linux / Windows。运行 `bash tools/tests/run_smoke_tests.sh` 可 5 秒完成全套环境自检。

---

## 一、`paper_ci/` — 论文一致性 CI、三线表生成与 PAP 模板（纯 Python 3 标准库）

| 文件 | 作用 | 快速命令 |
|---|---|---|
| `check_numbers_ci.py` | 核查冻结文件 SHA-256、拦截禁用词（`p=0.000`/因果越界/`TODO`）、正文与表格数字全量回查结果 CSV | `python3 tools/paper_ci/check_numbers_ci.py --config ci_config.json --out-md ci_report.md` |
| `table_gen.py` | 从标准结果 CSV 一键输出 `amj` / `jfe` / `cn_gb`（中文国标）Markdown + LaTeX 三线表 | `python3 tools/paper_ci/table_gen.py --input res.csv --style cn_gb --title "表1 基准回归" --out-md t1.md --out-tex t1.tex` |
| `TEMPLATE_pre_analysis_plan.md` | 跑全套回归前冻结假设、方程、TOST/Oster/HonestDiD 门槛与止损规则的 PAP 模板 | 复制到项目目录填写并记录哈希 |

---

## 二、`prose_audit/` — 双语学术文风自动质检（纯 Python 3 标准库）

| 文件 | 作用 | 快速命令 |
|---|---|---|
| `prose_lint.py`（依赖同目录 `prose_metrics.py`、`prose_cliches.json`） | 扫描连续 4 段等长单调窗口（对照顶刊参考 CV）、超长句、过强因果宣称、防御开头、AI 套话与理论段缺引用 | `python3 tools/prose_audit/prose_lint.py --input draft.md --profile auto --out-md prose_report.md` |

> 可用 `--profile cn_top | amj_en | jfe_en` 指定对标档位，或 `--dictionary custom.json` 替换套话表。脚本无法检测中文句式杂糅，终稿须人工通读首句与过渡段。

---

## 三、`text_audit/` — 文本“防假零”与稀有事件盲审信度（Python：`numpy`, `pandas`）

| 文件 | 核心函数 | 解决痛点 |
|---|---|---|
| `corpus_integrity.py` | `clean_anti_false_zero()`、`audit_corpus_integrity()` | 严防缺文件/扫描空文本（`<500` 字）被静默填 `0`；核验子章节命中 ≤ 全文命中 |
| `sampling.py` | `stratified_sample()`、`build_negative_control_pool()` | 无放回分层 IPW 抽样（自动拦阻单样本孤立层）＋ 答案键隔离的盲审负对照题包 |
| `reliability.py` | `krippendorff_alpha()`、`cohens_kappa()`、`rare_class_audit()`、`export_adjudication_sheet()` | 名义/定序/定距 α、κ、稀有类 Wilson 95% 区间与患病率偏误、分歧仲裁表 |

---

## 四、`econ_r/` — R 现代计量模板

| 文件 | 核心函数 | 依赖 R 包 |
|---|---|---|
| `equivalence_tost.R` | `tost_equivalence()`、`batch_tost_table()` | `data.table` |
| `sensitivity_oster.R` | `oster_delta()`、`cinelli_hazlett_rv()`、`sensitivity_from_fits()` | `fixest` |
| `causal_did_suite.R` | `run_sun_abraham()`、`run_callaway_santanna()`、`run_honest_did()` | `data.table`, `fixest`, `did`, `HonestDiD` |
| `panel_and_event_study.R` | `strict_lag_join()`、`run_fe_panel()`、`wald_diff()`、`event_study()` | `data.table`, `fixest`（事件研究仅需基础 R） |
