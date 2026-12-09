# Format Data

This guide describes the data files and variables used by epiviewVPD. The core
dashboard requires the following data files: `counties.csv`, `schools.csv`, and `cases.csv`; 
additional files support optional features described in the [Additional
Features](adding-more.md) guide.

The instructions use the `app_data` folder and `my_settings.R` file described
in the [Use your own data](../README.md#create-an-rstudio-project) section of the README. 

For a direct example of the correct format for the data, users can review the 
artificial data included in the epiviewVPD package. To view these, run the 
following code in the R Console:

```r
library(epiviewVPD)
example_data_dir()         # the three core files and county boundaries
example_data_dir("full")   # every file
```

## Data files

| File | One row per | Description | Purpose |
|---|---|---|---|
| `counties.csv` | County | County-level vaccination coverage map | Provides county geographic information and county vaccination coverage |
| `schools.csv` | School | School-level vaccination coverage map and tables | Provides each school’s location, enrollment, vaccination coverage, and optional school details |
| `cases.csv` | County and year | Surveillance map, table, and charts with past cases | Provides the county location and total number of historical cases |
| `facilities.csv` | Child care program | [Child care](adding-more.md#child-cares) vaccination coverage map and tables | Provides each child care program’s location, enrollment, and vaccination coverage |
| `grades.csv` | School and grade | [Grade-level vaccination coverage](adding-more.md#grade-level-coverage) tables and figures | Provides enrollment and vaccination coverage by grade within each school |
| `districts.csv` | School district | [School districts](adding-more.md#school-districts) vaccination coverage map and tables | Provides district-level enrollment and vaccination coverage, linked to schools and district boundaries by `district_id` |
| `healthcare_centers.csv` | Healthcare location | [Proximity map tab](adding-more.md#proximity-search) to identify nearby healthcare clinics | Provides names and locations of healthcare facilities displayed on the proximity map |
| `county_boundaries.geojson` | County | Optional county boundaries; downloaded from the U.S. Census if omitted | Defines county shapes used to draw maps and match data records to counties |
| `district_boundaries.geojson` | School district | Optional school district boundaries; downloaded from the U.S. Census if omitted | Defines school district shapes used to draw maps and match district data by `district_id` |

For missing files, data errors, and warnings, see the
[Troubleshooting guide](troubleshooting.md#data-errors).

## File specifications

### `counties.csv`

One row per county for one reporting period.

| Variable | Requirement | Description |
|---|---|---|
| `county_fips`, `county_name` | At least one | County code or name; each row requires at least one |
| `enroll` | Required | Number of students enrolled |
| `full_vax_pct` | Required | Percentage of students fully vaccinated |
| `full_vax` | Optional | Number fully vaccinated; used to calculate the statewide rate above the county map |
| `students_of_color_pct` | Optional | Percentage of students of color |
| `frl_eligible_pct` | Optional | Percent eligible for free or reduced-price meals |
| `reporting_status` | Optional | `reported` or `not_reported` |

The following example shows `counties.csv` with the required variables. Each
row is one county:

| county_name | enroll | full_vax_pct |
|---|---|---|
| Abbotsmere | 1528 | 92.5 |
| Alderfield | 2850 | 84.8 |
| Alderglade | 4065 | 92.7 |

Optional variables are added as additional columns. Enter percentages from 0
to 100, such as `92.5`. A value of `0.925` is interpreted as less than 1%.

### `schools.csv`

One row per school.

| Variable | Requirement | Description |
|---|---|---|
| `school_id` | Required | Unique ID for each school. Used by the interactive dashboard to identify the selected school, and to link to `grades.csv` when it is included |
| `school_name` | Required | School name to display |
| `latitude`, `longitude` | Required | Coordinates in decimal degrees. Required to place the school on the map |
| `enroll` | Required | Number of students enrolled |
| `full_vax_pct` | Required | Percentage of students fully vaccinated |
| `county_fips`, `county_name` | Optional | School's county; determined from coordinate if neither fips or name are included |
| `school_type` | Optional | A label such as `Public`, `Private`, or `Charter` |
| `full_vax` | Optional | Number fully vaccinated |
| `partial_vax` | Optional | Number partly vaccinated or with no doses |
| `partial_vax_pct` | Optional | Percentage partly vaccinated or with no doses |
| `medical_pct` | Optional | Percentage with medical exemptions |
| `nonmedical_pct` | Optional | Percentage with nonmedical exemptions |
| `grade_range` | Optional | A label such as `K-5`, shown in the school map pop-up |
| `district_id` | Optional | School's district; blank if the school does not belong to any district |
| `home_languages` | Optional | Languages spoken at home, such as `"English, Spanish"` (in quotes, because of the comma). Shown in the school details panel |
| `contact_info` | Optional | Contact information for the school administration, such as an email address. Displayed in the proximity search |
| `address` | Optional | School address, used to differentiate between schools with the same name |
| `reporting_status` | Optional | `reported` or `not_reported` |

The following example shows `schools.csv` with the required variables. Each
row is one school:

| school_id | school_name | latitude | longitude | enroll | full_vax_pct |
|---|---|---|---|---|---|
| S00002 | Foxbrook Middle School | 49.297107 | -112.523407 | 553 | 93.1 |
| S00011 | Glenford Elementary | 48.571342 | -111.741229 | 1309 | 59.3 |
| S00013 | Silverfield Elementary | 48.745945 | -111.574723 | 746 | 92.8 |

Enter `latitude` and `longitude` in decimal degrees, as in the example, not in
degrees and minutes. Longitudes in the United States are negative. Optional
variables are added as additional columns.

### `cases.csv`

One row per county and year. If the optional `age_group` variable is
included, one row per county, year, and age group.

| Variable | Requirement | Description |
|---|---|---|
| `county_fips`, `county_name` | One of them | County code or name; each row requires at least one |
| `year` | Required | Calendar year; cannot be blank |
| `n_cases` | Required | Number of cases |
| `age_group` | Optional | A label such as `0-4` or `Unknown` |

The following example shows `cases.csv` with the optional `age_group`
variable. Each row is the number of cases in one county, in one year, in one
age group:

| county_name | year | n_cases | age_group |
|---|---|---|---|
| Quillcrest | 2023 | 2 | 0-4 |
| Quillcrest | 2023 | 1 | 5-11 |
| Quillcrest | 2024 | 3 | 0-4 |
| Elderdale | 2023 | 1 | Unknown |

The following example shows the same cases without the optional `age_group`
variable, with one row per county and year:

| county_name | year | n_cases |
|---|---|---|
| Quillcrest | 2023 | 3 |
| Quillcrest | 2024 | 3 |
| Elderdale | 2023 | 1 |

Each year is a separate row, not a separate column. A county and year with no
cases does not need a row; by default, it is treated as having zero cases (see
**Missing records** below).

- **Unique records:** Do not include multiple rows for the same county, year,
  and age group.
- **All-ages totals:** Do not include all-ages totals alongside age-group rows.
  Rows are summed, so totals would count cases twice. If the data is not
  stratified by age, omit `age_group`.
- **Age-group labels:** Use consistent labels. For example, `0-4` with a hyphen
  and `0–4` with a long dash are treated as different groups.
- **Missing records:** By default, a county and year without a row is treated
  as having zero cases. If missing records represent places that did not
  report, change `case_data = list(missing_records = "zero"),` to `case_data =
  list(missing_records = "unknown"),` in `my_settings.R`. A blank `n_cases` is
  always treated as unknown.
- **Age-group order.** Groups sort by their first number. To set the order
  yourself, change `case_age_groups = NULL,` in `my_settings.R` to list every
  group: `case_age_groups = c("0-4", "5-17", "18+", "Unknown"),`. This must
  include all age groups in `cases.csv`, or else the dashboard does not run.
- **Years.** The dashboard displays every year from the first to the last in
  `cases.csv`. To change the years on the map slider, change `case_years =
  NULL,` in `my_settings.R`, giving all three values: `case_years = list(min =
  2015, max = 2025, selected = c(2020, 2025)),`.

### `facilities.csv`

One row per child care program.

| Variable | Requirement | Description |
|---|---|---|
| `facility_id` | Required | A unique ID, such as a child care license number |
| `facility_name` | Required | The facility name to display |
| `latitude`, `longitude` | Required | Decimal degrees. Leave both blank for a facility with no known location |
| `enroll` | Required | Number of children enrolled |
| `full_vax_pct` | Required | Percent fully vaccinated among eligible children |
| `full_vax` | Optional | Number fully vaccinated |
| `enroll_eligible` | Optional | Number of children old enough for the vaccine. Fills the "MMR Eligible" column in the child care table, which shows `NA` without it. If every enrolled child is eligible, use the same number as `enroll` |
| `county_fips`, `county_name` | Optional | The facility's county. Found from the coordinates if both are blank |
| `reporting_status` | Optional | `reported` or `not_reported` |

The following example shows `facilities.csv` with the required variables.
Each row is one child care program:

| facility_id | facility_name | latitude | longitude | enroll | full_vax_pct |
|---|---|---|---|---|---|
| 746141 | Prairie Early Learning | 48.860284 | -112.015938 | 29 | 86.4 |
| 601743 | Brookside Family Child Care | 49.176601 | -111.990951 | 81 | 87.1 |
| 255729 | Bearhaven Learning Center | 48.854521 | -113.315535 | 171 | 84.3 |

Enter `latitude` and `longitude` as in `schools.csv`. Optional variables are
added as additional columns.

### `grades.csv`

One row per grade in each school. Don't include an all-grades row.

| Variable | Requirement | Description |
|---|---|---|
| `school_id` | Required | Must match a `school_id` in `schools.csv` |
| `grade` | Required | `K` or `0` for kindergarten (pick one), then `1` through `12` |
| `enroll` | Required | Number enrolled in that grade |
| `full_vax_pct` | Required | Percent fully vaccinated in that grade |
| `full_vax` | Optional | Number fully vaccinated |
| `partial_vax_pct` | Optional | Percent partially vaccinated or with no doses |
| `medical_pct`, `nonmedical_pct` | Optional | Percent with medical or nonmedical exemptions |
| `reporting_status` | Optional | `reported` or `not_reported` |

The following example shows `grades.csv` with the required variables for one
high school. Each row is one grade in one school:

| school_id | grade | enroll | full_vax_pct |
|---|---|---|---|
| S00003 | 9 | 262 | 85.0 |
| S00003 | 10 | 277 | 91.5 |
| S00003 | 11 | 293 | 78.9 |
| S00003 | 12 | 303 | 91.7 |

Each school has one row for each grade it serves. The `school_id` matches the
school's `school_id` in `schools.csv`. Optional variables are added as
additional columns.

### `districts.csv`

One row per school district.

| Variable | Requirement | Description |
|---|---|---|
| `district_id` | Required | A unique ID that matches the boundaries and `schools.csv` |
| `district_name` | Required | The district name to display |
| `enroll` | Required | Number of students enrolled |
| `full_vax_pct` | Required | Percent fully vaccinated |
| `full_vax` | Optional | Number fully vaccinated |
| `reporting_status` | Optional | `reported` or `not_reported` |

The following example shows `districts.csv` with the required variables. Each
row is one school district:

| district_id | district_name | enroll | full_vax_pct |
|---|---|---|---|
| 0001 | Sample School District 0001 | 1355 | 87.9 |
| 0002 | Sample School District 0002 | 1555 | 92.9 |
| 0003 | Sample School District 0003 | 613 | 68.5 |

Keep any leading zeros in `district_id` (`0001`, not `1`). The artificial data
uses its own district boundaries, so its IDs are short; with Census boundaries,
`district_id` is the 7-character Census district code (see [School districts
matching](#school-districts-matching)). Optional variables are added as
additional columns.

### `healthcare_centers.csv`

One row per location.

| Variable | Requirement | Description |
|---|---|---|
| `name` | Required | The facility name to display |
| `latitude`, `longitude` | Required | Decimal degrees. Can't be blank |

The following example shows `healthcare_centers.csv`. Each row is one
healthcare location:

| name | latitude | longitude |
|---|---|---|
| Sample Health Center 01 | 47.857574 | -113.187721 |
| Sample Health Center 02 | 44.835665 | -113.721134 |
| Sample Health Center 03 | 48.705036 | -113.280368 |

Enter `latitude` and `longitude` as in `schools.csv`.

### `county_boundaries.geojson`

| Property | Needed? | What to put in it |
|---|---|---|
| `county_name` | Required | County name, different for each county |
| `county_fips` | Optional | County code as text. Needed if your CSV files use `county_fips` |

### `district_boundaries.geojson`

| Property | Needed? | What to put in it |
|---|---|---|
| `district_id` | Required | District ID, different for each district |

## General formatting requirements

- Save CSV files with a header row. UTF-8 encoding is recommended. Files saved
  in another encoding can still load, but the dashboard issues a warning to
  check accented names.
- File and variable/column names must match the names in this guide exactly,
  including capitalization.
- Include all **required** columns. **Optional** columns may be omitted.
- **Leave unknown values blank** while retaining the variable. IDs and names
  cannot be blank.
- Extra columns are ignored, but every column must have a nonblank header

| Value | Format |
|---|---|
| IDs | Text. Preserve leading zeros, such as `01001`; they are not added automatically. Excel may remove them. |
| Counts | Nonnegative whole numbers without commas, such as `1250` |
| Coverage percentages (`full_vax_pct`, `partial_vax_pct`, `medical_pct`, `nonmedical_pct`) | Values from `0` to `100`: `92.4`. A trailing `%` is allowed. A value of `0.924` is interpreted as less than 1%. |
| Demographic percentages (`students_of_color_pct`, `frl_eligible_pct`) | Numeric values from `0` to `100`, without `%` signs or ranges. |
| Latitude, longitude | Decimal degrees: `44.95`, `-93.09`. Both are required for schools. Both may be blank for a child care program with no known location. |
| Years | Whole calendar years, such as `2024` |

### Missing, zero, and withheld values

Use `0` for a true zero and leave unknown or withheld values blank.

If the data uses characters for withheld (or redacted) values, such as `*`,
`S`, or `NA`, specify them in the `suppression` setting of `my_settings.R` (see [Withheld
and missing values](settings.md#withheld-and-missing-values)). For example,
replace:

```r
redacted_codes = character(0),
```

with:

```r
redacted_codes = c("*", "S", "NA"),
```

These codes are treated as blank. Other text in a numeric column, such as
`N/A`, stops the dashboard.

Ranges such as `>95` are displayed as entered. For map coloring, the dashboard
assigns a value one percentage point beyond the stated threshold: `>95` is
treated as 96, and `<5` as 4. To change this offset, update `blurred_offset =
1` in `my_settings.R`.

### Reporting status

The files `counties.csv`, `schools.csv`, `facilities.csv`, `grades.csv`, and
`districts.csv` may include a `reporting_status` variable. For this variable,
enter `reported`, `not_reported`, or leave it as a blank value.

For a row marked `not_reported`, vaccination values are displayed as unknown
while the name and enrollment are retained. Reporting status applies within
each file: marking a school as `not_reported` in `schools.csv` will not remove
or modify its corresponding rows in `grades.csv` where grade-level enrollment
counts may be stored.

### Coverage percentages and counts

Enter `full_vax_pct` as reported; the dashboard does not recalculate it from
provided enrollment and vaccination counts.

The statewide rate displayed above the county map is the sum of `full_vax`
divided by the sum of `enroll`. Both columns need to be filled in for every
county; it reads "Unknown" if some entries are blank.

## County matching

The dashboard matches records to counties in the following order:

- `county_fips`, using an exact match.
- `county_name`, ignoring capitalization.
- Latitude and longitude, for schools and child cares when both county
  variables are blank.

An unmatched `county_fips` stops the dashboard; it does not fall back to the
`county_name`. Specify the county for schools near a county line, where
coordinates may place a school in the wrong county.

- **Census boundaries:** `county_fips` is the 5-character code (`"01001"`).
  `county_name` is the Census name without "County". Where a city and county
  share a name, such as Baltimore, MD, `Baltimore` is the county and `Baltimore
  city` is the city.
- **Custom boundaries:** Use the names or codes in the boundary file.

Each county may appear in `counties.csv` only once. A county with no row shows
unknown coverage.

## School districts matching

`district_id` must match exactly in `districts.csv`, `schools.csv`, and the
district boundaries. Districts are not matched by name.

- Census boundaries use the 7-character district code from the U.S. Census.
- Custom boundaries may use any text ID that matches across files, such as
  `"0001"`.
- A `districts.csv` ID with no boundary stops the dashboard. A boundary with no
  row shows unknown coverage.
- A school with a blank `district_id` has no district. It still shows in county
  maps, tables, and reports.
- A `district_id` that matches nothing gives a warning.

## Boundary files

**Census boundaries.** If you don’t include your own boundary files, epiviewVPD
will download them from the U.S. Census based on the state specified in the
geography line of `my_settings.R` (see [Configure
Settings](settings.md)). This also includes an option to
select the type of school district boundaries (`"unified"`, `"elementary"`, or
`"secondary"`) and the specific Census year:

```r
geography = list(state = "WI", district_type = "unified", year = 2023),
```

**Your own boundaries:** If a boundary file is included in your `app_data`
folder, epiviewVPD will use this instead of downloading boundaries from the
U.S. Census.

A boundary file needs:

- One shape per county or district, with no repeats.
- Valid Polygon or MultiPolygon shapes.
- Coordinates in longitude and latitude (EPSG:4326). A file in another
  coordinate system is converted if the file says which one it uses.
- Properties required for [county](#county_boundariesgeojson) and
  [district](#district_boundariesgeojson) boundary files are listed above.

### Convert a shapefile

It’s recommended for epiviewVPD users to utilize the option for downloading
county and district boundary data from the U.S. Census. If you prefer to
utilize your own shapefile data, ensure the shapefile is converted to a GeoJSON
file (`4326` instructs R to convert to the appropriate geocoordinate reference
system):

```r
bounds <- sf::st_read("my_counties.shp")
bounds <- sf::st_transform(bounds, 4326)
# Replace NAME with the column that holds your county names.
names(bounds)[names(bounds) == "NAME"] <- "county_name"
sf::st_write(bounds, "app_data/county_boundaries.geojson", delete_dsn = TRUE)
```
