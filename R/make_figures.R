make_mobile_figure_1 <- function(height = NULL) {
  all_periods_palette_fun <- colorRampPalette(c("#A8DEF8", "#0C293C"))

  former_monitorings |>
    mutate(
      category = case_when(
        category == "SNSF OA (gold, green, hybrid)" ~ oa_snsf,
        category == "other OA" ~ oa_other,
        category == "restricted" ~ oa_restricted
      ) |>
        # Ordering and labels
        fct_relevel(c(oa_snsf, oa_other, oa_restricted)),
      data_id = row_number()
    ) |>
    ggplot() +
    aes(
      x = category,
      y = value,
      fill = period,
      tooltip = paste0(
        switch(
          params$lang,
          en = "OA category: ",
          de = "OA-Kategorie: ",
          fr = "Catégorie OA : "
        ),
        category,
        "<br>",
        switch(
          params$lang,
          en = "Period: ",
          de = "Zeitraum: ",
          fr = "Période: "
        ),
        period,
        "<br>",
        switch(
          params$lang,
          en = "Publication percentage: ",
          de = "Publikationen in Prozent: ",
          fr = "Pourcentage de publications : "
        ),
        value,
        "%"
      ),
      data_id = data_id
    ) +
    # Hack: Add a geom_col under the interactive one, only to be able to provide
    # correct looking legend items (round although bar chart),
    # geom_col_interactive does not take the argument 'key_glyph'
    geom_col(
      position = position_dodge(width = 0.8),
      width = 0.1,
      # Draw point instead of square symbol
      key_glyph = draw_key_dotplot
    ) +
    geom_col_interactive(
      position = position_dodge(width = 0.8),
      width = 0.8,
      color = "white",
      show.legend = FALSE
    ) +
    geom_text(
      aes(label = paste0(value, "%"), y = (value + 2)),
      hjust = 0.5,
      color = "#4F4F4F",
      fontface = "bold",
      position = position_dodge(width = 0.8),
      size = 2.35
    ) +
    scale_y_continuous(
      labels = percent_format(accuracy = 1, scale = 1),
      limits = c(0, 85),
      breaks = seq(0, 85, 10)
    ) +
    scale_fill_manual(
      values = all_periods_palette_fun(
        length(unique(former_monitorings$period))
      )
    ) +
    get_datastory_theme(text_axis = "x") +
    theme(
      legend.text = element_text(size = 10),
      axis.text.x = element_text(size = 10)
    ) +
    guides(
      fill = guide_legend(
        nrow = 2,
        ncol = 7,
        theme = theme(legend.byrow = TRUE) 
      )
    )
}

make_desktop_figure_1 <- function() {
  make_ggiraph(
    make_mobile_figure_1(),
    h = 3.5,
    sw = NA,
    scolor = NA
  )
}

make_mobile_figure_2 <- function(height = NULL) {
  oa_colors <- c("#406AF5", "#90AAFF", "#CCD8FF", "#AFAFAF", "#4F4F4F")
  names(oa_colors) <- c(oa_gold, oa_green, oa_hybrid, oa_other, oa_restricted)

  dat_2023_summary <- snsf_oa_categories_2023 |>
    mutate(
      data_id = paste0(data_id, row_number()),
      oa_status = fct_relabel(
        oa_status,
        \(x) {
          case_when(
            x == "gold" ~ oa_gold,
            x == "green" ~ oa_green,
            x == "hybrid" ~ oa_hybrid,
            x == "other OA" ~ oa_other,
            x == "restricted" ~ oa_restricted
          )
        }
      )
    )

  snsf_oa_categories_2024 |>
    mutate(
      oa_status = fct_relabel(
        oa_status,
        \(x) {
          case_when(
            x == "gold" ~ oa_gold,
            x == "green" ~ oa_green,
            x == "hybrid" ~ oa_hybrid,
            x == "other OA" ~ oa_other,
            x == "restricted" ~ oa_restricted
          )
        }
      )
    ) |>
    ggplot() +
    aes(
      x = fct_rev(oa_status),
      y = freq,
      fill = oa_status,
      data_id = data_id,
      tooltip = paste0(
        switch(
          params$lang,
          en = "OA category: ",
          de = "OA-Kategorie: ",
          fr = "Catégorie OA : "
        ),
        oa_status,
        "<br>",
        switch(
          params$lang,
          en = "Publication percentage: ",
          de = "Publikationen in Prozent: ",
          fr = "Pourcentage de publications : "
        ),
        print_num(round(freq * 100, 1)),
        "%<br>",
        switch(
          params$lang,
          en = "Number of publications in 2024: ",
          de = "Anzahl Publikationen 2024: ",
          fr = "Nombre de publications en 2024 : "
        ),
        print_num(n)
      )
    ) +
    geom_col_interactive(width = 0.8) +
    geom_text(
      aes(
        y = if_else(oa_status == oa_green, freq - 0.03, freq - 0.02),
        label = paste0(round(freq * 100), "%")
      ),
      size = 3.5,
      hjust = 0.5,
      color = "white",
      fontface = "bold"
    ) +
    geom_point_interactive(
      data = dat_2023_summary,
      aes(
        x = fct_rev(oa_status),
        y = freq,
        tooltip = paste0(
          switch(
            params$lang,
            en = "OA category: ",
            de = "OA-Kategorie: ",
            fr = "Catégorie OA : "
          ),
          oa_status,
          "<br>",
          switch(
            params$lang,
            en = "Publication percentage: ",
            de = "Publikationen in Prozent: ",
            fr = "Pourcentage de publications : "
          ),
          print_num(round(freq * 100, 1)),
          "%<br>",
          switch(
            params$lang,
            en = "Number of publications in 2023: ",
            de = "Anzahl Publikationen 2023: ",
            fr = "Nombre de publications en 2023 : "
          ),
          print_num(n)
        ),
        data_id = data_id
      ),
      inherit.aes = FALSE,
      size = 2.25,
      color = "#7F7F7F",
      fill = "#7F7F7F",
      shape = 21
    ) +
    scale_y_continuous(labels = percent_format(accuracy = 1)) +
    scale_fill_manual(values = oa_colors, guide = "none") +
    coord_flip() +
    get_datastory_theme() +
    theme(
      axis.text.x = element_text(size = 10),
      axis.text.y = element_text(size = 10)
    )
}

