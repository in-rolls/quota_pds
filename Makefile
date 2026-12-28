.PHONY: tables validate lint check

tables:
	Rscript --vanilla scripts/05a_tables.R
	Rscript --vanilla scripts/05b_readme.R

validate:
	Rscript --vanilla scripts/98_validate.R
	Rscript --vanilla scripts/05b_readme.R --check

lint:
	Rscript --vanilla -e 'l <- lintr::lint_dir("scripts"); print(l); stopifnot(length(l) == 0L)'

check: validate lint
