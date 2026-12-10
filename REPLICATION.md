# Replication notes

Pelz, S., Chinichian, N., Neyrand, C. and Blechinger, P. (2023). Electricity supply quality and use among rural and peri-urban households and small firms in Nigeria. *Scientific Data* 10, 273. https://doi.org/10.1038/s41597-023-02185-0

The repository has been audited and updated since publication. The following minor changes were identified.

The archive was checked against the published data descriptor and its data release on Harvard Dataverse (doi:10.7910/DVN/GTNEJD, version 1.2). The sample counts in the text were recounted from the released data, along with the sampled and grid-connected columns of Table 4 and the file list in Table 5. Table 4 was typed into the manuscript by hand. The authors' sampling and table code was found in their project folders and is now in the archive, with code that rebuilds the sample frame from public WorldPop, URCA and GADM data and the licensed AtlasAI layer. Figure 2 and Table 4 regenerate from it. Figure 3 does not: it is a map of household locations, which are not released. The script `Code/05_make_submitted_manuscript_outputs.R` (`R/paper1.R` in the 2023 archive) produces descriptive tables and figures that were in the submitted manuscript and were dropped at revision; none of them appears in the published paper. From both the GitHub and the Dataverse copies of the data, those tables regenerate exactly. The figures match the 2023 files except for font rendering.

One released file contains a free-text field that names settlements; see "Data" below.

## Notes on Table 4

**1. Grid-connected includes mini-grids.** In two Rivers State enumeration areas (`RI_232`, Town; `RI_230`, < 1hr to large city), all 32 households report a local mini-grid as their primary electricity source, and none reports a national grid connection. Table 4 counts both areas as grid-connected, because the authors count a mini-grid as a grid connection. The areas the text names as not grid-connected (one in North Central and six in North West) are those with neither a national grid nor a mini-grid connection. Readers who need national-grid areas only should read the South South Grid-connected cells as 9 (Town) and 45 (< 1hr to large city). The descriptive table in the submitted manuscript (`Data/processed/submitted_manuscript/submitted_grid_access_by_zone.tex`, 97% in South South) counts national grid connections only. The authors' code defines a grid-connected area this way (any household reporting the national grid or a mini-grid), and the regenerated Grid-connected column matches the published one.

**2. Desired EAs in South South.** The table prints 17 for "< 1hr to int. city", and the South South rows sum to 76, while the text gives a zonal sample of 75 areas. The authors' code allocates the 75 areas per zone by largest remainder. Two South South values tie at .5 (16.5 and 4.5); the code rounds the first down and the second up, which gives 16 and a total of 75. The intended value is 16. The printed 17 is 75 times the two-decimal Share rounded half up. The Sampled EAs column sums to 75 in every zone, as the text states.

## Text and labels

**3. Code availability:** the statement says no custom code was used. `Code/05_make_submitted_manuscript_outputs.R` produced the descriptive tables and figures of the submitted manuscript. The code that built the sample frame and computed Table 4 and the survey weights was not in the GitHub or Zenodo copy; it is now in `Code/` (steps 00 to 04, and the authors' scripts as found in `Code/original/`).

**4. Codebooks (Table 5):** the enterprise codebook on Dataverse does not document 39 columns of `peoplesun_ent_anon.csv`: a choice-experiment and willingness-to-pay block (`att_opt_*`, `q605_*` to `q610`, `wtp_*`), `comment` and `validated`. Neither codebook documents the survey weight `natweight` or the identifier columns (`zone`, `state`, `eaid`, `lga`, `urca_cat`, `hhid`/`entid`). The household file on Dataverse does not include the choice-experiment block.

## Notes on method

- Fig. 3 states that sample locations are jittered by up to 10 km. The jitter step is not in the archive, and no coordinates are in any released file.
- The paper's 2020 electrification layer is the AtlasAI December 2019 electrification file, delivered to the project in April 2021.
- Five enterprises were planned per area; one area has 3 and one has 4, which gives the 1,122 in the text.

## Data

The enterprise file on Dataverse, `peoplesun_ent_anon.csv`, holds a free-text enumerator `comment` column (540 entries). Some entries name the settlement where the interview took place, which places firms more finely than the released LGA and enumeration-area codes do. No analysis uses the column.

The GitHub copy (setupelz/repl_2023_peoplesun) and its Zenodo release v1.0.0 (doi:10.5281/zenodo.22687003) were not the Dataverse release:
- the household file had 45 columns that the Dataverse household file holds back: trust items, the choice experiment, willingness to pay, `validated`, and the free-text `comment` (1,611 entries);
- the enterprise file had six trust columns (`q601_*` to `q603`) that the Dataverse enterprise file holds back, and its `comment` column;
- both choices files listed the full names of the 12 field supervisors.

The files in `Data/raw/survey/` now match the Dataverse release column for column, with the enterprise `comment` removed, without the population columns `wpop` and `hhs` in the enumeration-area key (no analysis uses them), and without the supervisor and enumeration-area code lists in the choices files. The codebooks are the Dataverse versions. Every table, figure and count above is unchanged on these files. The enumeration-area key keeps its GitHub name, `eaidgeokey_eas_anon.csv` (Dataverse: `eaidgeokey_anon.csv`).

## Changes made to run the archive

These fix paths and the software environment. No analysis logic was changed.

- A fresh copy of the GitHub or Zenodo release stops at the first table: the script writes to `Manuscript/Tables` and `Manuscript/Figures`, which the release does not contain. `run_all.R` creates the output folders and runs the script, now `Code/05_make_submitted_manuscript_outputs.R`, with only its file paths changed to this layout.
- Packages are pinned in `renv.lock` (R 4.2.3, the last CRAN binaries built for R 4.2); `renv::restore()` from it was tested. `.Rprofile` turns off the renv sandbox, whose copy of the graphics device writes PNG files with shifted text. The descriptive tables regenerate identically to the 2023 archived output, apart from whitespace, so no package versions were pinned to 2023.
