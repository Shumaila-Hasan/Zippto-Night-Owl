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

```

## M1. Data quality

Raw `orders.csv` has **340,249 rows**. Every issue, the rows it affected and the fix:

| # | Issue | Rows affected | Fix | Count before → after |
|---|---|---|---|---|
| 1 | **UTC and IST timestamps mixed** (`legacy_pos` rows end in `Z`). This matters for a midnight window: an order at 23:00 UTC is 04:30 IST. | **102,224** | Added 5h 30m to UTC rows to get IST, then derived hour, night flag and launch flag from IST | Mixed → all IST |
| 2 | **City spellings** (Bombay, Bangalore, BLR, Gurgaon, Hyd, trailing spaces, mixed case) | 13 spellings | Trimmed, lower-cased and mapped to 4 names | **13 → 4** cities |
| 3 | **Duplicate order rows** (same `order_id`): 2,155 same-system pairs and 1,547 `app` + `legacy_pos` pairs. Copies agree on time, city, GMV, status and customer after the IST and city fixes. | **3,702** | Kept one row per `order_id` (the `app` copy) | 340,249 → **336,547** |
| 4 | **Test orders** (`C_TEST_QA`, GMV = 1) | 900 (917 before de-duplication) | Removed | 336,547 → **335,647** |
| 5 | **Refunds stored as negative rows** (`order_id` ends in `-R`) | 10,005 | Separated into a `refunds` table, linked to the original order, added as a positive `refund_amount` column (0 if none) | All 10,005 linked to a delivered order |
| 6 | **Cancelled orders** (not delivered) | 8,661 | Excluded from analysis | 325,642 → **316,981** |

**Row flow:** 340,249 raw → 336,547 after de-duplication → 335,647 after removing test orders → 325,642 after separating refund rows → **316,981 delivered orders**.

**Checks after cleaning:** 0 duplicate order IDs, 0 test orders, 0 night orders before launch (a good sign that the IST conversion is correct), 0 missing rider costs. Total refunded GMV: ₹33,74,553.

**Other tables:** `customers`, `stores`, `riders`, `experiment_assignment` and `cost_rider_by_hour` were checked for nulls, duplicates, key uniqueness and broken links. No issues found.

---
