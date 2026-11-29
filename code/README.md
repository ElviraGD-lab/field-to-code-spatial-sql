# Code

Every SQL block of the book is in a script here. Each script runs top to bottom in `psql` on PostgreSQL 18 with PostGIS, and it is the same code as in the lesson, in the same order.

- Chapters 1 and 2 and lesson 3.1: one script per chapter, `chNN_slug.sql`.
- From lesson 3.2 on: one script per lesson, `chNN/NN_MM_slug.sql`.

Run a script from the folder of the repository:

```bash
psql -d spatial_sql -f code/ch03/03_02_top_height.sql
```

On Windows add `-U postgres`; on Linux run it as `sudo -u postgres psql …`. The first lines of every script give the exact command for each system.
