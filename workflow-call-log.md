# SKILL 调用记录

## 1. 建立与分析规范

实际调用 `$microeco-amplicon`。SKILL 以克隆的官方 `microeco_tutorial` R Markdown 为来源，禁止生造接口，并规定分析链、保存物和结论等级。

## 2. 首次环境检查

临时隔离环境安装 R 4.6.2 和 microeco 2.5.0。`check_environment.R` 确认 `magrittr`、`ggplot2`、`ape`、`vegan`、`igraph` 可用。

## 3. 首次运行与问题修复

真实运行发现：

1. `cal_betadisper()` 返回 `permutest.betadisper`，不是 data.frame，不能直接 `write.csv()`。工作流改为保存可读文本和 RDS。
2. `trans_env$plot_ordination()` 需要教程依赖 `ggrepel`。该依赖被加入环境检查后重新运行。

## 4. 从零复验

修复后再次从官方数据开始运行，完成组成图、Alpha 检验、PCoA、PERMANOVA、PERMDISP、属水平 Wilcoxon、db-RDA、图和对象导出。

## 5. 结果对象断言

重新载入 `official_smoke_test.RData` 并验证：

- 三个 R6 对象均为 `microtable`；
- 原始特征 13,628 个，过滤后 13,296 个；
- 90 个样本全部在 10,000 reads 深度完成稀化；
- Bray 和 Jaccard 距离均存在。

## 6. 结论生成

根据实际结果表生成 `results/research-conclusions.md`。文档把 PERMANOVA 与 PERMDISP、环境关联与因果、差异发现与已验证标志物分开，并记录 Group 与盐度、地域混杂的限制。
