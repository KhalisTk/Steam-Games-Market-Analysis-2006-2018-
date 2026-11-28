# Steam-Games-Market-Analysis-2006-2018-
Steam as a game launcher has grown to be one of the biggest and most used in the current gaming ecosystem. Therefore, this  project aims to analyse the changes &amp; growth of games released in the Steam launcher.

About 27,000 Steam games were analysed in PostgreSQL and presented in an interactive Power BI dashboard.

Data dictionary

Source table: steam (from steam.csv, one row per game)

Column	Type	Description
appid	INTEGER	Unique Steam ID of the game
name	TEXT	Game title
release_date	DATE	Release date (YYYY-MM-DD)
english	SMALLINT	1 if the game supports English, 0 if not
developer	TEXT	Developer name(s)
publisher	TEXT	Publisher name(s)
platforms	TEXT	Supported platforms, separated by ; (e.g. windows;mac;linux)
required_age	SMALLINT	Minimum age rating (0 = none)
categories	TEXT	Steam categories, separated by ; (e.g. Single-player;Multi-player)
genres	TEXT	Genres, separated by ; (e.g. Action;Indie)
steamspy_tags	TEXT	Top user tags from SteamSpy, separated by ;
achievements	INTEGER	Number of Steam achievements
positive_ratings	INTEGER	Number of positive user reviews
negative_ratings	INTEGER	Number of negative user reviews
average_playtime	INTEGER	Average playtime per user, in minutes
median_playtime	INTEGER	Median playtime per user, in minutes
owners	TEXT	Estimated owners as a SteamSpy range (e.g. 20000-50000)
price	NUMERIC	Price at data collection (2019); no currency in the file, most likely GBP

Clean view: games (built from steam, used by every question)

Column	Type	Description
release_year	INTEGER	Year taken from release_date
total_ratings	INTEGER	positive_ratings + negative_ratings
rating_pct	NUMERIC	% of reviews that are positive, rounded to 1 decimal
owners_min	INTEGER	Lower bound of the owners range (e.g. 20000-50000 becomes 20000)

The view also keeps appid, name, developer, genres, price, average_playtime and median_playtime from the source table.

Dashboard

<img width="1033" height="578" alt="image" src="https://github.com/user-attachments/assets/34e344e7-9da8-4975-857b-e44b8fc8058d" />
