# ベトナムにおけるオシダ科シダ植物の種多様性および系統的多様性の解析

## 1. 概要

**ベトナム（国コード：`VN`）**に分布する**オシダ科（*Dryopteridaceae*）**シダ植物を対象に、GBIFの標本記録と系統樹を用いて、**種多様性（種数）**および**系統的多様性（Phylogenetic Diversity: PD）**の空間分布と両者の関係を解析しました。

### 対象データと条件

| 項目 | 内容 |
| :--- | :--- |
| **対象分類群** | オシダ科（*Dryopteridaceae*） |
| **対象地域** | ベトナム（`country = "VN"`） |
| **分布データ** | GBIF（`rgbif::occ_search()` にて取得）<br>条件：標本記録（`PRESERVED_SPECIMEN`）、座標あり、**1980〜2026年**、上限10,000件 |
| **系統樹** | Fern Tree of Life（`ftolr::ft_tree(drop_og = TRUE)`） |
| **地図データ** | Natural Earth（`rnaturalearth::ne_countries(country = "Vietnam", scale = "medium")`） |
| **空間解像度** | **0.2度グリッド**（`grid_size = 0.2`） |

