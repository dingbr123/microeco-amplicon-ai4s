# Official microeco example: result interpretation

## Analysis scope

- Data: official wetland-soil 16S rRNA example distributed with microeco.
- Groups: inland wetlands (IW), coastal wetlands (CW), and Tibet Plateau wetlands (TW).
- Samples: 30 per group, 90 total.
- Feature processing: 13,628 input features; 13,296 retained after documented taxonomy/contaminant filtering; diversity analyses used 10,000 reads per retained sample.
- Differential analysis: genus level, `filter_thres = 0.001`, pairwise Wilcoxon tests, FDR-adjusted p-values.
- Software: R 4.6.2 and microeco 2.5.0.

## Main findings

### 1. Community composition differs among wetland groups

PERMANOVA based on Bray-Curtis distance found a clear overall association between wetland group and bacterial community composition:

- R2 = 0.207
- F = 11.329
- p = 0.001

This means the IW/CW/TW group variable explains approximately 20.7% of the analyzed Bray-Curtis variation. The result is shown in `tables/permanova.csv` and `figures/pcoa_bray.png`.

The overall group difference must not be interpreted as a pure difference in group centroids. PERMDISP was also significant:

- F = 4.3613
- p = 0.018

The pairwise dispersion output especially indicates IW-TW heterogeneity (permuted p = 0.006). Therefore, the significant PERMANOVA can partly reflect unequal within-group dispersion as well as different community composition. See `tables/permdips.txt`.

### 2. Dominant phyla show descriptive group-level shifts

Proteobacteria was the most abundant phylum across the dataset, but its mean relative abundance was highest in CW. Acidobacteria was substantially higher in IW, whereas Bacteroidetes was highest in TW.

| Phylum | IW mean, % | CW mean, % | TW mean, % |
| --- | ---: | ---: | ---: |
| Proteobacteria | 23.46 | 37.42 | 31.64 |
| Chloroflexi | 17.63 | 12.43 | 11.61 |
| Bacteroidetes | 6.54 | 10.11 | 18.45 |
| Acidobacteria | 19.33 | 7.14 | 7.68 |
| Actinobacteria | 10.39 | 9.57 | 10.20 |
| Firmicutes | 2.96 | 9.25 | 5.68 |

These are mean relative abundances from `tables/taxa_abund/Phylum_abund.csv`. They describe the groups; phylum-level statistical tests were not part of this smoke test.

### 3. Estimated richness differs, but observed richness and evenness do not

Kruskal-Wallis tests with FDR adjustment found:

- Chao1: adjusted p = 0.0239
- ACE: adjusted p = 0.0280
- Observed richness: adjusted p = 0.8947
- Shannon: adjusted p = 0.9088
- Simpson and inverse Simpson: adjusted p = 0.9088
- Pielou evenness: adjusted p = 0.9088
- Coverage: adjusted p = 0.2002

Group means place IW highest and TW lowest for Chao1 and ACE:

| Group | Chao1 | ACE | Observed | Shannon |
| --- | ---: | ---: | ---: | ---: |
| IW | 4529.4 | 4708.1 | 2299.6 | 6.548 |
| CW | 4329.1 | 4518.5 | 2205.7 | 6.400 |
| TW | 4113.6 | 4272.7 | 2250.0 | 6.493 |

The supported conclusion is limited to estimated richness: Chao1 and ACE differ among groups, whereas observed richness, Shannon diversity, and evenness do not. The smoke test did not run pairwise adjusted alpha-diversity post-tests, so it does not identify exactly which group pairs differ. See `tables/alpha_kw.csv` and `figures/alpha_shannon.png`.

### 4. Many high-abundance genera differ between groups

Of 81 genera tested, 75 were significant in at least one pairwise comparison after FDR adjustment, and 26 were significant in all three pairwise comparisons.

| Comparison | Significant genera out of 81 |
| --- | ---: |
| IW vs CW | 51 |
| IW vs TW | 61 |
| CW vs TW | 56 |

Strong and consistent examples include:

| Genus | IW mean, % | CW mean, % | TW mean, % | Pattern |
| --- | ---: | ---: | ---: | --- |
| Pedobacter | 0.02 | 0.09 | 1.67 | highest in TW |
| Robiginitalea | 0.01 | 1.00 | 0.03 | highest in CW |
| Haliea | 0.01 | 0.39 | 0.07 | highest in CW |
| Anderseniella | 0.01 | 0.37 | 0.02 | highest in CW |
| Sulfurovum | 0.03 | 1.55 | 0.24 | highest in CW |
| Marinicella | 0.06 | 1.34 | 0.15 | highest in CW |
| Flavobacterium | 0.13 | 0.60 | 1.73 | highest in TW |
| Candidatus Solibacter | 2.39 | 0.12 | 0.31 | highest in IW |
| Bryobacter | 1.13 | 0.15 | 0.66 | highest in IW |
| Thiobacillus | 0.28 | 0.63 | 2.35 | highest in TW |

These are discovery results from one differential-abundance method and relative-abundance data. They are not validated biomarkers or proof of ecological function. See `tables/genus_wilcox.csv`.

### 5. Environmental variables are associated with community structure

The db-RDA model using Bray-Curtis distance explained:

- R2 = 0.307
- adjusted R2 = 0.239

In marginal environmental fits, the largest associations were:

- Temperature: r2 = 0.841, p = 0.001
- pH: r2 = 0.779, p = 0.001
- Precipitation: r2 = 0.587, p = 0.001
- Conductivity: r2 = 0.564, p = 0.001
- TOC: r2 = 0.329, p = 0.001
- TN: r2 = 0.344, p = 0.001
- NO3: r2 = 0.087, p = 0.020
- NH4: r2 = 0.005, p = 0.787

The sequential db-RDA term tests also identified Temperature, Precipitation, TOC, NH4, pH, and Conductivity, whereas NO3 and TN were not significant at the 0.05 threshold in that model. Sequential tests depend on variable order and are not independent variance partitions.

These results support environmental association, not environmental causation. See `tables/dbrda_envfit.txt`, `tables/dbrda_terms.csv`, and `figures/dbrda_environment.png`.

## Overall interpretation

The official example supports the following conclusions:

1. Bacterial community composition is strongly associated with the IW/CW/TW wetland grouping.
2. Group dispersion is also unequal, so the PERMANOVA result should not be interpreted solely as a shift in group centroids.
3. Chao1- and ACE-estimated richness differ among groups, while observed richness, Shannon diversity, and evenness do not.
4. Multiple genera have strong directional differences, including TW-associated Pedobacter, Flavobacterium, and Thiobacillus, CW-associated Robiginitalea and Sulfurovum, and IW-associated Candidatus Solibacter and Bryobacter.
5. Temperature, pH, precipitation, and conductivity show the strongest marginal associations with community structure.

## Important limitations

- `Group` is completely confounded with salinity in this example: all IW samples are non-saline, while all CW and TW samples are saline. Geographic region also differs among groups.
- Therefore, the analysis cannot separate wetland type, salinity, geographic region, and correlated environmental effects.
- Results are based on relative abundance and genus-level 16S profiles, not absolute abundance, expressed function, or strain-level identification.
- The differential analysis used one method (Wilcoxon with FDR correction). No second differential-abundance method was run as sensitivity analysis.
- The PERMANOVA and PERMDISP results concern association, not causation.
- The smoke test is intended to validate the workflow with official example data, not to provide a definitive ecological study of the wetlands.
