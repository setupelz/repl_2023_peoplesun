# Regenerates the outputs of this archive from the released data.
# Usage, from the repository root: Rscript run_all.R   (about 15 seconds)
# 1. Code/03_make_fig2_table4.R: Fig. 2 and Table 4 of the published data descriptor, from the
#    sample-frame household counts (Data/processed/) and the survey data, each compared with the article.
# 2. Code/05_make_submitted_manuscript_outputs.R: the descriptive tables and figures of the submitted
#    manuscript (February 2023), which are not in the published data descriptor.
# Outputs: Manuscript/Tables/ and Manuscript/Figures/ (paper objects), Data/processed/ (comparisons with
# the article, and the submitted-manuscript outputs in submitted_manuscript/); see README.md.
# Stages A and B of the sample frame (Code/01_build_sample_grid.R, 02_count_frame_households.R) and
# the Fig. 3 map (Code/04_draw_fig3_map.R) need licensed or restricted inputs. Stage B runs here only
# when the grid from stage A is present.

dir.create("logs", showWarnings = FALSE)
dir.create(file.path("Manuscript", "Tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("Manuscript", "Figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("Data", "processed", "submitted_manuscript"), recursive = TRUE, showWarnings = FALSE)
cat("R:", R.version.string, "\n")

run <- function(script, args = character()) {
  log_file <- file.path("logs", paste0(tools::file_path_sans_ext(basename(script)), ".log"))
  cat("==>", script, "(log:", log_file, ")\n")
  t0 <- Sys.time()
  status <- system2(file.path(R.home("bin"), "Rscript"), c(args, script),
                    stdout = log_file, stderr = log_file)
  if (!identical(status, 0L)) stop(script, " failed with status ", status, "; see ", log_file)
  cat("   done in", format(round(Sys.time() - t0, 1)), "\n")
  invisible(readLines(log_file))
}

# Stage A and B inputs are licensed (AtlasAI); say so instead of skipping silently.
grid <- file.path("Data", "processed", "nigeria_h3polyg_sf.gpkg")
if (file.exists(grid)) {
  cat("Sample-frame grid found; rebuilding the household counts in Data/processed/\n")
  # Spatial packages (sf) are not in renv.lock: this stage uses the system library (README).
  run(file.path("Code", "02_count_frame_households.R"), "--no-init-file")
} else {
  cat("Skipped: sample-frame stages A and B (need the licensed AtlasAI rasters; see README).",
      "Using the shipped household counts in Data/processed/.\n")
}

# 1. Fig. 2 and Table 4.
out <- run(file.path("Code", "03_make_fig2_table4.R"))
cat(paste0("   ", grep("matching|natweight", out, value = TRUE), collapse = "\n"), "\n")

# 2. Tables and figures of the submitted manuscript.
run(file.path("Code", "05_make_submitted_manuscript_outputs.R"))
cat("Skipped: Fig. 3 map (Code/04_draw_fig3_map.R needs the restricted EA locations).\n")
# Rscript writes Rplots.pdf when a script prints a plot with no open device; it is not an output.
unlink("Rplots.pdf")
cat("All outputs written. Package versions are pinned in renv.lock.\n")
