-- 1. Overall app benchmark
SELECT d.app_name, COUNT(*) AS total_reviews, ROUND(AVG(r.rating),2) AS avg_rating,
       ROUND(100.0*SUM(CASE WHEN r.rating<=2 THEN 1 ELSE 0 END)/COUNT(*),1) AS pct_low_rating
FROM fact_reviews r JOIN dim_app d ON r.app_key=d.app_key
GROUP BY d.app_name;

-- 2. Most common themes overall
SELECT t.theme_label, COUNT(*) AS mention_count
FROM review_theme rt
JOIN dim_theme t ON rt.theme_key = t.theme_key
GROUP BY t.theme_label
ORDER BY mention_count DESC;

-- 3. Core finding: which themes skew toward LOW vs HIGH ratings
SELECT
    t.theme_label,
    SUM(CASE WHEN r.rating <= 2 THEN 1 ELSE 0 END) AS low_rating_mentions,
    SUM(CASE WHEN r.rating >= 4 THEN 1 ELSE 0 END) AS high_rating_mentions,
    ROUND(1.0 * SUM(CASE WHEN r.rating <= 2 THEN 1 ELSE 0 END) /
          NULLIF(SUM(CASE WHEN r.rating >= 4 THEN 1 ELSE 0 END), 0), 2) AS low_to_high_ratio
FROM review_theme rt
JOIN fact_reviews r ON rt.review_id = r.review_id
JOIN dim_theme t    ON rt.theme_key = t.theme_key
GROUP BY t.theme_label
ORDER BY low_to_high_ratio DESC;

-- 4. Per-app theme comparison — where each app specifically underperforms
SELECT d.app_name, t.theme_label,
       SUM(CASE WHEN r.rating <= 2 THEN 1 ELSE 0 END) AS low_rating_mentions,
       COUNT(*) AS total_mentions
FROM review_theme rt
JOIN fact_reviews r ON rt.review_id = r.review_id
JOIN dim_app d       ON r.app_key   = d.app_key
JOIN dim_theme t     ON rt.theme_key = t.theme_key
GROUP BY d.app_name, t.theme_label
ORDER BY d.app_name, low_rating_mentions DESC;

-- 5. Untagged reviews — inspect for keyword gaps
SELECT r.review_id, d.app_name, r.rating, r.review_text
FROM fact_reviews r
JOIN dim_app d ON r.app_key = d.app_key
LEFT JOIN review_theme rt ON r.review_id = rt.review_id
WHERE rt.review_id IS NULL
LIMIT 50;

-- 1. Theme incidence rate: how often does each theme show up, out of ALL
-- reviews for that app (this is what tells you DriveU's cancellation
-- problem isn't just "high count because high volume")
SELECT
    d.app_name,
    t.theme_label,
    COUNT(*) AS mentions,
    ROUND(100.0 * COUNT(*) / total.total_reviews, 2) AS pct_of_all_reviews
FROM review_theme rt
JOIN fact_reviews r ON rt.review_id = r.review_id
JOIN dim_app d ON r.app_key = d.app_key
JOIN dim_theme t ON rt.theme_key = t.theme_key
JOIN (SELECT app_key, COUNT(*) AS total_reviews FROM fact_reviews GROUP BY app_key) total
  ON r.app_key = total.app_key
WHERE t.theme_key NOT IN ('generic_praise','generic_complaint')
GROUP BY d.app_name, t.theme_label, total.total_reviews
ORDER BY d.app_name, mentions DESC;

-- 2. Theme share of each app's BAD reviews specifically — this is the
-- "what's actually driving dissatisfaction, per app" number
SELECT
    d.app_name,
    t.theme_label,
    SUM(CASE WHEN r.rating<=2 THEN 1 ELSE 0 END) AS low_mentions,
    low_total.low_reviews,
    ROUND(100.0 * SUM(CASE WHEN r.rating<=2 THEN 1 ELSE 0 END) / low_total.low_reviews, 1) AS pct_of_app_bad_reviews
FROM review_theme rt
JOIN fact_reviews r ON rt.review_id = r.review_id
JOIN dim_app d ON r.app_key = d.app_key
JOIN dim_theme t ON rt.theme_key = t.theme_key
JOIN (SELECT app_key, SUM(CASE WHEN rating<=2 THEN 1 ELSE 0 END) AS low_reviews FROM fact_reviews GROUP BY app_key) low_total
  ON r.app_key = low_total.app_key
WHERE t.theme_key NOT IN ('generic_praise','generic_complaint')
GROUP BY d.app_name, t.theme_label, low_total.low_reviews
ORDER BY d.app_name, pct_of_app_bad_reviews DESC;