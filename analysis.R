# Create output directories
dir.create("data_raw", showWarnings = FALSE)
dir.create("results", showWarnings = FALSE)

# Load required packages
library(tidyverse)
library(rgbif)
library(sf)
library(ape)
library(ftolr)

csv_path <- "data_raw/dryopteridaceae_vietnam_gbif.csv"

# Download GBIF data only if the raw CSV does not exist yet
if (!file.exists(csv_path)) {
  # Download occurrence data of Dryopteridaceae in Vietnam from GBIF
  ferns_gbif <- occ_search(
    scientificName = "Dryopteridaceae",     # fern family
    country        = "VN",                  # Vietnam
    hasCoordinate  = TRUE,                  # has coordinates
    basisOfRecord  = "PRESERVED_SPECIMEN",  # preserved specimens
    year           = "1980,2026",           # from 1980 onward
    limit          = 10000
  )

  # Select only needed columns and save raw data
  ferns_gbif$data |>
    select(
      key, species, scientificName, taxonRank,
      decimalLatitude, decimalLongitude, coordinateUncertaintyInMeters,
      year, institutionCode, catalogNumber
    ) |>
    write_csv(csv_path)
}

# Read saved raw data
ferns_raw <- read_csv(csv_path)

# Clean occurrence data
ferns <- ferns_raw |>
  filter(!is.na(species), species != "") |>                   # keep only records with a species name
  mutate(
    coordinateUncertaintyInMeters =
      replace_na(coordinateUncertaintyInMeters, 0)            # treat missing uncertainty as 0
  ) |>
  filter(coordinateUncertaintyInMeters <= 10000) |>           # coordinate uncertainty of 10 km or less
  select(species, lat = decimalLatitude, long = decimalLongitude) |>
  distinct()                                                  # remove duplicates

# Outlier check: row counts, coordinate ranges, and records with longitude below 102 or above 110
nrow(ferns_raw)
nrow(ferns)
summary(ferns)
ferns |>
  filter(long < 102 | long > 110)

# Exclude outliers outside Vietnam's longitude range
ferns <- ferns |>
  filter(long >= 102, long <= 110)

# Aggregate occurrences into grid cells
grid_size <- 0.2

ferns_grid <- ferns |>
  mutate(
    lat_cell  = floor(lat / grid_size) * grid_size + grid_size / 2,
    long_cell = floor(long / grid_size) * grid_size + grid_size / 2
  ) |>
  distinct(species, lat_cell, long_cell)

# Calculate species richness per grid cell
richness <- ferns_grid |>
  count(lat_cell, long_cell, name = "richness")

# Plot species richness map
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
  sub_tree <- keep.tip(tree, species)   # phylogeny of the community's species only
  sum(sub_tree$edge.length)             # sum of branch lengths
}

# Calculate richness and PD for each grid cell (>= 2 species)
pd_by_cell <- ferns_grid |>
  filter(species_tree %in% dryop_tree$tip.label) |>
  group_by(lat_cell, long_cell) |>
  filter(n() >= 2) |>                     # cells with 2 or more species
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
