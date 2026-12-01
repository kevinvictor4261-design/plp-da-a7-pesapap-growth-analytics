# PesaPap Growth Memo — Onboarding Experiment & Core Growth Performance

## Result
- **Core Growth & Activation:** Across **3,000** registered users, **2,716** completed at least one valid transaction (**90.53%** activation rate), generating **KES 10,956,778.00** across **8,263** valid transactions (**KES 1,326.00** AOV and **KES 3,652.26** ARPU).
- **Onboarding A/B Experiment:** Group B (`n = 1,557`) achieved a **13.81%** conversion rate versus **10.46%** in Group A (`n = 1,443`), representing an absolute lift of **+3.34 percentage points** (**+31.96%** relative lift), with a **95% CI of [1.01%, 5.67%]**, $\chi^2 = 7.8197$, and **$p = 0.0052$**.

## Impact
- **Converted Users & Volume:** A **+3.34 percentage-point** conversion gain across **3,000** new signups equates to roughly **100 additional converted users** per 3,000 signups. Multiplying projected incremental conversions by observed **KES 3,652.26** / **KES 4,034.16** shows the expected transaction volume upside if onboarding lift translates into active payments.
- **Retention & Engagement:** Combining cohort retention and RFM segments highlights how many early signups progress from one-time activity into repeat transactions (**79.75%**).

## Recommendation
- **Roll out the simplified sign-up screen (Group B) to 100% of new users.** Pair the onboarding change with targeted activation nudges for low-frequency and at-risk RFM segments across high-volume counties (`Nairobi`, `Mombasa`, `Kisumu`, `Nakuru`, `Eldoret`) and core products (`Send Money`, `Airtime`, `Bill Pay`, `Merchant Pay`).

## Caveats
- **Pre-Signup Transaction Anomalies:** **3,737** of **12,000** raw transactions (**31.14%**) had `txn_date < signup_date` due to independent date ranges in the `seed 77` simulation; these rows were excluded from valid transaction metrics (`txn_date >= signup_date`).
- **Right-Censored Cohort Window:** Later signup cohorts have shorter observation windows (with the final observation month ending mid-month on `2026-06-13`), so trailing retention cells are incomplete and flagged in the retention table.
- **Simulated Dataset & Post-Signup Downstream Value:** Because data is synthetically generated (`seed 77`) and `converted` is recorded in `experiment.csv`, downstream net revenue, fees, and long-term retention after conversion should be verified on production data.
