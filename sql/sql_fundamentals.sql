CREATE TABLE loan_portfolio (
    sk_id_curr BIGINT PRIMARY KEY,
    target SMALLINT,
    name_contract_type VARCHAR(50),
    code_gender VARCHAR(10),
    flag_own_car VARCHAR(5),
    flag_own_realty VARCHAR(5),
    cnt_children INTEGER,
    amt_income_total NUMERIC(15,2),
    amt_credit NUMERIC(15,2),
    amt_annuity NUMERIC(15,2),
    name_income_type VARCHAR(100),
    name_education_type VARCHAR(100),
    name_family_status VARCHAR(100),
    name_housing_type VARCHAR(100),
    days_birth INTEGER,
    days_employed INTEGER,
    occupation_type VARCHAR(100),
    employment_days_unknown SMALLINT,
    age_years NUMERIC(5,1),
    employment_years NUMERIC(5,1),
    annuity_income_ratio NUMERIC(10,4),
    age_group VARCHAR(20),
    income_group VARCHAR(20)
);

ALTER TABLE loan_portfolio
ALTER COLUMN days_employed TYPE NUMERIC(10,1);

SELECT COUNT(*) AS total_records
FROM loan_portfolio;

-- %% 1. Inspect the dataset
SELECT *
FROM loan_portfolio
LIMIT 10;

-- %% 2. Inspect calculated age and employment columns

SELECT
    sk_id_curr,
    days_birth,
    age_years,
    days_employed,
    employment_years
FROM loan_portfolio
LIMIT 10;

-- %% 3. Select relevant applicant information

SELECT
    sk_id_curr,
    age_years,
    code_gender,
    name_income_type,
    amt_income_total,
    amt_credit,
    amt_annuity,
    target
FROM loan_portfolio
LIMIT 10;

-- %% 4. Filter applicants with payment difficulties

SELECT
    sk_id_curr,
    age_years,
    code_gender,
    amt_income_total,
    amt_credit,
    amt_annuity,
    target
FROM loan_portfolio
WHERE target = 1
LIMIT 20;

-- %% 5. Filter using multiple business conditions

SELECT
    sk_id_curr,
    age_years,
    amt_income_total,
    amt_credit,
    target
FROM loan_portfolio
WHERE target = 1
  AND age_years < 30
  AND amt_income_total > 200000
ORDER BY age_years ASC
LIMIT 20;

-- %% 6. Overall portfolio summary

SELECT
    COUNT(*) AS total_applicants,
    SUM(target) AS applicants_with_payment_difficulty,
    ROUND(AVG(target::NUMERIC) * 100, 2) AS payment_difficulty_rate_pct,
    ROUND(AVG(amt_income_total), 2) AS average_income,
    ROUND(AVG(amt_credit), 2) AS average_loan_amount
FROM loan_portfolio;

-- %% 7. Compare applicants by payment outcome

SELECT
    target,
    COUNT(*) AS applicant_count,
    ROUND(AVG(amt_income_total), 2) AS avg_income,
    ROUND(AVG(amt_credit), 2) AS avg_loan_amount,
    ROUND(AVG(age_years), 2) AS avg_age
FROM loan_portfolio
GROUP BY target
ORDER BY target;

-- %% 8. Payment difficulty by loan contract type

SELECT
    name_contract_type,
    COUNT(*) AS total_applicants,
    SUM(target) AS applicants_with_difficulty,
    ROUND(AVG(target::NUMERIC) * 100, 2) AS difficulty_rate_pct
FROM loan_portfolio
GROUP BY name_contract_type
ORDER BY difficulty_rate_pct DESC;

-- %% 8. Conditional aggregation: compare payment outcomes

SELECT
    COUNT(*) AS total_applicants,

    SUM(CASE WHEN target = 0 THEN 1 ELSE 0 END)
        AS no_difficulty_applicants,

    SUM(CASE WHEN target = 1 THEN 1 ELSE 0 END)
        AS difficulty_applicants,

    ROUND(AVG(CASE WHEN target = 0 THEN amt_credit END), 2)
        AS avg_credit_no_difficulty,

    ROUND(AVG(CASE WHEN target = 1 THEN amt_credit END), 2)
        AS avg_credit_with_difficulty,

    ROUND(AVG(CASE WHEN target = 0 THEN age_years END), 2)
        AS avg_age_no_difficulty,

    ROUND(AVG(CASE WHEN target = 1 THEN age_years END), 2)
        AS avg_age_with_difficulty

