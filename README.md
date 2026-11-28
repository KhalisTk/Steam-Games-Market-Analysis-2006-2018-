# Steam Games Market Analysis (2006–2018)

Steam has grown into one of the biggest and most used game launchers in the gaming ecosystem. This project analyses how the games released on Steam have changed and grown, and what separates well-reviewed games from the rest.

About 27,000 Steam games were analysed in **PostgreSQL** and presented in an interactive **Power BI** dashboard.

## Data dictionary

**Source table: `steam`** (from `steam.csv`, one row per game)

| Column | Type | Description |
|---|---|---|
| `appid` | INTEGER | Unique Steam ID of the game |
| `name` | TEXT | Game title |
| `release_date` | DATE | Release date (YYYY-MM-DD) |
| `english` | SMALLINT | 1 if the game supports English, 0 if not |
| `developer` | TEXT | Developer name(s) |
| `publisher` | TEXT | Publisher name(s) |
| `platforms` | TEXT | Supported platforms, separated by `;` (e.g. `windows;mac;linux`) |
| `required_age` | SMALLINT | Minimum age rating (0 = none) |
| `categories` | TEXT | Steam categories, separated by `;` (e.g. `Single-player;Multi-player`) |
| `genres` | TEXT | Genres, separated by `;` (e.g. `Action;Indie`) |
| `steamspy_tags` | TEXT | Top user tags from SteamSpy, separated by `;` |
| `achievements` | INTEGER | Number of Steam achievements |
| `positive_ratings` | INTEGER | Number of positive user reviews |
| `negative_ratings` | INTEGER | Number of negative user reviews |
| `average_playtime` | INTEGER | Average playtime per user, in minutes |
| `median_playtime` | INTEGER | Median playtime per user, in minutes |
| `owners` | TEXT | Estimated owners as a SteamSpy range (e.g. `20000-50000`) |
| `price` | NUMERIC | Price at data collection (2019); no currency in the file, most likely GBP |

**Clean view: `games`** (built from `steam`, used by every question)

| Column | Type | Description |
|---|---|---|
| `release_year` | INTEGER | Year taken from `release_date` |
| `total_ratings` | INTEGER | `positive_ratings + negative_ratings` |
| `rating_pct` | NUMERIC | % of reviews that are positive, rounded to 1 decimal |
| `owners_min` | INTEGER | Lower bound of the `owners` range (e.g. `20000-50000` becomes 20000) |

The view also keeps `appid`, `name`, `developer`, `genres`, `price`, `average_playtime` and `median_playtime` from the source table.

Dashboard

<a href="https://github.com/user-attachments/assets/16cc3147-bc6a-4caa-bce9-0c7b0186d353">
  <img width="700" alt="Steam Games Market dashboard" src="https://github.com/user-attachments/assets/16cc3147-bc6a-4caa-bce9-0c7b0186d353" />
</a>

## Key findings

All ratings use games with **50+ reviews** so the percentages are reliable. Prices have no currency in the source file and are most likely GBP.

### 1. Which genres get the best reviews?

| Genre | Games | Avg rating | Avg price |
|---|---|---|---|
| Indie | 7,861 | 75.4% | 6.22 |
| Adventure | 4,552 | 75.2% | 7.54 |
| Casual | 3,329 | 74.8% | 4.47 |
| RPG | 2,310 | 74.7% | 8.55 |
| Action | 5,278 | 73.6% | 7.90 |
| Strategy | 2,548 | 72.5% | 8.39 |
| Simulation | 2,396 | 70.7% | 9.09 |
| Sports | 523 | 70.7% | 10.96 |
| Racing | 461 | 70.0% | 9.55 |

*Results from [`Q1_Genres.csv`](Data%20(.csv)/Q1_Genres.csv), the output of Q1 in [`SQL/SqlQuery.sql`](SQL/SqlQuery.sql).*

Indie games are the best-reviewed genre (**75.4% positive**), while pricier genres such as Sports, Racing and Simulation score lowest (**70–71%**).

The gap is about 5 percentage points. It is small, but it puts Racing (70.0%) right at the edge of Steam's *Mostly Positive* band (70–79%), where many individual games will fall into *Mixed*.

### 2. Do more expensive games get better reviews or more playtime?

| Price band | Games | Avg rating | Avg median playtime |
|---|---|---|---|
| Free | 1,561 | 72.1% | ~12 hrs |
| Under 5 | 4,148 | 71.3% | ~3 hrs |
| 5 to 15 | 4,639 | 77.3% | ~3.5 hrs |
| 15 to 30 | 1,207 | 77.9% | ~8 hrs |
| 30 and above | 263 | 73.8% | ~24 hrs |

*Results from [`Q2_Price_Bands.csv`](Data%20(.csv)/Q2_Price_Bands.csv), the output of Q2 in [`SQL/SqlQuery.sql`](SQL/SqlQuery.sql).*

- **Mid-priced games get the best reviews:** 5–15 (77.3%) and 15–30 (77.9%).
- **Games under 5 score lowest (71.3%)**, even below free games (72.1%). Cheaper does not mean better rated.
- The 5–15 band is the largest (4,639 games) and 30+ the smallest (263 games), so the 30+ average is less reliable than the others.
- **Playtime is highest at the extremes:** 30+ games (~24 hours median) and free games (~12 hours). A possible reason is that free games include long-running online titles that make money from in-game purchases, but this analysis does not test that.

