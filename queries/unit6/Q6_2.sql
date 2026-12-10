/**
  Task 6.2: Compare each row to its neighbors
Part A: Row to row
Is a producer’s metric going up or down over time, not just high or low overall? For each event, show the metric from the previous event and the next event, in time order.

*/

WITH event_trends AS (
    SELECT
        p.post_id AS producer_id,
        p.post_title AS title,
        u.user_name AS actor,
        l.liked_at AS event_datetime,
        l.dwell_ms AS current_metric,

        LAG(l.dwell_ms) OVER (
            PARTITION BY p.post_id
            ORDER BY l.liked_at, l.like_id
        ) AS previous_metric,

        LEAD(l.dwell_ms) OVER (
            PARTITION BY p.post_id
            ORDER BY l.liked_at, l.like_id
        ) AS next_metric

    FROM likes AS l
    JOIN posts AS p
        ON p.post_id = l.post_id
    JOIN users AS u
        ON u.user_id = l.user_id
)
SELECT
    producer_id,
    title,
    actor,
    event_datetime,
    previous_metric,
    current_metric,
    next_metric,
    current_metric - previous_metric AS delta_from_previous
FROM event_trends
WHERE producer_id = 3  -- replace 123 with the post_id you want to inspect
ORDER BY event_datetime;

--The first event’s previous_metric and the last event’s next_metric will be NULL,
-- because those neighboring events do not exist. A positive delta means
-- the metric increased from the previous event; a negative delta means it decreased.

--This assumes likes.like_id uniquely identifies an event and can break ties
-- when events have the same timestamp. If your event ID column has a different name, substitute it.




/**
Part B: Cumulative and smoothed
How is the platform doing over time, both in total and on a recent average? Leadership wants to see where things stand now and how they got there.
*/


WITH settings AS (
    SELECT 1000000::numeric AS target_ms
),
event_metrics AS (
    SELECT
        l.like_id,
        l.liked_at AS event_datetime,
        l.dwell_ms,

        SUM(l.dwell_ms) OVER (
            ORDER BY l.liked_at, l.like_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_total_ms,

        AVG(l.dwell_ms) OVER (
            ORDER BY l.liked_at, l.like_id
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS moving_avg_7_events_ms

    FROM likes AS l
)
SELECT
    e.event_datetime,
    e.like_id,
    e.dwell_ms,
    e.running_total_ms,
    ROUND(
        100.0 * e.running_total_ms / s.target_ms,
        2
    ) AS target_reached_percent,
    s.target_ms - e.running_total_ms AS ms_remaining_to_target,
    ROUND(e.moving_avg_7_events_ms, 2) AS moving_avg_7_events_ms
FROM event_metrics AS e
CROSS JOIN settings AS s
ORDER BY e.event_datetime, e.like_id;

-- target_reached_percent shows progress toward the target. ms_remaining_to_target reaches zero when the target is met
-- and becomes negative if the running total exceeds it. The moving average uses up to seven events, not seven days.
--
-- ROWS counts physical rows in the ordered result. With ORDER BY liked_at alone, RANGE treats rows with
-- the same timestamp as peers, so they can receive the same cumulative value; this query uses like_id
-- as a tie-breaker to give events a deterministic order. If your event ID or
-- timestamp columns have different names, substitute them.



/**
Part C: Where the series stops
One producer stops for a while and then starts again. Find that gap. Then think about what you cannot tell yet: did the producer leave, or did your data lose them?
*/

WITH event_gaps AS (
    SELECT
        l.post_id AS producer_id,
        l.like_id,
        l.liked_at AS current_event_time,
        LAG(l.liked_at) OVER (
            PARTITION BY l.post_id
            ORDER BY l.liked_at, l.like_id
        ) AS previous_event_time
    FROM likes AS l
),
gaps AS (
    SELECT
        producer_id,
        previous_event_time,
        current_event_time,
        current_event_time - previous_event_time AS gap_duration
    FROM event_gaps
    WHERE previous_event_time IS NOT NULL
)
SELECT
    producer_id,
    previous_event_time,
    current_event_time,
    gap_duration
FROM gaps
WHERE gap_duration >= INTERVAL '7 days'
ORDER BY gap_duration DESC;

--A detected gap shows that no events for that post appear in the dataset during that interval.
-- It cannot tell you by itself whether activity stopped or the data is incomplete;
-- you would need additional information, such as collection coverage or producer status.




