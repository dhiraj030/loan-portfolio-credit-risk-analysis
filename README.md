# Loan Portfolio & Credit Risk Analytics

An end-to-end data analytics project exploring applicant-level payment difficulties and credit exposure using Python, PostgreSQL, and Power BI.

## Project Overview

This project analyzes the **Home Credit Default Risk** dataset to understand which applicant segments are more associated with payment difficulties and how credit exposure is distributed across those segments.

The objective is to turn raw applicant data into meaningful business insights through data cleaning, exploratory analysis, SQL querying, and interactive Power BI dashboards.

**Dataset:** Home Credit Default Risk  
**Original records:** 307,511 applicants  
**Prepared dataset:** 307,511 rows × 23 columns  
**Unit of analysis:** One row per applicant

> Note: `TARGET = 1` represents payment difficulties as defined by the source dataset. It should not be interpreted as a confirmed NPA, EMI bounce, or regulatory loan default.

## Tools & Technologies

- **Python:** Pandas, NumPy, Matplotlib — data cleaning, feature engineering and exploratory data analysis.
- **PostgreSQL:** Data validation, aggregations, CTEs, subqueries, conditional aggregation and window functions.
- **Power BI:** DAX measures, interactive dashboards, slicers and credit exposure analysis.
- **Git & GitHub:** Version control and project documentation.

## Project Workflow

1. **Business Understanding** — Defined the analytical objectives, business questions and key performance indicators.
2. **Data Preparation (Python)** — Profiled the dataset, handled missing values, reviewed special codes and engineered analytical features.
3. **SQL Analysis (PostgreSQL)** — Analyzed applicant segments, payment difficulty rates, occupation-level patterns and credit exposure.
4. **Power BI Dashboard** — Developed interactive reports to explore portfolio performance and segment-level risk.
5. **Business Insights** — Interpreted findings and developed data-supported recommendations.

## Key Business Questions

- What is the overall payment difficulty rate?
- How does payment difficulty vary across age and income groups?
- Do cash loans and revolving loans show different difficulty rates?
- Which occupation groups have higher observed difficulty rates?
- How does credit exposure compare with payment difficulty across segments?
- Which segments deserve closer monitoring based on both difficulty rate and exposure?

## Key Findings

| Metric / Segment | Finding |
|---|---:|
| Total applicants | 307,511 |
| Payment difficulty cases | 24,825 |
| Overall difficulty rate | 8.07% |
| Total credit exposure | 184.21 billion |
| Difficulty-associated exposure | 13.85 billion |
| Difficulty exposure share | 7.52% |
| Cash loan difficulty rate | 8.35% |
| Revolving loan difficulty rate | 5.48% |
| Age 21–25 difficulty rate | 12.27% |
| Income group 1–2L difficulty rate | 8.55% |
| Male difficulty rate | 10.14% |
| Female difficulty rate | 7.00% |

### Occupation-Level Observations

- Drivers recorded an 11.33% payment difficulty rate.
- Laborers represented the largest difficulty-associated credit exposure among the occupation groups examined.
- The occupation field was not recorded for 31.35% of applicants, highlighting a data completeness concern.

These are descriptive associations from the dataset and do not establish causation.

## Power BI Dashboards

### 1. Portfolio Overview
![Portfolio Overview](screenshots/portfolio-overview.png)
Explores overall portfolio performance, applicant distribution, payment difficulty rates by contract type, occupation, age group and income group.

### 2. Credit Risk & Exposure Analysis
![Credit Risk and Exposure Analysis](screenshots/credit-risk-exposure-analysis.png)
Examines credit exposure and difficulty-associated exposure across income groups, age groups, gender and contract types.

## Repository Structure

```text
loan-portfolio-credit-risk-analysis/
│
├── data/
│   ├── RAW/
│   └── PROCESSED/          (excluded from GitHub)
│
├── python/
│   └── 01_data_understanding.ipynb
│
├── sql/
│   └── sql_fundamentals.sql
│
├── power bi/
│   └── Loan_Portfolio_Analysis.pbix
│
├── screenshots/
│   ├── portfolio-overview.png
│   └── credit-risk-exposure-analysis.png
│
├── .gitignore
└── README.md


The raw and prepared datasets are excluded from this public repository. The original dataset can be obtained from the Home Credit Default Risk competition on Kaggle. Refer to the dataset provider's terms before downloading or redistributing data.

## Business Recommendations

Based on the observed patterns:

1. Review affordability and income verification practices for segments with higher observed payment difficulty.
2. Monitor both payment difficulty rates and associated credit exposure when prioritizing segments.
3. Examine cash loan segments more closely, given their higher observed difficulty rate than revolving loans.
4. Improve occupation and employment data completeness to support more reliable risk analysis.
5. Incorporate repayment history, days past due, income trends and loan servicing data in future analysis.

These recommendations are exploratory. Additional borrower-level and repayment data would be required to validate them.

## Limitations

- The analysis uses application-level data rather than actual loan servicing and repayment histories.
- The dataset does not provide sufficient information to calculate actual days past due, NPA status, or EMI repayment behavior.
- The analysis is descriptive and does not establish causal relationships.
- No predictive machine learning model is included in this project.

## Future Scope

- Integrate repayment and delinquency history.
- Analyze days-past-due trends and repayment behavior.
- Incorporate borrower cash-flow and employment history.
- Explore predictive credit risk modelling with appropriate validation.

---

**Author:** Dhiraj Beherani  
**Project:** Loan Portfolio & Credit Risk Analytics
