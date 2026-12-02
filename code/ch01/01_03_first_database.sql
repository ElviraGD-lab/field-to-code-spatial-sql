-- Lesson 1.3. Our first database

-- Stop at the first error
\set ON_ERROR_STOP on

-- Databases on the server before we start
\l

-- Create the database of our project
CREATE DATABASE spatial_sql;

-- The new database is in the list
\l

-- Move into the new database and ask the server where we are
\c spatial_sql
SELECT current_database();
