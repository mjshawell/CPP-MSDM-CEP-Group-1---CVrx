# Pre-render step (runs automatically via presentation/_quarto.yml).
# Packs the AO2 dashboard into the deck so slide 17 works however the deck
# is opened (browser, Positron preview, classroom PC).
# Output: presentation/_dashboard-embed.html (gitignored, rebuilt each render).

library(base64enc)

here <- if (dir.exists("presentation")) "presentation" else "."
root <- dirname(normalizePath(here))
out  <- file.path(here, "_dashboard-embed.html")

# The dashboard lands in analysis/ when rendered on its own, or in _site/analysis/
# when the whole website project is rendered. Use whichever copy is newest.
candidates <- file.path(root, c("analysis/03-ao2-dashboard.html",
                                "_site/analysis/03-ao2-dashboard.html"))
candidates <- candidates[file.exists(candidates)]

if (length(candidates) == 0) {
  message("AO2 dashboard not found; slide 17 will show a placeholder. ",
          "Run: quarto render analysis/03-ao2-dashboard.qmd")
  writeLines('<script id="ao2dash-data" type="text/plain"></script>', out)
} else {
  dash <- candidates[which.max(file.mtime(candidates))]
  writeLines(paste0('<script id="ao2dash-data" type="text/plain">',
                    base64encode(dash), '</script>'), out)
  message("Embedded ", dash, " (", round(file.size(dash) / 1e6, 1), " MB)")
}
