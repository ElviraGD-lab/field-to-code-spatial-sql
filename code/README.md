# Code

Every lesson with code has its own script here, `chNN/NN_MM_slug.sql`: the same SQL as in the lesson, in the same order. Each script runs top to bottom in `psql` and is tested on PostgreSQL 18 with PostGIS 3.6.

Run a script from the folder of the repository:

```bash
psql -d spatial_sql -f code/chNN/NN_MM_slug.sql
```

On Windows add `-U postgres`; on Linux run it as `sudo -u postgres psql …`. The first lines of every script give the exact command for each system.

Scripts are added together with their lessons.