make_desktop_figure_2 <- function() {
  make_ggiraph(
    make_mobile_figure_2(),
    h = 3.5,
    sw = 3.5,
    scolor = "#f6685e"
  )
}

make_mobile_figure_3 <- function(height = NULL) {
  bind_rows(
    license_dat_2024 |>
      summarise(n = sum(n), .by = license) |>
      mutate(pct = n / sum(n), monitoring = 2024),
    license_dat_2023 |>
      summarise(n = sum(n), .by = license) |>
      mutate(pct = n / sum(n), monitoring = 2023)
  ) |>
    mutate(
      license = fct_relabel(
        license,
        \(x) {
          case_when(
            x == "Unknown" ~ lc_unknown,
            x == "Other CC BY" ~ lc_other_cc_by,
            x == "Other OA/public domain" ~ lc_other_oa,
            .default = x
          )
        }
      ),
      license = fct_reorder(license, n, .desc = TRUE)
    ) |>
    mutate(
      diff = pct[monitoring == 2024] - pct[monitoring == 2023],
      .by = license
    ) |>
    mutate(data_id = row_number()) |>
    ggplot() +
    aes(
      x = pct,
      y = license,
      fill = license,
      data_id = data_id,
      tooltip = paste0(
        switch(
          params$lang,
          en = "Licence: ",
          de = "Lizenz: ",
          fr = "Licence : "
        ),
        license,
        "<br>",
        switch(
          params$lang,
          en = "Publication percentage: ",
          de = "Publikationen in Prozent: ",
          fr = "Pourcentage de publications : "
        ),
        print_num(round(pct * 100, 1)),
        "%<br>",
        switch(
          params$lang,
          en = "Number of publications in 2024: ",
          de = "Anzahl Publikationen 2024: ",
          fr = "Nombre de publications en 2024 : "
        ),
        print_num(n)
      )
    ) +
    geom_col_interactive(
      data = \(x) filter(x, monitoring == 2024),
      show.legend = FALSE
    ) +
    geom_point_interactive(
      data = \(x) filter(x, monitoring == 2023),
      aes(
        x = pct,
        y = license,
        tooltip = paste0(
          switch(
            params$lang,
            en = "Licence: ",
            de = "Lizenz: ",
            fr = "Licence : "
          ),
          license,
          "<br>",
          switch(
            params$lang,
            en = "Publication percentage: ",
            de = "Publikationen in Prozent: ",
            fr = "Pourcentage de publications : "
          ),
          print_num(round(pct * 100, 1)),
          "%<br>",
          switch(
            params$lang,
            en = "Number of publications in 2023: ",
            de = "Anzahl Publikationen 2023: ",
            fr = "Nombre de publications en 2023 : "
          ),
          print_num(n)
        ),
        data_id = data_id
      ),
      inherit.aes = FALSE,
      size = 2.25,
      color = "#7F7F7F",
      fill = "#7F7F7F",
      shape = 21,
      show.legend = FALSE
    ) +
    geom_text(
      data = \(x) filter(x, monitoring == 2024),
      aes(
        label = paste0(
          if_else(
            round(pct * 100) == 0 & n > 0,
            "< 1",
            as.character(round(pct * 100))
          ),
          "%"
        ),
        x = case_when(
          pct > 0.15 | (pct < 0.1 & pct > 0.02) ~ pct - 0.00375,
          .default = pct + 0.00375
        ),
        color = case_when(
          pct > 0.15 | (pct < 0.1 & pct > 0.02) ~ "white",
          .default = "#4F4F4F"
        ),
        hjust = case_when(
          pct > 0.15 | (pct < 0.1 & pct > 0.02) ~ 1,
          .default = 0
        )
      ),
      size = 3.25,
      fontface = "bold",
      show.legend = FALSE
    ) +
    scale_fill_manual(values = get_datastory_scheme(n_col = 7)[-4]) +
    scale_x_continuous(
      labels = scales::percent,
      expand = expansion(add = c(0, 0.05))
    ) +
    scale_color_identity() +
    get_datastory_theme(text_axis = "x") +
    facet_wrap(~license, ncol = 1, scales = "free_y") +
    theme(plot.margin = margin(l = 10),
      axis.text.x = element_text(size = 10),
      legend.text = element_text(size = 10),
      strip.text = element_text(
        face = "plain",
        size = 10,
        hjust = 0,
        color = "#4F4F4F",
        margin = margin(1, 1, 1)
      ),
      panel.spacing.y = unit(0.25, "lines")
    )
}

make_desktop_figure_3 <- function() {
  make_ggiraph(
    make_mobile_figure_3(),
    h = 4,
    sw = 4,
    scolor = "#f6685e"
  )
}
