# 🍕 Pizza Sales — SQL Data Analysis (PostgreSQL)

PostgreSQL me pizza sales data par SQL analysis project. Poora kaam **ek hi file** `pizza_sales_analysis.sql` me hai: tables banana, CSV data import karna, aur saare sawalon ki queries.

## Dataset

| File | Rows | Description |
|------|------|-------------|
| `data/pizza_types.csv` | 32 | Pizza ka naam, category, ingredients |
| `data/pizzas.csv` | 96 | Har pizza ka size aur price |
| `data/orders.csv` | 21,350 | Order ki date aur time |
| `data/order_details.csv` | 48,620 | Har order me pizza aur quantity |

```
pizza_types ──< pizzas ──< order_details >── orders
```

## Questions (`Questions.txt`)

- **Basic:** total orders, total revenue, highest-priced pizza, most common size, top 5 pizza types
- **Intermediate:** category-wise quantity, orders by hour, category-wise distribution, average pizzas per day, top 3 types by revenue
- **Advanced:** revenue contribution %, cumulative revenue over time, top 3 types by revenue per category

## Project structure

```
pizza-sales-sql-analysis/
├── data/                        # 4 CSV files
├── pizza_sales_analysis.sql     # tables + import + saari queries
├── Questions.txt
└── README.md
```

## Kaise run karein

1. Database banao:
   ```bash
   psql -U postgres -c "CREATE DATABASE pizza_sales;"
   ```
2. Project root folder se file run karo (taake `data/` ka path sahi chale):
   ```bash
   psql -U postgres -d pizza_sales -f pizza_sales_analysis.sql
   ```

**pgAdmin / DBeaver use kar rahe hain?** `\copy` sirf psql me chalta hai. Step 1 (tables) chala kar har table par right-click → *Import/Export Data* se CSV import karo (pizza_types.csv ke liye encoding `WIN1252` select karo), phir Step 3 ki queries chalao.

## SQL concepts used

`JOIN`, `GROUP BY`, `ORDER BY`, `LIMIT`, `SUM / COUNT / AVG / ROUND`, `EXTRACT(HOUR ...)`, CTEs (`WITH`), window functions (`SUM() OVER`, `RANK() OVER (PARTITION BY ...)`)

## Notes

- Revenue = `quantity × price`.
- Q4 (most common size) quantity ke hisab se hai.
- Q8 menu me har category ki pizza types ki count hai; ordered quantity Q6 me hai.
