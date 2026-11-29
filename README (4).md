# Telco Customer Churn: Analysis Summary

Excel segment analysis and a one-page stakeholder brief based on the IBM Telco Customer Churn sample dataset (7,043 customers).

This repository supports my full project: [telco-churn-project](https://github.com/infantpriya/telco-churn-project) (data preparation, XGBoost and LightGBM models, SHAP explainability and a Power BI dashboard).

## Files

| File | What it is |
|---|---|
| `Telco_Churn_Segment_Analysis.xlsx` | Formula-driven workbook: KPIs, churn tables by contract, payment method, internet service, tech support and online security, two charts, and an adjustable retention scenario. |
| `Telco_Churn_Stakeholder_Brief.pdf` | One-page brief for business stakeholders: headline finding, segment table, recommended actions and limitations. |

## Key findings

- 26.54% of customers churned (1,869 of 7,043).
- Month-to-month contracts account for 88.6% of churners (1,655 customers); churn is 42.71% on month-to-month vs 2.83% on two-year contracts.
- Electronic-check payers churn at 45.29%.
- Customers without tech support churn at 41.64% vs 15.17% with it.

## Recommendations

1. Offer incentives to move month-to-month customers to longer contracts.
2. Bundle tech support and online security.
3. Encourage electronic-check payers to switch to automatic payments.
4. Review pricing for high-bill, month-to-month customers.

## How to use the workbook

- The `Data` sheet holds the customer records; every number on the `Summary` sheet is a formula (COUNTIF, COUNTIFS, SUMIFS) on that data.
- To test a different scenario, change the yellow cell (assumed reduction in month-to-month churners). Currently 10%, which gives about 166 retained customers and lowers overall churn from 26.54% to 24.19%.

## Important notes

- The dataset is a public IBM sample, not real company data.
- The analysis is descriptive. It shows where churn concentrates; it does not prove the recommended actions will reduce churn.
- The retention scenario is an illustrative estimate, not a measured result.

## Tools

Excel, Python, Power BI (in the main project), GitHub.

## Author

Infant Mychiline Priya R | [LinkedIn](https://www.linkedin.com/in/infant-priya-53a13522) | [GitHub](https://github.com/infantpriya)
