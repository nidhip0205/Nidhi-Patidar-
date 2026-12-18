# Excel Workbook & Power BI DAX Guide — E-Commerce RTO & Margin Leakage

## Part A: Excel Analysis Workflow (`ecommerce_orders.csv`)
1. **Power Query Ingestion & Cleaning**:
   - Load `ecommerce_orders.csv` via *Data -> From Text/CSV -> Transform Data*.
   - Enforce types (`order_date` as Date, numeric fields as Currency/Decimal).
   - Add Conditional Column `Payment_Bucket`: `if [payment_mode] = "COD" then "COD" else "Prepaid"`.
2. **Calculated Columns (Unit Economics)**:
   - `Net_Realized_Revenue`: `=IF(M2="Delivered", H2-I2, 0)`
   - `Direct_RTO_Loss`: `=IF(M2="RTO", K2+L2, 0)`
   - `Net_Contribution_Margin`: `=IF(M2="Delivered", (H2-I2)-J2-K2, -(K2+L2))`
3. **Pivot Tables & XLOOKUP Modeling**:
   - **Pivot 1**: `city_tier` (Rows) x `Payment_Bucket` (Columns) showing `RTO %` and `Direct_RTO_Loss`.
   - **Pivot 2**: `category` showing `Net_Realized_Revenue`, `RTO %`, and `Margin %`.
   - **What-If Sensitivity Table**: Use `XLOOKUP` + Data Table to model savings if **15% of Tier 3 COD orders shift to Prepaid via a ₹30 UPI cashback incentive**.

---

## Part B: Power BI DAX Measures
```dax
Gross GMV (Cr) =
DIVIDE(SUM(ecommerce_orders[gross_amount_inr]), 10000000, 0)

Net Realized Revenue (Cr) =
DIVIDE(
    CALCULATE(
        SUMX(ecommerce_orders, ecommerce_orders[gross_amount_inr] - ecommerce_orders[discount_inr]),
        ecommerce_orders[order_status] = "Delivered"
    ),
    10000000,
    0
)

RTO Rate % =
DIVIDE(
    CALCULATE(COUNTROWS(ecommerce_orders), ecommerce_orders[order_status] = "RTO"),
    COUNTROWS(ecommerce_orders),
    0
)

RTO Logistics Loss (Lakhs) =
DIVIDE(
    CALCULATE(
        SUMX(ecommerce_orders, ecommerce_orders[shipping_cost_inr] + ecommerce_orders[rto_reverse_cost_inr]),
        ecommerce_orders[order_status] = "RTO"
    ),
    100000,
    0
)

Net Contribution Margin % =
VAR NetMargin =
    SUMX(
        ecommerce_orders,
        IF(
            ecommerce_orders[order_status] = "Delivered",
            ecommerce_orders[gross_amount_inr] - ecommerce_orders[discount_inr] - ecommerce_orders[cogs_inr] - ecommerce_orders[shipping_cost_inr],
            -(ecommerce_orders[shipping_cost_inr] + ecommerce_orders[rto_reverse_cost_inr])
        )
    )
VAR NetRev =
    CALCULATE(
        SUMX(ecommerce_orders, ecommerce_orders[gross_amount_inr] - ecommerce_orders[discount_inr]),
        ecommerce_orders[order_status] = "Delivered"
    )
RETURN
DIVIDE(NetMargin, NetRev, 0)
```
