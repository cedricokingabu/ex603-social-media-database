-- Task 5.3 — the CROSS JOIN and the EXPLAIN statement.
-- Part A: Explore CROSS JOIN
-- the CROSS JOIN and count the resulting rows.
WITH small_users AS (
    SELECT user_id, user_name
    FROM users
    ORDER BY user_id
    LIMIT 3
),
small_hashtags AS (
    SELECT hashtag_id, hashtag_name
    FROM hashtags
    ORDER BY hashtag_id
    LIMIT 2
)
SELECT
    u.user_id,
    u.user_name,
    h.hashtag_id,
    h.hashtag_name
FROM small_users AS u
CROSS JOIN small_hashtags AS h
ORDER BY u.user_id, h.hashtag_id;

--1. The table small_users has 3 records and the small_hashtags has 2 records

--2. The result of the cross query is 6 records.

--3.The result of this query shows the matching 6 rows
   WITH small_users AS (
    SELECT user_id, user_name
    FROM users
    ORDER BY user_id
    LIMIT 3
),
small_hashtags AS (
    SELECT hashtag_id, hashtag_name
    FROM hashtags
    ORDER BY hashtag_id
    LIMIT 2
)
SELECT
    (SELECT COUNT(*) FROM small_users) AS user_count,
    (SELECT COUNT(*) FROM small_hashtags) AS hashtag_count,
    (SELECT COUNT(*) FROM small_users)
      * (SELECT COUNT(*) FROM small_hashtags) AS expected_cross_join_rows,
    (SELECT COUNT(*)
     FROM small_users
     CROSS JOIN small_hashtags) AS actual_cross_join_rows;


--4. A CROSS JOIN pairs every selected user with every selected hashtag,
-- so the number of output rows equals the two source counts multiplied together.
-- Cartesian products can be useful for generating every possible combination,
-- but they may indicate a query error if a join condition was accidentally omitted.

-- Part B: Examine a Query Execution Plan
-- Return to your three-table join from Task 5.1, Part A.
    EXPLAIN
SELECT
    u.user_name AS actor,
    p.post_title AS post,
    l.liked_at AS event_datetime
FROM likes AS l
JOIN users AS u
    ON u.user_id = l.user_id
JOIN posts AS p
    ON p.post_id = l.post_id;
-- The join algorithm used are Nested Loop and Hash Join
-- It has used these algorithms because Nested loop are for small outer table , indexed inner table
-- and Hash Join for Large Unsorted tables, equi-join conditions.

-- The query’s most scaling-sensitive part is reading likes and joining each row to users and posts.
-- Because there’s no WHERE clause, the query returns every like.
-- As likes grows, the database has more rows to read and join, and the result itself gets larger.
-- That full read may be unavoidable if you need every like.
--
-- The joins can become especially slow if the join columns aren’t indexed. Ideally:
--
-- users.user_id and posts.post_id are primary keys (and therefore indexed).
-- likes.user_id and likes.post_id are indexed where appropriate.


-- -- EXPLAIN ANALYZE also runs the query and reports actual timings.
    EXPLAIN ANALYZE
SELECT
    u.user_name AS actor,
    p.post_title AS post,
    l.liked_at AS event_datetime
FROM likes AS l
JOIN users AS u
    ON u.user_id = l.user_id
JOIN posts AS p
    ON p.post_id = l.post_id;

-- The join algorithm used are Nested Loop and Hash Join
-- It has used these algorithms because Nested loop are for small outer table , indexed inner table
-- and Hash Join for Large Unsorted tables, equi-join conditions.

-- The part most likely to become less efficient as the dataset grows is the join over every row in likes.
-- There’s no WHERE clause, so the query must return every like and look up its user and post.
-- As likes grows, the amount of data scanned and the number of joined rows grow too.
--
-- The joins can be faster if users.user_id and posts.post_id are indexed (typically primary keys),
-- and likes.user_id and likes.post_id are indexed where appropriate. However, because this query returns all rows,
-- indexes may not eliminate the main cost: reading and producing the full result.
--
-- EXPLAIN ANALYZE will show the actual plan and whether the database is scanning tables or using indexes.




-- The **sequential scan of `likes`** is the part most likely to become less efficient as the dataset grows, because PostgreSQL must read every like row for this query. The hash join then processes those rows as well. With the current 200 rows, that’s inexpensive; if the query later filters by user, post, or date, suitable indexes on those `likes` columns may help. The repeated post lookups are currently aided by the primary-key index and `Memoize`.





