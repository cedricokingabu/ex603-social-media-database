-- Task 5.1 — the three-table join, the junction traversal, and the self join.
--1 Who are the people behind the events?

SELECT
    u.user_name AS actor,
    p.post_title AS post,
    l.liked_at AS event_datetime
FROM likes AS l
JOIN users AS u
    ON u.user_id = l.user_id
JOIN posts AS p
    ON p.post_id = l.post_id;


--2 Do the producers identified in Assignment 4 share certain catalog credentials or tags?

SELECT DISTINCT
    p.post_id AS Producer,
    p.post_title AS Post,
    h.hashtag_name AS Theme
FROM posts AS p
Inner JOIN post_hashtags AS ph
    ON ph.post_id = p.post_id
INNER JOIN hashtags AS h
    ON h.hashtag_id = ph.hashtag_id
WHERE h.hashtag_name = 'travel';


-- 3 How do the producers compare with one another? Write a self join to compare records within the producer table.
SELECT
    p1.post_id AS post_1_id,
    p1.post_title AS post_1,
    p1.author_country,
    p1.like_count AS post_1_likes,
    p2.post_id AS post_2_id,
    p2.post_title AS post_2,
    p2.like_count AS post_2_likes,
    p1.like_count - p2.like_count AS like_count_difference
FROM posts AS p1
INNER JOIN posts AS p2
    ON p1.author_country = p2.author_country
   AND p1.post_id < p2.post_id
ORDER BY p1.author_country, ABS(p1.like_count - p2.like_count) DESC;
