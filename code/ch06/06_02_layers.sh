#!/bin/zsh
# Lesson 6.2. Layers come into the database
# The Terminal commands of the lesson, in the lesson's order (Mac, Postgres.app).
# Run them from the data folder of the book: cd ~/projects/spatial-sql-lessons/data
# The SQL checks of the lesson are in 06_02_layers.sql (DBeaver).
#
# Section 1, once per computer (from the Postgres.app documentation):
#   sudo mkdir -p /etc/paths.d && echo /Applications/Postgres.app/Contents/Versions/latest/bin | sudo tee /etc/paths.d/postgresapp
# then close Terminal and open it again.

which ogr2ogr
ogr2ogr --version

# ===== Section 2
ogrinfo lineas_limite.gpkg

# ===== Section 3
ogrinfo -so -nomd lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89

# ===== Section 4
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign

# ===== Section 5
# Without -overwrite a second run appends the same 8132 rows again (16264 rows).
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" lineas_limite.gpkg recintos_municipales_inspire_peninbal_etrs89 -nln municipalities_ign -overwrite

# ===== Section 6
ls mfe_principadodeasturias
cat mfe_principadodeasturias/MFE_12.prj
ogrinfo -so -nomd mfe_principadodeasturias/MFE_12.shp MFE_12

# ===== Section 7
# Fails on purpose: numeric field overflow (column shape_area, declared width 19.11 in the .dbf).
# ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" mfe_principadodeasturias/MFE_12.shp -nln forest_mfe25 -lco GEOMETRY_NAME=geom
ogr2ogr -f PostgreSQL PG:"host=localhost port=5432 dbname=pajares user=postgres" mfe_principadodeasturias/MFE_12.shp -nln forest_mfe25 -lco GEOMETRY_NAME=geom -lco PRECISION=NO

# ===== Programmer's tricks
ogrinfo PG:"host=localhost port=5432 dbname=pajares user=postgres"
