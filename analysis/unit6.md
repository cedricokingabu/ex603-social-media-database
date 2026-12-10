
## Task 6.1: Compute across a window without collapsing

1. **Question**: For every like event, was its dwell_ms above or below the average dwell time for that post?

A GROUP BY post_id query returns one average per post, collapsing many like events into a single row. It therefore cannot show each event’s own dwell_ms alongside its post’s average. A window function keeps every event row:

sql

2. A **“Top Posts This Week” leaderboard** could rank posts by their number of likes. I’d use **`RANK()`** so posts with the same number of likes receive the same rank: if two posts tie for first, both are ranked 1 and the next post is ranked 3.

That makes clear the tied posts performed equally; `ROW_NUMBER()` would arbitrarily put one above the other. If the feature instead groups posts into consecutive tiers with no skipped rank numbers, **`DENSE_RANK()`** would be appropriate.



## Task 6.2: Compare each row to its neighbors

### 1.What would a large delta tell someone about your platform, and what should they do about it?
A large positive or negative delta means the producer’s `dwell_ms` changed sharply between two consecutive events. That could reflect a real change in user behavior, an unusual event, or a data-quality issue; it does **not** by itself explain why the change happened.

Check the event timestamps and raw records, then compare the change with that producer’s usual range and with other producers. If it is unexpected and sustained, investigate the relevant platform feature or data pipeline before treating it as a problem or making changes.

### 2.Why does a running total answer a question that a plain SUM cannot?
A plain `SUM()` returns **one total for the entire set** (or one total per group). It tells you how much accumulated overall, but not how the total changed from event to event.

A running total uses a window function to show the accumulated value **at each row in time order**. That lets you see when the total increased, how quickly it grew, and what it had reached at a particular point.


### 3. Why did you pick your moving-average window size? A different size tells a different story.

I chose a **7-event window** as a simple way to smooth short-term fluctuations while still showing relatively recent changes. It includes the current event and the six preceding events—not necessarily seven days. If the goal is to show a weekly trend, I’d use a time-based window instead, because events may occur irregularly.



### 4.What does a gap mean in your platform: a data quality problem, a real stop in activity, or a side effect of how events were recorded? Each needs a different response. Say which one yours is and how you know.
Based on this analysis, I would describe the gap as **a period with no recorded like events for that post**, not proof that the producer stopped or that the data is faulty. The query only compares timestamps of consecutive rows in `likes`; it cannot explain why no events appear between them. Since the producer here is a post, the gap means the post received no recorded likes during that interval—not that its author left the platform.

To determine the cause, I would check whether the event pipeline was collecting data reliably during that period, including possible outages or delayed records. If collection was complete, the gap likely reflects a real pause in likes; if collection was incomplete, it may be a recording or data-quality issue.



## Task 6.3: Build the reporting patterns

### 1. Name the feature in your platform that top-N would power. Explain why three is the right number, rather than one or ten.
A **“Top Posts This Week”** section could use a top-3 ranking by number of likes. Three gives users a quick view of several popular posts without taking over the page; one offers little variety, while ten may add clutter and make the section less scannable.

Three is a practical product choice, not a conclusion from the data. I’d validate it with user feedback or an experiment comparing engagement with top-1, top-3, and top-10 lists.

### 2. What would a large month-over-month change mean in your domain, and what should someone do about it? A number nobody acts on is not a metric.
For this platform, a large month-over-month change in **likes or `dwell_ms`** could indicate a meaningful shift in engagement—but it could also result from seasonality, a change in the number of active posts or users, or missing event data.

I’d first verify that data collection and definitions stayed consistent, then compare **rates per active user or post**, not just raw totals. If the change is real, investigate which producers, content, or user groups drove it and decide whether to respond—for example, address a drop in engagement or learn from a sustained increase. A large change is a signal to investigate, not an explanation by itself.




