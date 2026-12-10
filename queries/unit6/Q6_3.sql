/**
  Task 6.3: Build the reporting patterns
Two patterns you will meet in nearly every analytics job.


Part A: Top N per category
Return the top three events by metric for each producer. Most leaderboards and recommendation features are built this way.

*/

WITH ranked_events AS (
    SELECT
        p.post_id AS producer_id,
        p.post_title AS producer,
        l.like_id AS event_id,
        u.user_name AS actor,
        l.liked_at AS event_datetime,
        l.dwell_ms AS metric,

        ROW_NUMBER() OVER (
            PARTITION BY p.post_id
            ORDER BY l.dwell_ms DESC NULLS LAST, l.liked_at, l.like_id
        ) AS event_rank,

        FIRST_VALUE(l.dwell_ms) OVER (
            PARTITION BY p.post_id
            ORDER BY l.dwell_ms DESC NULLS LAST, l.liked_at, l.like_id
        ) AS producer_best_metric

    FROM likes AS l
    JOIN posts AS p
        ON p.post_id = l.post_id
    JOIN users AS u
        ON u.user_id = l.user_id
)
SELECT
    producer_id,
    producer,
    event_id,
    actor,
    event_datetime,
    metric,
    event_rank,
    producer_best_metric
FROM ranked_events
WHERE event_rank <= 3
ORDER BY producer_id, event_rank;










/**

Part B: Period over period
Is the platform getting better or worse each month? This is the founder’s real question. Group your events by calendar month, then compare each month with the month before.

*/

WITH bounds AS (
    SELECT
        DATE_TRUNC('month', MIN(liked_at))::date AS first_month,
        DATE_TRUNC('month', MAX(liked_at))::date AS last_month
    FROM likes
    WHERE liked_at IS NOT NULL
),
monthly AS (
    SELECT
        DATE_TRUNC('month', liked_at)::date AS month,
        COUNT(*) AS event_count,
        AVG(dwell_ms) AS avg_dwell_ms
    FROM likes
    WHERE liked_at IS NOT NULL
    GROUP BY DATE_TRUNC('month', liked_at)::date
),
calendar AS (
    SELECT g.month_start::date AS month
    FROM bounds AS b
    CROSS JOIN LATERAL GENERATE_SERIES(
        b.first_month::timestamp,
        b.last_month::timestamp,
        INTERVAL '1 month'
    ) AS g(month_start)
),
filled_months AS (
    SELECT
        c.month,
        COALESCE(m.event_count, 0) AS event_count,
        m.avg_dwell_ms,
        (m.month IS NULL) AS is_missing_month
    FROM calendar AS c
    LEFT JOIN monthly AS m
        ON m.month = c.month
),
with_previous AS (
    SELECT
        month,
        event_count,
        avg_dwell_ms,
        is_missing_month,
        LAG(event_count) OVER (ORDER BY month) AS previous_month_event_count,
        LAG(avg_dwell_ms) OVER (ORDER BY month) AS previous_month_avg_dwell_ms
    FROM filled_months
)
SELECT
    month,
    event_count,
    previous_month_event_count,
    ROUND(
        100.0 * (event_count - previous_month_event_count)
        / NULLIF(previous_month_event_count, 0),
        2
    ) AS event_count_change_pct,
    ROUND(avg_dwell_ms::numeric, 2) AS avg_dwell_ms,
    ROUND(previous_month_avg_dwell_ms::numeric, 2) AS previous_month_avg_dwell_ms,
    ROUND(
        100.0 * (avg_dwell_ms - previous_month_avg_dwell_ms)
        / NULLIF(previous_month_avg_dwell_ms, 0),
        2
    ) AS avg_dwell_change_pct,
    is_missing_month
FROM with_previous
ORDER BY month;

