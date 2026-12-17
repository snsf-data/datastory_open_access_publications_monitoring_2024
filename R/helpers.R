#' Clean/summarize data on publication licences
#'
#' @param dat The SNSF OA monitoring dataset containing the publication licences
#' to clean and summarize (must contain variables named `up_license` and
#' `oa_status`).
#'
#' @returns A data frame with the number and percentage of publication licence
#' types, by open access status.

clean_licences <- function(dat) {
  dat |>
    select(license = up_license, oa_status) |>
    filter(oa_status != "unknown") |>
    mutate(
      license = replace_na(license, "Unknown"),
      license = case_when(
        # Use regex to detect licenses categorized as "Unknown"
        str_starts(license, "acs-specific|publisher-specific|NULL|pd") ~
          "Unknown",
        # Use regex to detect licenses categorized as "Other OA/public domain"
        (str_detect(license, "oa user license|implied-oa") |
           license %in%
           c(
             "public-domain",
             "publisher-specific-oa",
             "unspecified-oa",
             "other-oa"
           )) ~
          "Other OA/public domain",
        # Use regex to detect licenses categorized as "Other CC BY"
        str_ends(license, "cc0|nc-sa|by-nd|by-sa") ~ "Other CC BY",
        .default = license
      ),
      license = fct(license),
      oa_status = fct_drop(oa_status, "unknown")
    ) |>
    count(license, oa_status, .drop = FALSE) |>
    mutate(
      pct = n / sum(n),
      oa_status = if_else(
        str_starts(oa_status, "other"),
        "Other OA",
        str_to_sentence(oa_status)
      ),
      license = str_replace_all(license, "cc-by", "cc by"),
      # First set the label of the licence to capital when it is a CC license.
      # Then, reorder the license levels based on the total number of licenses
      # (i.e. from the most used to the less used licence).
      license = fct_reorder(
        # The factor variable to reorder
        if_else(
          str_starts(license, "cc"),
          str_to_upper(license),
          license
        ),
        # The variable to use to reorder
        .x = n,
        # The function to apply to `.x` to reorder (here the level the highest
        # sum of counts will be first, and so on).
        .fun = sum
      ),
      .by = oa_status
    ) |>
    mutate(oa_status = fct_relevel(oa_status, "Restricted", after = 4))
}

#' Compute the share of the Open Access types of publications
#'
#' @param dat The SNSF OA monitoring dataset containing the publications to
#' summarize (must contain a variable named `oa_status`).
#'
#' @returns A data frame with the number and percentage of publications by type
#' of open access status (as well as an id variable which can be used when the
#' data are used to create interactive plots)

compute_oa_share <- function(dat) {
  dat |>
    filter(oa_status != "unknown") |>
    count(oa_status) |>
    mutate(
      freq = n / sum(n),
      data_id = paste0("2020", row_number())
    )
}

#' Read SNSF OA monitoring data from Github
#'
#' @param url The url where is stored the raw content of the SNSF Github
#' page (default to "https://raw.githubusercontent.com/snsf-data/")
#' @param repo The name of the OA monitoring repository
#' @param file The name of the data file
#'
#' @returns A data frame with the data used for the OA monitoring stored on
#' Github, as specified with the arguments passed to the function.

read_oa_data_from_gh <- function(
    repo,
    file,
    url = "https://raw.githubusercontent.com/snsf-data/"
) {
  read_csv(file.path(url, repo, "main", "data", file)) |>
    # Filter publications that are books or monograph
    mutate(
      oa_status = fct_relevel(
        recode(oa_status, "closed" = "restricted"),
        c("gold", "green", "hybrid", "other OA", "restricted")
      ),
      # SNSF only considers gold, green and hybrid as OA ("other OA" are mainly
      # non-peer-reviewed OA records).
      is_oa = oa_status %in% c("gold", "green", "hybrid")
    )
}

#' Extract the share of a specific OA category
#'
#' @param dat A data frame as returned by `compute_oa_share()`
#' @param oa_type A string with the OA category for which to extract the
#' share ("snsf_oa", "other_oa", or "other_oa").
#'
#' @returns A data frame with the share for the corresponding OA category.

get_oa_share <- function(dat, oa_type) {
  oa_type <- switch(
    oa_type,
    snsf_oa = "^(?!other|rest)",
    restricted = "^rest",
    other_oa = "^other"
  )
  
  dat |>
    filter(str_detect(oa_status, oa_type)) |>
    summarise(pct = round(sum(freq) * 100)) |>
    pull(pct)
}

#' Add a new row with the OA categories share from another data frame
#'
#' @param old_dat A data frame with the summary of OA share (according to the
#' SNSF classification). The data frame must contain variables named: `period`,
#' `SNSF OA (gold, green, hybrid)`, `restricted`, and `other OA`.
#' @param new_dat The data frame to summarize and add to `old_dat`.
#' @param period The period covered in `new_dat`
#'
#' @returns A data frame as passed to `old_dat`, updated with a new row
#' containing the summary of `new_dat`.

add_oa_shares_row <- function(old_dat, new_dat, period) {
  old_dat |>
    add_row(
      period = period,
      `SNSF OA (gold, green, hybrid)` = get_oa_share(new_dat, "snsf_oa"),
      restricted = get_oa_share(new_dat, "restricted"),
      `other OA` = get_oa_share(new_dat, "other_oa")
    )
}

#' Make a plot interactive with `ggiraph`
#'
#' @param x The ggplot to make interactive.
#' @param h The height of the SVG generated.
#' @param sw The width of the stroke.
#' @param fcolor The color (fill) to use when hovering on interactive parts.
#' @param scolor The color (stroke) to use when hovering on interactive parts.
#'
#' @returns An `ggiraph` interactive plot

make_ggiraph <- function(
    x,
    h = 4,
    sw = 2,
    fcolor = "#f6685e",
    scolor = "#f6685e"
) {
  girafe(
    ggobj = x,
    height_svg = h,
    options = list(
      opts_toolbar(hidden = c("selection", "zoom", "misc")),
      opts_hover(
        css = girafe_css(
          css = glue::glue(
            "fill:{fcolor};stroke:{scolor};stroke-width:{sw};"
          ),
          text = "stroke:none; color:blue;"
        )
      ),
      opts_tooltip(
        css = get_ggiraph_tooltip_css(family = "Theinhardt"),
        opacity = 0.8,
        delay_mouseover = 0,
        delay_mouseout = 0
      )
    )
  )
}
