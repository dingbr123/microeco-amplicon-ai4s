# microeco 扩增子分析：可复用 AI4S 工作流与官方示例复现

这个仓库把一个可复用的 `microeco-amplicon` SKILL、实际调用记录、分析脚本、结果表和可视化报告放在一起，用于复现官方 `microeco_tutorial` 的湿地土壤 16S rRNA 示例。

- GitHub Pages：<https://dingbr123.github.io/microeco-amplicon-ai4s/>
- 主 SKILL：`skills/microeco-amplicon/SKILL.md`
- 分析入口：`analysis/scripts/run_official_smoke_test.R`
- 工作流调用记录：`analysis/workflow-call-log.md`
- 完整解读：`analysis/results/research-conclusions.md`

## 科研需求

官方示例包含 90 个湿地土壤样本，分为 IW、CW、TW 三组，每组 30 个样本。项目需要完成从特征表到群落差异、统计检验和环境关联分析的完整流程，并把分析过程沉淀为能够在新项目中复用的 SKILL。

## SKILL 设计

`skills/microeco-amplicon/SKILL.md` 明确规定：

1. 原始 FASTQ 先由 QIIME 2/DADA2 处理，microeco 从 ASV/OTU 特征表开始；
2. 保留原始 R6 对象并用 `clone()` 建立独立副本；
3. 记录分类清理、污染过滤、低丰度过滤、稀化和随机种子；
4. 用组成、Alpha、Beta、PERMANOVA/PERMDISP 和差异丰度构成核心分析链；
5. 环境模型、网络、功能预测和机器学习只作为有前提的解释模块；
6. 结论必须区分描述、统计关联、预测与因果；
7. 保存结果表、图和 session 信息，使每条结论都可以回查。

## 实际调用与复现结果

运行环境为 R 4.6.2、microeco 2.5.0。官方 smoke test 已实际运行通过，覆盖：

- microtable 创建、分类清理、线粒体和叶绿体过滤；
- 13,628 个输入特征过滤为 13,296 个；
- 90 个样本分别稀疏化至 10,000 reads；
- 组成图、Alpha 多样性、PCoA、PERMANOVA、PERMDISP；
- 属水平 Wilcoxon 差异分析与 FDR 校正；
- db-RDA、环境变量拟合、结果导出和对象复核。

主要结果：

- Bray-Curtis PERMANOVA：R² = 0.207，F = 11.329，p = 0.001；
- PERMDISP：F = 4.3613，p = 0.018，说明组内离散度也不同；
- Chao1 和 ACE 的 FDR 校正后 p 值分别为 0.0239 和 0.0280，但 Observed richness、Shannon 和均匀度无显著差异；
- 81 个高丰度属中有 75 个至少在一种两两比较中显著；
- db-RDA 的 R² = 0.307，校正 R² = 0.239；Temperature、pH、Precipitation 和 Conductivity 的边际关联最强。

## 解释边界

本数据中 `Group` 与盐度完全共线：IW 全为非盐土，CW 和 TW 全为盐土，地域分布也不同。因此只能报告组间关联，不能把结果归因于湿地类型、盐度或地域中的单一因素。差异丰度只使用一种方法，也没有做第二种方法的敏感性分析。

## 本地复现

核心环境为 R、`microeco`、`ggplot2`、`ape`、`magrittr` 和 `ggrepel`。脚本与环境要求见 `analysis/README.md`。
