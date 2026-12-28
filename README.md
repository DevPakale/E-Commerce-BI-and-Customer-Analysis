# Ecommerce BI and Customer Analytics

An end-to-end business intelligence project using the Brazilian Olist ecommerce datasets. The workflow covers data understanding and cleaning in Python, relational analysis in MySQL.


## Executive snapshot

| Metric | Result |
| --- | ---: |
| Orders | 99,441 |
| Unique customers | 96,096 |
| Sellers | 3,095 |
| Delivered orders | 96,478 |
| Product revenue | R$13,591,643.70 |
| Average review score | 4.09 / 5 |
| Average delivery time | 12.50 days |

Product revenue is the sum of item prices across the cleaned order-items file, before freight and without an order-status filter. Delivery time uses delivered orders with both purchase and delivery dates. Values are calculated from the supplied cleaned CSV files.

## Power BI dashboards

### Executive overview

![Executive overview with monthly revenue, order trends, KPIs and review scores](Customer_Intelligence.png)

### Customer intelligence

![Customer intelligence dashboard with repeat customers, delivery time and state distribution](Executive_Overview.png)

### Revenue and payment breakdown

![Revenue dashboard with payment mix and average order value by state](Product_and_Seller_Performance.png)

The Power BI file also contains a **Product and Seller Performance** page. Dashboard screenshots show rounded values. For definitions and differences between SQL and dashboard denominators, see the [analytical report](Ecommerce_Analytics_Report.pdf).

## Database model

![MySQL Workbench entity relationship diagram](MySQL_Ecommerce.png)

Orders link to customer records. Order items link orders, products and sellers. Payments and reviews link to orders. The relationship script defines these foreign keys. Geolocation and category translation are separate tables in the supplied relationship script.

## Business findings

- São Paulo (SP) leads product revenue by customer state at R$5.20M.
- Health and beauty is the highest-revenue product category at R$1.26M.
- November 2017 has the highest monthly product revenue at R$1.01M.
- Credit cards account for approximately 78.34% of payment value.
- 2,997 of 96,096 unique customers placed more than one order, or 3.12% using all order statuses.
- 7,826 of 96,470 delivered orders with an estimated date arrived after the estimate, or 8.11%.

These are descriptive results for the supplied historical dataset.

## Tools and workflow

| Tool | Role |
| --- | --- |
| Python, Pandas, Jupyter | Inspect nine source tables, check keys and dates, remove exact duplicates and export cleaned CSVs |
| MySQL | Create tables, load data, add keys and run business and customer queries |
| MySQL Workbench | Inspect the relational model |
| Power BI | Explore KPIs, trends, customer behaviour, products and sellers |

1. Review the raw tables in `data_understanding.ipynb`.
2. Run `data_cleaning.ipynb` to clean and export the tables.
3. Create the MySQL schema, load the cleaned data and apply keys.
4. Run the business and customer analysis queries, including RFM scoring and cohort activity.
5. Open the Power BI report and review the dashboard pages.

## Repository structure

```text
Ecommerce_BI_and_Customer_Analytics/
├── Assets/
│   ├── Dashboards/
│   │   ├── Executive_Overview.png
│   │   ├── Customer_Intelligence.png
│   │   └── Product_and_Seller_Performance.png
│   └── MySQL_Ecommerce.png
├── Data/
│   ├── Raw/
│   └── Cleaned/
├── Jupyter Notebook/
│   ├── data_understanding.ipynb
│   └── data_cleaning.ipynb
├── MySQL/
│   ├── Create_Tables.sql
│   ├── Load_Data.sql
│   ├── Database_Relation.sql
│   ├── Business_Analysis.sql
│   ├── Customers_Analysis.sql
│   ├── MySQL_Ecommerce.mwb
│   └── MySQL_Ecommerce.mwb.bak
├── Power BI/
│   └── Ecommerce BI and Customer Analysis.pbix
├── Presentation/
│   └── Olist_Marketplace_Analytics.pptx
├── Report/
│   └── Ecommerce_Analytics_Report.pdf
└── README.md
```

## Project files

| File | Description |
| --- | --- |
| [Cleaned data](Ecommerce_BI_and_Customer_Analytics/Data/Cleaned/) | Nine cleaned CSV tables |
| [Data understanding](Ecommerce_BI_and_Customer_Analytics/Jupyter%20Notebook/data_understanding.ipynb) | Data profiling and quality checks |
| [Data cleaning](Ecommerce_BI_and_Customer_Analytics/Jupyter%20Notebook/data_cleaning.ipynb) | Cleaning and CSV export |
| [Create tables](Ecommerce_BI_and_Customer_Analytics/MySQL/Create_Tables.sql) | Table definitions |
| [Load data](Ecommerce_BI_and_Customer_Analytics/MySQL/Load_Data.sql) | CSV import statements |
| [Database relationships](Ecommerce_BI_and_Customer_Analytics/MySQL/Database_Relation.sql) | Primary and foreign keys |
| [Business analysis](Ecommerce_BI_and_Customer_Analytics/MySQL/Business_Analysis.sql) | Revenue, orders, sellers and delivery queries |
| [Customer analysis](Ecommerce_BI_and_Customer_Analytics/MySQL/Customers_Analysis.sql) | Repeat purchase, RFM and cohort queries |
| [Workbench model](Ecommerce_BI_and_Customer_Analytics/MySQL/MySQL_Ecommerce.mwb) | Editable database model |
| [Power BI report](Ecommerce_BI_and_Customer_Analytics/Power%20BI/Ecommerce%20BI%20and%20Customer%20Analysis.pbix) | Interactive dashboard |
| [Analytical report](Ecommerce_BI_and_Customer_Analytics/Report/Ecommerce_Analytics_Report.pdf) | 19-page report with findings, definitions and recommendations |

## Run locally

### Python

Install Python and run `python -m pip install pandas numpy jupyter`, then start `jupyter notebook`. Open the notebooks in the order shown above. Their file paths point to the original Windows project directory. Update the input and export paths to your local `Data/Raw` and `Data/Cleaned` folders before running.

### MySQL

Use MySQL 8 or later for the CTEs and window functions.

1. Create a database named `ecommerce`.
2. Run `Create_Tables.sql`.
3. Update the paths in `Load_Data.sql` and import the cleaned CSVs. Check filename case and line endings on your system. Enable local infile in the client and server if required.
4. Run `Database_Relation.sql` after checking that key columns contain unique, non-null values.
5. Run `Business_Analysis.sql` and `Customers_Analysis.sql`.

### Power BI

Open the PBIX file in Power BI Desktop. Update the data source paths or MySQL connection in Power Query for your environment, then refresh.

## Metric definitions and limitations

- Product revenue sums `orders_items.price`. Freight and payment value are separate measures.
- The SQL average order value divides product revenue by distinct orders in the items table. The executive dashboard displays R$136.68, consistent with dividing product revenue by all 99,441 orders. The SQL definition gives R$137.75.
- Repeat rate here uses distinct `customer_unique_id` values with more than one order divided by distinct customers with orders. The dashboard shows 3.01%, consistent with using the total order count as denominator.
- RFM and cohort queries use delivered orders. Quintile scoring can split ties across groups, especially when purchase frequency is low.
- Multiple items, payments and reviews may exist per order. Aggregate each table to the required grain before combining them to avoid double counting.
- The data covers September 2016 to October 2018. Results are historical and do not establish causation.

## Dataset

The project uses the Olist Brazilian ecommerce dataset with customers, geolocation, orders, order items, payments, products, reviews, sellers and category translations. Review the dataset's distribution terms and remove sensitive free-text review content before publishing data publicly.
