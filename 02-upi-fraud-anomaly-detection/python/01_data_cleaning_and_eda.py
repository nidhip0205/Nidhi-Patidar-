"""
Project 2: UPI & Digital Payment Fraud Anomaly Detection & Data Cleaning Pipeline
Author: Nidhi Patidar
Stack: Python (Pandas, NumPy) | SQL
"""

import pandas as pd
import numpy as np

# 1. Load Raw Dataset
RAW_PATH = "../data/upi_transactions_raw.csv"
df_raw = pd.read_csv(RAW_PATH)
print(f"Raw shape: {df_raw.shape}")

# 2. Data Quality Audit & Cleaning Pipeline
df = df_raw.copy()

# 2a. Remove exact duplicate transactions
dup_count = df.duplicated(subset=["tx_id"]).sum()
df = df.drop_duplicates(subset=["tx_id"], keep="first").reset_index(drop=True)

# 2b. Clean text-prefixed amounts (e.g., "INR 14,520" -> 14520.0)
df["amount_inr"] = (
    df["amount_raw"]
    .astype(str)
    .str.replace("INR", "", regex=False)
    .str.replace(",", "", regex=False)
    .str.strip()
    .astype(float)
)

# 2c. Parse mixed timestamp formats (ISO yyyy-mm-dd, dd-mm-yyyy, & dd/mm/yyyy)
ts_iso = pd.to_datetime(df["tx_timestamp"], format="%Y-%m-%d %H:%M:%S", errors="coerce")
ts_dmy_dash = pd.to_datetime(df["tx_timestamp"], format="%d-%m-%Y %H:%M", errors="coerce")
ts_dmy_slash = pd.to_datetime(df["tx_timestamp"], format="%d/%m/%Y %H:%M", errors="coerce")
df["tx_dt"] = ts_iso.fillna(ts_dmy_dash).fillna(ts_dmy_slash)
df["tx_hour"] = df["tx_dt"].dt.hour

# 2d. Standardize city whitespace & casing; flag missing device_id
df["city"] = df["city"].astype(str).str.strip().str.title()
df["missing_device_flag"] = df["device_id"].isna().astype(int)
df["device_id"] = df["device_id"].fillna("UNKNOWN_DEVICE")

print(f"Duplicates removed: {dup_count} | Clean unique rows: {len(df)}")

# 3. Exploratory Data Analysis (EDA) & Feature Engineering
# 3a. User-level baseline median spend & spike ratio
user_median = df.groupby("user_id")["amount_inr"].transform("median")
df["amt_to_user_median"] = df["amount_inr"] / np.maximum(user_median, 1.0)

# 3b. IQR Outlier Detection
q1, q3 = df["amount_inr"].quantile([0.25, 0.75])
iqr = q3 - q1
iqr_upper = q3 + 1.5 * iqr
df["is_iqr_outlier"] = (df["amount_inr"] > iqr_upper).astype(int)

fraud_med = df.loc[df["is_fraud"] == 1, "amount_inr"].median()
legit_med = df.loc[df["is_fraud"] == 0, "amount_inr"].median()
print(f"IQR Upper Fence: {iqr_upper:,.2f} | Fraud Median: {fraud_med:,.2f} vs Legit Median: {legit_med:,.2f} ({fraud_med / legit_med:.1f}x)")

# 3c. Segment Fraud Rates by Odd-Hours, New Device, and Velocity
df["is_odd_hour"] = (df["tx_hour"] < 5).astype(int)
print("\nFraud Rate by Odd-Hour (00:00-04:59):")
print(df.groupby("is_odd_hour")["is_fraud"].agg(["count", "mean"]))

print("\nFraud Rate by New Device:")
print(df.groupby("is_new_device")["is_fraud"].agg(["count", "mean"]))

# 4. Multi-Signal Risk Scoring Matrix (Interpretable Compliance Rules)
df["rule_high_velocity"] = ((df["tx_count_1h"] >= 4) & (df["amount_inr"] >= 10000)).astype(int)
df["rule_new_device_high"] = ((df["is_new_device"] == 1) & (df["amount_inr"] >= 15000)).astype(int)
df["rule_odd_hour_burst"] = (
    (df["tx_hour"] < 5)
    & (df["amount_inr"] >= 12000)
    & ((df["tx_count_1h"] >= 3) | (df["is_new_device"] == 1))
).astype(int)

df["alert_flagged"] = (
    (df["rule_high_velocity"] == 1)
    | (df["rule_new_device_high"] == 1)
    | (df["rule_odd_hour_burst"] == 1)
).astype(int)

# 5. Business Evaluation Metrics
tp = ((df["alert_flagged"] == 1) & (df["is_fraud"] == 1)).sum()
fp = ((df["alert_flagged"] == 1) & (df["is_fraud"] == 0)).sum()
fn = ((df["alert_flagged"] == 0) & (df["is_fraud"] == 1)).sum()
tn = ((df["alert_flagged"] == 0) & (df["is_fraud"] == 0)).sum()

fraud_val = df.loc[df["is_fraud"] == 1, "amount_inr"].sum()
captured_val = df.loc[(df["is_fraud"] == 1) & (df["alert_flagged"] == 1), "amount_inr"].sum()

print("\n=== RISK RULE ENGINE EVALUATION ===")
print(f"Total Alerts: {tp + fp} ({(tp + fp) * 100 / len(df):.2f}% review queue)")
print(f"Recall (Fraud Count): {tp}/{tp + fn} ({tp * 100 / (tp + fn):.1f}%)")
print(f"Fraud Value Captured: {captured_val * 100 / fraud_val:.1f}%")
print(f"False Positive Rate: {fp * 100 / (fp + tn):.2f}%")