FROM loan_portfolio;

-- %% 9. Cross-segment analysis: loan type and gender

SELECT
    name_contract_type,
    code_gender,
    COUNT(*) AS applicant_count,
    SUM(target) AS difficulty_cases,
    ROUND(AVG(target::NUMERIC) * 100, 2) AS difficulty_rate_pct
FROM loan_portfolio
GROUP BY
    name_contract_type,
    code_gender
ORDER BY
    difficulty_rate_pct DESC;

	-- %% 10. Identify significant segments above portfolio difficulty rate

SELECT
    name_contract_type,
    code_gender,
    COUNT(*) AS applicant_count,
    ROUND(AVG(target::NUMERIC) * 100, 2) AS difficulty_rate_pct
FROM loan_portfolio
GROUP BY
    name_contract_type,
    code_gender
HAVING
    COUNT(*) >= 5000
    AND AVG(target::NUMERIC) > 0.0807
ORDER BY difficulty_rate_pct DESC;

-- %% 11. Credit-to-income segmentation using CASE WHEN

WITH applicant_ratios AS (
    SELECT
        sk_id_curr,
        target,
        amt_credit,
        amt_income_total,
        (amt_credit / NULLIF(amt_income_total, 0)) * 100
            AS credit_income_ratio
    FROM loan_portfolio
)

SELECT
    CASE
        WHEN credit_income_ratio < 100 THEN 'Below 100%'
        WHEN credit_income_ratio < 200 THEN '100% - 200%'
        WHEN credit_income_ratio < 300 THEN '200% - 300%'
        WHEN credit_income_ratio < 500 THEN '300% - 500%'
        ELSE '500%+'
    END AS credit_income_band,

    COUNT(*) AS applicant_count,
    SUM(target) AS difficulty_cases,
    ROUND(AVG(target::NUMERIC) * 100, 2) AS difficulty_rate_pct

FROM applicant_ratios

GROUP BY 1
ORDER BY difficulty_rate_pct DESC;


-- %% 12. Payment difficulty vs financial exposure

SELECT
    COUNT(*) AS total_applicants,

    SUM(target) AS difficulty_applicants,

    ROUND(AVG(target::NUMERIC) * 100, 2)
        AS difficulty_applicant_pct,

    SUM(amt_credit) AS total_portfolio_exposure,

    SUM(CASE
        WHEN target = 1 THEN amt_credit
        ELSE 0
    END) AS difficulty_exposure,

    ROUND(
        SUM(CASE WHEN target = 1 THEN amt_credit ELSE 0 END)
        * 100.0 / NULLIF(SUM(amt_credit), 0),
        2
    ) AS difficulty_exposure_pct,

    ROUND(
        AVG(CASE WHEN target = 1 THEN amt_credit END),
        2
    ) AS avg_credit_difficulty_applicants

FROM loan_portfolio;

-- %% 13. Data quality and derived-field validation

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE target NOT IN (0, 1) OR target IS NULL
    ) AS invalid_target_records,

    COUNT(*) FILTER (
        WHERE amt_income_total IS NULL
           OR amt_income_total <= 0
    ) AS invalid_income_records,

    COUNT(*) FILTER (
        WHERE amt_credit IS NULL
           OR amt_credit <= 0
    ) AS invalid_credit_records,

    COUNT(*) FILTER (
        WHERE age_years IS NULL
           OR age_years <= 0
           OR age_years > 100
    ) AS invalid_age_records,

    COUNT(*) FILTER (
        WHERE amt_annuity IS NULL
    ) AS missing_annuity_records,

    COUNT(*) FILTER (
        WHERE ABS(age_years - ABS(days_birth) / 365.25) > 0.1
    ) AS age_calculation_mismatches,

    COUNT(*) FILTER (
        WHERE amt_annuity IS NOT NULL
          AND amt_income_total > 0
          AND ABS(
              annuity_income_ratio -
              (amt_annuity / amt_income_total * 100)
          ) > 0.01
    ) AS annuity_ratio_mismatches

FROM loan_portfolio;

-- %% 14. Occupation segments above portfolio benchmark

