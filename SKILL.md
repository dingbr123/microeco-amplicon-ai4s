---
name: microeco-amplicon
description: Analyze amplicon feature tables with the official microeco R workflow, covering import, preprocessing, normalization, community exploration, statistics, visualization, and evidence-based reporting. Use for downstream 16S/ITS ASV or OTU projects; use DADA2 or QIIME 2 for raw FASTQ denoising before importing into microeco.
metadata:
  short-description: Reproducible microeco amplicon analysis and reporting
---

# microeco amplicon analysis

Use the cloned official tutorial as the source of truth, not memory or invented examples. The tutorial is pinned in `references/microeco_tutorial/`; read `references/source-index.md` before starting and use the exact classes, methods, parameters, and output fields demonstrated there.

## Scope and data boundary

This skill starts from downstream amplicon data: an ASV/OTU feature table, sample metadata, and preferably a taxonomy table and phylogenetic tree.

- For raw paired-end FASTQ files, first perform primer removal, quality filtering, denoising, merging, chimera removal, taxonomy assignment, and tree construction with the upstream tool's official workflow. Use `file2meco::qiime2meco()` for QIIME 2 outputs or `file2meco::phyloseq2meco()` for a phyloseq object.
- Do not claim that microeco performs raw-read denoising. Its documented preprocessing starts with the feature table and microtable data preparation.
- Do not analyze unpublished data by uploading it to an external service unless the user explicitly requests that action.

## Required workflow

1. Record the project question, experimental unit, group variable, covariates, batch variables, sequencing region, upstream denoiser, taxonomy database, and software versions.
2. Inspect all input tables before analysis. Feature names must be row names in the feature and taxonomy tables; sample names must be column names in the feature table and row names in the metadata and environmental tables.
3. Create a `microtable` object and retain an untouched clone with `clone()`. R6 assignment does not make an independent copy.
4. Run `tidy_taxonomy()`, remove documented contaminants such as mitochondria and chloroplasts when appropriate, run `tidy_dataset()`, and explicitly record feature filtering thresholds.
5. Normalize according to the next analysis. Use rarefaction for depth-equalized diversity workflows, and use the method documented for the selected differential or compositional analysis. Do not apply one normalization blindly to every module.
6. Explore composition, alpha diversity, beta diversity, and group differences. Save both the statistical tables and the plotting data, not only images.
7. Add environmental, network, functional, ecological-assembly, or machine-learning modules only when the scientific question and data support them.
8. Produce `research-conclusions.md` from the generated result tables. State the analysis method, effect direction, uncertainty, adjusted significance, and support limits. Never infer causation from an observational association.

Read these references as needed:

- `references/workflow.md` for the end-to-end operating procedure and import paths.
- `references/analysis-menu.md` for the exact official examples behind each analysis module.
- `references/reporting.md` for the evidence and conclusion rules.
- `references/microeco_tutorial/15-Pipeline.Rmd` for the official pipeline examples.

## Execution rules

- Run `Rscript scripts/check_environment.R` before a project run. It reports availability without silently installing packages.
- Use `Rscript scripts/run_official_smoke_test.R <output-dir>` to validate a new microeco installation against the tutorial data.
- Copy `assets/project-template/config.R` into the project, edit paths and design fields, then run `Rscript scripts/run_project.R <config-file>`.
- Keep `set.seed(123)` or another recorded seed for rarefaction, permutation, tree, network, and machine-learning steps.
- Check function help by class name, for example `?microtable`, `?trans_norm`, `?trans_diff`, and `?trans_env`. If the installed API differs from the pinned tutorial, stop using the differing call and consult that installed version's help before adapting.
- Preserve raw inputs, the used config, result CSV/TSV files, figures, session information, and the official tutorial commit.

## Analysis routing

- For QIIME 2 input, use the documented `qiime2meco()` example in `references/microeco_tutorial/08-file2meco.Rmd`.
- For custom CSV/TSV tables, use the `microtable$new()` format documented in `02-basic_class.Rmd`.
- For composition and shared/unique features, use `trans_abund` and `trans_venn`.
- For alpha and beta diversity, use `trans_alpha`, `trans_beta`, and `trans_rarefy`; for overall community separation, pair PERMANOVA with PERMDISP rather than reporting PERMANOVA alone.
- For differential taxa, use `trans_diff` with a method appropriate to the design. Save the tested table, adjusted p-values, group direction, and the method name.
- For environment-linked structure, use `trans_env` (ordination, Mantel, or correlation) and describe association, not causation.
- For co-occurrence, use `trans_network`. A network edge is an association hypothesis, not proof of biological interaction.
- For function, use `trans_func` and label results as predicted potential unless function was measured directly.
- For classification or regression, use `trans_classifier` only with a held-out validation design and report performance beyond training accuracy.

## Deliverable

Place project results under `results/microeco/` unless the user specifies otherwise. Include:

- `tables/`: filtered feature table, taxa abundance, alpha/beta results, statistical tests, and optional module outputs.
- `figures/`: composition, diversity, ordination, and optional evidence modules.
- `objects/`: the raw and analyzed R6 objects.
- `config-used.R`, `session-info.txt`, and `run-log.txt`.
- `research-conclusions.md`: findings that are traceable to the saved tables and figures.
