library(testthat)

test_that("card months can be restored independently of completed ingestion", {
    root <- tempfile("quota-pds-")
    dir.create(root)
    withr::defer(unlink(root, recursive = TRUE))
    tx <- file.path(root, "data", "transactions")
    dir.create(tx, recursive = TRUE)
    dir.create(file.path(root, "data", "tmp"))
    dir.create(file.path(root, "scripts"))
    file.create(file.path(root, ".here"))
    scripts <- c("00_config.R", "00_sources.R", "00_utils.R", "02a_transactions_to_parquet.R")
    stopifnot(all(file.copy(file.path("scripts", scripts), file.path(root, "scripts"))))
    withr::local_dir(root)

    run_stage <- function(monthly = FALSE) {
        args <- c("--vanilla", "scripts/02a_transactions_to_parquet.R")
        if (monthly) args <- c(args, "--card-month-only")
        log <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
            args, stdout = TRUE, stderr = TRUE))
        if (!is.null(attr(log, "status"))) stop(paste(log, collapse = "\n"))
    }

    bills <- file.path(tx, "bills.parquet")
    months <- file.path(tx, "card_month.parquet")
    cards <- file.path(tx, "card_offtake.parquet")
    flag <- file.path(tx, ".ingest_complete")
    file.create(flag)
    arrow::write_parquet(data.frame(card_no = "A", qty_2019 = 7), cards)
    original <- tools::md5sum(cards)
    expect_error(run_stage(TRUE), "Cannot rebuild without")
    expect_false(file.exists(months))

    arrow::write_parquet(data.frame(
        card_no = c("A", "A", "A", "B", "B"),
        bill_date = as.Date(c("2019-01-01", "2019-01-31", "2020-02-01", "2019-01-08", NA)),
        qty = c(3, 4, 5, NA, 99)
    ), bills)
    run_stage()
    expect_false(file.exists(months))
    run_stage(TRUE)
    out <- arrow::read_parquet(months)
    out <- out[order(out$card_no, out$month), ]
    expect_equal(out$card_no, c("A", "A", "B"))
    expect_equal(as.Date(out$month), as.Date(c("2019-01-01", "2020-02-01", "2019-01-01")))
    expect_equal(as.numeric(out$n_bills), c(2, 1, 1))
    expect_equal(out$qty, c(7, 5, NA))
    expect_identical(tools::md5sum(cards), original)
    expect_true(file.exists(flag))

    unlink(c(months, cards))
    run_stage()
    expect_false(file.exists(months))
    rebuilt <- arrow::read_parquet(cards)
    expect_equal(rebuilt$qty_2019[rebuilt$card_no == "A"], 7)
    expect_equal(rebuilt$total_qty[rebuilt$card_no == "A"], 12)

    run_stage(TRUE)
    kept <- tools::md5sum(months)
    unlink(cards)
    run_stage()
    expect_identical(tools::md5sum(months), kept)

    # A fresh ingest should publish current features in one pass.
    unlink(c(flag, cards, months, bills))
    dir.create("data/raw")
    dir.create("data/audit")
    raw <- "data/raw/rural_rationcardtransaction.csv.gz"
    readr::write_csv(data.frame(
        Ration_Card_Number = c("1", "1"),
        Bill_Date = c("12 Mar 2019 10:00", "22 Mar 2019 10:00"),
        Quantity_of_Food = c("2.5 kg", "4 kg"),
        Type_of_Food = c("चावल", "चावल")
    ), raw)
    run_stage()
    expect_true(file.exists(flag))
    expect_true(file.exists(bills))
    expect_false(file.exists(months))
    expect_equal(arrow::read_parquet(cards)$qty_2019, 6.5)

    # Fresh and recovered tables must agree when a bill is post-dated.
    unlink(c(flag, cards, bills))
    this_month <- as.Date(format(Sys.Date(), "%Y-%m-01"))
    dates <- c(
        seq(this_month, length.out = 2, by = "-12 months")[2],
        seq(this_month, length.out = 2, by = "-1 month")[2],
        Sys.Date() + 1
    )
    readr::write_csv(data.frame(
        Ration_Card_Number = "1",
        Bill_Date = paste(format(dates, "%d"), month.abb[as.integer(format(dates, "%m"))],
                          format(dates, "%Y 10:00")),
        Quantity_of_Food = c("1 kg", "2 kg", "4 kg"),
        Type_of_Food = "चावल"
    ), raw)
    run_stage()
    fresh <- as.data.frame(arrow::read_parquet(cards))
    unlink(cards)
    run_stage()
    expect_equal(as.data.frame(arrow::read_parquet(cards)), fresh)
})
