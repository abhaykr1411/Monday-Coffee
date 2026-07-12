# Market Expansion Analysis 
**Given sales data from multiple cities, which cities should we open our next stores in?**

My first instinct was "wherever we're already selling the most" - but that's kind of lazy and not optimal, alot more things has to be considered. A city can look good just because it's had a head start, not because it's actually a good market to be in.

## The database

Four tables, nothing crazy - just enough to actually connect sales to a place and a person.

| Table | What's in it | Rows |
|---|---|---|
| `city` | city name, population, estimated commercial rent, an internal city rank | 14 |
| `customers` | customer name + which city they belong to | 497 |
| `products` | product name + price | 28 |
| `sales` | every individual transaction - date, product, customer, amount, rating | 10,388 |

`sales` connects to `customers` through `customer_id`, and `customers` connects to `city` through `city_id`.

![schema](schema_diagram.png)

## How I approached it

I split it into 7 questions and built up from "obvious" to "actually useful." Each one adds a layer to the previous one.

### 1. Who's already winning (revenue and order by city)

Just joining sales → customers → city and grouping by city name. 

| City | Orders | Revenue (₹) | Avg Order Value |
|---|---|---|---|
| Pune | 2,135 | 12,58,290 | 589.4 |
| Chennai | 1,601 | 9,44,120 | 589.7 |
| Bangalore | 1,464 | 8,60,110 | 587.5 |
| Jaipur | 1,377 | 8,03,450 | 583.5 |
| Delhi | 1,305 | 7,50,420 | 575.0 |

Pune's on top by a good margin, and honestly the average order value barely moves city to city (roughly ₹550-610 everywhere). 
Learning: The avg order value gap is not big and it mostly happening because of higher order count especially in pune.
That why we should look at number of customers/orders, not spending

### 2. market penetration

This was the one that changed my thinking the most. I looked at customers per million people in each city, basically asking "of all the people who could be buying from us here, how many actually are?"

| City | Population | Current Customers | Customers per Million |
|---|---|---|---|
| Jaipur | 40,00,000 | 69 | 17.25 |
| Kanpur | 31,00,000 | 35 | 11.29 |
| Pune | 75,00,000 | 52 | 6.93 |
| Chennai | 1,11,00,000 | 42 | 3.78 |
| Bangalore | 1,23,00,000 | 39 | 3.17 |
| Delhi | 3,10,00,000 | 68 | 2.19 |
| Mumbai | 2,04,00,000 | 27 | 1.32 |

Jaipur already has a good number of customers compared to its population, so there isn't as much room to grow. Delhi and Mumbai are the opposite—they have huge populations but relatively few customers. That suggests there's still a lot of potential in those cities, even though Pune currently generates the most revenue.

### 3. Who's actually worth the most - revenue per customer & rent affordability

Revenue per customer tells you how valuable an average customer is in that city. Rent-to-revenue ratio tells you how much a new store would cost relative to what that market is already generating - basically a rough affordability check.

| City | Revenue/Customer (₹) | Rent-to-Revenue Ratio |
|---|---|---|
| Pune | 24,198 | 0.012 |
| Chennai | 22,479 | 0.018 |
| Bangalore | 22,054 | 0.035 |
| Delhi | 11,036 | 0.030 |
| Mumbai | 8,704 | 0.134 |

Customers in Pune, Chennai and Bangalore spend much more on average than customers in Delhi. These cities also have lower rent compared to the revenue they generate. Mumbai is different because its rent is much higher relative to revenue, making it a more expensive city to expand into.

### 4. What should even be on the shelf - top products per city

Used `RANK() OVER (PARTITION BY city)` to get the top 3 products per city instead of doing it manually 14 times. Cold Brew Coffee Pack and Coffee Beans (500g) show up as #1/#2 in almost every single city - so that's your safe default lineup for any new store. The #3 spot is where cities differ a bit (gift hampers in some places, tote bags in Chennai, espresso in Delhi) which is useful if you want to tailor opening inventory instead of shipping identical stock everywhere.

### 5. Are people actually happy - average rating per city

Quick gut check before recommending we pour money into a city - if demand's high but people are rating it 2 stars, that's a warning sign, not an opportunity. Nothing alarming came up here, ratings were fairly consistent across cities, so I didn't need to flag anyone out for quality issues.

### 6. Putting it all together - the opportunity score

This is really the core of the project. I took four of the metrics above and ranked every city on each one (1 = best), then just added the ranks together. Lower total = better overall opportunity.

- Revenue per customer → higher is better
- Population → higher is better (bigger market to sell into)
- Rent-to-revenue ratio → lower is better (cheaper relative to what it earns)
- Customers per million → lower is better (more untapped room)

Built with a couple of CTEs so it stays readable instead of turning into one massive nested query.

| Rank | City | Opportunity Score |
|---|---|---|
| 1 | Delhi | 14 |
| 2 | Chennai | 18 |
| 2 | Bangalore | 18 |
| 4 | Pune | 21 |
| 5 | Mumbai | 22 |

### So what's the actual recommendation

**Delhi first, then Chennai and Bangalore.**

Delhi comes out on top because it has a large population, relatively few existing customers, and a good rent-to-revenue ratio. This means there's still plenty of room to grow while keeping costs reasonable. Chennai and Bangalore are the next best choices because they have strong revenue per customer and lower rent relative to revenue.

Pune is currently the highest revenue-generating city, but it ranks lower in the opportunity score because it already has a relatively high customer penetration. Expanding there could still make sense, but it's more about strengthening an existing market than entering a new growth opportunity.

Mumbai also has a large potential market, but its rent-to-revenue ratio is much higher than the other top cities. It could be a good option, but the higher operating cost makes it a riskier choice.

On the other hand, Hyderabad, Ahmedabad and Nagpur have lower revenue per customer along with higher rent ratios. Based on this analysis, they would be lower priority for expansion.
