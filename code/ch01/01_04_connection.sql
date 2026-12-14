-- Lesson 1.4. The connection
-- Run in DBeaver connected to any database of the server (in the lesson: postgres).
-- Each note answers with a table.

SELECT 1 + 1;

SELECT 1 + 1 AS answer;

SELECT version();

-- A broken note, kept as a comment: the server answers with error 42601 (syntax_error).
-- SELECT 1 +;

-- Task
SELECT 7 * 24 AS hours_per_week;
