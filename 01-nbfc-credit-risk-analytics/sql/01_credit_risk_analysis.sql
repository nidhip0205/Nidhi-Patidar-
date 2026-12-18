-- ============================================================================
-- Project 1: NBFC Consumer Loan Portfolio & Credit Risk Analytics
-- Author: Nidhi Patidar
-- Database Dialect: PostgreSQL / Standard ANSI SQL
-- ============================================================================

-- 1. Portfolio Executive Summary KPIs
WITH portfolio_base AS (
    SELECT
        loan_id,
        borrower_id,
        origination_quarter,
        state,
        employment_type,
        loan_purpose,
        cibil_band,
        monthly_income_inr,
        loan_amount_inr,
        interest_rate_pct,
        tenure_months,
        dti_pct,
        max_dpd,
        loan_status,
        recovery_rate_pct,
        CASE WHEN max_dpd >= 31 THEN 1 ELSE 0 END AS is_par_30,
        CASE WHEN max_dpd >= 90 THEN 1 ELSE 0 END AS is_npa_90,
        CASE
            WHEN max_dpd >= 90 THEN loan_amount_inr * (1.0 - recovery_rate_pct)
            WHEN max_dpd >= 31 THEN loan_amount_inr * 0.25 * 0.40
            ELSE 0
        END AS estimated_loss_inr
    FROM nbfc_loan_portfolio
)
SELECT
    COUNT(*) AS total_loans,
    ROUND(SUM(loan_amount_inr) / 10000000.0, 2) AS total_disbursed_cr,
    SUM(is_par_30) AS par_30_count,
    ROUND(SUM(is_par_30) * 100.0 / COUNT(*), 2) AS par_30_loan_pct,
    ROUND(SUM(CASE WHEN is_par_30 = 1 THEN loan_amount_inr ELSE 0 END) / 10000000.0, 2) AS par_30_principal_cr,
    SUM(is_npa_90) AS npa_90_count,
    ROUND(SUM(is_npa_90) * 100.0 / COUNT(*), 2) AS npa_90_loan_pct,
    ROUND(SUM(CASE WHEN is_npa_90 = 1 THEN loan_amount_inr ELSE 0 END) / 10000000.0, 2) AS npa_principal_cr,
    ROUND(SUM(estimated_loss_inr) / 10000000.0, 2) AS estimated_credit_loss_cr
FROM portfolio_base;


-- 2. CIBIL Credit Band Risk Concentration & Share of NPA Principal
WITH band_agg AS (
    SELECT
        cibil_band,
        COUNT(*) AS loan_count,
        SUM(loan_amount_inr) AS band_exposure_inr,
        SUM(CASE WHEN loan_status = 'NPA (90+ DPD)' THEN 1 ELSE 0 END) AS npa_count,
        SUM(CASE WHEN loan_status = 'NPA (90+ DPD)' THEN loan_amount_inr ELSE 0 END) AS npa_principal_inr,
        ROUND(AVG(interest_rate_pct), 2) AS avg_interest_rate
    FROM nbfc_loan_portfolio
    GROUP BY cibil_band
)
SELECT
    cibil_band,
    loan_count,
    ROUND(band_exposure_inr * 100.0 / SUM(band_exposure_inr) OVER (), 1) AS exposure_share_pct,
    ROUND(npa_count * 100.0 / loan_count, 2) AS npa_rate_pct,
    ROUND(npa_principal_inr * 100.0 / SUM(npa_principal_inr) OVER (), 1) AS share_of_total_npa_pct,
    avg_interest_rate
FROM band_agg
ORDER BY npa_rate_pct DESC;


-- 3. Debt-to-Income (DTI) Stress Testing
SELECT
    CASE
        WHEN dti_pct <= 35 THEN '<=35% (Healthy)'
        WHEN dti_pct <= 50 THEN '36-50% (Moderate)'
        ELSE '>50% (Stressed)'
    END AS dti_tier,
    COUNT(*) AS total_loans,
    ROUND(AVG(loan_amount_inr), 0) AS avg_ticket_size_inr,
    SUM(CASE WHEN loan_status = 'NPA (90+ DPD)' THEN 1 ELSE 0 END) AS npa_loans,
    ROUND(SUM(CASE WHEN loan_status = 'NPA (90+ DPD)' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS npa_rate_pct
FROM nbfc_loan_portfolio
GROUP BY 1
ORDER BY npa_rate_pct ASC;


-- 4. Origination Quarter Vintage Performance & Cumulative Risk Ranking
WITH vintage AS (
    SELECT
        origination_quarter,
        COUNT(*) AS originated_loans,
        ROUND(SUM(loan_amount_inr) / 10000000.0, 2) AS disbursed_cr,
        ROUND(SUM(CASE WHEN max_dpd >= 31 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS par_30_pct,
        ROUND(SUM(CASE WHEN max_dpd >= 90 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS npa_90_pct
    FROM nbfc_loan_portfolio
    GROUP BY origination_quarter
)
SELECT
    origination_quarter,
    originated_loans,
    disbursed_cr,
    par_30_pct,
    npa_90_pct,
    ROUND(npa_90_pct - LAG(npa_90_pct) OVER (ORDER BY origination_quarter), 2) AS qoq_npa_bps_change,
    DENSE_RANK() OVER (ORDER BY npa_90_pct DESC) AS risk_rank
FROM vintage
ORDER BY origination_quarter;


-- 5. State x Employment Type High-Risk Pockets (Window Function Top-3 per Employment)
WITH state_emp AS (
    SELECT
        employment_type,
        state,
        COUNT(*) AS loans,
        ROUND(SUM(CASE WHEN max_dpd >= 90 THEN loan_amount_inr ELSE 0 END) * 100.0 / SUM(loan_amount_inr), 2) AS principal_npa_pct
    FROM nbfc_loan_portfolio
    GROUP BY employment_type, state
    HAVING COUNT(*) >= 100
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY employment_type ORDER BY principal_npa_pct DESC) AS rn
    FROM state_emp
)
SELECT employment_type, state, loans, principal_npa_pct
FROM ranked
WHERE rn <= 3;
