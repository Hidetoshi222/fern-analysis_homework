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

# ① 行数と座標の最小・最大値（外れ値チェック）
nrow(ferns_raw)
nrow(ferns)
summary(ferns)

# ① 経度が102度未満（または110度超）の外れ値レコードを確認
ferns |>
  filter(long < 102 | long > 110)

# ついでに全レコードの経度の小さい順・大きい順の上位5件を見る
ferns |> arrange(long) |> head(5)
ferns |> arrange(desc(long)) |> head(5)

# ② 系統樹との種名照合（何種マッチして、何種漏れるか）
library(ape)
library(ftolr)
fern_tree <- ft_tree(drop_og = TRUE)

ferns |>
  distinct(species) |>
  mutate(
    species_tree = str_replace(species, " ", "_"),
    in_tree = species_tree %in% fern_tree$tip.label
  ) |>
  count(in_tree)

# Clean occurrence data
ferns <- ferns_raw |>
  filter(!is.na(species), species != "") |>                   # 種名がある記録のみ
  mutate(
    coordinateUncertaintyInMeters =
      replace_na(coordinateUncertaintyInMeters, 0)            # 誤差NAは0として扱う
  ) |>
  filter(coordinateUncertaintyInMeters <= 10000) |>           # 座標誤差10km以下
  select(species, lat = decimalLatitude, long = decimalLongitude) |>
  filter(long >= 102, long <= 110) |>                         # ベトナム国外の外れ値を除外
  distinct()                                                  # 重複を除く


