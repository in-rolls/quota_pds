.PHONY: tables validate lint check card-month test-card-month

tables:
	Rscript --vanilla scripts/05a_tables.R
	Rscript --vanilla scripts/05b_readme.R

validate:
	Rscript --vanilla scripts/98_validate.R
	Rscript --vanilla scripts/05b_readme.R --check

lint:
	Rscript --vanilla -e 'l <- lintr::lint_dir("scripts"); print(l); stopifnot(length(l) == 0L)'

card-month:
	Rscript --vanilla scripts/02a_transactions_to_parquet.R --card-month-only

test-card-month:
	Rscript --vanilla scripts/test_card_month.R

check: validate lint test-card-month
