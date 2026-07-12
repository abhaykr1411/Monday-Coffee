# Monday Coffee — Market Expansion Analysis (SQL)

A SQL-based data analysis project that answers a real business question for a fictional coffee retail brand, **Monday Coffee**:

> **In which cities should the company open its next physical stores?**

Using sales, customer, product, and city-demographic data, this project builds a composite **Market Opportunity Score** to rank 14 Indian cities on expansion potential — combining revenue performance, customer value, market penetration, and rent affordability into one data-driven shortlist.

---

## 📊 Dataset

| Table | Rows | Description |
|---|---|---|
| `city` | 14 | City name, population, estimated commercial rent, city rank |
| `customers` | 497 | Customer name mapped to a city |
| `products` | 28 | Product name and price |
| `sales` | 10,388 | Individual sale transactions (date, product, customer, amount, rating) |

Available in both **SQLite** (`monday_coffee.db`, ready to query out of the box) and **PostgreSQL** (`schema_postgres.sql` + `\copy` load scripts).

---

## 🧩 Business Questions Answered

| # | Question | What it reveals |
|---|---|---|
| Q1 | Which cities generate the most revenue and orders? | Baseline demand by market |
| Q2 | How many customers per million population does each city have? | Market penetration vs. untapped whitespace |
| Q3 | What's the revenue per customer and rent-to-revenue ratio per city? | Customer value and store affordability |
| Q4 | What are the top 3 selling products in each city? | Recommended inventory/product mix for new stores |
| Q5 | What's the average customer rating by city? | Service quality / product-fit risk flags |
| Q6 | **Composite Market Opportunity Score** | Final data-driven city ranking |
| Q7 | Top 5 recommended cities for expansion | Direct answer to the business question |

---

## 🏆 Key Finding

Combining customer value, market size, rent affordability, and untapped whitespace into a single ranked score, the top expansion targets are:

1. **Delhi** — largest untapped population, low penetration, affordable rent-to-revenue
2. **Chennai** — high revenue per customer, low-risk "double down" market
3. **Bangalore** — strong existing demand, healthy unit economics
4. **Pune** — current #1 revenue city; ideal for densification rather than first entry
5. **Mumbai** — large whitespace opportunity, but highest rent-to-revenue ratio in the top tier

Full reasoning in [`report.md`](./report.md).

---

## 🛠️ Tech / Skills Used

- SQL (window functions, CTEs, multi-table joins, aggregate functions, composite scoring via `RANK()`)
- SQLite & PostgreSQL (cross-dialect schema + query design)
- Business/data analysis: market sizing, unit economics, opportunity scoring frameworks

---

## 📁 Repo Structure

```
├── schema.sql              # Table definitions (SQLite)
├── queries.sql             # 7 documented business queries (SQLite)
├── schema_postgres.sql     # Table definitions + \copy load commands (PostgreSQL)
├── queries_postgres.sql    # Same 7 queries, adapted for PostgreSQL
├── monday_coffee.db         # Pre-loaded SQLite database, ready to query
├── report.md                # Findings write-up and final recommendation
└── README.md
```

---

## ▶️ How to Run

**SQLite (fastest — no setup needed):**
```bash
sqlite3 monday_coffee.db < queries.sql
```

**PostgreSQL:**
```bash
psql -d your_database -f schema_postgres.sql
psql -d your_database -f queries_postgres.sql
```

---

## 📄 License
For educational/portfolio use.
