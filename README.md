# Electricity supply quality and use among rural and peri-urban households and small firms in Nigeria

[![paper](https://img.shields.io/badge/paper-10.1038%2Fs41597--023--02185--0-1f6feb)](https://doi.org/10.1038/s41597-023-02185-0) [![Zenodo](https://zenodo.org/badge/611306776.svg)](https://zenodo.org/badge/latestdoi/611306776) [![licence](https://img.shields.io/badge/licence-MIT-8a8f98)](LICENSE)

- Paper: https://doi.org/10.1038/s41597-023-02185-0
- Data of record: Harvard Dataverse, https://doi.org/10.7910/DVN/GTNEJD (ODC-By 1.0)
- Archive of record: https://doi.org/10.5281/zenodo.22687002 (concept DOI; every release is archived on Zenodo)
- Summary page: https://setupelz.com/work/nigeria-survey.html
- Replication notes: [REPLICATION.md](REPLICATION.md)

Replication archive for:

> Pelz, S., Chinichian, N., Neyrand, C. and Blechinger, P. (2023). Electricity
> supply quality and use among rural and peri-urban households and small firms
> in Nigeria. *Scientific Data* 10, 273.
> https://doi.org/10.1038/s41597-023-02185-0

The paper is a data descriptor for the PeopleSuN survey of households and small enterprises in
rural and peri-urban Nigeria (2021). Code in this archive regenerates its Fig. 2 and Table 4 from
the sample frame, and checks the survey weights against it. Tables 1 to 3 and 5 and Fig. 1 are
static. Fig. 3, a map of the sample, needs the enumeration-area locations, which are not released
(see "Sample frame"). `Code/05_make_submitted_manuscript_outputs.R` produces the descriptive tables
and figures of the submitted manuscript (February 2023), which were left out of the published
version. The sample counts in the paper (3,599 households, 1,122 enterprises, 225 enumeration
areas) can be recounted from the data with `Code/checks/check_table4_counts.R`.

## Data access

| What | Where | Status |
| --- | --- | --- |
| Household and enterprise survey files, appliance and stove modules, enumeration-area key, ODK codebooks and choice lists | `Data/raw/survey/` | Ship. They match the Dataverse release (doi:10.7910/DVN/GTNEJD) column for column, without the enterprise free-text `comment` column and without the per-EA population `wpop` and household estimate `hhs` in the enumeration-area key (see REPLICATION.md) |
| The same files as deposited | Harvard Dataverse | Public, ODC-By 1.0 |
| Sample-frame household counts behind Fig. 2 (30 rows) and Table 4 (12 rows) | `Data/processed/frame_fig2_households.csv`, `frame_table4_households.csv` | Ship. Built from the rasters below by `Code/01_build_sample_grid.R` and `Code/02_count_frame_households.R` |
| Sample-frame rasters: WorldPop, URCA; state boundaries: GADM 3.6 | `Code/00_download_inputs.R`, into `Data/raw/sample_frame/` | Public; downloaded with md5 checks |
| Sample-frame rasters: AtlasAI asset wealth and electrification | not in the repository | Licensed from AtlasAI; needed only to rebuild the household counts |
| Enumeration-area locations (H3 cells) | not in the repository | Withheld: they locate the surveyed communities |

## Requirements

R 4.2.3 (the outputs here were made with it on macOS, Apple Silicon). Package versions are pinned
in `renv.lock`: `Rscript -e 'renv::restore()'`. `.Rprofile` activates the project library and turns
off the renv sandbox, which changes how PNG text is rendered.

## Run

```bash
git clone https://github.com/setupelz/repl_2023_peoplesun
cd repl_2023_peoplesun
Rscript -e 'renv::restore()'
Rscript run_all.R        # about 15 seconds
```

`run_all.R` creates its output folders, runs
`Code/03_make_fig2_table4.R` (Fig. 2, Table 4, and their comparison with the article) and then
`Code/05_make_submitted_manuscript_outputs.R`, with logs in `logs/`. It prints which sample-frame
steps it skipped and why. The tables are the same as the 2023 archived files apart from
whitespace; the figures rebuild byte-identically on the platform they were made on. PNG bytes
depend on the installed fonts.

## Sample frame

The sample was drawn from a grid of H3 cells (resolution 8, about 0.74 km2) covering Nigeria, with
WorldPop population, URCA rurality class, and AtlasAI electrification and asset values per cell.
Households per cell are population divided by the state's mean household size (DHS 2018). The
code is in `Code/`:

| Stage | Script | Needs | In `run_all.R` |
| --- | --- | --- | --- |
| Inputs | `00_download_inputs.R` | internet | no |
| A: grid | `01_build_sample_grid.R` | WorldPop, URCA, AtlasAI rasters, GADM 3.6 states | no |
| B: household counts | `02_count_frame_households.R` | the grid from stage A | only when the grid exists |
| C: Fig. 2, Table 4, weights | `03_make_fig2_table4.R` | the shipped household counts and survey data | yes |
| Fig. 3 | `04_draw_fig3_map.R` | the withheld EA locations, the AtlasAI raster | no |

Stages A and B and Fig. 3 use `sf` 1.0.16, `terra` 1.7.71, `exactextractr` 0.10.0 and `h3jsr` 1.3.1
from the system library (they are not in `renv.lock`; run them with `Rscript --no-init-file`).
Stage A, run with the downloaded WorldPop, URCA and GADM files and the authors' AtlasAI files
(April 2021), rebuilds the authors' grid of 19 November 2021 exactly: the same 1,334,966 cells,
with identical zone, state, population, households, URCA class, category, asset and
electrification values in every cell (13.5 minutes on a laptop; it works state by state).
Stage B on that grid writes the two shipped count files byte for byte. One rule is inferred
rather than found: the 576 cells without a URCA value (all in coastal states) are "Urban core" in
the authors' grid, and `01_build_sample_grid.R` assigns them so.

The enumeration-area key in this archive omits the per-EA WorldPop sum `wpop` and the household
estimate `hhs` derived from it (`Code/data_release/make_survey_release_files.py`). With them, the grid recipe and public WorldPop
matched 173 of the 225 enumeration areas to a single H3 cell by state and population alone, and 219
with the released URCA, asset and electrification values added. Rounding `wpop` to the nearest
5,000 still left 7 single matches; without the two columns no enumeration area matches a single
cell (at least 4 cells by state, URCA class, asset value and electrification, median 454). No
table or figure uses either column.

`Code/original/` holds the authors' scripts as found in their project folders: the sampling
script (`authors_sampling.R`, August 2021, with the H3 ids of rejected enumeration areas
withheld), the block of a 2022 analysis script that drew Fig. 2 (`authors_fig2.R`), and the 2021
survey preparation code that computed Table 4 and the survey weights
(`authors_table4_weights.R`). Each has a short header naming its source file.

Fig. 3 is not regenerated by this archive. The authors laid it out in QGIS (project
`datavis.qgz`, layout "fullimage", November 2021), drawing the household GPS points with a
point-cluster renderer over the AtlasAI electrification raster. Both inputs are withheld: the GPS
points locate the surveyed households and the raster is licensed. `Code/04_draw_fig3_map.R`
redraws a similar map from enumeration-area locations for anyone holding those inputs; it does
not reproduce the QGIS rendering and its output is not in the repository. The published points were jittered
by up to 10 km (caption); the jitter step is not in the archive.

Results against the article (`Data/processed/table4_compared_with_published.csv`, `Data/processed/fig2_compared_with_published.csv`):
- Fig. 2: all 30 bar labels match.
- Table 4: 59 of 60 cells match. South South, "<1hr to int. city", Desired EAs is 16, as the
  authors' code gives and the authors intend; the article prints 17. The code allocates the 75 EAs
  per zone by largest remainder (`round_preserve_sum`), and South South has two tied remainders
  (16.5 and 4.5): with the rows in the table's order, 4.5 rounds up and 16.5 down, so the zone sums
  to 75. The printed 17 equals 75 times the share rounded half up, which gives a zone sum of 76. Grid-connected
  counts include mini-grids, as in the authors' code.
- Survey weights: `natweight` in the released data equals the share of grid-connected households
  outside the urban core in each zone and category, for all 12 cells.

## Script-to-output table

| Script | Output | Paper |
| --- | --- | --- |
| `Code/03_make_fig2_table4.R` | `Manuscript/Figures/fig2_household_distribution.png` | Fig. 2 |
| | `Data/processed/fig2_compared_with_published.csv` | Fig. 2 bar labels compared with the article |
| | `Manuscript/Tables/table4_sample_design_updated.tex`, `table4_sample_design_as_published.tex` | Table 4, regenerated (Desired EAs 16 in South South, "<1hr to int. city") and as printed (17), from `Data/raw/published/table4_published.csv` |
| | `Data/processed/table4_compared_with_published.csv` | Table 4 compared with the article, cell by cell |
| `Code/05_make_submitted_manuscript_outputs.R` | `Data/processed/submitted_manuscript/submitted_summary_stats_households.tex`, `submitted_summary_stats_enterprises.tex` | submitted manuscript only: summary statistics |
| | `Data/processed/submitted_manuscript/submitted_grid_access_by_zone.tex` | submitted manuscript only: grid access by zone |
| | `Data/processed/submitted_manuscript/submitted_electricity_sources_households.tex`, `submitted_electricity_sources_enterprises.tex`, `submitted_cooking_sources_households.tex` | submitted manuscript only: primary and secondary electricity and cooking sources |
| | `Data/processed/submitted_manuscript/submitted_grid_supply_hours.png`, `submitted_appliance_ownership.png`, `submitted_energy_services_households.png`, `submitted_energy_services_enterprises.png` | submitted manuscript only |

Not run by `run_all.R`, or only when their inputs are present:

| Script | Output | Paper |
| --- | --- | --- |
| `Code/00_download_inputs.R` | WorldPop, URCA and GADM files in `Data/raw/sample_frame/` (not in the repository) | inputs to stage A |
| `Code/01_build_sample_grid.R` | `Data/processed/nigeria_h3polyg_sf.gpkg` (not in the repository) | input to stage B |
| `Code/02_count_frame_households.R` | `Data/processed/frame_fig2_households.csv`, `frame_table4_households.csv` | inputs to Fig. 2 and Table 4; runs in `run_all.R` when the grid exists |
| `Code/04_draw_fig3_map.R` | `Data/processed/fig3_sample_map.png` (not in the repository) | Fig. 3, redrawn |
| `Code/checks/check_table4_counts.R` | console only | recounts Table 4 (sampled and grid-connected EAs) and the sample counts in the text |
| `Code/checks/check_south_south_minigrids.R` | console only | the two South South mini-grid enumeration areas (REPLICATION.md) |
| `Code/data_release/make_survey_release_files.py` | `Data/raw/survey/eaidgeokey_eas_anon.csv` and the de-identified survey files | builds the released survey files from the Dataverse version 1.2 originals, which are not in this repository |

`Data/raw/published/` holds the Table 4 cells and Fig. 2 bar labels as printed in the article,
which `Code/03_make_fig2_table4.R` compares with its output. Fig. 1 is a schematic, and Tables 1
to 3 and 5 are static; see the article at the DOI.

## Layout

```
repl_2023_peoplesun/
├── run_all.R                     # entry point
├── Code/
│   ├── 00_download_inputs.R      # sample-frame inputs: WorldPop, URCA, GADM (not in run_all.R)
│   ├── 01_build_sample_grid.R    # stage A: H3 grid (needs licensed AtlasAI rasters)
│   ├── 02_count_frame_households.R  # stage B: household counts behind Fig. 2 and Table 4
│   ├── 03_make_fig2_table4.R     # stage C: Fig. 2, Table 4, survey weights
│   ├── 04_draw_fig3_map.R        # Fig. 3, redrawn (needs withheld EA locations)
│   ├── 05_make_submitted_manuscript_outputs.R  # descriptive tables and figures of the submitted manuscript
│   ├── checks/                   # recounts of Table 4 and the text, and the South South check
│   ├── data_release/             # builds the released survey files from the Dataverse originals
│   └── original/                 # the authors' sampling and table scripts as found
├── Data/
│   ├── raw/survey/               # survey data, EA key, codebooks and choice lists
│   ├── raw/state_hhsize_dhs2018.csv  # zone and household size by state
│   ├── raw/published/            # Table 4 and Fig. 2 values as printed in the article
│   └── processed/                # sample-frame household counts (stage B), comparisons with the article,
│                                 #   and submitted_manuscript/ (tables and figures dropped at revision)
├── Manuscript/
│   ├── Figures/                  # Fig. 2
│   └── Tables/                   # Table 4 (updated and as published)
├── REPLICATION.md
├── renv.lock, renv/activate.R, .Rprofile, repl_2023_peoplesun.Rproj
├── CITATION.cff, LICENSE
```

## Inputs

| File | Source | Version or DOI | Licence | Ships |
| --- | --- | --- | --- | --- |
| `Data/raw/survey/peoplesun_hh_anon.csv`, `peoplesun_hhapps_anon.csv`, `peoplesun_hhstoves_anon.csv` | PeopleSuN household survey (authors) | Dataverse doi:10.7910/DVN/GTNEJD v1.2 | ODC-By 1.0 | yes |
| `Data/raw/survey/peoplesun_ent_anon.csv`, `peoplesun_entapps_anon.csv`, `peoplesun_entequips_anon.csv`, `peoplesun_entstoves_anon.csv` | PeopleSuN enterprise survey (authors) | v1.2, enterprise `comment` column removed | ODC-By 1.0 | yes |
| `Data/raw/survey/eaidgeokey_eas_anon.csv` | Enumeration-area key (authors); holds state household size (`hhsize`) and per-EA values derived from URCA (`urca`, `urca_cat`) and AtlasAI (`asset`, `asset_cat`, `elec2013`, `elec2016`, `elec2019`) | v1.2 (`eaidgeokey_anon.csv` on Dataverse) without `wpop` and `hhs`; written by `Code/data_release/make_survey_release_files.py` | ODC-By 1.0 for the authors' work; URCA licence not stated; AtlasAI values: AtlasAI, licensed to the PeopleSuN project | yes |
| `Data/raw/survey/peoplesun_*_odk_codebook.xlsx`, `peoplesun_*_odk_choices.xlsx` | Survey instrument (authors) | v1.2 | ODC-By 1.0 | yes |
| `Data/processed/frame_fig2_households.csv` | Households by zone and rurality category, all and in cells AtlasAI classes as electrified (Fig. 2) | built from the inputs below | WorldPop CC BY-SA 4.0; URCA licence not stated; electrification status: AtlasAI, Nigeria electrification layer (December 2019), licensed to the PeopleSuN project; counts shipped with the authors' agreement, raster not included | yes |
| `Data/processed/frame_table4_households.csv` | Households in electrified cells outside the urban core, three sampled zones (Table 4, Households) | built from the inputs below | as above | yes |
| `Data/raw/state_hhsize_dhs2018.csv` | Geopolitical zone and mean household size (one decimal) by state, taken from the authors' boundary file; the paper gives the 2018 Nigeria DHS as the source; sizes not checked against the DHS report | NDHS 2018 | published statistics | yes |
| WorldPop `NGA_population_v1_2_gridded.tif` | Bondarenko et al. (2020), WorldPop bottom-up population v1.2 | https://data.worldpop.org/repo/wopr/NGA/population/v1.2/ (zip md5 `af3421b7...`) | CC BY-SA 4.0 | no, `Code/00_download_inputs.R` |
| URCA global raster | Cattaneo, Nelson and McMenomy (2021) | doi:10.6084/m9.figshare.12579572.v4, file 25809068 (md5 `942ffae0...`) | not stated on figshare | no, `Code/00_download_inputs.R` |
| AtlasAI `nigeria_AssetWealth2020.tif`, `nigeria_Electrification_2019_12.tif` | AtlasAI, delivered April 2021 | none | licensed | no |
| GADM `gadm36_NGA.gpkg`, layer `gadm36_NGA_1` (37 states) | GADM, https://gadm.org; identical, coordinate for coordinate, to the authors' state polygons | 3.6, https://geodata.ucdavis.edu/gadm/gadm3.6/gpkg/gadm36_NGA_gpkg.zip (md5 `abd97a1e...`) | non-commercial use; no redistribution | no, `Code/00_download_inputs.R` |

## Licence

Code: MIT ([LICENSE](LICENSE)). Data: ODC-By 1.0, as deposited on Dataverse; the derived
WorldPop, URCA and AtlasAI values in the EA key and in `Data/processed/` keep their source terms.
GADM boundaries are downloaded, not redistributed.
The sample-frame household counts use AtlasAI electrification data (AtlasAI, Nigeria
electrification layer, December 2019, licensed to the PeopleSuN project). They hold the 12 counts
printed in Table 4 and the 30 pairs of counts drawn in Fig. 2; the AtlasAI rasters are not included.

## Citation

Cite the paper above and, for the data, the Dataverse deposit. `CITATION.cff` gives the
machine-readable citation.
