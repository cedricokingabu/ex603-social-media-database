--Task 6.1: Compute across a window without collapsing
--The tasks
--1.Compare each event to its producer’s average.

SELECT
    l.like_id,
    u.user_name AS actor,
    p.post_id AS producer_id,
    p.post_title AS producer,
    l.dwell_ms AS event_metric,
    AVG(l.dwell_ms) OVER (
        PARTITION BY l.post_id
    ) AS producer_avg_metric,
    l.dwell_ms - AVG(l.dwell_ms) OVER (
        PARTITION BY l.post_id
    ) AS difference_from_producer_avg
FROM likes AS l
JOIN users AS u
    ON u.user_id = l.user_id
JOIN posts AS p
    ON p.post_id = l.post_id;

--Group by version
SELECT
    p.post_id AS producer_id,
    p.post_title AS producer,
    AVG(l.dwell_ms) AS producer_avg_metric,
    COUNT(*) AS event_count
FROM likes AS l
JOIN posts AS p
    ON p.post_id = l.post_id
GROUP BY p.post_id, p.post_title;

-- The window query returns one row per matching like event.
-- The GROUP BY query returns one row per post with matching likes.
-- The grouped result loses the individual event details—such as
-- each actor and each event’s dwell_ms—and retains only the aggregate information.



--2.Rank producers three ways. Leadership wants to publish a producer leaderboard.


WITH producer_counts AS (
    SELECT
        p.post_id,
        p.post_title,
        COUNT(l.post_id) AS event_count
    FROM posts AS p
    LEFT JOIN likes AS l
        ON l.post_id = p.post_id
    GROUP BY p.post_id, p.post_title
),
ranked_producers AS (
    SELECT
        post_id,
        post_title,
        event_count,
        ROW_NUMBER() OVER (
            ORDER BY event_count DESC, post_id
        ) AS row_number_rank,
        RANK() OVER (
            ORDER BY event_count DESC
        ) AS rank_value,
        DENSE_RANK() OVER (
            ORDER BY event_count DESC
        ) AS dense_rank_value,
        COUNT(*) OVER (
            PARTITION BY event_count
        ) AS producers_with_this_count
    FROM producer_counts
)
SELECT
    post_id,
    post_title,
    event_count,
    row_number_rank,
    rank_value,
    dense_rank_value,
    producers_with_this_count
FROM ranked_producers
ORDER BY event_count DESC, post_id;


--3.Sort producers into four bands. Use NTILE(4) to split producers into four groups by number of events.

WITH producer_counts AS (
    SELECT
        p.post_id,
        p.post_title,
        COUNT(l.post_id) AS event_count
    FROM posts AS p
    LEFT JOIN likes AS l
        ON l.post_id = p.post_id
    GROUP BY p.post_id, p.post_title
),
tiled AS (
    SELECT
        post_id,
        post_title,
        event_count,
        NTILE(4) OVER (
            ORDER BY event_count DESC, post_id
        ) AS band
    FROM producer_counts
),
tie_bands AS (
    SELECT
        event_count,
        COUNT(*) AS producers_with_same_count,
        MIN(band) AS first_band,
        MAX(band) AS last_band
    FROM tiled
    GROUP BY event_count
    HAVING COUNT(*) > 1
)
SELECT
    t.post_id,
    t.post_title,
    t.event_count,
    t.band,
    CASE
        WHEN tb.first_band < tb.last_band THEN 'Tie split across bands'
        WHEN tb.event_count IS NOT NULL THEN 'Tie stayed in one band'
        ELSE 'No tie'
    END AS tie_result
FROM tiled AS t
LEFT JOIN tie_bands AS tb
    ON tb.event_count = t.event_count
ORDER BY t.band, t.event_count DESC, t.post_id;
-- band = 1 contains posts with the most likes; band = 4 contains those with the fewest.
-- NTILE(4) makes the bands as close to equal in size as possible. It does not keep equal
-- event counts together, so a tie can be split across a band boundary.
-- The tie_result column identifies whether that happened.



