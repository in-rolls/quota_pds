# Do Women Pradhans Reduce Corruption in the PDS?

India's Public Distribution System moves subsidized grain to roughly 800 million people through village-level Fair Price Shops, and gram panchayat (GP) heads, called pradhans or sarpanches, sit at the last mile of its administration. Rajasthan reserves a rotating subset of pradhan seats for women. This repository asks whether reservation predicts fewer potential signs of PDS leakage in the 2021 ration-card census itself: 16 million rural cards, their 63 million member rosters, their photographs, and over 700 million transaction rows, joined to GP reservation histories and to the 2018 electoral rolls.

**Author**: Gaurav Sood

## Key findings

**We find no clear difference in the eight-marker index by 2020 reservation status.** The estimate is +0.007 standard deviations (95% confidence interval −0.061 to +0.074). A shared name, old age or missing bill can have an innocent explanation. These records alone cannot tell us how much grain went missing.

The [base rates](data/audit/02b_card_flag_stats.csv) cover 12,971,021 cards joined to the geographic bridge, before the sample restrictions below.

| Marker | Share of cards |
|---|---|
| Duplicate identity (same applicant + father + village on more than one card) | 1.2% |
| Photograph shared across cards with 3+ different applicant names | 0.03% |
| Member aged 85 or older recorded (all cards in denominator, including missing rosters) | 1.1% |
| No matching bill in the transaction file | 27.3% |

Requiring at least 50 cards per GP and a match to the election panel leaves 8,012,229 cards in 4,656 GPs (48.2% reserved). The index requires all eight components. Only 2,975 GPs meet that condition, and 12 drop out because no other GP in their samiti qualifies. We include GPs with no flagged subsidized cards at zero flagged grain per card.

The intent-to-treat (ITT) estimates compare GPs with and without a seat reserved for a woman in 2020. We weight GPs by card count, include samiti fixed effects, caste-category indicators and the number of prior reservations, and cluster standard errors by samiti. Randomization inference (RI) p-values compare the estimate with 1,000 permutations of 2020 reservation within samiti and caste category across the 4,656 GPs. Blank cells indicate outcomes without a permutation test.

<!-- markers:start -->
| Outcome (standardized) | GPs | ITT estimate | p | RI p |
|---|---|---|---|---|
| Corruption index (Anderson, 8 components) | 2963 | +0.007 | 0.844 | 0.826 |
| Duplicate identities | 4656 | +0.011 | 0.688 | 0.722 |
| Photo reuse | 4656 | -0.019 | 0.575 |  |
| Excess cross-register ghosts | 2977 | +0.004 | 0.869 |  |
| Member aged 85+ | 2977 | -0.018 | 0.537 |  |
| Targeting discretion | 4634 | +0.005 | 0.855 |  |
| Irregular delivery | 4656 | +0.016 | 0.582 | 0.539 |
| Flagged grain per card | 4656 | +0.002 | 0.943 |  |
| Subsidized cards with no bills / all cards | 4656 | +0.007 | 0.788 |  |
<!-- markers:end -->

The prior-reservation coefficient on the index is +0.024 (p = .221). The share of all cards that are subsidized and lack bills rises by 0.041 standard deviations per prior reservation (unadjusted p = .014), one of several comparisons. In open seats, the fully adjusted index difference between women and men winners is +0.113 (p = .113, 1,491 GPs).

The APL classification share (p = .970) and benchmark absence rate (p = .829) show little evidence of imbalance. These checks cannot establish the power to detect changes in leakage.

### Access and generosity

<!-- access:start -->
| Outcome (standardized) | GPs | ITT estimate | p | RI p |
|---|---|---|---|---|
| Grain per stated member-month, subsidized cards | 4656 | -0.030 | 0.281 | 0.199 |
| Same, 2019 only (pre-election check) | 4656 | -0.022 | 0.445 |  |
| Grain per card-month, all cards | 4656 | +0.024 | 0.286 |  |
| Cards per 100 electoral-roll households | 2877 | -0.040 | 0.469 | 0.421 |
| Share of roll households linked to a card | 2877 | -0.015 | 0.548 |  |
<!-- access:end -->

