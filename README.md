# SUPPLY CHAIN ORDER LATE DELIVERY ANALYSIS

> An end-to-end data analytics project covering Data Cleaning, Exploratory Analysis, SQL Queries and Power BI Visualization on a Supply Chain dataset.


<img width="673" height="377" alt="ACA Project" src="https://github.com/user-attachments/assets/9949e931-d0d9-40e8-8109-ecbf3b06b095" />

## 📌 Project Overview
This project explores the operational and financial performance of an e-commerce supply chain using the DataCo Smart Supply Chain for Big Data Analysis dataset.

The business scenario is straightforward: an e-commerce company is experiencing customer dissatisfaction linked to late deliveries.
Management needs a clearer picture of where delays occur, which shipping methods and markets are most affected, and whether late fulfilment is associated with lower profitability.

I took the raw dataset through a structured analytics workflow: data inspection and cleaning, SQL-based business analysis, and then the development of an interactive Power BI dashboard.

The goal is not simply to report numbers, but to make the data useful for understanding fulfilment performance and supporting better operational decisions.


## 🎯 Project Objectives
- Measure the proportion of orders delivered late, on time, early, and cancelled.
- Identify shipping modes with the highest late-delivery rates and average delays.
- Compare delivery performance across markets and order regions.
- Identify the product categories generating the highest sales and profit.
- Highlight product categories with negative total profit.
- Examine monthly and yearly sales and order-volume trends.
- Compare the profitability of late orders with on-time orders.
- Present the key findings in an interactive Power BI dashboard.

## 🗂️ Dataset

**Dataset:** DataCo Smart Supply Chain for Big Data Analysis

**Raw file:** DataCoSupplyChainDataset.csv

**Dataset size:** Approximately 180,000 order-line records and 53 columns.

The dataset contains order and shipping dates, scheduled and actual shipping durations, delivery status, shipping mode, market, order region, product category, customer segment, sales, discounts and profit-related fields etc.

**Dataset source:** https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis


## 🧰 Tools & Technologies

**Microsoft Excel:** Initial data inspection, cleaning, date preparation and data-quality checks.

**SQL:** Querying the cleaned data, calculating KPI and answering the business questions.

**Microsoft Power BI:** Data modelling, measures, interactive visuals and dashboard development.


## Git & GitHub Version control, project documentation and sharing the work.

## 🔍 Project Workflow

**1. Data Understanding & Preparation --- Excel**
Before analysis, I will inspect the raw file, understand the available fields and prepare the data for reliable reporting.

Planned cleaning and preparation tasks:

- Remove columns that have no analytical value or contain masked/sensitive information:
  - *Customer Email*
  - *Customer Password*
  - *Product Description* (empty)
  - *Product Image*
  - *Order Zipcode* (mostly blank)
- Combine *Customer Fname* and *Customer Lname* into a *Customer Name* field where required for analysis.
- Convert *order date (DateOrders)* and *shipping date (DateOrders)* into proper date fields.
- Extract the order year and month for trend analysis.
- Create a calculated *Delay_Days* field:
  *Delay_Days = Days for shipping (real) - Days for shipment (scheduled)*
- Check for duplicate order-item rows and investigate negative sales values.
- Standardize text fields by trimming unnecessary spaces and applying consistent casing to category and region names.
- Record removed columns, data-quality issues and any filtering or limitations in the project log.
