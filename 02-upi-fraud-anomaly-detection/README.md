# UPI & Digital Payment Fraud Anomaly Detection & Data Cleaning Pipeline

**Tools:** Python (Pandas, NumPy) | SQL (PostgreSQL Window Functions) | Forensic Analytics

---

## Business Problem
Digital payment platforms must intercept high-value fraudulent transfers in real time without overwhelming compliance analysts with false alerts. Using a **25,320-row raw UPI & card transaction log** containing real-world ingestion defects, this project builds a reproducible cleaning pipeline, IQR-based outlier profiling, and an interpretable multi-signal risk-scoring rule engine.

---

## Visual Previews

### 1. Data Quality Audit & Fraud EDA
![Data Audit & Anomaly EDA](images/01_fraud_eda_overview.png)

### 2. Multi-Signal Risk Rule Engine Performance
![Rule Engine Performance](images/02_rule_engine_performance.png)

---

## Data Cleaning & Audit Summary
- **Deduplication**: Identified and removed **320 duplicate `tx_id` records**, yielding **25,000 unique transactions**.
- **Format Standardization**: Parsed **365 mixed `DD-MM-YYYY` / `DD/MM/YYYY` timestamps** into unified ISO datetime, stripped currency prefixes/commas across **596 `"INR ..."` text amounts**, standardized **778 trailing/lowercase city names**, and flagged **715 missing `device_id` records**.

---

## Key Verified Findings
- **Fraud Exposure & IQR Profiling**: **635 fraudulent transactions (2.54% incidence)** accounted for **₹341.27 Lakh** (`INR 34.13M`) in high-risk volume. Fraud transactions carried a **17.0x higher median ticket** (`₹54,014` vs. `₹3,176` legitimate), with the IQR upper fence (`₹18,596`) capturing **92.3% of fraud cases**.
- **High-Precision Alerting**: A 3-rule risk matrix (1-hour velocity bursts `>=4 tx/hr` & `>=₹10,000`, new-device high-ticket transfers `>=₹15,000`, and `00:00–04:59` odd-hour bursts `>=₹12,000`) captured **93.5% of fraud cases (594/635)** and **92.8% of total fraud value (₹316.7 L)** at **88.5% precision**.
- **Minimal Operational Friction**: Flagged only **2.68% of overall transaction volume (671 alerts)** for step-up OTP/manual review, holding the **False Positive Rate at just 0.32% (77 alerts)**.

---

## Repository Structure
- `data/upi_transactions_raw.csv` — 25,320-row raw transaction log with realistic ingestion defects
- `python/01_data_cleaning_and_eda.py` — End-to-end Pandas/NumPy cleaning, IQR outlier analysis, EDA, and rule evaluation
- `python/requirements.txt` — Python dependencies (`pandas`, `numpy`)
- `sql/fraud_velocity_rules.sql` — PostgreSQL deduplication, timestamp/amount cleaning, and channel-level alert audit
- `images/` — EDA & Rule Engine evaluation charts (`01_fraud_eda_overview.png`, `02_rule_engine_performance.png`)

---

## Quickstart (Run Locally)
```bash
pip install -r python/requirements.txt
cd python
python 01_data_cleaning_and_eda.py
```
