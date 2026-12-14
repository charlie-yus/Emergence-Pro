# 阶段 4｜现代因果推断、TOST 等价检验与实证取证防坑

> **对应工具**：[equivalence_tost.R](../tools/econ_r/equivalence_tost.R)、[sensitivity_oster.R](../tools/econ_r/sensitivity_oster.R)、[causal_did_suite.R](../tools/econ_r/causal_did_suite.R)、[panel_and_event_study.R](../tools/econ_r/panel_and_event_study.R)
> **底线原则**：一切实证结果必须来自真实统计引擎（R / Stata / Python 经校验包），严禁 AI 口头报数或在 Stata 中用 `capture` 静默吞报错。

---

## 一、交错与连续 DID 标准决策流

1. **先验 TWFE 负权重**：用 Goodman-Bacon 分解（`bacondecomp`）查 Later-vs-Earlier 禁忌比较权重——`<10%` 可控，`10%–20%` 建议替换，`>20%` 必须改用异质性稳健估计量作主表。
2. **按数据结构选估计量**：
   - 标准吸收性交错处理（有从未处理组）→ **`Callaway–Sant'Anna`**（`did::att_gt` / Stata `csdid`，未处理组 `gvar=0`，绝不设 `-1/999`）＋ **`Sun–Abraham`**（`fixest::sunab` / `eventstudyinteract`，见 [causal_did_suite.R](../tools/econ_r/causal_did_suite.R)）＋ **`BJS 插补`**（`did_imputation`）三法互证；
   - 全部单位最终都被处理 → 加 `notyettreated` 对照组；
   - 处理可逆（1→0）或时变剂量 → `did_multiplegt_dyn`（de Chaisemartin & D'Haultfœuille）；
   - 时不变连续剂量 DID → R/Stata `contdid`（区分弱平行趋势下的水平效应 $ATT(d|d)$ 与强平行趋势下的边际斜率 $ACRT(d)$）。
3. **平行趋势擦边显著的合规 4 步解**：
   - 先报**事前联合 Wald/F 检验**（事前 5 期逐期 5% 检验天然有 22.6% 假阳性）；
   - 切换 CS / SA 清除 TWFE 跨期污染；
   - 跑 **HonestDiD（Rambachan & Roth, 2023）** 敏感性崩溃点 $\bar{M}^*$（见 `run_honest_did()`），报告相对幅度与平滑度约束下的稳健置信集；
   - 结构失衡时用**合成 DID（SDID）**、**部分池化交错 SCM（`augsynth`）**或**熵平衡**（严禁匹配 $Y$ 滞后项或坏控制）。
4. **跨层级安慰剂致命坑**：政策冲击在**城市/省层面**、数据是**企业面板**时，**严禁直接对企业行做随机置换安慰剂**！必须按城市/省层面随机抽伪试点，再 `merge` 回企业面板重跑 500–1000 次。

---

## 二、“不显著 ≠ 无效应”：TOST 双单侧等价检验

只要论文要主张“某投入没有效果”“承诺未兑现”或“两类组无显著差异”，**绝不能只凭 $p > 0.10$ 下结论**（样本不足或噪音大同样不显著）。

必须事前锁最小有意义效应边界 $[-b, +b]$，调用 [equivalence_tost.R](../tools/econ_r/equivalence_tost.R) 的 `tost_equivalence()`：
- 仅当两个单侧检验均显著（$p_{\text{TOST}} < 0.05$，等价于 **90% 置信区间完整落入 $(-b, +b)$ 内部**）时，才能声称“在界限 $b$ 内统计等价于零”；
- 若 90% CI 越过边界，必须诚实撤回“无效应”主张，改述为“样本内未能精确排除有意义效应”。

---

## 三、内生性对症治理与敏感性边界（禁堆“全家桶”）

先明确**最可能的内生性来源与偏误方向**，再选 1–2 个最贴合方法：
- **遗漏变量（OVB）**：升级高维交互固定效应（`行业×年` / `省份×年`）＋ [sensitivity_oster.R](../tools/econ_r/sensitivity_oster.R) 跑 **Oster (2019) 完整矩方程 $\delta$**（要求短/长模型严格同样本）与 **Cinelli–Hazlett (2020) $RV_q$ / $RV_{q,\alpha}$**。
- **反向因果**：使用前置滞后 $X_{t-1}$ ＋ 领跑安慰剂（Lead Placebo，$X_{t+1}$ 回归 $Y_t$）。
- **工具变量（IV）**：优先海外外生行业/任务暴露映射 IV、Leave-One-Out Bartik IV（须报 Rotemberg 权重）、历史地理/自然事件 IV；必报第一阶段 **Kleibergen–Paap rk Wald F**（弱 IV 补 Anderson–Rubin 置信区间 / LIML）与 **Hansen J**。
- **无完美外生冲击时**：不要硬造脆弱 IV，改走 **负对照暴露/负对照结果 ＋ 同期政策赛马 ＋ 三维下沉面板（如 `企业×技术领域×年` 加 `企业×年 FE`）＋ 替代解释矩阵**，并如实对齐主张上限。
- **机制与异质性规范**：机制首选直接微观渠道代理 $X \to M$ ＋ 处理前特征交互 $X \times Z$（弃用有争议的温忠麟三步占比）；分组异质性**禁止只看“一组显著一组不显著”**，必报组间系数差异检验（Wald / Chow / 费舍尔组合检验，见 `wald_diff()`）。

---

## 四、实证取证 4 大高频致命陷阱

1. **非平衡面板滞后错位**：企业存在跳年或晚上市时，严禁直接按行 `shift(1)`！必须使用 [panel_and_event_study.R](../tools/econ_r/panel_and_event_study.R) 中的 `strict_lag_join()` 按 `(id, year - k)` 做**日历年精确关联**并检查 `gap_warnings`。
2. **事件窗口污染与右删失**：检验公告后是否触发新增监管问询或资本开支兑现时，必须剥离 **`t=0` 当日伴随公告、历史问询回复函与滞后处罚**；对距数据截止日不足完整兑现窗口的近期事件，必须明确标注**右删失（Right-Censoring）**，绝不能归入“未兑现”。
3. **事件聚集与截面相关性**：股市题材/政策公告高度扎堆发生，普通 $t$ 检验会严重高估显著性；CAR 事件研究须采用 **FF3 / CH-4 多因子模型 ＋ Kolari–Pynnönen（2010）截面相关修正 $t$ 检验 ＋ Corrado 非参秩检验**（见 `event_study()`），并单列澄清/蹭热点公告的 `[-10, -2]` 事前抢跑作为对照。
4. **多零值计数变量缩放敏感**：`ln(1 + y)` 在高比例零值与大方差样本中对量纲敏感（Chen & Roth, 2024），专利/计数类结果必补 **PPML 泊松固定效应回归**（见 `run_fe_panel(..., family = "ppml")`）验证方向稳健。
