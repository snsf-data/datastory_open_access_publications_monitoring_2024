#==============================================================================#
# Read and process raw data                                                 ####
#==============================================================================#

dat_2018_19 <- read_oa_data_from_gh(
  "datastory_oa_monitoring_new_figures_2018_2019",
  "publications_2018_2019_dec_2020.csv"
) |>
  # Filter publications that are books or monograph
  filter(!str_detect(type, "ook|onograph"))

# Read data for 2020 directly from the corresponding Github repository
dat_2020 <- read_oa_data_from_gh(
  "datastory_new_figures_oa_monitoring_2020",
  "publications_2020_dec_2021.csv"
) |>
  # Filter publications that are books or monograph
  filter(!str_detect(type, "ook|onograph"))

# Read data for 2021 directly from the corresponding Github repository
dat_2021 <- read_oa_data_from_gh(
  "datastory_oa_monitoring_2021",
  "publications_2021_mar_2023.csv"
) |>
  # Filter publications that are books or monograph
  filter(!str_detect(type, "ook|onograph"))

# Read data for 2022 directly from the corresponding Github repository
dat_2022 <- read_oa_data_from_gh(
  "datastory_open_access_publications_monitoring_2022",
  "publications_2022_feb_2024.csv"
) |>
  # Filter publications that are books or monograph
  filter(!str_detect(type, "ook|onograph"))

# Read data for 2022 directly from the corresponding Github repository
dat_2023 <- read_oa_data_from_gh(
  "datastory_open_access_publications_monitoring_2023",
  "publications_2023_mar_2025.csv"
) |>
  # Filter publications that are books or monograph
  filter(!str_detect(type, "ook|onograph")) |>
  mutate(
    oa_status = fct_relevel(
      recode(oa_status, "closed" = "restricted"),
      c("gold", "green", "hybrid", "other OA", "restricted")
    ),
    # SNSF only considers gold, green and hybrid as OA ("other OA" are mainly
    # non-peer-reviewed OA records).
    is_oa = oa_status %in% c("gold", "green", "hybrid")
  )

# Read data on Open Access in 2023 from the data folder (current monitoring)
pub_2024 <- read_csv(file.path("data", "publications_2024_sept_2026.csv"))
n_pub_2024 <- nrow(pub_2024)
dat_2024 <- pub_2024 |>
  # Filter publications that are books or monograph
  filter(!str_detect(type, "ook|onograph")) |>
  mutate(
    oa_status = fct_relevel(
      recode(oa_status, "closed" = "restricted"),
      c("gold", "green", "hybrid", "other OA", "restricted")
    ),
    # SNSF only considers gold, green and hybrid as OA ("other OA" are mainly
    # non-peer-reviewed OA records).
    is_oa = oa_status %in% c("gold", "green", "hybrid")
  )

#==============================================================================#
# OA share per category                                                     ####
#==============================================================================#

snsf_oa_categories_2018_19 <- compute_oa_share(dat_2018_19)
snsf_oa_categories_2020 <- compute_oa_share(dat_2020)
snsf_oa_categories_2021 <- compute_oa_share(dat_2021)
snsf_oa_categories_2022 <- compute_oa_share(dat_2022)
snsf_oa_categories_2023 <- compute_oa_share(dat_2023)
snsf_oa_categories_2024 <- compute_oa_share(dat_2024)

#==============================================================================#
# Combine present and previous monitorings                                  ####
#==============================================================================#

# Summarise for all monitorings share of OA categories and combine all data. The
# raw data for the monitorings covering the periods "2013-2015" and "2014-2018"
# are not publicly available. Consequently, the summary values are taken from
# the code used for the 2018-2019 monitoring (see lines 523-530):
# https://github.com/snsf-data/datastory_oa_monitoring_new_figures_2018_2019/blob/main/en.Rmd
#
former_monitorings <- tibble(
  period = c("2013-2015", "2014-2018"),
  `SNSF OA (gold, green, hybrid)` = c(39, 48),
  restricted = c(44, 33),
  `other OA` = c(17, 19)
) |>
  add_oa_shares_row(snsf_oa_categories_2018_19, period = "2018-2019") |>
  add_oa_shares_row(snsf_oa_categories_2020, period = "2020") |>
  add_oa_shares_row(snsf_oa_categories_2021, period = "2021") |>
  add_oa_shares_row(snsf_oa_categories_2022, period = "2022") |>
  add_oa_shares_row(snsf_oa_categories_2023, period = "2023") |>
  add_oa_shares_row(snsf_oa_categories_2024, period = "2024") |>
  pivot_longer(cols = -period, names_to = "category")

#==============================================================================#
# Licenses                                                                  ####
#==============================================================================#

license_dat_2022 <- clean_licences(dat_2022)
license_dat_2023 <- clean_licences(dat_2023)
license_dat_2024 <- clean_licences(dat_2024)
