---
title: "Answers to the exercises"
---

(en-ch01-l01)=
## Lesson 1.1. How PostgreSQL works

1. **Recall.** Let's put the five levels in order, from largest to smallest: table, server, row, database, schema.

   **Answer:** server → database → schema → table → row.

2. **Write a query.** The `towers` table has a column `slope_deg`: the slope of the ground under the tower, in degrees. On paper, we write a query that shows the label and slope of the towers where the slope is more than 20 degrees. We've nowhere to run it yet, so we check the text itself.

   **Answer:** `SELECT label, slope_deg FROM towers WHERE slope_deg > 20;`

3. **Look back.** Why can't we use fire detections from the FIRMS archive without checking them?

   **Answer:** some of the detections are persistent heat sources, such as factories. Without a check, they'll end up on the map as fires.

[Back to the lesson](#en-ch01-l01-lesson)

