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

## 2. ファイル構成

生データ（`data_raw/`）および出力画像（`results/`）は除外しており、`analysis.R` の実行時に自動生成されます。

```text
fern-analysis_homework/
├── analysis.R                         # データ取得・PD計算・作図を一括実行するスクリプト
├── README.md                          # 本プロジェクトの概要・手順・結果など
├── .gitignore                         # data_raw/ と results/ をGit管理から除外する
├── fern-analysis_homework.Rproj       # RStudio プロジェクトファイル
├── data_raw/                          # 【自動生成・Git管理外】GBIFから取得した生データ（CSV）
│   └── dryopteridaceae_vietnam_gbif.csv
└── results/                           # 【自動生成・Git管理外】解析で出力される図（PNG）
    ├── richness_map.png               # 種数の空間分布図
    ├── richness_pd_scatter.png        # 種数とPDの散布図
    └── pd_map.png                     # PDの空間分布図
```

## 3. 再現手順

### 必要なRパッケージ

以下のパッケージがインストールされている環境で実行してください。

- `tidyverse`
- `rgbif`
- `sf`
- `ape`
- `ftolr`
- `rnaturalearth`

### 実行方法

本リポジトリをダウンロードし、`fern-analysis_homework.Rproj` を開いたあと、`analysis.R` を上から一括実行してください。`results/` フォルダ内に**3枚の図**が出力されます。
