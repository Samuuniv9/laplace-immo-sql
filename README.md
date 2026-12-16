# Laplace Immo: property sales database

A PostgreSQL database that answers 12 business questions about French property sales in the first half of 2020.

OpenClassrooms Data Engineer program, project 3. The client is a training scenario. Status: completed.

## The problem

A property network wanted to compare prices and sales volumes across regions and cities. The information was spread over several public files: sales, towns and administrative regions.

## What I built

- A relational model with four tables: region, commune (town), bien (property) and vente (sale)
- Constraints that reject impossible values, such as a negative price
- 12 SQL queries, one per business question

![Data model: region, commune, property and sale](docs/modele_de_donnees.jpg)

## Results on the real data

| Check | Value |
|---|---|
| Regions / towns / properties / sales loaded | 17 / 3,125 / 34,169 / 34,169 |
| Apartments sold | 31,378 |
| Change in sales, Q1 to Q2 2020 | +3.68% |
| Highest average price per m² | Paris, €12,056 |
| Two-room versus three-room price per m² | +14.17% |

The `results/` folder holds the output of 11 of the 12 queries. Question 6 lists individual sales, so its output is not published.

## Technical decisions

- **One rule for the price per m².** The same formula and the same exclusions are used everywhere.
- **Inconsistent areas are kept but excluded from averages.** For 241 properties, the legal area is more than twice the built area.
- **Missing prices stay missing.** 18 sales have no price. They are never replaced by zero.

## Why the sales data is not here

The real files contain the exact address and price of each property. I removed the buyers' names from my database, but an address can still point to a person. This repository therefore contains only the public list of regions and towns, plus a script that creates **invented** sales.

## Try it

You need PostgreSQL 14 or later. From the root of the repository:

```bash
createdb laplace_immo
psql -d laplace_immo -f sql/01_creer_tables.sql
psql -d laplace_immo -f sql/02_charger_referentiels.sql
psql -d laplace_immo -f sql/03_donnees_exemple.sql
psql -d laplace_immo -f sql/04_requetes_12_besoins.sql
```

The expected values written in the query comments only match the real data. `05_controles_donnees_reelles.sql` is also for the real data. SQL comments are in French.

## Limitations

- The data covers six months of 2020, partly during lockdown.
- Some extreme values remain, for example an apartment of 9.10 m² sold for €9 million. They pull averages up. A median would be a useful next step.
- Some regional averages rest on very few sales.

## Author

Samuel Nubery, Data Engineer in training. [Portfolio](https://samuuniv9.github.io)
