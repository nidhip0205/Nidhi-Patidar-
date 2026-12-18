# NBFC Consumer Loan Portfolio & Credit Risk Analytics

**Tools:** SQL (CTEs, Window Functions) | Power BI (`.pbip` Star Schema, DAX) | Financial Risk Modeling

---

## Business Problem
Retail NBFCs face severe margin erosion when aggressive loan disbursement in subprime segments inflates Non-Performing Assets (NPAs). This project evaluates a **12,000-loan retail lending portfolio (₹539.03 Cr disbursed)** across 8 Indian states (`2024-Q1` to `2025-Q2`) to quantify **PAR 30+**, **Gross NPA (90+ DPD)**, **Estimated Credit Loss (ECL)**, and underwriting risk drivers.

---

## Dashboard Previews

### 1. Executive Risk Overview
![Executive Risk Overview](images/01_executive_overview.png)

### 2. Underwriting & Risk Concentration Deep-Dive
![Underwriting & Concentration](images/02_underwriting_concentration.png)

### 3. 31–89 DPD Early Collection Watchlist
![Collection Watchlist](images/03_collection_watchlist.png)

---

## Key Verified Findings
- **Portfolio Health Snapshot**: Out of **12,000 loans (₹539.03 Cr)** at a **15.19% weighted average yield**, **22.78% of principal (₹122.80 Cr / 22.73% of loans)** reached **PAR 30+**, while **12.64% of principal (₹68.15 Cr / 12.60% of loans)** slipped into **NPA (90+ DPD)**, creating an estimated credit loss of **₹52.38 Cr**.
- **Severe Subprime Risk Concentration**: Borrowers with **CIBIL `<680`** (`<600` High Risk + `600-679` Subprime) account for only **32.1% of total disbursed exposure (₹173.17 Cr)** yet generate **67.29% of total NPA principal** (`33.05%` + `34.24%`).
- **11.9x Default Multiple**: `<600` CIBIL loans default at **38.65%** compared to just **3.24%** in the `750+` Prime segment.
- **CIBIL × DTI Compounding Stress**: High-risk `<600` CIBIL borrowers with **Stressed DTI (`>50%`)** hit a **59.67% Gross NPA rate**, versus **2.28%** for `750+` Prime borrowers with Healthy DTI (`<=35%`).
- **Early Collection Bucket**: **1,215 accounts (10.13% of loans / ₹54.65 Cr)** currently sit in `31–89 DPD` before rolling into 90+ NPA where recovery drops below 40%.

---

## Business Recommendations
1. **Tighten Underwriting Cutoffs**: Cap DTI at `<=45%` for `<680` CIBIL applicants or mandate collateral/co-applicant guarantees, directly eliminating the `35.05%–59.67%` extreme-stress pockets.
2. **Early Collection Trigger at 31 DPD**: Prioritize outreach on the `31–89 DPD` watchlist (**₹54.65 Cr**) via automated reminders at 31 DPD and relationship-manager calls for `>=₹5L` or `>=60 DPD` accounts.
3. **Risk-Based Pricing Audit**: Reprice `600–679` unsecured loans upward by 150–200 bps or shift origination mix toward `680–749` Near-Prime salaried borrowers.

---

## Repository Structure
- `data/nbfc_loan_portfolio.csv` — 12,000-row loan-level portfolio dataset
- `data/nbfc_loan_portfolio.xlsx` — Excel copy of the portfolio dataset
- `sql/01_credit_risk_analysis.sql` — CTEs, window functions, vintage ranking, and DTI stress-testing queries
- `powerbi/nbfc_dashboard.pbip` — Power BI Project entry point (Star Schema with `fact_loans` + 4 dimension tables, 7 DAX measures, 3 report pages)
- `powerbi/nbfc_dashboard.Report/` — Report layout JSON definition
- `powerbi/nbfc_dashboard.SemanticModel/` — TMDL semantic model, relationships, and DAX definitions
- `powerbi/dax_measures.md` — Standalone Star Schema blueprint and DAX reference
- `images/` — Dashboard screenshots (`01_executive_overview.png`, `02_underwriting_concentration.png`, `03_collection_watchlist.png`)

---

## How to Open in Power BI Desktop
1. Open `powerbi/nbfc_dashboard.pbip` in **Power BI Desktop**.
2. Go to **Home → Transform data → Edit parameters** and set `CsvPath` to the local path of `data/nbfc_loan_portfolio.csv` on your machine.
3. Click **Close & Apply** to refresh all visuals and DAX measures.
