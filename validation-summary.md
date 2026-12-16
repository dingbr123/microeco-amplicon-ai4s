# microeco official smoke test

Run date: 2026-12-14, Asia/Shanghai

## Environment

- R: 4.6.2
- microeco: 2.5.0
- ggplot2: 4.0.5
- ape: 5.8.1
- vegan: 2.7.8
- ggrepel: 0.9.8
- igraph: 2.3.4

R and R packages were installed in an isolated temporary environment. The user's global R configuration was not changed.

## Result

The official tutorial dataset ran to completion through:

- microtable construction and taxonomy cleaning;
- mitochondrial/chloroplast filtering;
- taxonomic abundance calculation;
- rarefaction and alpha diversity;
- Bray-Curtis/Jaccard beta diversity;
- phylum composition visualization;
- Kruskal-Wallis alpha-diversity tests;
- PCoA;
- PERMANOVA and PERMDISP;
- genus-level Wilcoxon differential abundance;
- db-RDA, ordination ANOVA and environmental factor fitting;
- export of tables, figures, RData and session information.

## Input and normalized data

- Original feature count: 13,628
- Filtered feature count: 13,296
- Samples: 90
- Rarefied reads per retained sample: 10,000

## Selected result checks

- Alpha tests: 9 test rows; Chao1 and ACE retained non-`ns` results after p-value adjustment.
- Genus Wilcoxon output: 243 taxon-by-comparison rows; 168 rows had a non-`ns` significance label.
- PERMANOVA: R2 = 0.2066, F = 11.3286, p = 0.001.
- PERMDISP: F = 4.3613, p = 0.018.
- Five publication-scale PNG figures were generated and opened successfully.
- The saved R6 objects were reloaded and asserted: all 90 samples had exactly 10,000 reads after rarefaction.

## Skill fixes confirmed by the run

- PERMDISP returns a `permutest.betadisper` object, not a data.frame. It is now saved as printed text and RDS.
- `trans_env$plot_ordination()` requires `ggrepel`; this dependency is now included in the environment check.

## Files

- `tables/`: exported feature, taxonomy, abundance, diversity and statistical results
- `figures/`: five generated PNG figures
- `objects/`: analyzed R6 objects and PERMDISP test object
- `session-info.txt`: exact package session
