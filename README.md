# E-commerce Conversion Funnel Analysis

An analysis of Google Merchandise Store traffic, conversion, and revenue, focusing on weekly performance and purchasing behavior across segments.

**Tools:** SQL (BigQuery), Tableau  
**Data:** [GA4 public obfuscated e-commerce dataset](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset), November 2020 – January 2021

[View the interactive dashboard](https://public.tableau.com/app/profile/taisiia.gurova/viz/FUNNEL_PROJECT_2/Dashboard2)

[![Dashboard](images/dashboard_2.png)](https://public.tableau.com/app/profile/taisiia.gurova/viz/FUNNEL_PROJECT_2/Dashboard2)

## Methodology

I combined user and session IDs to identify sessions, keeping individual events for revenue analysis. I extracted landing pages from session_start rather than the first page_view: the paths matched in 97.73% of comparable cases, and this approach retained 26,132 sessions without a recorded page_view.

I initially planned a sequential funnel, but 40.65% of purchasing sessions had no add-to-cart event, and 35.95% of sessions containing both checkout and shipping had no checkout-before-shipping sequence. Both steps also had identical session counts, raising the possibility of a shared trigger, which would require checking event overlap and timestamps. I used window functions to flag events within sessions and built an event reach funnel alongside a heatmap of pairwise rates. Pairwise rates measure event co-occurrence within sessions containing the reference event, regardless of order.

I removed 320 repeated purchase records using transaction IDs within sessions; their revenue matched the retained records. Since some transactions lacked reliable IDs, I chose revenue per session (RPS) rather than average order value (AOV).

## Key Findings

- **Purchase journeys may span multiple visits.** Sessions starting on Cart or Checkout accounted for only 1.39% of traffic but 9.62% of revenue. Together with the missing add-to-cart events, this suggests shoppers may return to complete purchases started in earlier visits.
- **Google Dino Game Tee.** The fourth most visited entry page (18,770 sessions) recorded only one purchasing session. The only purchasing session occurred in the week of November 30, when traffic to this page also began to increase sharply, suggesting that the product may have gone out of stock. Other possible explanations include viral but low-intent traffic or a page or tracking issue. I would investigate product availability and traffic sources first.
- **Desktop and mobile performed similarly.** Both generated $0.94 per session. Mobile conversion was slightly higher (1.38% vs. 1.31%), giving little reason to prioritize mobile-specific improvements based on these metrics alone.
- **Acquisition.** Sessions from users first acquired through Google CPC had below-average purchase conversion (0.97%) and RPS ($0.54), possibly reflecting a less relevant audience or a mismatch between ads and landing pages. The Store Domain / Referral segment accounted for 7.9% of sessions, suggesting possible self-referrals worth investigating if the original referrer domains match the store.
- **Missing attributes.** Sessions with an unknown language accounted for 32.7% of traffic but 52.8% of revenue, potentially biasing language-based comparisons.
- **Holiday-period performance.** Traffic and conversion peaked around Black Friday and early December, consistent with holiday shopping. Traffic recovered in January, but conversion and RPS remained below earlier peaks.

## Data Notes

Acquisition fields describe the user's original source, not each session's source; assessing ad efficiency requires session attribution and advertising costs. The dataset is obfuscated; purchases without reliable transaction IDs may still include duplicates. I excluded 110 purchase records without a matching session_start.
