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


## M2. Unit economics

**Definitions (from `cost_sheet.json`):**
- Net revenue = 22% × (GMV − discount) + delivery fee
- Contribution margin = net revenue − rider cost (by hour) − packaging (₹7) − night store cost
- Night store cost = ₹2,300 per night-enabled store per night × 16 stores × 56 nights = **₹20,60,800**. It is charged to night orders only, so store-nights with no orders are included.

### Margin build-up per order (since launch, 28 Sep to 22 Nov 2026)

| ₹ per order | Day | Night | Night − Day |
|---|---|---|---|
| Average order value (GMV) | 575.30 | 475.08 | -100.22 |
| Discount | 11.73 | 10.84 | -0.89 |
| **Net revenue** | 138.99 | 113.71 | -25.28 |
| Rider cost | 34.81 | 58.00 | +23.19 |
| Packaging | 7.00 | 7.00 | 0.00 |
| Night store cost | 0.00 | 70.23 | +70.23 |
| **Contribution margin** | **97.17** | **-21.52** | **-118.69** |
| Orders | 144,383 | 29,343 | |

### Margin per order by hour band

| Hour band | Orders | Margin per order (₹) | Margin-positive? |
|---|---|---|---|
| **Night 00-03** | 29,343 | **-21.52** | **No** |
| Morning 04-11 | 30,545 | 97.61 | Yes |
| Afternoon 12-16 | 39,435 | 98.88 | Yes |
| Evening 17-21 | 59,747 | 97.58 | Yes |
| Late 22-23 | 14,656 | 90.02 | Yes |

### Night margin by city, and break-even volume

| City | Night orders | Margin per night order (₹) | Orders per store per night | Break-even orders per store per night |
|---|---|---|---|---|
| Hyderabad | 5,061 | **-52.14** | 22.6 | 46.3 |
| Gurugram | 5,239 | -50.65 | 23.4 | 48.2 |
| Mumbai | 8,973 | -9.41 | 40.1 | 47.9 |
| Bengaluru | 10,070 | -1.77 | 45.0 | 46.6 |
| **All cities** | **29,343** | **-21.52** | **32.7** | **47.2** |

### Margin per order by hour band and city (₹)

| Hour band | Bengaluru | Gurugram | Hyderabad | Mumbai |
|---|---|---|---|---|
| **Night 00-03** | **-1.8** | **-50.7** | **-52.1** | **-9.4** |
| Morning 04-11 | 97.7 | 98.1 | 96.9 | 97.6 |
| Afternoon 12-16 | 99.5 | 99.3 | 98.1 | 98.4 |
| Evening 17-21 | 97.0 | 98.0 | 98.0 | 97.7 |
| Late 22-23 | 88.9 | 90.3 | 91.4 | 90.4 |

**Insights**
- Night orders are **not** margin-positive in any city. Every other hour band earns ₹90 to ₹99 per order.
- Night revenue per order is ₹25 lower, rider cost is ₹23 higher (₹58 against ₹35), and the fixed store cost adds ₹70.
- The cause is volume. Each store needs about **47 orders a night** (₹2,300 ÷ about ₹49 earned per order before store cost). Bengaluru is close at 45, while Gurugram and Hyderabad get about half.

---
