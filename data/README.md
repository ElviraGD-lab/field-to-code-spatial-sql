# Data passport

Small files that the lessons load are stored in this folder. Larger datasets are not stored here: they will be published as an open **data package** on Zenodo, with a DOI. This file says, for every dataset the book uses, where it comes from, under which licence, when it was prepared and how to get it again.

The working coordinate system of the book is **ETRS89 / UTM zone 30N (EPSG:25830)**.

Status of each entry: **checked** (source, licence and file verified) or **to check** (to be verified before the first lesson that uses it).

| Dataset | Source | Licence and attribution | Downloaded | Chapters | Status |
|---|---|---|---|---|---|
| 112 Asturias incidents related to trees and power lines, by day, municipality (concejo), locality and type, 15 June 2012 – 19 November 2026 (32,847 rows, 35,461 incidents) | Servicio de Emergencias del Principado de Asturias (SEPA), extraction of 19 November 2026, released on request (access to public information) | reuse allowed with the attribution «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.» and without distorting the meaning of the data: these are calls to 112 and incidents handled, not verified damage | 2026-11-24 | 1– | checked |
| Population of the municipalities of Asturias by sex, 1996–2026 (INE table 2886, «Asturias: Población por municipios y sexo», Padrón municipal; 1 January of each year, 1 May for 1996; no figures for 1997) | Instituto Nacional de Estadística (INE), https://www.ine.es/jaxiT3/Tabla.htm?t=2886 | CC BY 4.0; attribution for derived data: «Elaboración propia con datos extraídos del sitio web del INE: www.ine.es» | 2026-12-16 | 3– | checked |
| Fire hotspots detected by VIIRS on Suomi NPP over Spain, 2025 (NASA FIRMS, yearly country file; 30,751 detections; one row is a pixel of about 375 m in one overpass) | NASA FIRMS, https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv | open data; acknowledgement: «We acknowledge the use of data and/or imagery from NASA's Fire Information for Resource Management System (FIRMS) (https://earthdata.nasa.gov/firms), part of NASA's Land, Atmosphere Near real-time Capability for Earth observations (LANCE) (https://earthdata.nasa.gov/lance) and NASA's Earth Science Data and Information System (ESDIS).» | 2026-12-23 | 6– | checked |
| Towers, spans and sections of the 400 kV line at the Pajares pass (33 towers, 34 spans, 5 sections) | Pajares project: OpenStreetMap topology, positions checked on PNOA orthophoto and LiDAR | contains information from OpenStreetMap, © OpenStreetMap contributors, available under the Open Database Licence (ODbL 1.0); tower heights derived from PNOA LiDAR, «Obra derivada de LiDAR-PNOA-cob3 2022-2025 CC-BY 4.0 scne.es»; ground elevations and slopes derived from MDT02, «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es» | 2026-10-17 | 9– | checked |

## Files in this folder

### `sepa_112_trees_powerlines_2012_2026.csv` — 112 Asturias incidents (part I and later)

32,847 rows and a header row; separator `;`; UTF-8 with a byte order mark; dates as `DD/MM/YYYY`. The file is kept exactly as SEPA delivered it (SHA-256 `4d9284d22c24471165e1af2bd80f72f6340c844b9fc2b10b5ff205e77c4f893f`): the lessons show how to load such a file as it is.

| Column | Meaning |
|---|---|
| `Fecha` | day of the incidents, `DD/MM/YYYY` |
| `Concejo` | municipality of Asturias (78) |
| `Localidad` | locality as written by the 112 operator; often empty; not normalised |
| `Tipo de incidencia` | one of five types: `Caída de árbol`, `Árbol o rama sobre vía o vehículo`, `Árbol o rama sobre tendido eléctrico`, `Caída de tendido eléctrico o poste`, `Falta de suministro eléctrico` |
| `Número de incidencias` | number of incidents of that type on that day in that place |

How to read it: these are calls to 112 and incidents handled, not verified damage. One incident can appear under more than one type. `Falta de suministro eléctrico` covers only the cases reported to 112, not all power cuts. No time of day, road or coordinates. Attribution in every product made with these data: «Fuente: Servicio de Emergencias del Principado de Asturias (SEPA) – 112 Asturias. Extracción de 19/11/2026.»


### `ine_population_asturias.csv` — population of the municipalities (part I and later)

7,347 rows and a header row (7,348 lines); separator `;`; UTF-8 with a byte order mark; Windows line ends. The file is kept exactly as downloaded from https://www.ine.es/jaxiT3/files/t/es/csv_bdsc/2886.csv on 16 December 2026 (SHA-256 `d0b62d03bbe380e1432a803fcd188772d989e0dd5fac343d527ee4dab4f682e0`). INE adds a new year once its figures are approved, so the numbers of the lessons match this copy, not necessarily today's file.

| Column | Meaning |
|---|---|
| `Municipios` | INE code and name in one cell, e.g. `33001 Allande`; the row `33 Asturias` is the province total |
| `Sexo` | `Total`, `Hombres`, `Mujeres`: the same people three times |
| `Periodo` | year, 1996–2026 |
| `Total` | inhabitants, with a dot as thousands separator (`1.476`); empty for 1997 |

Checks: 78 municipalities plus the province row; sum of the municipalities = province total in every year with figures (2026: 1,021,412).


### `viirs-snpp_2025_Spain.csv` — fire hotspots over Spain, 2025 (part II; not stored here)

The reader downloads this file from NASA FIRMS, as lesson 6.1 shows: https://firms.modaps.eosdis.nasa.gov/data/country/viirs-snpp/2025/viirs-snpp_2025_Spain.csv. The copy used for the numbers of the lessons was downloaded on 23 December 2026: 2,407,569 bytes, 30,751 rows and a header row, comma-separated, SHA-256 `5d0fdaf6fb9cfe64240c6bcf9e9ddc005daba0f4ab91f753488ff6e823ed439f` (the file on the server was last changed on 10 October 2026). If NASA updates the file, the numbers can differ slightly; the SHA-256 tells whether a copy is the same.

| Column | Meaning |
|---|---|
| `latitude`, `longitude` | centre of the nominal 375 m fire pixel, degrees, WGS 84 (EPSG:4326) |
| `acq_date`, `acq_time` | date and time (UTC, `HHMM`) of the satellite overpass |
| `confidence` | `l` low, `n` nominal, `h` high |
| `frp` | fire radiative power of the pixel, MW |
| `daynight` | `D` day, `N` night |
| `type` | inferred hot spot type: `0` presumed vegetation fire, `2` other static land source, `3` offshore (all rows of this file: 27,444 / 3,292 / 15) |
| other columns | `bright_ti4`, `bright_ti5`, `scan`, `track`, `satellite`, `instrument`, `version` (all rows: `2`, standard processing) |

Attribution in every product made with these data: the FIRMS acknowledgement above.


### `towers.csv` — towers of the 400 kV line (part III)

33 rows, one per tower; comma-separated, first row = column names; UTF-8.

| Column | Type | Meaning |
|---|---|---|
| `label` | text | tower label, e.g. N01; unique |
| `sections` | text | section(s) of the line the tower belongs to (N, A, B, C, S); junction towers list several, e.g. `N,A,B,C` |
| `x`, `y` | numeric | ETRS89 / UTM zone 30N (EPSG:25830), metres |
| `ground_z_m` | numeric | ground elevation at the tower base from MDT02, m |
| `height_m` | numeric | tower height from the PNOA LiDAR normalised surface model, m |
| `slope_deg` | numeric | terrain slope at the tower, degrees |
| `anchor_candidate` | boolean | `true` if the tower may be an anchor (dead-end) tower, e.g. at a bend of the line |

Prepared from the Pajares project file `powerline_reference_east400_towers.csv` (2026-10-17): 8 of its 28 columns, renamed (the source column `lines` is called `sections` here: it is one line in five sections). Licence of this file: **ODbL 1.0** (it contains information from OpenStreetMap). Attribution: © OpenStreetMap contributors; «Obra derivada de LiDAR-PNOA-cob3 2022-2025 CC-BY 4.0 scne.es»; «Obra derivada de MDT02-cob2 2015-2021 CC-BY 4.0 scne.es».
