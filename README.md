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

## M3. The 12 questions

Queries are in [`sql/zippto_12_questions.sql`](sql/zippto_12_questions.sql) (PostgreSQL). Answers use cleaned, delivered orders. "Since launch" means orders on or after 28 Sep 2026 00:00 IST.

### Answer table

| # | Question | Answer |
|---|---|---|
| 1 | Delivered orders after cleaning (all 16 weeks) | **316,981** |
| 2 | Net GMV by city since launch, ranked | 1. Bengaluru **₹3,21,23,772** · 2. Mumbai **₹2,91,64,027** · 3. Gurugram **₹1,70,17,373** · 4. Hyderabad **₹1,68,15,853** |
| 3 | Night share of orders since launch | **16.89%** (29,343 of 173,726) |
| 4 | Average order value (GMV) | Night **₹475.08** · Day **₹575.30** |
| 5 | On-time % (delivered within the promised minutes) | Night **80.31%** · Day **66.58%** (see note) |
| 6 | Contribution margin per order | Night **-₹21.52** · Day **+₹97.17** |
| 7 | City with the most negative margin per night order | **Hyderabad (-₹52.14)** |
| 8 | Night repeat rate (customers with a night order who placed 2+ night orders) | **85.72%** (7,687 of 8,968) |
| 9 | Refund rate (refunded GMV as % of GMV) | Night **2.72%** · Day **1.81%** |
| 10 | Duplicate order rows removed | **3,702** |
| 11 | Raw rows with UTC timestamps | **102,224** |
| 12 | Night orders per assigned user: free delivery vs control | **0.7467** vs **0.6501**, lift **+14.85%** |

### Query outputs

**Q2. Net GMV by city since launch** (net GMV = GMV − refunds, total ₹9,51,21,024)

| Rank | City | Net GMV (₹) |
|---|---|---|
| 1 | Bengaluru | 3,21,23,772 |
| 2 | Mumbai | 2,91,64,027 |
| 3 | Gurugram | 1,70,17,373 |
| 4 | Hyderabad | 1,68,15,853 |

**Q4 and Q5. AOV and on-time %**

| Order type | Orders | Avg order value (₹) | On-time orders | On-time % |
|---|---|---|---|---|
| Night | 29,343 | 475.08 | 23,566 | 80.31 |
| Day | 144,383 | 575.30 | 96,136 | 66.58 |

**Q6. Contribution margin per order** (night store cost is the fixed ₹20,60,800)

| Order type | Orders | Net revenue (₹) | Rider cost (₹) | Packaging (₹) | Store cost (₹) | Margin per order (₹) |
|---|---|---|---|---|---|---|
| Night | 29,343 | 33,36,582 | 17,01,894 | 2,05,401 | 20,60,800 | **-21.52** |
| Day | 144,383 | 2,00,67,265 | 50,26,270 | 10,10,681 | 0 | **97.17** |

**Q7. Margin per night order by city**

| City | Night stores | Night orders | Margin before store cost (₹) | Store cost (₹) | Margin per night order (₹) |
|---|---|---|---|---|---|
| **Hyderabad** | 4 | 5,061 | 2,51,304 | 5,15,200 | **-52.14** |
| Gurugram | 4 | 5,239 | 2,49,820 | 5,15,200 | -50.65 |
| Mumbai | 4 | 8,973 | 4,30,778 | 5,15,200 | -9.41 |
| Bengaluru | 4 | 10,070 | 4,97,384 | 5,15,200 | -1.77 |

**Q8. Night repeat rate**

| Night customers | Repeat customers (2+ night orders) | Night repeat rate |
|---|---|---|
| 8,968 | 7,687 | **85.72%** |

**Q9. Refund rate**

| Order type | Orders | Refunded orders | GMV (₹) | Refunded GMV (₹) | Refund rate |
|---|---|---|---|---|---|
| Night | 29,343 | 1,357 | 1,39,40,154 | 3,78,998 | **2.72%** |
| Day | 144,383 | 4,320 | 8,30,63,651 | 15,03,783 | **1.81%** |

**Q10 and Q11. Duplicates and UTC rows**

| Raw rows | Unique order IDs | Duplicate rows removed | Raw rows in UTC |
|---|---|---|---|
| 340,249 | 336,547 | **3,702** | **102,224** |

