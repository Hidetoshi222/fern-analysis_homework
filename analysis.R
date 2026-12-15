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

# Aggregate occurrences into grid cells
grid_size <- 0.2

ferns_grid <- ferns |>
  mutate(
    lat_cell  = floor(lat / grid_size) * grid_size + grid_size / 2,
    long_cell = floor(long / grid_size) * grid_size + grid_size / 2
  ) |>
  distinct(species, lat_cell, long_cell) |>
  mutate(present = 1)                      # この地点にいる = 1

# Create community matrix (sites x species)
comm_matrix <- ferns_grid |>
  pivot_wider(
    names_from  = species,
    values_from = present,
    values_fill = 0
  )

# Calculate species richness per grid cell
richness <- ferns_grid |>
  count(lat_cell, long_cell, name = "richness")

# Plot species richness map
library(sf)

vietnam <- rnaturalearth::ne_countries(
  country = "Vietnam", scale = "medium", returnclass = "sf"
)

richness_map <- ggplot() +
  geom_sf(data = vietnam, fill = "grey90", color = "grey60") +
  geom_tile(
    data = richness,
    aes(x = long_cell, y = lat_cell, fill = richness),
    width = grid_size,
    height = grid_size
  ) +
  scale_fill_viridis_c() +
  labs(x = NULL, y = NULL, fill = "Species richness") +
  theme_bw()

ggsave("results/richness_map.png", richness_map, width = 5, height = 7)


# Load fern phylogeny and match species names
library(ape)
library(ftolr)

fern_tree <- ft_tree(drop_og = TRUE)

ferns_grid <- ferns_grid |>
  mutate(species_tree = str_replace(species, " ", "_"))

species_list <- ferns_grid |>
  distinct(species_tree) |>
  mutate(in_tree = species_tree %in% fern_tree$tip.label)

# Check how many species match the phylogeny
species_list |>
  count(in_tree)

species_list |>
  filter(!in_tree)

# Prune the phylogeny to species present in the dataset
dryop_tree <- keep.tip(
  fern_tree,
  species_list |>
    filter(in_tree) |>
    pull(species_tree)
)

# Function to calculate Faith's phylogenetic diversity (PD)
calc_pd <- function(species, tree) {
  sub_tree <- keep.tip(tree, species)   # 群集の種だけの系統樹
  sum(sub_tree$edge.length)             # 枝の長さの合計
}

# Calculate richness and PD for each grid cell (>= 2 species)
pd_by_cell <- ferns_grid |>
  filter(species_tree %in% dryop_tree$tip.label) |>
  group_by(lat_cell, long_cell) |>
  filter(n() >= 2) |>                     # 2種以上の地点
  summarize(
    richness = n(),
    pd       = calc_pd(species_tree, dryop_tree),
    .groups  = "drop"
  )


# Plot relationship between species richness and PD
richness_pd_scatter <- ggplot(pd_by_cell, aes(x = richness, y = pd)) +
  geom_point() +
  labs(
    x = "Species richness",
    y = "Phylogenetic diversity (PD)"
  ) +
  theme_bw()

ggsave("results/richness_pd_scatter.png", richness_pd_scatter, width = 6, height = 6)

# Plot phylogenetic diversity (PD) map
pd_map <- ggplot() +
  geom_sf(data = vietnam, fill = "grey90", color = "grey60") +
  geom_tile(
    data = pd_by_cell,
    aes(x = long_cell, y = lat_cell, fill = pd),
    width = grid_size,
    height = grid_size
  ) +
  scale_fill_viridis_c() +
  labs(x = NULL, y = NULL, fill = "PD") +
  theme_bw()

ggsave("results/pd_map.png", pd_map, width = 5, height = 7)

