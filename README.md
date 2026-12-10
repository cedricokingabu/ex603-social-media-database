Cedric Huma Okinga Panguiepona  / Social Media database project

This is a project of a social media database handling  post creation , rating and hashtags.


# Social Media Database Schema

**Assignment:** EX 603
**Author:** Cedric Huma Okinga Panguiepona  
**Target:** PostgreSQL 16.13  
**Theme:** Social Media Platform Database

---

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Schema Design](#schema-design)
3. [Tables](#tables)
4. [Design Decisions](#design-decisions)
5. [Installation](#installation)
6. [Usage](#usage)
7. [Sample Queries](#sample-queries)
8. [Unit 4 Query Catalogue](#unit-4-query-catalogue)
9. [Unit 6 Engagement Analytics](#unit-6-engagement-analytics)
10. [Video of queries demonstration](#Video-of-queries-demonstration)

---

## 🎯 Project Overview

This database schema models a **social media platform** similar to Twitter/X, Instagram, or LinkedIn. It supports:
- User accounts with profiles
- Creating and sharing posts with media
- Liking posts
- Hashtag management
- User engagement tracking (time spent viewing posts)

The schema is normalized to ensure data integrity and optimal performance while maintaining flexibility for social media features.

---

## 🏗️ Schema Design

### Database Organization




<img width="1325" height="678" alt="ERD_Assignement2" src="https://github.com/user-attachments/assets/1cc78ee3-5309-4bc7-9d6e-9eb388b1789d" />


### Data Model Summary

| Table | Records | Purpose | Key Relationship |
|-------|---------|---------|------------------|
| **users** | 7 | User accounts & profiles | PK: id |
| **posts** | 10 | User-generated content | FK: user_id → users |
| **likes** | 33 | Post engagement | FK: user_id, post_id |
| **hashtags** | 16 | Unique tags | PK: id |
| **post_hashtags** | 17 | Posts ↔ Hashtags (M:M) | FK: post_id, hashtag_id |
| **dwell_ms** | 18 | Time tracking | FK: user_id, post_id |

---

## 📊 Tables

### 1. USERS Table

**Purpose:** Stores user account information and authentication data.

```sql
CREATE TABLE social_media.users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR(50)   NOT NULL,
    email VARCHAR(255)  NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100),
    bio TEXT,
    profile_image_url VARCHAR(500),
    is_active BOOLEAN not null DEFAULT TRUE,
    created_at TIMESTAMP not null DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP,
    referred_by INTEGER,
    CONSTRAINT uq_users_username UNIQUE (username),
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT fk_users_referrer FOREIGN KEY (referred_by)
        REFERENCES social_media.users(id) ON DELETE SET NULL,
    CONSTRAINT chk_users_no_self_referral
        CHECK (referred_by IS DISTINCT FROM id)

);

```

### 2. POSTS Table

**Purpose:** Stores post  messages.
```
CREATE TABLE social_media.posts (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    content TEXT NOT NULL,
    image_url VARCHAR(500),
    video_url VARCHAR(500),
    is_edited BOOLEAN NOT NULL DEFAULT FALSE,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
   ,
  CONSTRAINT fk_posts_user FOREIGN KEY (user_id)
        REFERENCES social_media.users(id) ON DELETE CASCADE
);

-- Indexes for performance
CREATE INDEX idx_posts_user_id ON social_media.posts(user_id);
CREATE INDEX idx_posts_created_at ON social_media.posts(created_at);

```
### 3. LIKES Table

**Purpose:** Stores likes linked to  messages.
```
CREATE TABLE  social_media.likes (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    post_id INTEGER NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT uq_likes_user_post UNIQUE (user_id, post_id),
    CONSTRAINT fk_likes_user FOREIGN KEY (user_id)
        REFERENCES social_media.users(id) ON DELETE CASCADE,
    CONSTRAINT fk_likes_post FOREIGN KEY (post_id)
        REFERENCES social_media.posts(id) ON DELETE CASCADE
);


-- Indexes for performance
CREATE INDEX idx_likes_user_id ON social_media.likes(user_id);
CREATE INDEX idx_likes_post_id ON social_media.likes(post_id);
```
### 4. HASHTAGS Table

**Purpose:** Stores hashtags linked to  messages.
```
CREATE TABLE  social_media.hashtags (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tag_name VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT uq_hashtags_tag_name UNIQUE (tag_name)
);
```
### 5. POSTS_HASHTAGS Junction Table

**Purpose:** Stores posts_hashtags .
```
CREATE TABLE  social_media.post_hashtags (
    post_id INTEGER NOT NULL,
    hashtag_id INTEGER NOT NULL,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
     CONSTRAINT pk_post_hashtags PRIMARY KEY (post_id, hashtag_id),
    CONSTRAINT fk_post_hashtags_post FOREIGN KEY (post_id)
        REFERENCES social_media.posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_post_hashtags_hashtag FOREIGN KEY (hashtag_id)
        REFERENCES social_media.hashtags(id) ON DELETE RESTRICT
);

-- Index for trending hashtags queries
CREATE INDEX idx_post_hashtags_hashtag_id ON social_media.post_hashtags(hashtag_id);
```
### 6. DWELL_MS Table

**Purpose:** Stores metric data related to the database .
```
CREATE TABLE  social_media.dwell_ms (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    post_id INTEGER NOT NULL,
    dwell_time_ms INTEGER NOT NULL,  -- Milliseconds spent viewing
    view_count INTEGER NOT NULL DEFAULT 1,
    viewed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
     CONSTRAINT chk_dwell_ms_nonnegative CHECK (dwell_time_ms >= 0),
    CONSTRAINT chk_dwell_ms_positive_views CHECK (view_count > 0),
    CONSTRAINT fk_dwell_ms_user FOREIGN KEY (user_id)
        REFERENCES social_media.users(id) ON DELETE CASCADE,
    CONSTRAINT fk_dwell_ms_post FOREIGN KEY (post_id)
        REFERENCES social_media.posts(id) ON DELETE CASCADE
);

-- Index for engagement queries
CREATE INDEX idx_dwell_user_post ON social_media.dwell_ms(user_id, post_id);

```


## 🎨 Design Decisions
### 1. Schema Segregation
**Decision**: All tables placed in social_media schema, not in default public schema.

**sql**
CREATE SCHEMA IF NOT EXISTS social_media;
CREATE TABLE social_media.users (...)
**Benefits**:

- ✅ Organizational clarity - related tables grouped together 
- ✅ Multi-application support - multiple apps can coexist in same database 
- ✅ Access control - can grant permissions per schema 
- ✅ Naming flexibility - different schemas can have "users" table 
**Trade-off**: Must prefix queries: SELECT * FROM social_media.users;

**Shortcut**: Use SET search_path TO social_media; to omit prefix


### 2. Surrogate Keys (INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY)
**Decision**: Use auto-incrementing integers as primary keys, not natural keys.

**sql:**

- id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY  
- ✅ Surrogate key
-  NOT: username VARCHAR(50) PRIMARY KEY  
-  ❌ Natural key

**Benefits**:

- ✅ Small Size: 4 bytes (int) vs 50+ bytes (varchar)
- ✅ Fast Lookups: Small keys = faster indexes and joins
- ✅ Immutable: User IDs don't change if username changes
- ✅ Standard Practice: Industry best practice for relational databases
- ✅ Foreign Keys: Smaller foreign keys improve performance
**Trade-off**: Need to query by username separately when needed

### 3. Soft Deletes (is_deleted flag)
**Decision**: Mark posts as deleted rather than permanently removing them.

**sql**

is_deleted BOOLEAN DEFAULT FALSE,
-- Query: WHERE is_deleted = FALSE
**Alternative**: Hard delete (physically remove rows)

Benefits of Soft Deletes:

- ✅ Data Preservation: Keep data for analytics, auditing, recovery
- ✅ Undo Functionality: Can restore accidentally deleted posts
- ✅ Referential Integrity: Related data (likes, comments) remains valid
- ✅ Legal/Compliance: Some regulations require keeping historical data
- ✅ Performance: No cascading deletes needed

**Trade-off**: Must filter WHERE is_deleted = FALSE in queries

### 4. Cascade Deletes
**Decision**: When a user is deleted, automatically delete all their posts, likes, and engagement records.

**sql**

|FOREIGN KEY (user_id) |REFERENCES social_media.users(id) ON DELETE CASCADE|
How It Works:

**sql**
DELETE FROM users WHERE id = 1;
-- AUTOMATICALLY deletes:
-- - All posts by user 1
-- - All likes by user 1
-- - All dwell_ms records for user 1
-- - All post_hashtags associations for those posts
**Benefits**:

- ✅ Referential Integrity: No orphaned records
- ✅ Automatic Cleanup: No manual intervention needed
- ✅ Data Consistency: Database stays clean
**Caution**: Combined with soft-delete, prevents permanent data loss

### 5. Unique Constraints
**Decision**: Enforce uniqueness at database level for critical fields.

**sql**

username VARCHAR(50) UNIQUE NOT NULL,
email VARCHAR(255) UNIQUE NOT NULL,
tag_name VARCHAR(100) UNIQUE NOT NULL,
UNIQUE(user_id, post_id),  -- Composite unique

What It Prevents:

- ❌ Two users with same username
- ❌ Two users with same email
- ❌ Two hashtags with same name
- ❌ One user liking the same post twice

  
**Benefits**:

- ✅ Data Quality: Prevents duplicates at database level
- ✅ Performance: Unique indexes are fast for lookups
- ✅ Business Rules: Enforces requirements automatically


### 6. Junction Table (post_hashtags)
**Decision**: Use many-to-many junction table instead of storing hashtags in JSON.

**Option A**: Junction Table (CHOSEN)

**sql**
CREATE TABLE  social_media.post_hashtags (
    post_id INTEGER NOT NULL,
    hashtag_id INTEGER NOT NULL,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
     CONSTRAINT pk_post_hashtags PRIMARY KEY (post_id, hashtag_id),
    CONSTRAINT fk_post_hashtags_post FOREIGN KEY (post_id)
        REFERENCES social_media.posts(id) ON DELETE CASCADE,
    CONSTRAINT fk_post_hashtags_hashtag FOREIGN KEY (hashtag_id)
        REFERENCES social_media.hashtags(id) ON DELETE RESTRICT
);
Option B: JSON Denormalization (NOT CHOSEN)

**sql**
CREATE TABLE posts (
    ...
    hashtags JSONB DEFAULT '[]'  -- e.g., '[1, 2, 5]'
);
Comparison:

| Aspect |	Junction Table	| JSON |
|-------|---------|---------|
| **Query Speed**	| ⭐⭐⭐⭐⭐ Optimized |	⭐⭐ Slower |
| **Data Consistency**	| ⭐⭐⭐⭐⭐ ACID compliant |	⭐⭐⭐ Application-level |
| **Hashtag Analytics**|	⭐⭐⭐⭐⭐ Easy |	⭐⭐ Complex |
| **Indexing Support**	| ⭐⭐⭐⭐⭐ Full |	⭐⭐⭐ Limited |
| **Flexibility**	| ⭐⭐⭐⭐ Rigid structure |	⭐⭐⭐⭐⭐ Flexible |

Why Junction Table? Better performance, analytics, and consistency for this use case.

### 7. Timestamps (created_at, updated_at)
**Decision**: Track creation and modification times for all critical tables.

**sql**
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

**Benefits**:

- ✅ Chronological Sorting: Show newest posts first
- ✅ Audit Trail: Know when things changed
- ✅ Analytics: Understand user activity patterns
- ✅ Feed Algorithms: Sort by recency
- ✅ Debugging: Identify timing issues

Sample Uses:

**sql**
-- Get posts from last 24 hours
SELECT * FROM posts WHERE created_at > NOW() - INTERVAL '24 hours';

-- Show newest posts first
SELECT * FROM posts ORDER BY created_at DESC;

### 8. Engagement Tracking (dwell_ms)
**Decision**: Separate table for time-series engagement data.

Why Separate Table?

- ✅ Scalability: Engagement data grows much faster than posts
- ✅ Flexibility: Can track multiple views per user
- ✅ Performance: Won't bloat posts table
- ✅ Analytics: Time-series queries are cleaner
- ✅ Archival: Easy to archive old engagement data
**Alternative**: Store in posts table

sql
-  ❌ NOT CHOSEN: bloats posts table, inflexible
CREATE TABLE posts (
    ...
    total_dwell_ms INT,
    unique_viewers INT
);

### 9. Indexes for Performance
**Decision**: Create 6 strategic indexes for common queries.

**sql**

|CREATE INDEX idx_posts_user_id ON social_media.posts(user_id);|
|CREATE INDEX idx_posts_created_at ON social_media.posts(created_at);|
|CREATE INDEX idx_likes_user_id ON social_media.likes(user_id);|
|CREATE INDEX idx_likes_post_id ON social_media.likes(post_id);|
|CREATE INDEX idx_post_hashtags_hashtag_id ON social_media.post_hashtags(hashtag_id);|
|CREATE INDEX idx_dwell_user_post ON social_media.dwell_ms(user_id, post_id);|


Why These Indexes?

| Index	| Common Query |	Speed Improvement |
|-------|---------|---------|
|posts.user_id	|"Get all posts by user X"	| 100x faster|
|posts.created_at	| "Get newest posts (feed)" |	100x faster|
|likes.user_id |	"What has user X liked?" |	50x faster|
|likes.post_id |	"How many likes on post?" |	50x faster|
|post_hashtags.hashtag_id |	"Find posts with #ai" |	100x faster|
|dwell_ms(user_id,post_id) |	"Get engagement metrics" |	50x faster|

**Trade-off**: Indexes use disk space but make queries much faster.

### 10. Normalization Level: 3rd Normal Form (3NF)
**Decision**: Design follows Third Normal Form (3NF).

What is Normalization?

| Level |	Rule	| Example |
|-------|---------|---------|
| 1NF	| No repeating groups	| ✅ Can't store hashtags: [1,2,3] in posts|
| 2NF	| All non-key fields depend on entire PK |	✅ No partial dependencies|
| 3NF	| No non-key field depends on another non-key	|✅ hashtags table is separate|

**Benefits**:

- ✅ No Redundancy: Data stored once, referenced many times
- ✅ Data Consistency: Can't have mismatched copies
- ✅ Flexible Queries: Works with joins
- ✅ Scalability: Easy to add new features
- 
**Trade-off**: Requires joins (but indexes make it fast).

**Example**:

__sql__
- ❌ NOT 3NF: hashtag data repeated
CREATE TABLE posts_bad (
    id INT,
    content TEXT,
    hashtag_name VARCHAR(100),
    hashtag_created_at TIMESTAMP
);

-  ✅ 3NF: separate tables
- CREATE TABLE posts (id INT, content TEXT);
- CREATE TABLE hashtags (id INT, tag_name VARCHAR(100), created_at TIMESTAMP);
- CREATE TABLE post_hashtags (post_id INT, hashtag_id INT);


## 🚀 Installation
 Prerequisites


## Unit 4 Query Catalogue

The queries below use the schema documented in this README. Here, a producer
means the user who authored a post (`posts.user_id`). The engagement events
come from `dwell_ms`, and the metric is `dwell_time_ms`.

### 1. Overall engagement-event statistics

**Business question:** Across all recorded view events, how many events are there,
how much total viewing time was recorded, what are the average, minimum, and
maximum viewing times, and how many distinct viewers are represented?

```sql
SELECT
    COUNT(*) AS event_count,
    SUM(dwell_time_ms) AS total_dwell_ms,
    ROUND(AVG(dwell_time_ms)) AS average_dwell_ms,
    MIN(dwell_time_ms) AS minimum_dwell_ms,
    MAX(dwell_time_ms) AS maximum_dwell_ms,
    COUNT(DISTINCT user_id) AS distinct_viewers
FROM social_media.dwell_ms;
```

### 2. Average metric for each like
**Business question:** Across all recorded events, what is the average metric for each event.

```sql
SELECT
    post_id,
    COUNT(*)       AS event_count,
    ROUND(AVG(dwell_ms) ) AS average_metric
FROM likes
GROUP BY post_id
ORDER BY event_count DESC;
```

### 3. Remove rate per post
**Business question:** This query will answer the correlation among failure and number of events

```sql
SELECT
    p.post_id,
    p.post_title,
    COUNT(l.like_id) AS like_events,
    COUNT(l.like_id) FILTER (WHERE l.unliked_at IS NOT NULL) AS removed_likes,
    ROUND(
        100.0 * COUNT(l.like_id) FILTER (WHERE l.unliked_at IS NOT NULL)
        / NULLIF(COUNT(l.like_id), 0),
        2
    ) AS removed_like_rate_pct
FROM posts AS p
JOIN likes AS l ON l.post_id = p.post_id
GROUP BY p.post_id, p.post_title
HAVING COUNT(l.like_id) >= 12
ORDER BY removed_like_rate_pct DESC;
```

### 4. Regional Failure rate per countries
**Business question:** The query shows the regional performance of the application so the leadership can better understand their regional impact.

```sql
SELECT
    client_country AS region,
    reaction_status,
    COUNT(*) AS event_count,
    ROUND(AVG(dwell_ms)) AS average_dwell_ms,
    MIN(dwell_ms) AS minimum_dwell_ms,
    MAX(dwell_ms) AS maximum_dwell_ms
FROM likes
GROUP BY client_country, reaction_status
ORDER BY region, reaction_status;
```

### 5. Two numbers in one pass
**Business question:** For each producer, compute the total number of events and the total number of events classified as failures, in a single pass over the event table, without a WHERE clause filtering the whole query.

```sql
SELECT
    p.post_id,
    p.post_title,
    COUNT(*) AS total_events,
    SUM(CASE
            WHEN l.reaction_status = 'flagged' THEN 1
            ELSE 0
        END) AS failure_events
FROM likes AS l
JOIN posts AS p ON p.post_id = l.post_id
GROUP BY p.post_id, p.post_title
ORDER BY failure_events DESC;

```

### 6. Subtotals and a grand total
***Business question:*** The regional director wants subtotals per region and a platform grand total, not the detail rows.

```sql
SELECT
    CASE
        WHEN GROUPING(client_country) = 1 THEN 'PLATFORM GRAND TOTAL'
        ELSE client_country
    END AS region,
    COUNT(*) AS total_events,
    SUM(CASE WHEN reaction_status = 'flagged' THEN 1 ELSE 0 END)
        AS failure_events
FROM likes
GROUP BY ROLLUP (client_country)
HAVING GROUPING(client_country) = 1
    OR GROUPING(client_country) = 0
ORDER BY GROUPING(client_country), client_country;

```

### 7. A two-step pipeline
***Business question:***  Among authors with at least 18 recorded view events,
how many qualify, and what is their average producer-level viewing-time average

```sql

WITH post_performance AS (
    SELECT
        post_id,
        COUNT(*) AS event_count,
        SUM(CASE
                WHEN reaction_status = 'flagged' THEN 1
                ELSE 0
            END) AS failure_events
    FROM likes
    GROUP BY post_id
)
SELECT
    COUNT(*) AS high_volume_posts,
    ROUND(
        AVG(100.0 * failure_events / NULLIF(event_count, 0)),
        2
    ) AS baseline_avg_failure_rate_pct
FROM post_performance
WHERE event_count >= 18;

```

## Unit 6 Engagement Analytics

In this unit, a **producer** is a post, an **event** is a recorded like, and the **actor** is the user who liked the post. The engagement metric is dwell time in milliseconds.

### Before running the queries

The scripts use unqualified table names and expect the following analytics columns. Select the schema containing these tables or compatible views before running the scripts. The installation DDL above uses different identifiers and stores viewing time separately in `dwell_ms`. Running that DDL alone will not supply the event-level dwell time these queries require.

| Table | Columns used by Unit 6 |
|---|---|
| `likes` | `like_id`, `post_id`, `user_id`, `liked_at`, `dwell_ms` |
| `posts` | `post_id`, `post_title` |
| `users` | `user_id`, `user_name` |

### 6.1 Compare like events and rank posts

[Q6_1.sql](Q6_1.sql) answers three questions:

- **How unusual was this event?** `AVG(dwell_ms) OVER (PARTITION BY post_id)` places the post average beside each like. Subtracting the average from the event's dwell time gives a signed difference in milliseconds. The companion `GROUP BY` query returns one row per post with likes and shows its average and event count.
- **Which posts received the most likes?** The leaderboard includes posts with zero likes. For counts of 10, 10, and 8, `RANK()` returns 1, 1, 3 and `DENSE_RANK()` returns 1, 1, 2. `ROW_NUMBER()` assigns separate positions, using post ID to break ties. The proposed *Top Posts This Week* feature would use `RANK()` to give tied posts equal standing. The supplied query counts likes across the full dataset.
- **Which posts fall in the highest-volume band?** `NTILE(4)` splits posts ordered by like count into four bands as evenly as possible. Band 1 contains the highest counts. The output flags equal counts that cross a band boundary.

### 6.2 Track changes between events

| Report in [Q6_2.sql](Q6_2.sql) | How to read it |
|---|---|
| Neighboring events | For post 3, `LAG` and `LEAD` show the previous and next dwell times. A positive delta means dwell time increased since the preceding like. The first event has no previous value and the last has no next value. Change the post ID to inspect another post. |
| Platform progress | A running sum tracks cumulative dwell time against a target of 1,000,000 ms. A moving average smooths the current event and up to six preceding events. Both windows order likes by timestamp, then by like ID to resolve ties. |
| Gaps in recorded likes | The query lists intervals of at least seven days between consecutive likes on the same post. Check collection coverage and delayed records before attributing a gap to a pause in engagement. |

### 6.3 Build engagement reports

[Q6_3.sql](Q6_3.sql) produces two reports:

1. **Top three events per post.** Each post contributes up to three likes, ordered by dwell time from highest to lowest, with missing values last. Timestamp and like ID break ties. `FIRST_VALUE` places the post's best dwell time alongside each selected event.
2. **Month-over-month engagement.** A calendar spans the first through last recorded like month. Each row compares the month's like count and average dwell time with the preceding calendar month. Months with no recorded likes receive a zero count, a `NULL` average and a missing-month flag. Percentage change is `NULL` when the prior value is missing or zero.

The [Unit 6 analysis notes](unit6.md) explain the choice of a seven-event smoothing window and a three-item leaderboard. For a sharp monthly change, first check data coverage, then compare engagement per active user or post to see whether a change in the active population explains it.

### 6.4 Finding for leadership

**The failure trend remains undetermined.** The Unit 6 reports measure recorded likes and dwell time. Neither metric identifies a failed operation. Unit 4 counted flagged reactions as failures for its own analysis. Before reporting a failure trend to leadership, confirm which outcome represents an operational failure and whether it was recorded consistently across the months being compared. See the [closing memo](unit6-finding.md).


## Video of queries demonstration
 This link will take you the video produced for the unit6 demonstration: https://bostonu.zoom.us/rec/share/-KzzH0g5mXWl-GLUezrb27Fiz0tq4n3vkZkW_fWsWN0pi_TfpsIvyAHjrXbWfspS.hfSi9xzSEUU1NdYo?startTime=1796933070000

Passcode: &#oz&5=L