**Q12. Night orders per assigned user**

| Group | Assigned users | Night orders | Night orders per user |
|---|---|---|---|
| Free delivery | 21,098 | 15,754 | **0.7467** |
| Control | 20,902 | 13,589 | **0.6501** |
| **Lift** | | | **+14.85%** |

**Note on Q5:** night orders promise **15 minutes** and day orders promise **10**. Night is on time against a looser promise, and night deliveries are actually slower (12.5 vs 9.1 minutes on average; 28% arrive within 10 minutes against 67% for day). On-time % is therefore not evidence that night service is better.

**Note on Q8:** "2 or more" counts **night** orders. If it counted any orders, the rate would be 97.97%, which says little.

**Note on Q12:** the denominator is all assigned users, including people who never ordered at night.

---


## M4. Experiment readout: free delivery vs control

The free group had the ₹25 night delivery fee waived (night fee ₹0 against ₹25 for control). All outcomes are per assigned user, over 8 weeks since launch, with 95% confidence intervals from a bootstrap that resamples users (orders from the same user are not independent).

### Randomisation check

| Check | Result |
|---|---|
| Group sizes (free vs control) | 21,098 vs 20,902, sample-ratio p = **0.339** (balanced) |
| City mix | p = **0.492** (balanced) |
| Orders per user before launch | 3.41 vs 3.41, standardised difference -0.002 (balanced) |
| Tenure | 253.6 vs 256.6 days, p = 0.009, standardised difference -0.026. A small imbalance, well below the 0.1 level of concern. Adjusting for it moves the effect from 0.0966 to 0.0968, so it does not change the result. |

### Effect of free delivery

| Metric | Free | Control | Difference (95% CI) | Significant? |
|---|---|---|---|---|
| **Night orders per assigned user** (frequency) | 0.747 | 0.650 | +0.097 (+14.9%, CI +10.1% to +19.9%) | **Yes** (p < 0.001) |
| **Conversion** (1+ night order) | 21.5% | 21.2% | +0.35 pts (CI -0.40 to +1.12) | No (p = 0.38) |
| Orders per converting user | 3.47 | 3.07 | +13% | Descriptive |
| **Night AOV** | ₹475.54 | ₹474.54 | +₹0.99 (CI -₹4.17 to +₹6.30) | No |
| Net revenue per night order | ₹102.26 | ₹126.99 | -₹24.73 | Yes |
| **Margin per night order** (before store cost) | ₹37.26 | ₹61.99 | -₹24.73 (-39.9%) | Yes |
| **Margin per assigned user** (before store cost) | ₹27.82 | ₹40.30 | **-₹12.48** (-31.0%, CI -34.2% to -27.6%) | **Yes** (p < 0.001) |
| Day orders per assigned user (side effect) | 3.454 | 3.421 | +0.033 (CI -0.027 to +0.089) | No |

Margin is compared before the fixed store cost, which does not depend on the group. The ₹24.73 revenue gap per night order is almost exactly the ₹25 fee the free group no longer pays.

### Novelty effect: lift by week

| Week | Free (orders per user) | Control | Lift | 95% CI |
|---|---|---|---|---|
| 1 | 0.1084 | 0.0794 | **+36.5%** | 26.6 to 47.1 |
| 2 | 0.1003 | 0.0789 | +27.1% | 18.6 to 37.4 |
| 3 | 0.0954 | 0.0851 | +12.1% | 4.0 to 20.5 |
| 4 | 0.0904 | 0.0790 | +14.4% | 6.1 to 23.1 |
| 5 | 0.0883 | 0.0801 | +10.2% | 2.5 to 18.4 |
| 6 | 0.0917 | 0.0815 | +12.5% | 5.0 to 20.6 |
| 7 | 0.0880 | 0.0819 | +7.4% | -0.2 to 15.6 |
| 8 | 0.0842 | 0.0843 | **-0.1%** | -7.2 to 7.5 |

Lift in weeks 1-2 averages +31.9% and in weeks 7-8 +3.7%. The change of about -28 points has a 95% CI of -36.7 to -20.8. A user-week regression with standard errors clustered by user gives a significant downward trend in the effect (-0.0034 orders per user per week, p < 0.001).

![Free-delivery lift by week](m4_novelty_chart.png)

### What free delivery costs

