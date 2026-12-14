# 经实测核验的高杠杆开源科研工具与 Agent Skills 精选

> **最后核验日期**：2026-12-14（GitHub API 实测核验）
> **安装纪律**：切忌把几百项技能大仓整包塞进 Agent 技能目录（会撑爆上下文并引发指令冲突）。按当前阶段每次只抽装 **1–3 个**直接相关的核心技能，其余仅作字典查阅。

---

## 一、经管实证、计量与因果推断

| 开源仓库 | 核心能力与推荐用法 |
|---|---|
| [brycewang-stanford/Auto-Empirical-Research-Skills](https://github.com/brycewang-stanford/Auto-Empirical-Research-Skills) | 覆盖社科实证全流程的技能索引；建议仅按需抽装 Stata/R/Python 主流程模块，勿全仓导入 |
| [brycewang-stanford/StatsPAI](https://github.com/brycewang-stanford/StatsPAI) | Python 生态平替 Stata/R 实证计量（`reghdfe` / `csdid` / `rdrobust` / `synth`），带 MCP 与 Skill |
| [pedrohcgs/claude-code-my-workflow](https://github.com/pedrohcgs/claude-code-my-workflow) | CSDID 作者 Pedro Sant'Anna 开源科研流：重点借鉴 `credible-claims`、`data-analysis`、`audit-reproducibility`、`devils-advocate`、`adjudicate-review` |
| [Lambenthan/empiricalwiki](https://github.com/Lambenthan/empiricalwiki) | 经管实证 10 类实体文献知识图谱（变量/数据/模型/机制/识别/稳健性等） |
| [xiaomihu1992/econometrics-skill](https://github.com/xiaomihu1992/econometrics-skill) | 17 种因果推断估计量技能（含中文指南） |
| [dylantmoore/stata-skill](https://github.com/dylantmoore/stata-skill) ＋ [haoyu-haoyu/stata-ai-fusion](https://github.com/haoyu-haoyu/stata-ai-fusion) | 规范 Stata 语法与 `reghdfe`/`coefplot`/`gtools` 出表参考 |
| [mimaowang/Econ-Variation](https://github.com/mimaowang/Econ-Variation) | 中国经管准自然实验与外生变异案例库（附政策原文核查规范） |
| [niuniuhaoyu/contdid](https://github.com/niuniuhaoyu/contdid) / [woahidmurad/ivlewfe](https://github.com/woahidmurad/ivlewfe) | Stata 外部包：连续处理 DID（Callaway et al., 2024）与面板 Lewbel 异方差 IV |
| [TiesdeKok/chatgpt_paper](https://github.com/TiesdeKok/chatgpt_paper) | *Management Science* (2025) 伴随代码：经管 LLM 文本分析漏斗架构与分布先验 Prompt |
| [uber/causalml](https://github.com/uber/causalml) / [py-why/dowhy](https://github.com/py-why/dowhy) / [py-why/EconML](https://github.com/py-why/EconML) | Python 因果推断、CATE 与双重机器学习（DML）基础库 |

---

## 二、文献精读、写作与完整性审计

| 开源仓库 | 核心能力与推荐用法 |
|---|---|
| [Yuan1z0825/nature-skills](https://github.com/Yuan1z0825/nature-skills) | 通用科研精读、引用核验、统计检查与模拟审稿套件 |
| [brycewang-stanford/Awesome-Journal-Skills](https://github.com/brycewang-stanford/Awesome-Journal-Skills) | AMJ / SMJ / AMR / ASQ / OrgSci 分环节写作与审稿模块（按目标刊每次只调 1 项） |
| [Imbad0202/academic-research-skills](https://github.com/Imbad0202/academic-research-skills) | 苏格拉底对话式研究规划与独立审稿人技能（持续迭代活跃） |
| [ai4s-research/ai4s-skills](https://github.com/ai4s-research/ai4s-skills) ＋ [wanshuiyin/Anti-Autoresearch](https://github.com/wanshuiyin/Anti-Autoresearch) | 论文证据完整性审计、真引用抓取、引文取证与全稿一致性核查 |
| [FeijiangHan/PaperForge](https://github.com/FeijiangHan/PaperForge) ＋ [QAbot-zh/citation-checker](https://github.com/QAbot-zh/citation-checker) | 中文主动式论文精读与本地免 API Crossref/OpenAlex 题录核验 |
| [blader/humanizer](https://github.com/blader/humanizer) ＋ [op7418/Humanizer-zh](https://github.com/op7418/Humanizer-zh) | 英文与中文去 AI 味底座（砍过度对冲与模板化套话） |
| [Adkid-Zephyr/anti-defensive-writing-Skill](https://github.com/Adkid-Zephyr/anti-defensive-writing-Skill) ＋ [Kiterlin/anti-defensive-writing](https://github.com/Kiterlin/anti-defensive-writing) | 反防御性写作（配合遮住测试防止误删科学边界） |
| [AIScientists-Dev/academic-humanizer](https://github.com/AIScientists-Dev/academic-humanizer) ＋ [danyuchn/asd-ste100-skill](https://github.com/danyuchn/asd-ste100-skill) | 学术语境论断校准与受控清晰表达规范 |
| [OthmanAdi/planning-with-files](https://github.com/OthmanAdi/planning-with-files) ＋ [muratcankoylan/Agent-Skills-for-Context-Engineering](https://github.com/muratcankoylan/Agent-Skills-for-Context-Engineering) | 长任务三文件持久化记忆与上下文防退化压缩 |

---

## 三、已实测排雷清单（避坑提醒）

1. **`epoko77-ai/im-not-ai`**：为韩语专用去 AI 味工具，中英文写作请勿误装。
2. **`SNL-UCSB/paper-writing-skill`**：2026-12-14 实测已返回 404 下线，改用 `nature-skills` 或 `Best-Paper-Writing-Skill`。
3. **黑盒“一键发顶会”全自动框架**：脱离基线复现与预分析契约的全自动生成框架极易产出幻觉与伪结论，严禁用于正式科研。
4. **自动外发私有稿件/PDF 的第三方插件**：未发表手稿与受限商业数据严禁上传陌生在线工具或自动外发 OCR 插件。
