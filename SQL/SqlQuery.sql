--csv > Database Exactly as in the CSV input/data
CREATE TABLE steam (
  appid            INTEGER PRIMARY KEY,
  name             TEXT,
  release_date     DATE,
  english          SMALLINT,
  developer        TEXT,
  publisher        TEXT,
  platforms        TEXT,
  required_age     SMALLINT,
  categories       TEXT,
  genres           TEXT,
  steamspy_tags    TEXT,
  achievements     INTEGER,
  positive_ratings INTEGER,
  negative_ratings INTEGER,
  average_playtime INTEGER,
  median_playtime  INTEGER,
  owners           TEXT,
  price            NUMERIC(8,2)
);

-- Check the Data (Number of Data)

SELECT Count(*) FROM FROM steam;

-- Creat the Year Column 
-- & Count Every game released for each year

SELECT EXTRACT(YEAR FROM release_date) AS year,
COUNT(*)
FROM steam
GROUP BY year
ORDER BY year;

-- Count how many games are in each owner range

SELECT owners, COUNT(*)
FROM steam
GROUP BY owners
ORDER BY Count(*) DESC;

-- Create a view used by every question, with three new columns:
--   rating_pct   = % of reviews that are positive
--   owners_min   = lower bound of the owners range, e.g. '20000-50000' becomes 20000
--   release_year = the year taken from release_date

CREATE VIEW games AS
SELECT appid, name, developer, genres, price,
    EXTRACT(YEAR FROM release_date)::int AS release_year,
    positive_ratings + negative_ratings AS total_ratings,
    ROUND(100.0 * positive_ratings
        / NULLIF(positive_ratings + negative_ratings, 0), 1) AS rating_pct,
    split_part(owners, '-', 1)::int AS owners_min,
    average_playtime, median_playtime
FROM steam; 

-- Q1: Which genres get the best reviews? 
-- Only games with 50+ reviews, so ratings are reliable.
-- A game with several genres is counted in each one.

SELECT gl.genre,
    Count(*) AS games,
    Round(AVG(g.rating_pct)) AS avg_rating_pct,
    ROUND(AVG(g.price), 2) AS avg_price
FROM games g
JOIN (VALUES ('Action'),('Adventure'), ('Casual'), ('Indie'), ('RPG'),
             ('Simulation'), ('Strategy'), ('Sports'), ('Racing')) AS gl(genre) 
    ON g.genres LIKE '%' || gl.genre || '%'
WHERE g.total_ratings >= 50
GROUP BY gl.genre
ORDER BY avg_rating_pct DESC;

--- Finding: Indie games are the best-reviewed genre (75.4% positive), while
-- pricier genres such as Sports, Racing and Simulation score lowest (70-71%).
-- The gap is about 5 percentage points: small, but it puts Racing (70.0%) right
-- at the edge of Steam's "Mostly Positive" band (70-79%), where many individual
-- games will fall into "Mixed". To further Question this, we will proceed with question 2 is done.

--Q2: Do more expensive games get better reviews or more playtime?
-- Create the price_band Column
-- Find the Average rating percentage for each
-- Find the median playtime for each
-- Group them by price_band to create the table

SELECT CASE
         WHEN price = 0  THEN '1: Free'
         WHEN price < 5  THEN '2: Under 5'
         WHEN price < 15 THEN '3: 5 to 15'
         WHEN price < 30 THEN '4: 15 to 30'
         ELSE '5: 30 and above'
       END AS price_band,
       COUNT(*)                       AS games,
       ROUND(AVG(rating_pct), 1)      AS avg_rating_pct,
       ROUND(AVG(median_playtime), 0) AS avg_median_playtime_min
FROM games
WHERE total_ratings >= 50
GROUP BY price_band
ORDER BY price_band;

-- Finding (games with 50+ reviews; prices likely GBP):
-- Mid-priced games get the best reviews: 5-15 (77.3%) and 15-30 (77.9%).
-- Games under 5 score lowest (71.3%), even below free games (72.1%).
-- The 5-15 band is the largest (4,639 games) and 30+ the smallest (263 games),
-- so the 30+ average (73.8%) is less reliable than the others.
-- Playtime is highest at the extremes: 30+ games (~24 hrs median) and
-- free games (~12 hrs). A possible reason is that free games include
-- long-running online titles such as Dota 2 & Apex Legends, Although this query does not test for it.

--Q3: How has steam changed year by year?
-- 2019 & above is excluded due to the data being stopped at May of 2019.

SELECT release_year,
    Count(*) AS games_released,
    ROUND(AVG(CASE WHEN total_ratings >= 50 THEN rating_pct END), 1) AS avg_rating_pct,
    ROUND(100.0 * SUM(CASE WHEN price = 0 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_free
FROM games
WHERE release_year BETWEEN 2006 AND 2018
GROUP BY release_year
ORDER BY release_year;

-- Finding: releases surged in 2014 (418 -> 1,555 games, nearly 4x),
-- and average ratings dipped to their lowest (71.1%) in the same year.
-- Ratings then rose steadily to 77.6% by 2018, while releases kept
-- growing to 8,160 games a year (~20x 2013).
-- Possible reasons (not tested here): more developers adapting and learning to make and
-- launch games on Steam over time. The 2018 figure may also be inflated,
-- since recent games needed to be popular to reach 50 reviews by early 2019.

--Q4: Which developers consistently make well-rated games?
--     Developers with at least 5 games that have 50+ reviews.

WITH dev AS (
  SELECT developer,
         COUNT(*)                  AS games,
         ROUND(AVG(rating_pct), 1) AS avg_rating_pct,
         SUM(owners_min)           AS total_owners_min
  FROM games
  WHERE total_ratings >= 50
  GROUP BY developer
  HAVING COUNT(*) >= 5
)
SELECT RANK() OVER (ORDER BY avg_rating_pct DESC) AS rank, *
FROM dev
ORDER BY rank
LIMIT 15;

-- Finding: the best-rated developers are mostly niche studios such as
-- VisualArts/Key (96.7%) which caters to heir niche of Visual Novels , 
-- but a few combine top ratings with mass reach, e.g. Relic Entertainment (92.7%, 10M+ owners).