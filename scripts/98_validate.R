library(testthat)
source(here::here("scripts", "00_sources.R"))

test_that("source acquisition checks downloaded bytes and ignores wrong sibling revisions", {
    root <- tempfile("pds-source-")
    dir.create(file.path(root, "project", "data"), recursive = TRUE)
    withr::defer(unlink(root, recursive = TRUE))
    withr::local_envvar(INDIA_DATA_HOME = file.path(root, "cache"))
    local_mocked_bindings(here = function(...) file.path(root, "project", ...), .package = "here")
    pinned <- charToRaw("pinned source\n")
    spec <- list(provider = "example", ref = paste(rep("a", 40), collapse = ""),
                 path = "input.csv", sha256 = digest::digest(pinned, "sha256", serialize = FALSE))
    jsonlite::write_json(list(example = spec), file.path(root, "project", "data", "sources.json"), auto_unbox = TRUE)
    requested <- character()
    local_mocked_bindings(download.file = function(url, destfile, ...) {
        requested <<- c(requested, url)
        writeBin(pinned, destfile)
        0L
    }, .package = "utils")
    cold <- source_path("example")
    expect_identical(readBin(cold, "raw", n = 100), pinned)
    expect_identical(requested, paste("https://raw.githubusercontent.com/in-rolls/example",
                                      spec$ref, "input.csv", sep = "/"))
    unlink(cold)
    dir.create(file.path(root, "example"))
    sibling <- file.path(root, "example", "input.csv")
    writeLines("different revision", sibling)
    expect_identical(readBin(source_path("example"), "raw", n = 100), pinned)
    expect_identical(readLines(sibling), "different revision")
    unlink(cold)
    pinned <- charToRaw("corrupt source")
    expect_error(source_path("example"), "Source checksum mismatch")
    expect_false(file.exists(cold))
})

test_that("canonical histories and geographic joins preserve source rows", {
    panel <- arrow::read_parquet(source_path("raj_panel"))
    linked <- treatment_panel()
    expect_identical(linked[names(panel)], panel)
    expect_equal(nrow(linked), 6024L)
    expect_equal(sum(!is.na(linked$lgd_gp_code)), 5311L)
    expect_false(anyDuplicated(arrow::read_parquet(source_path("raj_lgd_bridge"))$source_id) > 0)
    census <- arrow::read_parquet(source_path("raj_census")) |>
        dplyr::filter(!is.na(lgd_gp_code)) |>
        dplyr::select(lgd_gp_code, dplyr::starts_with("pc01_")) |>
        dplyr::distinct()
    expected <- census[match(linked$lgd_gp_code, census$lgd_gp_code), setdiff(names(census), "lgd_gp_code")]
    expect_identical(linked[names(expected)], expected)
})

test_that("study treatment rows match the canonical elected and reserved outcomes", {
    panel <- treatment_panel() |>
        dplyr::filter(!is.na(lgd_gp_code))
    treatment <- arrow::read_parquet(here::here("data", "outcomes", "gp_treatment.parquet"))
    common <- setdiff(intersect(names(treatment), names(panel)), "winner_female_2020")
    expect_identical(treatment[common], panel[common])
    expect_identical(treatment$winner_female_2020, panel$winner_woman_from_candidates_2020)
    expect_false(anyDuplicated(treatment$lgd_gp_code) > 0)
})

test_that("each card is counted once", {
    cards <- arrow::read_parquet(here::here("data", "cards", "card_flags.parquet"),
                                 col_select = "card_no")
    expect_false(anyDuplicated(cards$card_no) > 0)
    stats <- read.csv(here::here("data", "audit", "02b_card_flag_stats.csv"))
    expect_equal(stats$n_cards, nrow(cards))
})

test_that("flagged offtake per card includes GPs with zero qualifying cards", {
    gp <- arrow::read_parquet(here::here("data", "outcomes", "gp_outcomes.parquet"))
    expect_true(all(is.finite(gp$o6b_ghost_offtake_pc)))
    expect_equal(min(gp$o6b_ghost_offtake_pc), 0)
    expect_identical(!is.na(gp$corruption_index), complete.cases(gp[grep("^z_o", names(gp))]))
})

test_that("permutation tests belong only to the five tested 2020 coefficients", {
    itt <- read.csv(here::here("data", "audit", "04a_itt_estimates.csv"))
    tested <- c("corruption_index", "z_o1_dup_share", "z_o6a_irregular",
                "z_a1_qty_pm_pc", "z_a4_cards_per_100hh")
    expect_false(anyDuplicated(itt[c("outcome", "term", "subset")]) > 0)
    expected <- with(itt, subset == "full" & term == "treat_2020" & outcome %in% tested)
    expect_equal(sum(expected), length(tested))
    expect_identical(!is.na(itt$ri_p), expected)
})
