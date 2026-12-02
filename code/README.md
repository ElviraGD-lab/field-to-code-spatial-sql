# Code

Every lesson with code has its own script here, `chNN/NN_MM_slug.sql`: the same SQL as in the lesson, in the same order. Each script runs top to bottom in `psql` and is tested on PostgreSQL 18 with PostGIS 3.6.

Run a script from the folder of the repository:

```bash
psql -d spatial_sql -f code/chNN/NN_MM_slug.sql
```

On Windows add `-U postgres`; on Linux run it as `sudo -u postgres psql …`. The lesson gives the exact command for each system.

When the lesson itself writes the script as a file (from lesson 1.3 on), the script here is that file line for line, so the line numbers in error messages are the same as in the lesson. Scripts for lessons typed by hand (lesson 1.2) start with a short header that gives the command.

Scripts are added together with their lessons.
