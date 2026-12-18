# Indian E-Commerce COD Return-to-Origin (RTO) & Margin Leakage Analytics

**Tools:** SQL (CTEs, Cohort Retention) | Advanced Excel (Formula Model, Sensitivity Analysis) | Power BI (`.pbip`, DAX)

---

## Business Problem
In Indian D2C & e-commerce, Cash-on-Delivery (COD) drives order volume in Tier 2/3 cities but triggers high Return-to-Origin (RTO) failures that erode profitability through double-sided shipping costs. This project audits **18,000 orders (₹4.68 Cr Gross GMV)** across `Oct 2025 – Sep 2026` to quantify revenue realization, COD vs. Prepaid RTO leakage, and category unit economics.

---

## Dashboard Preview
![E-Commerce RTO & Margin Leakage Dashboard](images/rto_dashboard.png)

---

## Key Verified Findings
- **GMV-to-Net Revenue Gap**: Out of **₹4.68 Cr Gross GMV**, only **₹3.54 Cr became Net Realized Revenue** due to discounts and **16.28% overall RTO (2,931 failed orders)**, generating **₹1.26 Cr Net Contribution Margin (35.63%)**.
- **COD Drives 3.9x Higher Failure**: **COD orders (9,272)** suffered a **25.47% RTO rate** compared to **6.52% for Prepaid (UPI/Card)**, causing **₹4.88 Lakh** in direct forward + reverse logistics write-offs.
- **Tier 3 & Category Hotspots**: **Tier 3 COD orders hit 31.1% RTO** (vs. **21.0%** in Tier 1). **Fashion & Apparel** logged the highest RTO (**21.5%**), whereas **Consumer Electronics** generated **₹1.52 Cr Net Revenue** at the tightest margin (**23.8%**).

---

## Actionable Recommendations
1. **COD-to-Prepaid Nudge**: Offer a ₹25–₹30 instant UPI cashback on Tier 3 COD orders above ₹1,000 and enforce OTP confirmation for high-risk COD pin codes (modeled in the Excel sensitivity sheet).
2. **Minimum Order Thresholds**: Introduce a ₹499 free-shipping floor on Beauty & Apparel COD orders to protect contribution margin from ₹204 round-trip Tier 3 shipping costs.

---

## Repository Structure
- `data/ecommerce_orders.csv` — 18,000-order dataset across Tier 1/2/3 cities and 5 categories
- `sql/01_rto_and_unit_economics.sql` — Revenue bridge, COD vs. Prepaid leakage, and monthly cohort retention SQL
- `excel/Ecommerce_RTO_Unit_Economics.xlsx` — Live formula-driven Excel workbook (`Executive_Summary` + `Order_Data` + What-If Tier 3 COD-to-Prepaid Sensitivity Model)
- `excel/excel_and_dax_guide.md` — Power Query workflow, Excel formulas, and DAX reference
- `powerbi/rto_dashboard.pbip` — Power BI Project entry point (`rto_dashboard.Report` + `rto_dashboard.SemanticModel` with 8 DAX measures)
- `powerbi/dax_measures.md` — Standalone DAX measures reference
- `images/rto_dashboard.png` — Executive Power BI dashboard visual

---

## How to Open Power BI & Excel Models
- **Power BI**: Open `powerbi/rto_dashboard.pbip` in **Power BI Desktop**, go to **Home → Transform data → Edit parameters**, update `CsvPath` to your local `data/ecommerce_orders.csv` path, and click **Close & Apply**.
- **Excel**: Open `excel/Ecommerce_RTO_Unit_Economics.xlsx` — the `Executive_Summary` tab dynamically computes KPIs, City Tier × Payment Mode tables, Category Unit Economics, and the ₹30 UPI Cashback Sensitivity Model from `Order_Data`.
