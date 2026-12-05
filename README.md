# Chemva

**Canva for medicinal chemists.** Paste SMILES and assay data from Excel — or pull an entire SAR series directly from ChEMBL — to generate R-group SAR tables, lead evolution routes, activity–property scatter plots, compound cards, automated SAR insights, Free-Wilson next-batch suggestions, and ADME comparisons. Export straight to **editable native PowerPoint (`.pptx`)** or high-DPI PNG.

[![Live App](https://img.shields.io/badge/Live_App-Open_Chemva-2563a8?style=flat-square)](https://yangsong0626.github.io/chemva/)
[![Desktop App](https://img.shields.io/badge/Desktop_App-macOS_%7C_Windows_%7C_Linux-0f766e?style=flat-square)](https://github.com/yangsong0626/chemva/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=flat-square)](LICENSE)
[![Privacy: 100% Local](https://img.shields.io/badge/Compute-100%25_Local_RDKit_WASM-16a34a?style=flat-square)](#why-chemva)
[![Language: 中文](https://img.shields.io/badge/Docs-中文说明-orange?style=flat-square)](README.zh-CN.md)

**[▶ Try Chemva Live](https://yangsong0626.github.io/chemva/)** · **[⬇ Download Desktop App](https://github.com/yangsong0626/chemva/releases/latest)** · **[Target Index](https://yangsong0626.github.io/chemva/targets.html)** · **[中文说明](README.zh-CN.md)**

> 🔒 **Zero data upload.** All structure rendering, MCS / R-group decomposition, descriptor calculations, and `.pptx` generation run 100% locally in your browser via RDKit.js (WebAssembly) and PptxGenJS. Your pasted structures and assay data never leave your machine.

![Chemva Demo — Paste SMILES to SAR Table, Lead Route, Scatter, ADME Comparison & Editable PowerPoint](docs/demo.gif)

---

## Why Chemva?

- **Built for PowerPoint, not screenshots.** Exported `.pptx` slides use native PowerPoint tables, editable text boxes, and arrows (via PptxGenJS), ready to tweak right before group meeting or project review.
- **Private by architecture.** Pure static HTML + WebAssembly — no backend server, no account, and proprietary structures stay strictly inside your browser tab.
- **Zero-install workflow.** Open the live page or run a single static HTTP server locally; works straight from an Excel copy-paste or a ChEMBL target query.

---

## Load Directly from ChEMBL

Type any target name in the top-left search box (e.g., `JAK1`, `BTK`, `KRAS`) → pick a target → browse every published paper or patent with ≥5 compounds (sortable by compound count, year, peak potency, or keyword) → click a paper to populate all views automatically:

- **Potency endpoints:** All binding/functional assays with `pChEMBL` values are split by `Target + Assay Type` (e.g., `JAK1 Ki`, `JAK2 Ki`, `JAK3 Ki`); multiple records per compound are combined as geometric means in nM.
- **ADME endpoints:** ADME assays (`assay_type = A`) from the same document are grouped by type and unit using median values.
- **Automatic provenance:** Document ID, journal citation, DOI, and `CC BY-SA 3.0` attribution are carried onto the page, exported PNGs, and PowerPoint slides.

> The browser calls the public [ChEMBL REST API](https://www.ebi.ac.uk/chembl/api/data/docs) sending only the target name and document ID (capped at 12,000 activity records for very large targets). Pasted local data is never transmitted.

---

## Seven Interactive Views

| View | What it does |
| :--- | :--- |
| **SAR Table** | Auto-detects the maximum common substructure (MCS, ring systems + linkers) and runs R-group decomposition. Compact substituents render as clean text (`Me`, `OMe`, `CF₃`, …) while larger R-groups render as 2D structures. Supports log-scale potency heatmaps, column sorting, and calculated properties (`MW`, `cLogP`, `TPSA`, etc.). |
| **Lead Evolution Route** | Arranges selected compounds into a hit → lead progression; highlights modified atoms at each step; annotates arrows with R-group deltas and fold changes. Every label is directly editable inline. |
| **Scatter Plot** | Flexible X / Y / color mapping; auto-converts `Ki` / `IC50` to `pKi` / `pIC50`; computes `LipE` and `LE`; overlays `LipE` contour lines when plotting `cLogP` vs. `pActivity`; hover to inspect structures. |
| **Compound Cards** | One profile card per molecule: 2D structure, potency & series rank, `LipE`/`LE`, physicochemical properties (Ro5/Veber violations flagged in red), property radar chart, editable tags, and notes. |
| **Auto-Insights** | Computes matched molecular pairs (including activity cliffs), position-specific R-group effects, Pearson correlations (potency vs. `cLogP`/`MW`/`TPSA` and multi-parameter trade-offs), ligand efficiency rankings, and Ro5 risk flags, plus an auto-drafted SAR summary. |
| **Next-Batch Designer** | Fits a ridge-regularized Free-Wilson additive model (`R²`, LOO `Q²`, `RMSE`), maps empty cells in the R-group matrix, enumerates untested R-group combinations via `molzip`, and selects the next batch by predicted potency, D-optimal information gain, or a balanced trade-off (automatically falling back to information-gain ranking when data is too sparse, with an explanation). |
| **Series Comparison** | Compounds as columns, parameters as rows; traffic-light ADME coloring against customizable thresholds; fold-change deltas relative to a reference compound; overlaid radar plot. |

**Exports:** Native editable **PowerPoint (`.pptx`)**, high-DPI **PNG**, **CSV**, and tab-delimited clipboard copy.

| Lead Evolution Route | Series & ADME Comparison |
| :---: | :---: |
| ![Lead Evolution Route](docs/route.png) | ![Series Comparison](docs/compare.png) |

| Activity–Property Scatter | Compound Cards |
| :---: | :---: |
| ![Activity–Property Scatter](docs/scatter.png) | ![Compound Cards](docs/cards.png) |

---

## Quick Start

### Use Online (Recommended)

Open **[https://yangsong0626.github.io/chemva/](https://yangsong0626.github.io/chemva/)** directly in Chrome, Edge, Safari, or Firefox:

1. Copy a table (including headers) from Excel and paste it into the left input box — or click **Example 1 (JAK1/JAK2)** / **Example 2 (ADME)** to try immediately.
2. Click **Generate SAR Table** (`生成 SAR 表`). SMILES, ID, and numeric columns are auto-detected and can be adjusted in **Column Settings**.
3. Set each numeric column's optimization direction: *lower is better* (`IC50`, `Ki`, `CLint`, `efflux ratio`) or *higher is better* (`% inhibition`, `solubility`, `fu`).
4. Switch tabs to explore all seven views and click **Export PPT** (`导出 PPT`) or **Export PNG**.

- Supports censored/qualified values such as `>10000`, `<0.5`, `~12`.
- Auto-recognizes ADME headers by keywords: `HLM` / `RLM` / `MLM` / `CLint`, `Sol` / `KSOL`, `MDCK` / `Caco` / `Papp`, `ER` / `efflux`, `PPB` / `fu` / `unbound`, `LogD`, `hERG`.

### Download Offline Desktop App (macOS / Windows / Linux)

For air-gapped or corporate environments where you prefer a standalone local app with **zero internet access required**:

1. **Standalone Desktop Installers (Electron)** — Download from **[GitHub Releases](https://github.com/yangsong0626/chemva/releases/latest)**:
   - **macOS (Apple Silicon / Intel):** `Chemva-*-mac-arm64.dmg` / `Chemva-*-mac-x64.dmg`
   - **Windows:** `Chemva-*-win-setup-x64.exe` (installer) or `Chemva-*-win-portable-x64.exe` (portable, no admin needed)
   - **Linux:** `Chemva-*-linux-x64.AppImage`
   > *Unsigned open-source build:* on macOS, right-click `Chemva.app` → **Open** (or run `xattr -cr /Applications/Chemva.app`); on Windows, click **More info → Run anyway**.

2. **1-Click Browser Install (PWA, ~8 MB)** — Open **[Chemva Live](https://yangsong0626.github.io/chemva/)** in Chrome or Edge and click **Install App** in the top bar (or browser address bar). Once cached, it launches in a standalone desktop window and works completely offline.

### Run Locally / Build Desktop from Source

Chemva is pure static HTML/JS with no build step. Because browsers require HTTP to load WebAssembly (`RDKit_minimal.wasm`), serve the folder with any local static server:

```bash
git clone https://github.com/yangsong0626/chemva.git
cd chemva
python3 -m http.server 8000
# Open http://localhost:8000 in your browser
```

To run or package the Electron desktop app locally:

```bash
cd desktop
npm install
npm start          # Launch Chemva Desktop locally
npm run dist:mac   # Or dist:win / dist:linux
```

---

## Pre-Built Target Pages & Deep Links

`tools/build-pages.mjs` fetches ChEMBL data for each target in `tools/targets.json` and generates static HTML pages (`t/<GENE>.html`) with target summaries, top active structures (RDKit SVG), literature-grouped SAR series, `targets.html`, `sitemap.xml`, and `robots.txt`.

It also emits lightweight `t/<GENE>.json` and `t/index.json` caches (tens of KB) so target lookups in the web app open instantly instead of waiting ~20s for live ChEMBL queries on large targets like BTK. A weekly GitHub Action (`.github/workflows/build-pages.yml`) keeps these pages fresh.

```bash
node tools/build-pages.mjs            # Rebuild all configured targets
node tools/build-pages.mjs JAK1 BTK   # Rebuild specific targets only
```

**Deep links:**
- `index.html#target-CHEMBL2835` — open directly on a target
- `index.html#doc-CHEMBL2385026` — load a specific literature SAR series directly

---

## Included Public Example Datasets

Both built-in examples live in `data/`:

- **Example 1 — JAK1 / JAK2 Ki (`data/example1_jak1_jak2_ki.tsv`):** 17 compounds from Genentech's imidazopyrrolopyridine JAK1 inhibitor series. Potency values from ChEMBL (`JAK1 = CHEMBL2835`, `JAK2 = CHEMBL2971`) via [MoleculeACE](https://github.com/molML/MoleculeACE) (ChEMBL CC BY-SA 3.0). Series reference: Zak et al., *J. Med. Chem.* 2012, 55, 6176; 2013, 56, 4764. *(Default Lead Evolution Route is selected for demonstration and does not represent historical synthesis order.)*
- **Example 2 — ADME (`data/example2_biogen_adme.tsv`):** 5 aminopyrimidine-piperidine amides from Biogen's open ADME dataset (Fang et al., *J. Chem. Inf. Model.* 2023, 63, 3263; [molecularinformatics/Computational-ADME](https://github.com/molecularinformatics/Computational-ADME), MIT), converted from log values to linear scale.

---

## Notes

- Default green/yellow/red ADME thresholds are common medicinal chemistry heuristics and can be customized per project under **Series Comparison → Threshold Settings**.
- Physicochemical descriptors (`cLogP`, `TPSA`, `MW`, etc.) are computed by RDKit.js rather than experimental measurements.
- Feedback, bug reports, and feature requests are welcome via [GitHub Issues](https://github.com/yangsong0626/chemva/issues).

---

## License

Code is licensed under the [MIT License](LICENSE). Third-party libraries (RDKit.js, PptxGenJS) are attributed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
