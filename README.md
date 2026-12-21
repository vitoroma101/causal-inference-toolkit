# Causal Inference Toolkit

Reproducible implementations of causal inference and impact evaluation methods.
Each folder contains a self-contained script, methodological notes, and clear
instructions to reproduce the results.

## Included methods

| Method | Folder | Language | Data |
|--------|--------|----------|------|
| Staggered DiD (Callaway & Sant'Anna) | [`staggered-did/`](staggered-did/) | R | Simulated |

## Why this repository

- **Reproducible:** fixed seeds, documented dependencies, clear structure.
- **Methodological rigor:** modern estimators, honest inference (clustering at assignment level), validation against known truths or real survey data.
- **Flexible:** includes both simulation-based validation (proof of concept) and applied empirical analyses when real data are available.

## Structure

```text
causal-inference-toolkit/
├── README.md
├── LICENSE
└── staggered-did/
    ├── staggered_did.R
    ├── methodological_notes.md
    ├── raw_trends.png
    ├── event_study.png
    └── density_plot.png
