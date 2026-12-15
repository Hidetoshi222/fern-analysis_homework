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

