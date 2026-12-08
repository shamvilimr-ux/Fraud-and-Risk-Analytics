# Fraud & Risk Analytics Dashboard

## Project Overview

I built this project using MySQL and Power BI to analyse fraudulent transactions, financial losses, recovery rates and investigation team performance.

The dataset contains 25,000 synthetic transactions covering January to December 2025.

## Tools Used

- MySQL
- Power BI
- Power Query
- DAX

## Dataset

The database consists of four related tables:

| Table | Records |
|---|---:|
| Customers | 1,000 |
| Transactions | 25,000 |
| Fraud Alerts | 1,250 |
| Investigations | 1,000 |

## Dashboard 1 - Fraud Overview

![Fraud Overview](Fraud_Overview.png)

This page provides an overview of fraud amounts, recovery rates, monthly trends, transaction types, city-wise fraud distribution and investigation status.

## Dashboard 2 - Investigation & Fraud Analysis

![Investigation Analysis](Investigation_Analysis.png)

This page focuses on investigation turnaround time, pending investigations, uninvestigated alerts, team performance and cumulative fraud loss.

## DAX Measures

Used DAX to create KPI measures and dynamic calculations in Power BI.

| DAX Function | Purpose |
|---|---|
| COUNTROWS() | Transaction, alert and investigation counts |
| CALCULATE() | Filtered fraud and investigation calculations |
| SUM() | Fraud and recovered amounts |
| DIVIDE() | Recovery rate and investigation coverage |
| Measure references | Net fraud loss and related KPIs |

The Fraud Overview measures respond to date, city and risk category filters, subject to the data model relationships.

[View DAX Measures](DAX_Measures.txt)


## SQL Analysis

Created six SQL views to answer the following business questions:

| Business Question | SQL Functions Used |
|---|---|
| How has fraud changed month over month? | CTE, LAG |
| What are the top 3 fraud cases in each city? | DENSE_RANK, PARTITION BY |
| What is the average investigation turnaround time by team? | TIMESTAMPDIFF, AVG |
| Which fraud alerts have not been investigated? | NOT EXISTS |
| Which team has the highest recovery rate? | CASE WHEN, GROUP BY |
| How much fraud loss has accumulated over time? | SUM() OVER() |

The SQL views were imported into Power BI for reporting.

[View SQL Script](Fraud_Risk_Analytics.sql)

## Data Cleaning and Validation

During the MySQL import, only 665 out of 1,000 investigation records were imported due to blank values in the closed_at column.

I resolved this using a staging table and temporary date values, which were later converted back to NULL.

I also cross-checked SQL results against Power BI measures and tested the dashboard filters before completing the report.

## Key Findings

- 236 confirmed fraud cases were identified.
- Total confirmed fraud amount was ₹6,14,460.45.
- The overall recovery rate was 55.32%, leaving a net loss of ₹2,74,533.59.
- December recorded a 123.94% increase in fraud amount compared to November.
- Out of 250 uninvestigated alerts, 70 were classified as high risk.
- Transaction Monitoring had the highest recovery rate at 57.27%.
- Account Security had the longest average investigation turnaround time at 252.01 hours.

Based on these findings, high-risk uninvestigated alerts should be prioritized, and investigation delays and recovery performance should be reviewed.

## Project Files

- [Power BI Dashboard](Fraud_and_Risk_Analytics.pbix)
- [SQL Queries and Views](Fraud_Risk_Analytics.sql)
- [DAX Measures](DAX_Measures.txt)
- [Customers](customers.csv)
- [Transactions](transactions.csv)
- [Fraud Alerts](fraud_alerts.csv)
- [Investigations](investigations.csv)


Download the PBIX file to explore the report in Power BI Desktop. Refreshing the data requires a configured MySQL connection.

The Fraud Overview page supports interactive filtering, while the second page presents overall results from SQL views.

Note: This is a personal portfolio project developed using synthetic data, not actual customer or company records.

## Author

Mohammed Shamvil

[LinkedIn](https://www.linkedin.com/in/shamvil-mohammed-2b07011a1)
