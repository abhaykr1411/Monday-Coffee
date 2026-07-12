# Monday Coffee - Market Expansion Analysis (SQL)

## What this project is

This is a SQL project I built around a fictional coffee brand called Monday Coffee, using their sales data to figure out a real business question - which cities should they open their next stores in.

The data has 4 tables - city (population, rent, rank), customers, products, and sales (10,388 transactions from ~497 customers across 14 Indian cities). Nothing fancy, just realistic retail data that you can actually ask business questions of.

I did this mainly to practice writing SQL that answers an actual business problem instead of just running random SELECT statements on a dataset. Also wanted something I could talk through in a PM/analyst interview without just reciting a tutorial.

Database is available in both SQLite (`monday_coffee.db`, just open and query) and PostgreSQL (schema + queries adapted separately since Postgres is stricter about some things, like rounding floats).

## The approach

I broke it down into 7 questions, going from basic to more layered:

**1. Which cities bring in the most revenue and orders**
Straightforward join across sales -> customers -> city, grouped by city. Pune came out on top with the most orders and revenue (~12.6L), followed by Chennai, Bangalore, Jaipur, Delhi. Average order value was pretty flat across all cities (₹575-600), which tells you the revenue gap between cities is mostly about how many orders are happening, not people spending differently per order.

**2. Customers per million population (market penetration)**
This is where it gets interesting - a city can have decent revenue just because there are more customers there today, not because it's actually a good market. So I looked at customers acquired per million population to see which cities are already saturated vs which ones are barely tapped.

Jaipur, Kanpur and Nagpur have the highest penetration relative to their size - basically already well covered. Mumbai and Delhi have massive populations (2 crore+ and 3.1 crore) but very low penetration (1.3 and 2.2 per million) - meaning there's a lot of room to grow there that hasn't been touched yet.

**3. Revenue per customer + rent-to-revenue ratio**
This tells you two things - how much a typical customer in that city is actually worth, and how affordable a new store would be relative to what the market already generates.
Pune, Chennai and Bangalore customers spend roughly double what Delhi/Jaipur customers spend, and rent is cheap relative to revenue in those cities. Mumbai's rent eats up a much bigger chunk of revenue (13%+) compared to others (1-3%), so it's a costlier bet even with the population advantage.

**4. Top 3 products per city**
Used a window function (RANK) partitioned by city to find best sellers. Cold Brew Coffee Pack and Coffee Beans (500g) are the top 2 almost everywhere - so that's a safe default assortment for any new store. The #3 product varies a bit by city (gift hampers in some, tote bags in Chennai, espresso in Delhi) which could matter for local inventory decisions.

**5. Average rating by city**
Just a sanity check - if a city has good demand but bad ratings, that's a red flag before scaling up there. Nothing too alarming showed up here across cities.

**6. The actual scoring model**
This is the main part. I combined 4 factors into one ranking using RANK() on each metric and adding the ranks together (lower total = better opportunity):
- revenue per customer (higher = better)
- population size (higher = better)
- rent-to-revenue ratio (lower = better, more affordable)
- customers per million (lower = better, more room to grow)

Used CTEs to keep it readable instead of one giant nested query.

**7. Final shortlist**
Just pulled the top 5 from the scoring query above as a clean, presentable answer to "so which cities do we open in."

## What I found

Based on the opportunity score, the ranking came out like this:

1. Delhi - biggest untapped population, still low penetration, rent is affordable relative to revenue. Basically the single biggest opportunity sitting there unused.
2. Chennai - already strong revenue per customer, low risk, proven demand
3. Bangalore - same story as Chennai, solid unit economics
4. Pune - technically the current #1 city by revenue, but it scored a bit lower on opportunity because it's already fairly saturated. Makes more sense to add more stores there (densify) rather than treat it as a "new" opportunity
5. Mumbai - huge population and whitespace, but rent eats too much of the revenue right now, so it needs more scrutiny before committing money there

My actual recommendation: prioritize Delhi first, then Chennai and Bangalore as safer bets to double down on. Keep Pune as a flagship market but expand density rather than "discovering" it. Hold off on Hyderabad, Ahmedabad and Nagpur for now - they combine low revenue-per-customer with high rent ratios, which is the worst combination for a new store.

## Files here

- `schema.sql` / `queries.sql` - SQLite version
- `schema_postgres.sql` / `queries_postgres.sql` - Postgres version (same logic, few syntax differences mainly around ROUND needing a numeric cast)
- `monday_coffee.db` - the SQLite db, pre-loaded with all the data if you just want to poke around
