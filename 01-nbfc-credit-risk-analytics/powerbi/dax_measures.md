# Power BI Data Model & DAX Measures — NBFC Credit Risk Analytics

## 1. Star Schema Design
- **Fact Table**: `fact_loans` (`nbfc_loan_portfolio.csv`)
- **Dimension Tables**:
  - `dim_cibil_band` (sorted by risk order: Prime -> Near-Prime -> Subprime -> High Risk)
  - `dim_dti_tier` (`<=35% Healthy`, `36-50% Moderate`, `>50% Stressed`)
  - `dim_geography` (`state`, region mapping)
  - `dim_quarter` (`origination_quarter`, chronological sort index)

---

## 2. Production DAX Measures

```dax
// 1. Total Loan Exposure (Crores)
Total Disbursed (Cr) =
DIVIDE(SUM(fact_loans[loan_amount_inr]), 10000000, 0)

// 2. Portfolio at Risk (PAR 30+ Principal %)
PAR 30+ % =
VAR ParPrincipal =
    CALCULATE(
        SUM(fact_loans[loan_amount_inr]),
        fact_loans[max_dpd] >= 31
    )
RETURN
DIVIDE(ParPrincipal, SUM(fact_loans[loan_amount_inr]), 0)

// 3. Gross NPA Ratio (90+ DPD Principal %)
Gross NPA % =
VAR NpaPrincipal =
    CALCULATE(
        SUM(fact_loans[loan_amount_inr]),
        fact_loans[max_dpd] >= 90
    )
RETURN
DIVIDE(NpaPrincipal, SUM(fact_loans[loan_amount_inr]), 0)

// 4. Weighted Average Interest Rate (Yield)
Weighted Avg Yield % =
DIVIDE(
    SUMX(fact_loans, fact_loans[loan_amount_inr] * fact_loans[interest_rate_pct]),
    SUM(fact_loans[loan_amount_inr]),
    0
)

// 5. Estimated Credit Loss (PD x LGD x EAD approximation)
Estimated Credit Loss (Cr) =
VAR LossInr =
    SUMX(
        fact_loans,
        SWITCH(
            TRUE(),
            fact_loans[max_dpd] >= 90, fact_loans[loan_amount_inr] * (1 - fact_loans[recovery_rate_pct]),
            fact_loans[max_dpd] >= 31, fact_loans[loan_amount_inr] * 0.25 * 0.40,
            0
        )
    )
RETURN
DIVIDE(LossInr, 10000000, 0)

// 6. Share of Total NPA Principal (for Concentration Pareto)
Share of NPA Principal % =
VAR BandNpa =
    CALCULATE(SUM(fact_loans[loan_amount_inr]), fact_loans[max_dpd] >= 90)
VAR TotalNpa =
    CALCULATE(SUM(fact_loans[loan_amount_inr]), ALL(fact_loans), fact_loans[max_dpd] >= 90)
RETURN
DIVIDE(BandNpa, TotalNpa, 0)
```

## 3. Recommended Dashboard Pages
1. **Executive Risk Overview**: KPI cards (Disbursed Cr, PAR 30+ %, Gross NPA %, Credit Loss Cr, Weighted Yield %), Vintage Quarter Trend, State Risk Map.
2. **Underwriting & Concentration Deep-Dive**: CIBIL vs. Exposure/NPA Pareto, DTI Stress Matrix (`CIBIL Band x DTI Tier` heatmap), Employment Type & Loan Purpose breakdown.
3. **Collection Watchlist**: Drill-through table of 31-89 DPD accounts sorted by exposure for early collection intervention.
