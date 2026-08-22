# Driver-Hire App Review Mining — Project Summary

## 1. Objective

What actually drives trust and dissatisfaction on India's on-demand driver-hire
apps — and does the answer differ by app? Turn real Play Store reviews into a
feature-prioritization recommendation: which problem should each app fix first,
backed by data rather than assumption.

**Category, explained simply:** on-demand personal driver-hire — you book a
driver to drive *your own car* (weddings, late nights, airport drop-offs), not
a ride-hailing cab. Apps analyzed: DriveU (market leader), Drivers4Me, CarChalak.

## 2. What We Set Out to Find

- Does driver behavior (conduct, punctuality) actually drive bad reviews, or
  is something else responsible?
- Does the market leader's dominant position translate into better satisfaction?
- Do the three apps fail for the *same* reasons, or does each have a distinct
  weak point?

## 3. Method (one line each)

1. Scraped 12,122 real Play Store reviews (Python, `google-play-scraper`)
2. Tagged each review against 7 keyword-based themes — safety, pricing,
   driver_conduct, punctuality, cancellation, app_ux, support (71.8% coverage;
   `generic_praise`/`generic_complaint` tagged but deliberately excluded from
   analysis to avoid circular reasoning)
3. Loaded into a SQLite star schema (`fact_reviews` hub, `dim_app`/`dim_theme`
   dimensions, `review_theme` many-to-many bridge)
4. Queried with SQL (aggregation, conditional counts, no regression — a
   deliberate, stated scope decision, not an oversight)
5. Visualized in Python (seaborn/matplotlib)

## 4. Key Findings — The Actual Numbers

| Metric | DriveU | Drivers4Me | CarChalak |
|---|---|---|---|
| Total reviews | 9,120 | 2,111 | 891 |
| Avg rating | 3.60 | 4.31 | 4.43 |
| % rated 1-2★ | **33.1%** | 16.8% | 13.2% |

**Finding 1 — Market leader, worst satisfaction.** DriveU dominates volume
(4x Drivers4Me, 10x CarChalak) but has by far the worst satisfaction rate.
Scale did not translate into quality.

**Finding 2 — It's not the drivers.** Industry-wide low:high mention ratio
by theme:

| Theme | Low:High Ratio | Reading |
|---|---|---|
| Cancellation | 30.5x | Severe pain point |
| App UX | 7.2x | Significant pain point |
| Safety | 2.3x | Moderate pain point |
| Support | 2.0x | Moderate pain point |
| Pricing | 1.7x | Mild pain point |
| Driver Conduct | 0.48x | **Net positive** |
| Punctuality | 0.45x | **Net positive** |

Driver conduct and punctuality are mentioned *more* in good reviews than bad
ones, across all three apps. The people aren't the problem.

**Finding 3 — Cancellation is DriveU-specific, not industry-wide.** As a %
of *all* reviews per app: DriveU 4.8%, Drivers4Me 2.4%, CarChalak 0.3%. A
16x gap between the leader and the smallest player. Within DriveU's own bad
reviews, cancellation is the #1 complaint (13.5% of them) — bigger than
support, punctuality, or pricing.

**Finding 4 — Each app fails differently.** Share of each app's own bad
reviews, by theme:

- **DriveU:** Cancellation (13.5%) → Support (10.4%) → Punctuality (9.0%)
- **Drivers4Me:** Support (20.3%) → Cancellation (13.2%) → Driver Conduct (11.5%)
- **CarChalak:** Driver Conduct (7.6%) → Support (6.8%) → App UX (5.9%)
  *(small base — 118 total bad reviews, treat as directional)*

No single fix works for all three — this is the strategic core of the project.

## 5. Recommendation (GTM / feature-prioritization framing)

1. **DriveU:** prioritize cancellation-flow / dispatch reliability — highest
   volume, most differentiated pain point, and the #1 driver of its own bad
   reviews.
2. **Drivers4Me:** prioritize support responsiveness — its distinct weak
   point, different from DriveU's.
3. **Across all three:** deprioritize driver training/incentives — already
   a relative strength, not a gap. Resources are better spent on booking
   infrastructure and support responsiveness than driver-side interventions.

## 6. Stated Limitations (say these before you're asked)

- Rule-based keyword tagging, not ML — 71.8% theme coverage, 28.2% of
  reviews matched no theme
- Purely descriptive/correlational — no regression or causal claim (a
  scoped-out decision, not a gap you missed)
- CarChalak's bad-review sample is thin (118 reviews) — per-theme %s there
  are directional, not high-precision
- Star schema has one deliberate deviation from pure form: `dim_theme`
  connects via a `review_theme` bridge table (many-to-many), not directly,
  because one review can have multiple themes

## 7. Resume Bullets (ready to use)

```
Driver-Hire App Review Mining | Python, SQL (SQLite), Seaborn/Matplotlib | GitHub

• Scraped and analyzed 12,122 Play Store reviews across 3 on-demand driver-hire
  apps, engineering a star-schema SQLite database and rule-based theme-tagging
  pipeline (71.8% coverage) to structure unstructured review text for analysis.
• Identified that the market-leading app has 33.1% negative reviews vs. 13-17%
  for competitors, and isolated cancellation friction — not driver quality — as
  the primary driver (30.5x higher mention rate in negative vs. positive reviews).
• Delivered a feature-prioritization recommendation showing each competitor
  fails on a distinct dimension, using SQL aggregation across a normalized
  4-table schema with reusable views as an abstraction layer.
```

## 8. What's Still Open

- [ ] Push notebook + charts to GitHub with a README (this document is most
      of that README already)
- [ ] Decide: keep `schema.sql` in sync, or drop it (see earlier discussion —
      notebook is current source of truth)