# Zippto Night Owl: are late-night orders making or losing money?


Zippto, a 10-minute grocery app, launched midnight-to-4 AM delivery in 4 cities 8 weeks ago and waived the delivery fee for a random half of users. The CFO thinks nights burn cash. Growth says nights build a habit. This repo settles it with data.

## Headline answer

| | Finding |
|---|---|
| **Are night orders margin-positive?** | **No.** A night order loses **₹21.52**; a day order earns **₹97.17**. About **₹6.3 lakh** lost on 29,343 night orders in 8 weeks. |
| **Why?** | Volume per store. A night store costs ₹2,300 a night and needs about **47 orders** to break even; the average is **33**. |
| **Did free delivery help?** | **No.** Night orders per user rose **+14.9%**, but conversion did not change, margin per user fell **₹12.48 (-31%)**, and the lift faded from **+36.5% (week 1) to about 0% (week 8)**. |
| **Recommendation** | **End the free night-delivery offer, keep night service but do not expand it**, and review stores below about 47 orders a night, starting with Gurugram and Hyderabad. |

## Deliverables

| Requirement | Where |
|---|---|
| Live dashboard (Power BI) | **[ADD DASHBOARD LINK]** |
| Report | **[ADD REPORT LINK]** |
| M6 CFO memo (1 page) | `report/M6_CFO_memo.pdf` · **[ADD LINK]** |
| M7 AI judgment | `report/M7_AI_judgment.pdf` · **[ADD LINK]** |
| M1 + M4 notebook | `01_cleaning_and_experiment.ipynb` |
| M2 + M3 SQL | `sql/` |


## Repository structure

```
zippto-night-owl-analysis/
├── README.md
├── 01_cleaning_and_experiment.ipynb   # M1 data quality, M2 unit economics, M4 experiment, bonus
├── sql/
│   └── zippto_12_questions.sql        # M3: the 12 questions, one query each
├── dashboard/
│   ├── Zippto_dashboard.pbix
│   ├── Zippto_dashboard.pdf
│   └── screenshots/
├── report/
│   ├── M6_CFO_memo.pdf
│   └── M7_AI_judgment.pdf
├── requirements.txt
└── .gitignore
```
