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

## 4. 解析の流れ

1. **データ取得とキャッシュ保存**  
   GBIFからベトナムのオシダ科標本データを取得し、解析に必要な列のみを抽出して `data_raw/` にCSV形式で保存します。
2. **データクリーニングと座標外れ値の除外**  
   種名が欠損している記録を除き、座標誤差が 10 km以下（欠損値は0扱い）のレコードに絞って重複を削除しました。ベトナムの経度範囲（約東経102°〜110°）から大きく外れる異常値（*Dryopteris labordei*、北緯21.5°・東経15.6°）が1件見つかったため、除外しました。
3. **グリッド集計と種数マップの作成**  
   クリーニング後の緯度経度を0.2度の格子に割り当ててセルごとのユニーク種数を算出し、Natural Earthのベトナム地図データに重ねて種数の空間分布図（`richness_map.png`）を作成しました。
4. **系統樹との照合とPDの算出・作図**  
   データ内の種名をFTOLの系統樹の枝先名と照合し、一致した種のみに系統樹を剪定しました。一致種が2種以上含まれるセルを対象にPDを計算し、種数とPDの散布図（`richness_pd_scatter.png`）およびPDの空間分布図（`pd_map.png`）を出力しました。

### データ処理の数値サマリー

| 処理段階 | レコード数 / セル数 | 種数・補足 |
| :--- | :--- | :--- |
| **GBIF生データ取得** | 1,351件 | — |
| **クリーニング・重複除去後** | 608件 | 132種 |
| **外れ値（経度15.6°の1件）除外後** | **607件** | **131種** |
| **0.2度グリッド集計** | 全103セル | 最大33種（2種以上は79セル） |
| **系統樹との照合** | — | **119種一致（90.8%）** / 12種不一致（※） |
| **PD算出対象（一致種が2種以上）** | **78セル** | 種数 **2〜32種** / PD **3.65〜1066.17** |

> **※系統樹と不一致だった12種**：*Polystichum pseudodangii*, *Cyrtomium calcis*, *Polystichum excellens*, *Polystichum articulatipilosum*, *Ctenitis dianguiensis*, *Polystichum chunii*, *Cyrtomium elongatum*, *Dryopteris liangkwangensis*, *Polystichum quangbinhense*, *Polystichum wattii*, *Polystichum meeboldii*, *Pleocnemia macrodonta*