SELECT
    occupation_type,
    COUNT(*) AS applicant_count,
    SUM(target) AS difficulty_cases,
    ROUND(AVG(target::NUMERIC) * 100, 2) AS difficulty_rate_pct

FROM loan_portfolio

GROUP BY occupation_type

HAVING COUNT(*) >= 1000
   AND AVG(target::NUMERIC) > (
       SELECT AVG(target::NUMERIC)
       FROM loan_portfolio
   )

ORDER BY difficulty_rate_pct DESC;

-- %% 15. Cumulative applicant and credit exposure by occupation risk

WITH occupation_summary AS (
    SELECT
        COALESCE(occupation_type, 'Not Recorded') AS occupation_type,
        COUNT(*) AS applicant_count,
        SUM(target) AS difficulty_cases,
        SUM(amt_credit) AS credit_exposure,
        AVG(target::NUMERIC) * 100 AS difficulty_rate_pct
    FROM loan_portfolio
    GROUP BY occupation_type
    HAVING COUNT(*) >= 1000
),

cumulative_analysis AS (
    SELECT
        occupation_type,
        applicant_count,
        difficulty_cases,
        credit_exposure,
        ROUND(difficulty_rate_pct, 2) AS difficulty_rate_pct,

        SUM(applicant_count) OVER (
            ORDER BY difficulty_rate_pct DESC, applicant_count DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_applicants,

        SUM(credit_exposure) OVER (
            ORDER BY difficulty_rate_pct DESC, applicant_count DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_exposure,

        SUM(applicant_count) OVER () AS eligible_applicants_total,

        SUM(credit_exposure) OVER () AS eligible_exposure_total

    FROM occupation_summary
)

SELECT
    occupation_type,
    applicant_count,
    difficulty_cases,
    difficulty_rate_pct,
    ROUND(credit_exposure, 2) AS credit_exposure,

    cumulative_applicants,

    ROUND(
        cumulative_applicants * 100.0 / eligible_applicants_total,
        2
    ) AS cumulative_applicant_pct,

    ROUND(cumulative_exposure, 2) AS cumulative_exposure,

    ROUND(
        cumulative_exposure * 100.0 / NULLIF(eligible_exposure_total, 0),
        2
    ) AS cumulative_exposure_pct

FROM cumulative_analysis

ORDER BY difficulty_rate_pct DESC, applicant_count DESC;
### Occupation-Based Risk Concentration

Occupation segments with payment-difficulty rates above the overall portfolio benchmark of 8.07% collectively represented 41.43% of eligible applicants and 39.30% of eligible credit exposure. Their combined payment-difficulty rate was approximately 10.53%.

Although Low-skill Laborers exhibited the highest segment rate at 17.15%, this group accounted for only 0.52% of eligible credit exposure. This demonstrates why portfolio risk analysis should consider both risk rates and segment materiality rather than prioritizing segments by rate alone.

*Analytical observation based on historical data; association does not imply causation.*

-- %% 16. Risk prioritization: rate, volume and exposure

WITH portfolio_benchmark AS (
    SELECT
        AVG(target::NUMERIC) * 100 AS portfolio_difficulty_rate,
        COUNT(*) AS portfolio_applicants,
        SUM(amt_credit) AS portfolio_exposure,
        SUM(target) AS portfolio_difficulty_cases
    FROM loan_portfolio
),

occupation_summary AS (
    SELECT
        COALESCE(occupation_type, 'Not Recorded') AS occupation_type,
        COUNT(*) AS applicant_count,
        SUM(target) AS difficulty_cases,
        SUM(amt_credit) AS credit_exposure,
        AVG(target::NUMERIC) * 100 AS difficulty_rate_pct
    FROM loan_portfolio
    GROUP BY occupation_type
    HAVING COUNT(*) >= 1000
)

SELECT
    o.occupation_type,
    o.applicant_count,
    o.difficulty_cases,

    ROUND(o.difficulty_rate_pct, 2)
        AS difficulty_rate_pct,

    ROUND(b.portfolio_difficulty_rate, 2)
        AS portfolio_benchmark_pct,

    ROUND(
        o.applicant_count * 100.0
        / b.portfolio_applicants, 2
    ) AS applicant_share_pct,

    ROUND(o.credit_exposure, 2)
        AS credit_exposure,

    ROUND(
        o.credit_exposure * 100.0
        / b.portfolio_exposure, 2
    ) AS exposure_share_pct,

    CASE
        WHEN o.difficulty_rate_pct > b.portfolio_difficulty_rate
         AND (
             o.applicant_count * 100.0 / b.portfolio_applicants >= 5
             OR o.credit_exposure * 100.0 / b.portfolio_exposure >= 5
         )
        THEN 'High Investigation Priority'

        WHEN o.difficulty_rate_pct > b.portfolio_difficulty_rate
        THEN 'Elevated Risk Rate'

        ELSE 'Below Portfolio Benchmark'
    END AS investigation_priority

FROM occupation_summary o

CROSS JOIN portfolio_benchmark b

ORDER BY
    CASE
        WHEN o.difficulty_rate_pct > b.portfolio_difficulty_rate
         AND (
             o.applicant_count * 100.0 / b.portfolio_applicants >= 5
             OR o.credit_exposure * 100.0 / b.portfolio_exposure >= 5
         )
        THEN 1
        WHEN o.difficulty_rate_pct > b.portfolio_difficulty_rate
        THEN 2
        ELSE 3
    END,
    o.difficulty_rate_pct DESC;

	/* ============================================================
   PROJECT FINDINGS & BUSINESS INSIGHTS
   Loan Portfolio & Credit Risk Analytics
   ============================================================

   1. PORTFOLIO OVERVIEW
   - Total applicants: 307,511
   - Payment difficulty cases: 24,825
   - Overall difficulty rate: 8.07%
   - Total credit exposure: 184.21 billion
   - Difficulty-associated exposure: 13.85 billion
   - Difficulty exposure share: 7.52%
   - Average credit (difficulty group): 557,778.53
   - Average credit (no-difficulty group): 602,648.28

   2. OCCUPATION RISK ANALYSIS
   - Low-skill Laborers: 17.15% difficulty rate (2,093 applicants)
   - Drivers: 11.33% (18,603 applicants)
   - Waiters/Barmen: 11.28% (1,348 applicants)
   - Security Staff: 10.74% (6,721 applicants)
   - Laborers: 10.58% (55,186 applicants)
   - Cooking Staff: 10.44% (5,946 applicants)
   - Sales Staff: 9.63% (32,102 applicants)
   - Cleaning Staff: 9.61% (4,653 applicants)

   3. RISK RATE VS FINANCIAL MATERIALITY
   - Low-skill Laborers had the highest difficulty rate (17.15%),
     but accounted for only 0.52% of total credit exposure.
   - Laborers accounted for 17.09% of total credit exposure,
     with a difficulty rate of 10.58%.
   - Drivers accounted for 6.18% of exposure at 11.33% difficulty.
   - Sales Staff accounted for 9.82% of exposure at 9.63% difficulty.

   4. HIGH INVESTIGATION PRIORITY SEGMENTS
   Based on exploratory criteria:
   difficulty rate above portfolio benchmark (8.07%) AND
   applicant share or exposure share of at least 5%.

   - Laborers: 10.58% difficulty | 17.95% applicants | 17.09% exposure
   - Drivers: 11.33% difficulty | 6.05% applicants | 6.18% exposure
   - Sales Staff: 9.63% difficulty | 10.44% applicants | 9.82% exposure

   5. OCCUPATION DATA COMPLETENESS
   - Occupation not recorded: 96,391 applicants (31.35%)
   - Difficulty rate in Not Recorded segment: 6.51%
   - Share of total credit exposure: 30.05%
   - Missing occupation data represents a significant analytical gap.

   6. DATA QUALITY VALIDATION
   - Total records validated: 307,511
   - Invalid TARGET values: 0
   - Invalid income records: 0
   - Invalid credit records: 0
   - Invalid age records: 0
   - Missing annuity values: 12
   - Age calculation mismatches: 0
   - Annuity ratio mismatches: 0

   7. ANALYTICAL CONCLUSION
   - Risk rate alone does not represent portfolio materiality.
   - Large segments with moderately elevated risk may have greater
     financial importance than small segments with extreme rates.
   - Occupation-based patterns are historical associations,
     not evidence of causation or standalone lending rules.
   - Findings are exploratory and should be validated further.

   ============================================================
*/