# PLP Data Analytics Assignment 7 — PesaPap Growth Analytics

## Project Summary
Growth analytics pipeline and experiment evaluation for **PesaPap**, a Kenyan digital-payments start-up. Using synthetic data generated with `seed 77`, the project builds a SQLite database (`pesapap.db`), runs data validation and SQL growth queries (`sql/queries.sql`), and evaluates KPIs, RFM segments, cohort retention, and onboarding A/B test results in `pesapap_analysis.ipynb`.

## Database Tables & Keys
- **`users`**: `user_id` (**Primary Key**), `signup_date`, `county`, `acquisition_channel`.
- **`transactions`**: `txn_id` (**Primary Key**), `user_id` (**Foreign Key** referencing `users.user_id`), `txn_date`, `product`, `amount`.
- **`experiment`**: `user_id` (**Primary Key** and **Foreign Key** referencing `users.user_id`), `group`, `converted`.

## Headline Recommendation
- **Roll out the simplified sign-up screen (Group B) to 100% of new users** based on the Group B vs. Group A conversion lift (**+3.34 pp**, relative lift **+31.96%**, 95% CI **[1.01%, 5.67%]**, $p = 0.0052$), while excluding invalid pre-signup transactions (`txn_date < signup_date`) and accounting for incomplete trailing cohort cells.

## How to Run
1. Install required packages from `requirements.txt`:
   ```bash
   pip install -r requirements.txt