The average across GPs is 5.03 kg of recorded grain per stated subsidized member-month. The estimate of −0.030 standard deviations corresponds to about −0.016 kg. The 2019 outcome predates the election and serves as a check on preexisting differences. In open seats, the grain-per-card association is +0.107 (p = .029, 2,364 GPs) without controls and +0.096 (p = .054) with them, in the 2,349 GPs that have the controls. Neither household measure establishes coverage. The count ratio can exceed 100 when the roll denominator is incomplete, and the linked share also depends on matching accuracy.

Estimates live in `data/audit/04a_itt_estimates.csv`, `04b_open_seat_estimates.csv`, `04c_placebo_estimates.csv`, and `04c_component_qvalues.csv`; formatted tables in `tabs/` (leakage: `itt_main.tex`, access: `access_main.tex`).

## Research design

**Treatment.** Two arms, honestly labeled. Arm 1 is intent-to-treat: the GP's pradhan seat was reserved for a woman in 2020, an assignment rotated within samiti and caste stratum, and a causal reading requires comparable GPs within those strata. The permutation test assumes assignments can be exchanged within each stratum even given past reservations. Arm 2 restricts to open seats and compares GPs where a woman won to GPs where a man did; women win 12% of open seats, and who wins is not random, so this arm is conditional on observables (census covariates, full reservation history, seat caste category) and is reported with coefficient-stability checks across control sets. A legacy-dose term (reservations 2005-2015) separates the sitting pradhan from persistence of past exposure.

**Outcomes.** These eight markers are capped at the 1st and 99th percentiles across GPs, standardized, and combined into an Anderson inverse-covariance-weighted index:

| Outcome | Construction |
|---|---|
| Duplicate identities | Share of cards sharing applicant name, father/husband name, and village with another card |
| Photo reuse | Share of cards whose photograph appears on cards with 3+ distinct applicant names |
| Excess ghosts | Card adults (25-70) with no counterpart in the 2018 electoral rolls via the [ration_roll_link](../ration_roll_link) person linkage, minus the same GP's absence rate for household heads (30-60), a benchmark for linkage errors |
| Age 85+ | Share of cards with roster information listing a member aged 85+ |
| Targeting discretion | Absolute residual of subsidized-card share regressed on Census poverty predictors and district fixed effects |
| Delivery regularity | Share of subsidized cards served in 10+ of the last 12 months (reversed) |
| Ghost offtake | Recorded grain on duplicate- or photo-flagged subsidized cards divided by all cards |
| No-transaction cards | Subsidized cards without a matching bill divided by all cards |

