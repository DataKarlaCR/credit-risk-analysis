# Credit Risk Analysis — Data Analyst Jr Portfolio

🇪🇸 [Leer en español](README.es.md)

Portfolio project for a career transition to Data Analyst. Analyzes the UCI Statlog German Credit Data dataset (1,000 clients, 20 variables) to identify the factors most associated with credit default risk, applying a **Bronze → Silver → Gold** data architecture and statistical significance testing on every finding.

**Author:** Karla Acuña Arias — [LinkedIn](https://linkedin.com/in/karlaacunaarias)
**Stack:** Python (pandas, numpy, scipy) · SQL (DuckDB) · Jupyter · Power BI (PBIP / TMDL)
**Dataset:** [UCI Statlog (German Credit Data)](https://archive.ics.uci.edu/dataset/144/statlog+german+credit+data) — 1,000 records, target variable `class` (1=Good / 2=Bad)

> Note: analysis notebooks are written in Spanish.

---

## Project architecture

| Layer | Notebook | What it does |
|---|---|---|
| **Bronze** | `notebooks/01_bronze_ingestion.ipynb` | Loads the raw dataset without modifying it. Audits dimensions, types, nulls and duplicates before any cleaning. |
| **Silver** | `notebooks/02_silver.ipynb` | Decodes the 13 UCI categorical codes (A11, A34, etc.) into readable values, creates derived variables (`risk`, `risk_binary`, `age_group`), validates that no nulls remain. |
| **Gold** | `notebooks/03_gold_analysis.ipynb` | Answers 5 business questions with pure SQL (DuckDB) on the clean dataset, each validated with a statistical significance test. |

```
data/
├── bronze/   → raw dataset + unmodified snapshot
├── silver/   → clean, decoded dataset (1000 × 23)
└── gold/     → 7 CSVs, one per business question — input for the Power BI dashboard
```

## The 5 business questions (Gold phase)

| # | Question | Main finding | Statistical test |
|---|---|---|---|
| **Q1** | Which credit purposes concentrate the highest default rate? | `education` has the highest rate (44.0%) | Chi-square, p=0.0001 |
| **Q2** | How do amount and duration vary by risk level? | Duration is the strongest predictor, with a monotonic but stepped, non-linear pattern (21.17% up to 12 months → 29.68% from 13 to 24 months → 44.35% above 24 months); 24 months is the actionable threshold where risk spikes. Amount shows a U-shaped pattern, also non-linear | t-test + Mann-Whitney U (robust to outliers) |
| **Q3** | Which age groups and job levels show higher risk? | Age is the only demographic axis with real predictive power (p=0.0002); job showed no significant association (p=0.5966) | Chi-square |
| **Q4** | What account profile characterizes the highest-risk client? | Low savings (`< 100 DM`) + negative checking account = 52.05% default (n=219) | Chi-square (univariate and combined) |
| **Q5** | What combination of factors describes the highest-risk client? | 26-35 years old, skilled employee, new car credit, savings < 100 DM → 50% default (n=28) | Exact binomial test against the portfolio baseline |

## Key findings

- 44.0% of credits with purpose "education" resulted in default (chi-square, p=0.0001). It's the category with the highest default rate in the dataset and warrants a stricter approval criterion than the rest of the purposes.
- The default rate increases monotonically with credit duration: 21.17% up to 12 months, 29.68% between 13 and 24 months, 44.35% above 24 months. 24 months works as the cutoff threshold for adjusting conditions or requiring additional collateral.
- Age is the only demographic variable with a statistically significant association with risk (p=0.0002); job level has none (p=0.5966). Segmentation models should weight age and drop job level as a predictive variable.
- The combination of savings below 100 DM and a negative checking account raises default to 52.05% (n=219). It's the account pattern with the strongest risk signal identified in the analysis and should trigger mandatory manual review.
- The compound highest-risk segment (26-35 years old, skilled employee, new car credit, savings <100 DM) shows 50% default (n=28). The sample size is small, so it's reported as an exploratory finding, not a statistically robust result.

## Business recommendations

- Credits with purpose "education" concentrate the highest default rate in the portfolio (44.0%). A stricter approval criterion is recommended (income verification, co-signer or additional backing) specific to this purpose, rather than the same threshold applied to the rest.
- Credits longer than 24 months, combined with the compound highest-risk profile (26-35 years old, skilled employee, new car, savings <100 DM), should require additional collateral or stricter approval conditions: these are the two factors with the strongest association with default found in the analysis.
- Age is the only demographic variable with significant predictive power (p=0.0002). The 18-25 group is the only one that is statistically distinct, with 42.1% default versus 29.6% (26-35), 23.7% (36-50) and 27.4% (51+). A more conservative approval criterion is recommended for the 18-25 segment, while the 36-50 group, with the lowest default rate in the portfolio, can access preferential conditions.
- The combination of savings below 100 DM and a negative checking account is the account-profile signal with the strongest association with default (52.05%, n=219). This combination is recommended to trigger an automatic alert in the scoring process for mandatory manual review before approval.

## Analysis limitations

- The dataset corresponds to a 1990s German credit context (UCI Statlog German Credit Data). The risk patterns identified reflect that market and that period, so they should not be extrapolated directly to the current Costa Rican credit market without validation against local data.
- The analysis is descriptive and based on statistical association (chi-square, t-test, Mann-Whitney, binomial test), not causal. A variable showing a significant association with default (purpose, duration, age, account profile) does not imply that changing it would reduce risk; it only indicates correlation within the historical dataset.
- The dataset does not include applicant income, detailed payment history, or an external credit score (bureau score). These are typically central variables in a real risk model, and their absence limits the analysis's ability to capture the client's true repayment capacity.
- The project is a descriptive segmentation based on statistical significance tests, not a trained and validated predictive model (no train/test split, no performance metrics such as AUC or precision/recall). It should not be used for automated approval or rejection decisions without a formal predictive model.

## Methodological discipline applied

- **Sample size verification** before interpreting any rate — combinations with insufficient n are discarded or flagged as indicative only (n<30 as the project standard; n<15 explicitly flagged as unreliable in Q5).
- **Significance testing** before turning any descriptive pattern into a business recommendation (chi-square, t-test, Mann-Whitney U, exact binomial test depending on variable type).
- **Explicit separation** between what each task asks for and the additional analysis that enriches it (e.g. monetary exposure in Q1, duration bands in Q2).

### Known limitations

- No multiple-comparisons correction (Bonferroni) was applied to the chi-square tests run on the same dataset in Q1/Q3/Q4 — with only 3 tests per block and p-values well below 0.05, this doesn't change any conclusion, but it would be warranted in a context with more variables.
- The main finding in Q5 (p=0.0208) is the result of searching for the maximum among 53 possible combinations; under a strict Bonferroni correction (0.05/53 ≈ 0.00094) it does not survive. It's presented as the most promising profile to investigate, backed by converging evidence from Q1 and Q4, not as a confirmed conclusion at 95% confidence without caveats.

## How to run the project

```bash
pip install -r requirements.txt
jupyter notebook
```

Run the notebooks in order: `01_bronze_ingestion.ipynb` → `02_silver.ipynb` → `03_gold_analysis.ipynb`.

## Dashboard

Three pages in Power BI.

![Executive Overview](images/dashboard_page1_executive_overview.png)

![Risk Factor Analysis](images/dashboard_page2_risk_factor_analysis.png)

![High Risk Client Profiles](images/dashboard_page3_high_risk_profiles.png)

## Possible next steps

- Validate these patterns against real Costa Rican credit data before using them for business decisions.
- Train a supervised predictive model (e.g. a logistic regression credit scorecard) with a train/test split and performance metrics such as AUC or KS, instead of relying only on significance tests.
- Add income, payment history, and external credit score (bureau) data to better capture the client's true repayment capacity.
