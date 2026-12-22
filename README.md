# Chemva

**Canva for medicinal chemists.** Paste SMILES and assay data from Excel, or pull a published SAR series from ChEMBL, to generate R-group SAR tables, lead evolution routes, activity-property scatter plots, compound cards, automated SAR insights, Free-Wilson next-batch suggestions, and ADME comparisons. Export directly to editable native PowerPoint (`.pptx`) or high-DPI PNG.

[![Live App](https://img.shields.io/badge/Live_App-Open_Chemva-2563a8?style=flat-square)](https://yangsong0626.github.io/chemva/)
[![Desktop App](https://img.shields.io/badge/Desktop_App-macOS_%7C_Windows_%7C_Linux-0f766e?style=flat-square)](https://github.com/yangsong0626/chemva/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=flat-square)](LICENSE)
[![Privacy: 100% Local](https://img.shields.io/badge/Compute-100%25_Local_RDKit_WASM-16a34a?style=flat-square)](#why-chemva)
[![Language: 中文](https://img.shields.io/badge/Docs-中文说明-orange?style=flat-square)](README.zh-CN.md)

**[Try Chemva Live](https://yangsong0626.github.io/chemva/)** | **[Download Desktop App](https://github.com/yangsong0626/chemva/releases/latest)** | **[Target Index](https://yangsong0626.github.io/chemva/targets.html)** | **[中文说明](README.zh-CN.md)**

> **Zero data upload.** Structure rendering, MCS and R-group decomposition, descriptor calculations, and `.pptx` generation run locally in the browser via RDKit.js (WebAssembly) and PptxGenJS. Pasted structures and assay data never leave your machine.

![Chemva Demo: Paste SMILES to SAR Table, Lead Route, Scatter, ADME Comparison and Editable PowerPoint](docs/demo.gif)

## Why Chemva?

- **Built for PowerPoint, not screenshots.** Exported `.pptx` slides use native PowerPoint tables, editable text boxes, and arrows via PptxGenJS.
- **Private by architecture.** Pure static HTML and WebAssembly with no backend server and no account requirement.
- **Zero-install workflow.** Open the hosted page or serve the folder locally; works from an Excel copy-paste or a ChEMBL target query.

## Load Directly from ChEMBL

Type a target name in the top-left search box (for example `JAK1`, `BTK`, `KRAS`), select a target, and browse published papers or patents with at least 5 compounds. Clicking a document populates all seven views automatically.

- **Potency endpoints.** Binding and functional assays with `pChEMBL` values split by `Target + Assay Type` (for example `JAK1 Ki`, `JAK2 Ki`). Multiple records per compound combine as geometric means in nM.
- **ADME endpoints.** ADME assays (`assay_type = A`) from the same document group by type and unit using median values.
- **Automatic provenance.** Document ID, journal citation, DOI, and `CC BY-SA 3.0` attribution appear on the page, exported PNGs, and PowerPoint slides.

> The browser calls the public [ChEMBL REST API](https://www.ebi.ac.uk/chembl/api/data/docs) with only the target name and document ID (capped at 12,000 activity records for very large targets). Pasted local data is never transmitted.

## Seven Interactive Views

| View | What it does |
| :--- | :--- |
| **SAR Table** | Detects the maximum common substructure (MCS, ring systems and linkers) and runs R-group decomposition. Compact substituents render as text (`Me`, `OMe`, `CF3`); larger R-groups render as 2D structures. Supports log-scale potency heatmaps, column sorting, and RDKit properties (`MW`, `cLogP`, `TPSA`). |
| **Lead Evolution Route** | Arranges selected compounds into a hit-to-lead progression, highlights modified atoms at each step, and annotates arrows with R-group deltas and fold changes. Labels are editable inline. |
| **Scatter Plot** | Flexible X, Y, and color mapping. Converts `Ki` and `IC50` to `pKi` and `pIC50`, computes `LipE` and `LE`, overlays `LipE` contour lines on `cLogP` vs. `pActivity`, and shows structures on hover. |
| **Compound Cards** | One profile card per molecule with 2D structure, potency and series rank, `LipE`/`LE`, physicochemical properties (Ro5/Veber violations flagged in red), radar chart, editable tags, and notes. |
| **Auto-Insights** | Computes matched molecular pairs and activity cliffs, position-specific R-group effects, Pearson correlations (potency vs. `cLogP`/`MW`/`TPSA`), ligand efficiency rankings, Ro5 risk flags, and a drafted SAR summary. |
| **Next-Batch Designer** | Fits a ridge-regularized Free-Wilson additive model (`R2`, LOO `Q2`, `RMSE`), enumerates untested R-group combinations via `molzip`, and selects the next batch by predicted potency, D-optimal information gain, or a balanced trade-off. |
| **Series Comparison** | Compounds as columns and parameters as rows, with traffic-light ADME coloring against customizable thresholds, fold-change deltas relative to a reference compound, and an overlaid radar plot. |

**Exports:** Native editable PowerPoint (`.pptx`), high-DPI PNG, CSV, and tab-delimited clipboard copy.

| Lead Evolution Route | Series & ADME Comparison |
| :---: | :---: |
| ![Lead Evolution Route](docs/route.png) | ![Series Comparison](docs/compare.png) |

| Activity-Property Scatter | Compound Cards |
| :---: | :---: |
| ![Activity-Property Scatter](docs/scatter.png) | ![Compound Cards](docs/cards.png) |

## Quick Start

### Use Online

Open [https://yangsong0626.github.io/chemva/](https://yangsong0626.github.io/chemva/) in Chrome, Edge, Safari, or Firefox:

1. Copy a table (including headers) from Excel and paste it into the left input box, or click **Example 1 (JAK1/JAK2)** or **Example 2 (ADME)**.
2. Click **Generate SAR Table**. SMILES, ID, and numeric columns are auto-detected and can be adjusted in **Column Settings**.
3. Set each numeric column's optimization direction: lower is better (`IC50`, `Ki`, `CLint`, `efflux ratio`) or higher is better (`% inhibition`, `solubility`, `fu`).
4. Switch tabs to inspect all seven views and click **Export PPT** or **Export PNG**.

- Supports censored values such as `>10000`, `<0.5`, and `~12`.
- Auto-recognizes ADME headers by keywords: `HLM`, `RLM`, `MLM`, `CLint`, `Sol`, `KSOL`, `MDCK`, `Caco`, `Papp`, `ER`, `efflux`, `PPB`, `fu`, `unbound`, `LogD`, `hERG`.

### Download Offline Desktop App (macOS / Windows / Linux)

For air-gapped or corporate environments with no internet access:

1. **Standalone Desktop Installers (Electron)** from [GitHub Releases](https://github.com/yangsong0626/chemva/releases/latest):
   - **macOS (Apple Silicon / Intel):** `Chemva-*-mac-arm64.dmg` / `Chemva-*-mac-x64.dmg`
   - **Windows:** `Chemva-*-win-setup-x64.exe` (installer) or `Chemva-*-win-portable-x64.exe` (portable)
   - **Linux:** `Chemva-*-linux-x64.AppImage`
   > Unsigned open-source build: on macOS, right-click `Chemva.app` and choose **Open** (or run `xattr -cr /Applications/Chemva.app`); on Windows, click **More info** then **Run anyway**.

2. **Browser Install (PWA, ~8 MB):** Open [Chemva Live](https://yangsong0626.github.io/chemva/) in Chrome or Edge and click **Install App** in the top bar. Once cached, it launches in a standalone window and works offline.

### Run Locally or Build Desktop from Source

Chemva is static HTML and JS with no build step. Serve the folder over HTTP so the browser can load `RDKit_minimal.wasm`:

```bash
git clone https://github.com/yangsong0626/chemva.git
cd chemva
python3 -m http.server 8000
# Open http://localhost:8000
```

Verify static assets, Service Worker manifest, datasets, and scripts:

```bash
node tools/verify-app.mjs
```

Run or package the Electron desktop app locally:

```bash
cd desktop
npm install
npm start          # Launch Chemva Desktop locally
npm run dist:mac   # Or dist:win / dist:linux
```

## Pre-Built Target Pages & Deep Links

`tools/build-pages.mjs` fetches ChEMBL data for each target in `tools/targets.json` and generates static HTML pages (`t/<GENE>.html`) with target summaries, top active structures (RDKit SVG), literature-grouped SAR series, `targets.html`, `sitemap.xml`, and `robots.txt`.

It also emits `t/<GENE>.json` and `t/index.json` caches so target lookups in the web app open immediately instead of waiting on live ChEMBL queries. A weekly GitHub Action (`.github/workflows/build-pages.yml`) refreshes these pages.

```bash
node tools/build-pages.mjs            # Rebuild all configured targets
node tools/build-pages.mjs JAK1 BTK   # Rebuild specific targets only
```

Deep links:
- `index.html#target-CHEMBL2835` opens directly on a target.
- `index.html#doc-CHEMBL2385026` loads a specific literature SAR series.

## Included Public Example Datasets

Both built-in examples live in `data/`:

- **Example 1 (`data/example1_jak1_jak2_ki.tsv`):** 17 compounds from Genentech's imidazopyrrolopyridine JAK1 inhibitor series. Potency values from ChEMBL (`JAK1 = CHEMBL2835`, `JAK2 = CHEMBL2971`) via [MoleculeACE](https://github.com/molML/MoleculeACE) (ChEMBL CC BY-SA 3.0). Reference: Zak et al., *J. Med. Chem.* 2012, 55, 6176; 2013, 56, 4764.
- **Example 2 (`data/example2_biogen_adme.tsv`):** 5 aminopyrimidine-piperidine amides from Biogen's open ADME dataset (Fang et al., *J. Chem. Inf. Model.* 2023, 63, 3263; [molecularinformatics/Computational-ADME](https://github.com/molecularinformatics/Computational-ADME), MIT), converted from log values to linear scale.

## Notes

- Default green/yellow/red ADME thresholds are medicinal chemistry heuristics and can be customized under **Series Comparison -> Threshold Settings**.
- Physicochemical descriptors (`cLogP`, `TPSA`, `MW`) are computed by RDKit.js rather than experimental measurements.
- Report bugs or request features in [GitHub Issues](https://github.com/yangsong0626/chemva/issues).

## License

Code is licensed under the [MIT License](LICENSE). Third-party libraries (RDKit.js, PptxGenJS) are attributed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
