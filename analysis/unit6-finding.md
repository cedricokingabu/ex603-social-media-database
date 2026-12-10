# Unit 6 Finding: Closing Memo

## To: Leadership
## Subject: Failure trend and next-quarter recommendation

### Is the failure problem getting better or worse?

**The trend cannot be determined from the data analyzed so far.** The available platform fields I have examined describe like events and dwell time; they do not identify failed operations. A change in likes or dwell time is not evidence that failures increased or decreased. This query reports engagement activity, not failures. Its results therefore cannot support a claim that the failure problem is improving or worsening.



## Task 6.4: The closing memo
### Reflection

In my social platform analysis, a useful reporting question is: **For each like event, was its `dwell_ms` above or below the average dwell time for that post?** The answer should include the event’s timestamp, the user who generated it, its dwell time, and the post’s average, so an analyst can identify unusual events without losing the surrounding detail.

A window function makes this straightforward. `AVG(dwell_ms) OVER (PARTITION BY post_id)` calculates an average for each post and places that value beside every like event for that post. Each event remains a separate row, making it easy to compare its metric with the post-level average or filter for events that differ substantially.

A `GROUP BY post_id` query alone cannot answer the question in the same result: it collapses all likes for each post into one row. That summary can show the average, but it loses each event’s timestamp, actor, and individual dwell time. It is possible to calculate the grouped averages and join them back to the event table, but that requires an extra query step and join. The window function expresses the comparison more directly while preserving the event-level data.

