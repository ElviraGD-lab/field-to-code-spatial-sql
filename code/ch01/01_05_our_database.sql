-- Lesson 1.5. Our database
--
-- Step 1 runs while connected to the database postgres, once per server:
--   CREATE DATABASE pajares;
-- A second run answers with error 42P04 (duplicate_database), so it is kept as a comment here.
--
-- Everything below runs while connected to the database pajares.
-- IF NOT EXISTS makes the command safe to repeat: the second time the server only gives a notice.

CREATE EXTENSION IF NOT EXISTS postgis;

SELECT postgis_full_version();
