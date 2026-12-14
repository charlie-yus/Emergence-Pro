# Emergence-Pro

An AI-assisted empirical research operating system for graduate papers and top-journal submissions (Management, Finance, Economics — e.g., AMJ, SMJ, OrgSci, JFE, *Economic Research Journal*, *Management World*).

- **Looking for a beginner undergraduate thesis workflow?** Use [Emergence](https://github.com/charlie-yus/Emergence) instead (zero econometric jargon, step-by-step to graduation).
- **Use Emergence-Pro when** you need rigorous identification, LLM/text measurement validation, pre-analysis plans, automated manuscript CI, and publication-grade prose auditing.

---

## 一、30 秒看懂这个仓库

`Emergence-Pro` 只做两件事：**防返工的科研方法论**（`guides/`，6 份单真相源实战卡）＋ **克隆即跑的科研质检与计量脚手架**（`tools/`，Python + R）。

给你的 AI（Claude Code / Codex / Cursor / Antigravity）发一句话即可开始：

> 请读本仓库的 `AGENTS.md`，结合我当前所处的阶段，只加载对应的 1 份 `guides/` 文档与所需脚本带我推进。

---

## 二、全流程 6 阶段地图（做哪一步，只看哪一页、只跑对应脚本）

| 阶段 | 必读指南（1 份） | 核心门禁与防坑重点 | 直接可用的配套脚本（`tools/`） |
|---|---|---|---|
| **1. 选题与设计** | [01-topic-and-design.md](guides/01-topic-and-design.md) | 5 路独立红队压测、第 1 周真实数据预检、ClaimNov 查新、撞题 6 切口、假设 1 页+ 厚推导、PAP 冻结 | [TEMPLATE_pre_analysis_plan.md](tools/paper_ci/TEMPLATE_pre_analysis_plan.md) |
| **2. 文献与证据** | [02-lit-and-evidence.md](guides/02-lit-and-evidence.md) | **未核验全文 PDF 绝不入正引**、本地 SQLite FTS5 原句/页码底座、三区争议地图综述 | — |
| **3. 数据与 LLM 测度** | [03-data-and-llm.md](guides/03-data-and-llm.md) | 打破年报词频 6 类新数据、**文本“防假零”门禁**、LLM 7 步 SOP + DSL/SIMEX 纠偏、稀有类 IPW 盲审 | [corpus_integrity.py](tools/text_audit/corpus_integrity.py)、[sampling.py](tools/text_audit/sampling.py)、[reliability.py](tools/text_audit/reliability.py) |
| **4. 因果与实证取证** | [04-causal-and-forensics.md](guides/04-causal-and-forensics.md) | 交错/连续 DID + HonestDiD、**TOST 等价检验**、内生性对症治理、日历年滞后/右删失/截面相关 4 大防坑 | [equivalence_tost.R](tools/econ_r/equivalence_tost.R)、[sensitivity_oster.R](tools/econ_r/sensitivity_oster.R)、[causal_did_suite.R](tools/econ_r/causal_did_suite.R)、[panel_and_event_study.R](tools/econ_r/panel_and_event_study.R) |
| **5. 写作与去 AI 味** | [05-writing-and-voice.md](guides/05-writing-and-voice.md) | **硬分工（终稿文字禁交 GPT）**、去防御三处定位门禁、摘要/结语标尺、段长分布破壁、人工清句式杂糅 | [prose_lint.py](tools/prose_audit/prose_lint.py) |
| **6. CI、审稿与返修** | [06-ci-review-and-rr.md](guides/06-ci-review-and-rr.md) | 论文 CI 四连检、10 篇顶刊盲排前 40%、三轮停手、Rebuttal 四段式与附录反制 AI 审稿 | [check_numbers_ci.py](tools/paper_ci/check_numbers_ci.py)、[table_gen.py](tools/paper_ci/table_gen.py) |

---

## 三、按需查阅的参考文档（无需默认塞进 AI 上下文）

- **[references/research-playbook.md](references/research-playbook.md)**：AI 科研协作 9 大避坑铁律、审稿意见 P0–P3 四刀切法、探索期 MVP 沙盒技巧（含转正进发表稿的前置条件）。
- **[references/open-source-skills.md](references/open-source-skills.md)**：经 GitHub API 实测核验的高杠杆开源科研仓库与 Agent Skills 精选（含排雷清单）。
- **[tools/README.md](tools/README.md)**：全部 Python/R 工具的命令行参数与依赖说明。

---

## 四、5 秒验证本机环境

```bash
git clone https://github.com/charlie-yus/Emergence-Pro.git
cd Emergence-Pro
bash tools/tests/run_smoke_tests.sh
```

> 隐私红线：本仓库仅含通用方法论与脱敏脚本。原始数据、付费数据库、未发表论文全文与 API 密钥请始终保留在本地或私有加密备份中。
