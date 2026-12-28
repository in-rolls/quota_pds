# 99_run_all.R
# Run the full quota_pds pipeline: Rscript scripts/99_run_all.R

library(cli)
library(here)

run_script <- function(script_name) {
    cli_rule(script_name)
    start_time <- Sys.time()
    status <- system2(
        file.path(R.home("bin"), "Rscript"),
        c("--vanilla", shQuote(here("scripts", script_name)))
    )
    if (!identical(status, 0L)) {
        stop(sprintf("Pipeline halted at %s (exit %d)", script_name, status), call. = FALSE)
    }
    elapsed <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))
    cli_alert_success("{script_name} finished in {round(elapsed, 1)}s")
}

STAGES <- c(
    "01a_download_transactions.R",
    "01b_snapshot_inputs.R",
    "02a_transactions_to_parquet.R",
    "02b_card_flags.R",
    "03a_gp_outcomes.R",
    "03b_treatment_table.R",
    "04a_itt.R",
    "04b_open_seats.R",
    "04c_index_and_placebos.R",
    "05a_tables.R",
    "05b_readme.R",
    "98_validate.R"
)

for (stage in STAGES) {
    run_script(stage)
}

cli_alert_success("Pipeline finished.")