| Measure | Value |
|---|---|
| Margin before store cost per assigned user | ₹27.82 (free) vs ₹40.30 (control) |
| Effect across the 21,098 free users over 8 weeks | about **-₹2.63 lakh** |
| Margin per night order | ₹37.26 (free) vs ₹61.99 (control) |
| Order lift needed to break even | about **+66%** (best week observed: +36.5%) |

### Conclusions

- **The test is valid:** the groups were balanced before launch.
- **Free delivery raises frequency, not reach.** The extra orders come from users who already order at night, and the share of users who try night does not move.
- **It loses money.** Margin per user falls 31%. Break-even would need about 66% more orders; the best week saw +36.5% and week 8 saw zero.
- **The lift is a novelty effect** that has vanished by week 8, so the headline +14.9% overstates the steady state.

**Could this result be wrong?** Eight weeks is short, so long-run habit is not ruled out. Seven metrics were tested, so a borderline result deserves caution (frequency and margin are far from borderline). The test covers the fee waiver only, not night delivery itself.

---

## M5. Dashboard (Power BI)

**Live link:** **[ADD DASHBOARD LINK]** · PDF export: ![`dashboard/Zippto_dashboard.pdf`]([dashboard/Zippto_dashboard.pdf](https://github.com/Shumaila-Hasan/Zippto-Night-Owl/blob/main/Zippto_dashboard_M5.pdf)) 
· Power BI file: 
  Get Interactive Report :
  https://app.powerbi.com/view?r=eyJrIjoiZmIzY2EwNWMtNWM4OC00NzQ4LWFkY2EtMWVmZDNkYzBkNjFmIiwidCI6ImM2ZTU0OWIzLTVmNDUtNDAzMi1hYWU5LWQ0MjQ0ZGM1YjJjNCJ9

### Pages

| Page | Question it answers | What it shows |
|---|---|---|
| **1. Overview: Night vs Day** | Are night orders making money? | Orders, net GMV, AOV, margin per order, on-time %, refund rate, share of orders and repeat rate; margin per order by hour band; margin by city and hour band; night orders per week |
| **2. Night Unit Economics** | Why do night orders lose money? | Night margin waterfall (₹113.71 revenue to -₹21.52 margin); night margin by city; orders per store per night against break-even |
| **3. Free Delivery Experiment** | Did free delivery pay off? | Night orders per user (free vs control) and lift; night margin per user; weekly lift showing the novelty effect |
| **4. Drill-through: unit economics by city and store** | Which stores and hours drive the result? | Orders, margin per order, on-time % and repeat rate by city, store and hour band |

### Filters and drill-down

- **Filters:** city, day/night, hour band, week and experiment group, on every page except the experiment page.
- **Drill-down:** hour band to hour of day; date to week.
- **Drill-through:** right-click a city on Page 1 or 2 and choose **Drill through** to open the store-level page.
- **Experiment page:** its data is per user, so the hour band and week filters do not apply to it.

### Screenshots

![Overview](dashboard/screenshots/page1_overview.png)
![Night unit economics](dashboard/screenshots/page2_unit_economics.png)
![Free delivery experiment](dashboard/screenshots/page3_experiment.png)

### Key figures shown (since launch)

| Metric | Value |
|---|---|
| Orders | 173,726 |
| Net GMV | ₹9.51 crore (95.12M) |
| AOV (all orders) | ₹558.37 |
| Margin per order: night / day | **-₹21.52 / ₹97.17** |
| Share of orders that are night | 16.9% |
| On-time %: night / day | 80.3% / 66.6% (against a 15-minute and a 10-minute promise) |
| Refund rate: night / day | 2.72% / 1.81% |
| Night repeat rate | 85.7% |

### Key measures

| Measure | Definition |
|---|---|
| `Orders` | Count of delivered orders |
| `Net GMV` | GMV minus refunded GMV |
| `AOV` | GMV ÷ orders |
| `Margin per Order` | Contribution margin ÷ orders (net revenue − rider − packaging − night store cost) |
| `On-time %` | Orders delivered within their own promised minutes ÷ orders |
| `Refund Rate %` | Refunded GMV ÷ GMV |
| `Night Orders per Store-Night` | Night orders ÷ (night stores × 56 nights) |
| `Break-even Orders per Store-Night` | ₹2,300 ÷ margin per night order before store cost |
| `Night Orders Lift %` | (free − control) ÷ control, in night orders per assigned user |

### Insights from the dashboard

- **Overview:** only the night band (00-03) is negative. All other hour bands earn ₹90 to ₹99 per order, and night is 16.9% of orders with a ₹100 smaller basket (₹475 vs ₹575).
- **Unit economics:** night revenue is ₹25 lower per order, rider cost is ₹23 higher and the fixed store cost adds ₹70, which gives -₹21.52. Night stores average about 33 orders a night against about 47 needed.
- **Cities:** Hyderabad (-₹52.14) and Gurugram (-₹50.65) get about half the volume they need. Bengaluru (-₹1.77) is close to break-even.
- **Experiment:** free delivery lifted night orders per user by 14.9% but cut margin per user from ₹40.30 to ₹27.82, and the lift fell from 36.6% to about 0% by week 8.

---

## M6. CFO memo

A one-page memo with the decision, three pieces of evidence and the risks: [`report/M6_CFO_memo.pdf`](report/M6_CFO_memo.pdf)

**Decision:** end the free night-delivery offer now, keep night service running, and do not expand it until a night store can reach about 47 orders a night. Review Gurugram and Hyderabad first.

## M7. AI judgment

Where AI helped, how I checked it, and where it was wrong: [`report/M7_AI_judgment.pdf`](report/M7_AI_judgment.pdf)

**Summary:** AI was used for planning, code drafts and explanations. Every result was re-counted from raw data and matched across pandas, SQL and Power BI. The clearest AI error was reading night on-time % as better service, when night orders actually promise 15 minutes against 10 for day, and night deliveries are slower.

---

## Bonus

### Do night users order more during the day too? No.

| Customers | Users | Orders before launch | Day orders since launch |
|---|---|---|---|
| Never ordered at night | 33,032 | 3.40 | 3.44 |
| Ordered at night | 8,968 | 3.45 | 3.44 |

Night customers place the same number of day orders as everyone else. The experiment agrees: free delivery changed day orders per user by +0.033 (CI -0.027 to +0.089, not significant). This compares two groups of people, so it shows that night ordering does not cannibalise day ordering but cannot prove cause on its own.

### 4-week night demand forecast

A trend plus day-of-week model, tested by holding out the last 2 weeks (average error 4.4%, against 4.8% for a flat average).

| Week ending | Forecast night orders |
|---|---|
| 29 Nov | 3,436 |
| 6 Dec | 3,384 |
| 13 Dec | 3,332 |
| 20 Dec | 3,281 |

Eight weeks is a short history, and part of the decline reflects the free-delivery novelty fading, so the forecast should not be extended much further.

---

## Assumptions and limitations

- **Refunds** are linked to the original order (by `order_id`), so a refund is counted in the order's day or night and its date. Margin follows the cost sheet and does not deduct refunds. If refunds also cost margin, night is between -₹24 and -₹34 per order, and the conclusion holds.
- **Night store cost** is the fixed ₹2,300 × 16 stores × 56 nights. All 896 store-nights had orders, so including empty nights changed nothing.
- **Night repeat rate** counts customers with 2 or more **night** orders. If "2 or more" meant any orders, it would be 97.97%, which says little.
- **Duplicates:** the copies agreed on every compared field after the IST and city fixes, so one row per `order_id` was kept.
- **Weeks** start on Monday. Launch (28 Sep 2026) is a Monday, so the weeks line up with the 8 experiment weeks.
- **Promised time:** night orders promise 15 minutes and day orders promise 10, so on-time % is not comparable as a measure of service quality.
- **Data window:** 56 nights, or 8 weeks of night data. Seasonality and long-run habits cannot be assessed.

## Recommendation

1. **End the free night-delivery offer this week.** It costs margin, and the lift has already faded.
2. **Keep night service, but do not expand it.** Set a threshold of about 47 orders per store per night, and review the stores below it, starting with Gurugram and Hyderabad.
3. **Test one change at a time** (for example, fewer night stores or shorter hours in one city) for 4 weeks, and re-measure margin per order.

---

Built with Python, PostgreSQL and Power BI. AI tools were used for planning, code drafts and explanations. See `report/M7_AI_judgment.pdf` for how the results were checked.
