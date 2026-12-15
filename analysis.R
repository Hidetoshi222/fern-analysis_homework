library(rgbif)
library(tidyverse)

# 1. 日本以外を選ぶ場合：2文字の国コード（iso2）を調べる
enumeration_country() |>
  filter(str_detect(title, "Viet")) |> # ここに調べたい国名の一部を入れる
  select(iso2, title)

# 2. 課題と同じ基本条件で件数を確認する（10,000件以下に収める）
occ_count(
  scientificName = "Dryopteridaceae",
  country = "VN", # 調べた2文字コード
  hasCoordinate = TRUE,
  basisOfRecord = "PRESERVED_SPECIMEN",
  year = "1980,2026"
)


usethis::use_git()
usethis::use_git_ignore(c("data_raw/", "results/"))
usethis::use_github()


# Create output directories
dir.create("data_raw", showWarnings = FALSE)
dir.create("results", showWarnings = FALSE)

# Load required packages
library(tidyverse)
library(rgbif)

# Download occurrence data of Dryopteridaceae in Vietnam from GBIF
ferns_gbif <- occ_search(
  scientificName = "Dryopteridaceae",     # オシダ科
  country        = "VN",                  # ベトナム
  hasCoordinate  = TRUE,                  # 緯度経度がある
  basisOfRecord  = "PRESERVED_SPECIMEN",  # 標本
  year           = "1980,2026",           # 1980年以降
  limit          = 10000
)

ferns_raw <- ferns_gbif$data

# Select only needed columns and save raw data
ferns_raw <- ferns_raw |>
  select(
    key, species, scientificName, taxonRank,
    decimalLatitude, decimalLongitude, coordinateUncertaintyInMeters,
    year, institutionCode, catalogNumber
  )

write_csv(ferns_raw, "data_raw/dryopteridaceae_vietnam_gbif.csv")

# Read saved raw data
ferns_raw <- read_csv("data_raw/dryopteridaceae_vietnam_gbif.csv")

# Clean occurrence data
ferns <- ferns_raw |>
  filter(!is.na(species), species != "") |>                   # 種名がある記録のみ
  mutate(
    coordinateUncertaintyInMeters =
      replace_na(coordinateUncertaintyInMeters, 0)            # 誤差NAは0として扱う
  ) |>
  filter(coordinateUncertaintyInMeters <= 10000) |>           # 座標誤差10km以下
  select(species, lat = decimalLatitude, long = decimalLongitude) |>
  distinct()                                                  # 重複を除く