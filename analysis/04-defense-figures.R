# Defense figures for AO1 (slide 12), AO3 (slide 19) and AO4 (slide 22).
# Input: data/processed/ao1_monthly_index.csv (Luis's monthly index; see 02-ao2-drivers.qmd).
# Output: analysis/figures/06_ao1_monthly_index.png, 07_ao3_logins_vs_updates.png
# Run from the project root:  Rscript analysis/04-defense-figures.R

library(dplyr)
library(readr)
library(ggplot2)
library(scales)

BLUE <- "#257de0"; ORANGE <- "#f47230"
theme_cvrx <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        plot.title = element_text(face = "bold", size = 17),
        plot.subtitle = element_text(colour = "grey40"),
        plot.caption = element_text(colour = "grey45", size = 8.5, hjust = 0),
        plot.title.position = "plot", plot.caption.position = "plot",
        legend.position = "none")
dir.create("analysis/figures", showWarnings = FALSE, recursive = TRUE)

mi <- read_csv("data/processed/ao1_monthly_index.csv", show_col_types = FALSE) |>
  mutate(month = as.Date(month))

# AO1 / AO4: monthly average index, reps with all four components (matches Luis's slide 12 table)
monthly <- mi |> filter(components_used == 4, !is.na(adoption_index)) |>
  group_by(month) |> summarise(reps = n(), avg = mean(adoption_index), .groups = "drop")

p6 <- ggplot(monthly, aes(month, avg)) +
  geom_line(colour = BLUE, linewidth = 1.2) +
  geom_point(colour = BLUE, size = 3.2) +
  geom_text(aes(label = sprintf("%.1f", avg)), vjust = -1.1, fontface = "bold", size = 4.3) +
  geom_text(aes(y = 52, label = paste0("n=", reps)), colour = "grey45", size = 3.6) +
  scale_x_date(date_labels = "%b", date_breaks = "1 month") +
  scale_y_continuous(limits = c(50, 85), breaks = seq(50, 85, 5)) +
  labs(title = "Monthly Adoption Index, January to September 2026",
       subtitle = "Average for reps scored on all four components (n = reps scored that month). A baseline, not proof of improvement.",
       x = NULL, y = "Average Adoption Index (0 to 100)",
       caption = "Source: AO1 Adoption Index (L. Berumen), CVRx Salesforce data. Reps included vary by month.") +
  theme_cvrx + theme(panel.grid.major.x = element_blank())
ggsave("analysis/figures/06_ao1_monthly_index.png", p6, width = 12, height = 6.2, dpi = 200, bg = "white")

# AO3: login days vs. meaningful-update days per rep (reps with all nine months)
reps9 <- mi |> group_by(alias_key) |> filter(n() == 9) |>
  summarise(login = mean(platform_activity_score, na.rm = TRUE) / 100,
            update = mean(workflow_regularity_score, na.rm = TRUE) / 100, .groups = "drop") |>
  filter(!is.na(login), !is.na(update))

p7 <- ggplot(reps9, aes(login, update)) +
  geom_point(colour = BLUE, size = 3.2, alpha = 0.7) +
  geom_smooth(method = "lm", se = FALSE, colour = ORANGE, linewidth = 1, formula = y ~ x) +
  scale_x_continuous(labels = percent, limits = c(0, 1)) +
  scale_y_continuous(labels = percent, limits = c(0, 0.8)) +
  labs(title = "Similar login rates, very different update rates",
       subtitle = paste0("Each dot is one rep (", nrow(reps9), " reps with all nine months). Average share of weekdays, January to September 2026."),
       x = "Weekdays with a login", y = "Weekdays with a meaningful update",
       caption = "Source: AO1 index components (platform activity, workflow regularity), CVRx Salesforce data. Exploratory; segments not yet confirmed.") +
  theme_cvrx
ggsave("analysis/figures/07_ao3_logins_vs_updates.png", p7, width = 12, height = 6.2, dpi = 200, bg = "white")

cat("Saved 06 and 07. Reps in AO3 chart:", nrow(reps9), "\n")
