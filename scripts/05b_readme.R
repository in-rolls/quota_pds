# Keep the two README tables in step with the full-sample 2020 estimates.
itt <- read.csv(here::here("data", "audit", "04a_itt_estimates.csv"))
itt <- subset(itt, term == "treat_2020" & subset == "full")
labels <- c(
    corruption_index = "Corruption index (Anderson, 8 components)",
    z_o1_dup_share = "Duplicate identities",
    z_o2_photo_share = "Photo reuse",
    z_o3_excess_ghost = "Excess cross-register ghosts",
    z_o4_dead_soul = "Member aged 85+",
    z_o5_targeting = "Targeting discretion",
    z_o6a_irregular = "Irregular delivery",
    z_o6b_ghost_offtake_pc = "Flagged grain per card",
    z_o6d_subsidised_no_tx = "Subsidized cards with no bills / all cards",
    z_a1_qty_pm_pc = "Grain per stated member-month, subsidized cards",
    z_a1b_qty_pm_pc_2019 = "Same, 2019 only (pre-election check)",
    z_a2_qty_per_card_pm = "Grain per card-month, all cards",
    z_a4_cards_per_100hh = "Cards per 100 electoral-roll households",
    z_a5_hh_linked_share = "Share of roll households linked to a card"
)
stopifnot(setequal(itt$outcome, names(labels)), !anyDuplicated(itt$outcome))
itt <- itt[match(names(labels), itt$outcome), ]
rows <- with(itt, sprintf("| %s | %d | %+.3f | %.3f | %s |", labels, n, estimate,
                          p, ifelse(is.na(ri_p), "", sprintf("%.3f", ri_p))))
path <- here::here("README.md")
original <- readLines(path)
updated <- original
access <- startsWith(itt$outcome, "z_a")
for (section in c("markers", "access")) {
    start <- which(updated == paste0("<!-- ", section, ":start -->"))
    end <- which(updated == paste0("<!-- ", section, ":end -->"))
    stopifnot(length(start) == 1L, length(end) == 1L, end > start)
    block <- c("| Outcome (standardized) | GPs | ITT estimate | p | RI p |",
               "|---|---|---|---|---|", rows[access == (section == "access")])
    updated <- c(updated[seq_len(start)], block, updated[end:length(updated)])
}
if ("--check" %in% commandArgs(trailingOnly = TRUE)) {
    if (!identical(updated, original)) stop("Run make tables to update README.md")
} else {
    writeLines(updated, path)
}
