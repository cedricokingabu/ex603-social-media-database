-- Task 5.2 — LEFT, RIGHT, and FULL OUTER joins, plus NOT EXISTS and EXCEPT.
-- Part A: Compare INNER JOIN and LEFT JOIN
--##LEFT JOIN — includes producers with no events:
SELECT
    p.post_id,
    p.post_title,
    COUNT(l.like_id) AS event_count
FROM posts AS p
LEFT JOIN likes AS l
    ON l.post_id = p.post_id
GROUP BY p.post_id, p.post_title
ORDER BY p.post_id;

--##INNER JOIN — includes only producers with at least one event:
SELECT
    p.post_id,
    p.post_title,
    COUNT(l.like_id) AS event_count
FROM posts AS p
INNER JOIN likes AS l
    ON l.post_id = p.post_id
GROUP BY p.post_id, p.post_title
ORDER BY p.post_id;


SELECT COUNT(*) AS producers_excluded
FROM posts AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM likes AS l
    WHERE l.post_id = p.post_id
);

-- The excluded producers are Post_14 and Post_15. These two posts have no matching row in likes.
-- The LEFT JOIN retains them and reports an event_count of 0; the INNER JOIN omits them.
-- The count uses each post’s unique post_id, so multiple events do not inflate it.


-- Part B: Explore RIGHT JOIN and FULL OUTER JOIN
-- Next, examine the same relationship using two additional join types.
 -- RIGHT JOIN
SELECT
    p.post_id,
    p.post_title,
    COUNT(l.like_id) AS event_count
FROM likes AS l
RIGHT JOIN posts AS p
    ON l.post_id = p.post_id
GROUP BY p.post_id, p.post_title
ORDER BY p.post_id;

-- It matches with the Left Join result
WITH left_result AS (
    SELECT
        p.post_id,
        p.post_title,
        COUNT(l.like_id) AS event_count
    FROM posts AS p
    LEFT JOIN likes AS l
        ON l.post_id = p.post_id
    GROUP BY p.post_id, p.post_title
),
right_result AS (
    SELECT
        p.post_id,
        p.post_title,
        COUNT(l.like_id) AS event_count
    FROM likes AS l
    RIGHT JOIN posts AS p
        ON l.post_id = p.post_id
    GROUP BY p.post_id, p.post_title
)
SELECT 'LEFT only' AS difference, *
FROM (
    SELECT * FROM left_result
    EXCEPT
    SELECT * FROM right_result
) AS left_only

UNION ALL

SELECT 'RIGHT only' AS difference, *
FROM (
    SELECT * FROM right_result
    EXCEPT
    SELECT * FROM left_result
) AS right_only;

-- FULL OUTER JOIN

  SELECT
    COALESCE(p.post_id, l.post_id) AS post_id,
    p.post_title,
    l.like_id,
    l.liked_at,
    CASE
        WHEN p.post_id IS NULL THEN 'event without matching post'
        WHEN l.like_id IS NULL THEN 'post without events'
        ELSE 'matched post and event'
    END AS match_status
FROM posts AS p
FULL OUTER JOIN likes AS l
    ON p.post_id = l.post_id
ORDER BY post_id, l.like_id;
-- A LEFT JOIN shows unmatched posts;
-- a RIGHT JOIN shows unmatched events when likes is on the preserved side.
-- A FULL OUTER JOIN reveals unmatched records from both tables in one result.
-- If a foreign key ensures every likes.post_id references a post,
-- there are two unmatched events which confirms that the full join validate the result.


-- Part C: Find Producers with No Events Using Two Approaches
-- Write two queries that identify producers who have never had an event and compare them.
--
-- ✓  NOT EXISTS.
SELECT p.post_id, p.post_title
FROM posts AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM likes AS l
    WHERE l.post_id = p.post_id
)
ORDER BY p.post_id;


-- ✓  EXCEPT.
--
SELECT post_id, post_title
FROM posts

EXCEPT

SELECT p.post_id, p.post_title
FROM posts AS p
JOIN likes AS l
    ON l.post_id = p.post_id
ORDER BY post_id;

--
-- Both approaches identify posts with no matching event: NOT EXISTS checks for the absence of a match, while EXCEPT subtracts posts with events from all posts.