**Geography.** PDS panchayats map to LGD GP codes through the transliteration-and-skeleton cascade built in ration_roll_link (82% of cards bridge cleanly); reservation histories and election-to-LGD links come directly from [local_elections_rajasthan](https://github.com/in-rolls/local_elections_rajasthan).

## Data

Nothing large is committed; `data/audit/` holds aggregate audit CSVs without personal data, and `data/sources.json` pins the shared inputs.

| Source | Contents | How to obtain |
|---|---|---|
| Harvard Dataverse [doi:10.7910/DVN/FIFZEX](https://doi.org/10.7910/DVN/FIFZEX) | 2021 Rajasthan PDS: transactions (9.5 GB, five parts) | `Rscript scripts/01a_download_transactions.R` |
| [in-rolls/jaali](https://github.com/in-rolls/jaali) | Card CSVs, photo-hash manifest, forensic outputs | Clone as a sibling directory |
| ration_roll_link | Panchayat-to-GP bridge; ration-to-rolls person links | Sibling directory; see its README |
| [local_elections_rajasthan](https://github.com/in-rolls/local_elections_rajasthan) | Canonical 2005–2020 election panel and LGD bridge | Immutable revision and SHA-256 in `data/sources.json` |
| [quota_representation](https://github.com/in-rolls/quota_representation) | Census covariates by LGD code | Pinned `fac76c4` reference; only Census columns are read |

The [monthly series](data/audit/02a_month_series.csv) counts 705,565,344 transaction rows across all products. The [transaction table](data/audit/02a_offtake_stats.csv) contains 11,479,148 distinct cards before joining to bridged cards.

## Reproduction

```bash
git clone https://github.com/in-rolls/quota_pds
cd quota_pds && Rscript -e 'renv::restore()'
export DATAVERSE_KEY=<your token>   # optional, files are public
Rscript scripts/99_run_all.R
```

After ingestion, keep `data/transactions/bills.parquet` and `card_offtake.parquet`.
The analysis can run without the intermediate `card_month.parquet`. To restore it
from the bills, run `make card-month`. This command works with the completion
marker in place, leaves existing tables alone and requires no raw CSV. It checks
the bill count before publishing the new file. Allow about 2.2 GiB for the
output plus temporary DuckDB space. The pipeline removes monthly files it
creates for aggregation after checking the final bill count. A normal rerun
skips this step when the card table is current.

Sibling directories expected at `../jaali` and `../ration_roll_link` (paths overridable via `JAALI_DIR` and `MILAAN_DIR`). The provenance stage also compares vendored utility functions with `../quota_marriage` (`QUOTA_MARRIAGE_DIR`); election data do not depend on its snapshots. Shared inputs resolve to `INDIA_DATA_HOME/{provider}/{ref}/{relative_path}`, with `INDIA_DATA_HOME` defaulting to `~/data`. A sibling file is used only if its SHA-256 matches; otherwise the immutable GitHub revision is downloaded, verified, and installed in the cache. Budget roughly 30 GB of transient disk and an hour, most of it the transaction download and scan. Every matching and construction stage writes an audit CSV to `data/audit/`.

The November 2026 update to `local_elections_rajasthan` `854c415` increased the four-election panel from 5,334 to 6,024 GPs and linked GPs from 4,728 to 5,311. The analysis sample grew from 4,165 to 4,656 GPs. With that panel, counting zero flagged grain where no subsidized card qualifies raises the index regression sample from 1,938 to 2,963 and changes the estimate from −0.014 to +0.012.

The source lists 85,129 cards more than once because some panchayats were scraped repeatedly. Earlier versions counted 79,543 of them 8 or more times after the geographic join and marked nearly all as duplicates of themselves. Counting every card once lowers the duplicate-identity share from 6.4% to 1.2%, removes 634,439 repeated rows and changes the index estimate from +0.012 to +0.007.

Run `make tables` to refresh the formatted tables and both ITT tables above after fitting the models. Run `make check` to verify the README tables and analysis checks.

After preparing inputs, run `Rscript scripts/98_validate.R` for source checks and join invariants, and `Rscript -e 'lintr::lint_dir("scripts")'` for correctness linting. The full runner includes validation.

## Caveats

- The snapshot captures card composition accumulated over years. The June 2020 through May 2021 transaction window overlaps pandemic relief and may include time before a pradhan took office. The GP regressions have no month fixed effects. Quantities include the wheat and rice labels selected in `02a`, excluding separate additional-wheat categories. Months with any product count toward regularity.
- Missing roster, linkage or census data limit the index sample. Extending the comparison to other GPs requires assumptions about those missing records.
- Women who win open seats may differ from men who win in ways the controls miss.

## Related work

Chattopadhyay and Duflo (2004, *Econometrica*) established that women pradhans change public-goods allocation; Beaman et al. (2012, *Science*) argued that exposure to them changes aspirations. This study examines how reservation relates to administrative markers and recorded grain in Rajasthan around the 2021 snapshot.

<!-- adjacent:start -->

## 🔗 Adjacent Repositories

- [in-rolls/quota_corruption](https://github.com/in-rolls/quota_corruption) — Women’s seat reservations and corruption in rural India: published bribery evidence and SEPRI survey analysis.
- [in-rolls/quota_marriage](https://github.com/in-rolls/quota_marriage) — Gender quotas and marriage outcomes in Rajasthan and Uttar Pradesh
- [in-rolls/ration_rajasthan_2021](https://github.com/in-rolls/ration_rajasthan_2021) — Scripts for scraping Transaction Level Ration Card Data From Rajasthan
- [in-rolls/quota_governance](https://github.com/in-rolls/quota_governance) — Women's political reservations and local governance in India
- [in-rolls/local_elections_rajasthan](https://github.com/in-rolls/local_elections_rajasthan) — Rajasthan GP Election Reservation Status and Results for 2020--2022

_Powered by [Adjacent](https://github.com/gojiplus/adjacent)_

<!-- adjacent:end -->
