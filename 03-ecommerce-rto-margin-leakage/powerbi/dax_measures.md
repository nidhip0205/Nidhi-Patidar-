# Power BI DAX Measures — E-Commerce RTO & Margin Leakage

Load `data/ecommerce_orders.csv` into Power BI Desktop, then create these measures:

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
