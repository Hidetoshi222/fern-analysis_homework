# Diversity of Dryopteridaceae in Vietnam

This project analyzes the spatial patterns of species richness and phylogenetic diversity (PD) of *Dryopteridaceae* ferns in Vietnam using specimen occurrence records from GBIF and the Fern Tree of Life (FTOL) phylogeny.

## Study System and Data Sources
- **Target taxon**: Dryopteridaceae
- **Study region**: Vietnam (`country = "VN"`)
- **Occurrence data**: GBIF, retrieved via `rgbif::occ_search()`
  - Filters: preserved specimens (`basisOfRecord = "PRESERVED_SPECIMEN"`), georeferenced records (`hasCoordinate = TRUE`), years 1980–2026 (`year = "1980,2026"`), limit 10,000 records
- **Phylogeny**: Fern Tree of Life via `ftolr::ft_tree(drop_og = TRUE)`
- **Base map**: Natural Earth via `rnaturalearth::ne_countries(country = "Vietnam", scale = "medium", returnclass = "sf")`

## Methods
1. **Data cleaning and outlier removal**
   - Retained records with non-missing species names and coordinate uncertainty of 10 km or less (`coordinateUncertaintyInMeters <= 10000`, treating missing values as `0`), and removed duplicate records.
   - Inspected coordinate ranges and identified one clear spatial outlier outside Vietnam's longitude range (~102°E–110°E): *Dryopteris labordei* recorded at 21.5°N, 15.6°E. Filtered coordinates to `102 <= long <= 110` to exclude this record.
2. **Grid-cell aggregation and species richness**
   - Aggregated occurrence records into 0.2° grid cells (`grid_size = 0.2`) and counted unique species per cell to generate a species richness map.
3. **Phylogeny matching and PD calculation**
   - Matched species names in the grid dataset to tip labels in the FTOL tree and pruned the phylogeny to the matched species.
   - For grid cells containing two or more matched species, calculated Faith's phylogenetic diversity (PD; sum of branch lengths of the pruned community subtree) and generated a richness–PD scatter plot and a PD map.

## Data Summary
- **Raw GBIF records**: 1,351
- **After cleaning and deduplication**: 608 records (132 species)
- **After outlier removal (1 record excluded)**: 607 records (131 species)
- **Grid aggregation (0.2° cells)**: 103 total cells (max richness: 33 species; 79 cells with ≥ 2 species)
- **Phylogeny matching**: 119 of 131 species matched (90.8%); 12 species unmatched
  - Unmatched species: *Polystichum pseudodangii*, *Cyrtomium calcis*, *Polystichum excellens*, *Polystichum articulatipilosum*, *Ctenitis dianguiensis*, *Polystichum chunii*, *Cyrtomium elongatum*, *Dryopteris liangkwangensis*, *Polystichum quangbinhense*, *Polystichum wattii*, *Polystichum meeboldii*, *Pleocnemia macrodonta*
- **Cells included in PD analysis (≥ 2 matched species)**: 78 cells (richness range: 2–32; PD range: 3.65–1066.17)

## Results and Discussion
*(To be added after inspecting the generated figures)*

## Reproducibility
### Required R Packages
`tidyverse`, `rgbif`, `sf`, `ape`, `ftolr`, `rnaturalearth`

### How to Run
Run `analysis.R` from the project root directory. If `data_raw/dryopteridaceae_vietnam_gbif.csv` does not exist locally, the script downloads and saves the raw GBIF data automatically, then generates the following figures in `results/`:

- `results/richness_map.png`: Spatial distribution of species richness
- `results/richness_pd_scatter.png`: Relationship between species richness and PD
- `results/pd_map.png`: Spatial distribution of PD