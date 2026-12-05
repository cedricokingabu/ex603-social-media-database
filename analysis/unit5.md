**Task 5.1: Connect Producers to Their Data**

1.**What feature or report on your platform could use the three-table join from Question 1? What information would it display?**

A feature that could use the three-table join from Question 1 is a "Post Engagement Analytic Dashboard." This dashboard would display post creators who engaged with their content by joining three tables: Users, Likes, and Posts.

2.**Why is the junction table important for answering Question 2? What would make this analysis more difficult without it?**

The junction table post_hashtags is essential for manipulating many-to-many relationships. The problem is that without junction table the parsing is difficult , a word could match another word that is just longer than the expected one. Also the update is difficult because we would have to update everywhere the tag is referred. The complexity of finding posts with 2 or more tags is exponentially increased, the performance is very slow and the redundancy will be everywhere.


**Task 5.2: Find Records That Joins May Exclude**

1.**Which producers were excluded by the inner join? Report their identifiers.**
The excluded producers are Post_14 and Post_15. These two posts have no matching 
row in likes. The LEFT JOIN retains them and reports an event_count of 0; the INNER 
JOIN omits them.

2.**What does it mean when a producer has no events? What are some possible explanations?**
A post with no events means the content has never been liked/engaged with by any user. It is most likely the new posts.

3.**How could a report based only on an inner join give leadership an incomplete picture of the platform?**
The inner joins are incomplete by definition because they ignore unmatching results. For the posts we only see the post that had interaction with users but we are missing the one that no ne has yet to interact with.

4.**Why might leadership want to identify producers who have never been active?**
For quality control,business metric or user experience.The leadership might want to know what is the percentage of the plateform that gets zero engagement. Are certain category underperforming or Do we have a quality problem? Seeking why these posts have no engagement could mean so many things so the leadership neeeds to know their existence.


5.**What action could leadership take based on these findings?**
The leadership can yue these findings to draw un plan after understanding the problem. If the post has less than 24 hours we can set a reminder to recheck how it is performing or check if the creator promoted the post. If the post is between 1 to 7 days but has no engagement we can take action on promoting the post or investigate more what's been happening. So the leadership needs to have these information in order to have a more successfull application.


**Task 5.3: Understand Join Performance and Execution Plans**

1.**Give an example of when a Cartesian product could be useful on your platform, or explain why you would not need one**.
Example: Generate All Possible Post-User Pairings 
-- ✅ Intentional Cartesian Product
SELECT
    u.user_id,
    u.user_name,
    p.post_id,
    p.post_title
FROM users u
CROSS JOIN posts p  -- Explicit Cartesian product
WHERE u.user_id NOT IN (
    SELECT user_id FROM likes WHERE post_id = p.post_id
)
ORDER BY u.user_id, p.post_id;

-- Use Case: "Show all posts this user hasn't liked yet"
-- Creates all possible user-post combinations, then filters

A Cartesian product occurs when NO JOIN condition is specified, creating every possible combination of rows from two tables.

2.**Which join algorithms did PostgreSQL choose for your query?**
The join algorithm used are Nested Loop.

3.**What information in the execution plan helps explain those choices?**
✅ Reasons:
├─ Inner table (users) is small
├─ Index available on users.user_id (PRIMARY KEY)
├─ For each of 50,000 likes: 1 index lookup
├─ Cost: 50,000 × 0.46 = 23,000 operations
│  Total: 200 (seq scan) + 23,000 = 23,200 ✅ Acceptable
├─ Alternative (Hash Join): 200 + 50,000 = 50,200 ❌ Worse
└─ Nested Loop chosen!
The cost values, the row estimated vs actual, the timing information, the index usage and the selectivity analysis are the reasons explaining the choice of Nested Loop. 

4.**Why is it useful to understand the selected join algorithms?**
It is useful to identify performance bottlenecks, decide between rewrite queries, plan for growth and understand the system behavior.

5.**What changes to the data or database might make another join algorithm more appropriate?**
The drop of the indexes can change query plan result from nested loop to hash join because without indexes the scan is not possible. We must use seq scan instead , nested loop not efficient without inde so hash join is the better choice. Also the data growth will change the small dataset good for Nested loop to large datasets which works better with hash join.