### 3. How has Steam changed year by year?

| Year | Games released | Avg rating | % free |
|---|---|---|---|
| 2006 | 48 | 81.1% | 14.6% |
| 2007 | 93 | 81.2% | 6.5% |
| 2008 | 145 | 77.8% | 5.5% |
| 2009 | 305 | 76.0% | 3.3% |
| 2010 | 238 | 74.5% | 3.4% |
| 2011 | 239 | 73.3% | 6.7% |
| 2012 | 320 | 76.0% | 7.5% |
| 2013 | 418 | 75.7% | 7.2% |
| **2014** | **1,555** | **71.1%** | 5.3% |
| 2015 | 2,597 | 72.1% | 7.2% |
| 2016 | 4,361 | 73.7% | 10.1% |
| 2017 | 6,357 | 74.3% | 9.4% |
| 2018 | 8,160 | 77.6% | 10.5% |

*Results from [`Q3_Year.csv`](Data%20(.csv)/Q3_Year.csv), the output of Q1 in [`SQL/SqlQuery.sql`](SQL/SqlQuery.sql).*

- Releases surged in **2014** (418 → 1,555 games, nearly 4×), and average ratings dipped to their **lowest (71.1%)** in the same year.
- Ratings then rose steadily to **77.6% by 2018**, while releases kept growing to **8,160 games a year** (about 20× 2013).
- Possible reasons, not tested here: more developers learning to make and launch games on Steam over time. The 2018 figure may also be inflated, since recent games needed to be popular to reach 50 reviews by early 2019.

### 4. Which developers consistently make well-rated games?

| Rank | Developer | Games | Avg rating | Owners (min) |
|---|---|---|---|---|
| 1 | VisualArts/Key | 7 | 96.7% | 140,000 |
| 2 | Nickervision Studios | 7 | 96.2% | 300,000 |
| 3 | 07th Expansion | 9 | 95.8% | 160,000 |
| 3 | NEKO WORKs | 6 | 95.8% | 1,950,000 |
| 5 | Wadjet Eye Games | 8 | 94.1% | 460,000 |
| 6 | BioWare | 5 | 93.5% | 3,600,000 |
| 7 | Relic Entertainment | 8 | 92.7% | 10,000,000 |
| 8 | Hanako Games | 5 | 92.2% | 290,000 |
| 9 | Zachtronics | 7 | 91.9% | 1,170,000 |
| 10 | Croteam | 5 | 91.7% | 4,700,000 |

*Results from [`Q4_Developers.csv`](Data%20(.csv)/Q4_Developers.csv), the output of Q1 in [`SQL/SqlQuery.sql`](SQL/SqlQuery.sql).*

Among developers with 5+ well-reviewed games, the top of the list is mostly niche studios such as **VisualArts/Key (96.7%)**. A few combine top ratings with mass reach, for example **Relic Entertainment (92.7%, 10M+ owners)**.

**Across the dataset:** about 27K games, 33M user reviews, 9.5% free-to-play, median price 3.99.

## Data

- **Source:** [Steam Store Games (Clean dataset)](https://www.kaggle.com/datasets/nikdavis/steam-store-games) by Nik Davis on Kaggle, combining Steam Store and SteamSpy API data, collected around May 2019.
- The raw file is not included in this repo. Download `steam.csv` from the link above to reproduce the analysis.

## Method

1. **Loaded** `steam.csv` into PostgreSQL (`CREATE TABLE` + `\copy`).
2. **Cleaned** it with a view (`games`) that adds three columns: `rating_pct` (% of reviews that are positive), `owners_min` (lower bound of the owners range, e.g. `20000-50000` becomes 20000) and `release_year`.
3. **Analysed** four questions in SQL using CTEs, `CASE` price bands, a `JOIN` against a genre list, `HAVING` and the `RANK()` window function. See [`SQL/SqlQuery.sql`](SQL/SqlQuery.sql).
4. **Built** an interactive Power BI dashboard with DAX measures, a genre table (genres split into rows in Power Query) and cross-filtering between charts.

## Limitations

- **The data ends in May 2019**, so 2019 is excluded from year trends.
- **Ratings are only compared for games with 50+ reviews.** Games with very few reviews have unreliable percentages.
- **Owner counts are SteamSpy ranges.** The lower bound is used as a conservative estimate, which undercounts small games (some show 0).
- **Price has no currency in the source file.** It is most likely GBP, and reflects 2019 prices rather than launch prices.
- **Timing bias:** early years (2006–2007) have few games, mostly well-known classics, and 2018 games needed to be fairly popular to reach 50 reviews by early 2019. Both likely push those years' averages up.
- **Genre matching:** a game with several genres is counted in each one. The SQL uses `LIKE` matching against a list of 9 main genres.
- **Findings show what happened together, not what caused it.** Explanations marked "possible" were not tested.

## Repo structure

```
├── README.md
├── sql/queries.sql
├── Data (.csv)/      Q1-Q4 result CSVs
└── dashboard/        Steam Games Market (2006-2018).pbix, Steam Games Market (2006-2018).pdf,
```

## Tools

PostgreSQL · SQL · Power BI · DAX · Power Query

---

*Analysis by Ahmad Khalis Bin Tengku Kamaludin · [LinkedIn](https://www.linkedin.com/in/ahmad-khalis-47112b2b9/) · [GitHub](https://github.com/KhalisTk)*
