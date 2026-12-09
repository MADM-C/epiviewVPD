<!--
Website home page. Only the website uses this file: README.md is the page
shown on GitHub and does not change the website, and this file does not
change README.md. The guides (guides/) are shared by both.

After editing, rebuild the website with source("pkgdown/build-site.R") and
commit docs/ together with this file.

Boxes: the text between a "::: name" line and a ":::" line gets a special
look. Leave an empty line above each "::: name" line and below each closing
":::" line, or the ::: shows up as text on the page.
  ::: ev-lead                    larger introduction text
  ::: ev-repo                    GitHub repository button
  ::: ev-callout                 callout box
  ::: {.ev-callout .ev-start}    the "Start here" box
Copy the <p class="ev-callout-label"> line and the button line as they are,
changing only the words.

Links: write links to guides as in README.md, (guides/settings.md), and
links to pages only the website has as (pages/name.md); the build turns them
into website links. The first list of guide links
("- **[Title](guides/name.md):** text") is shown as cards.

Headings: the Start here box and the guides link to sections of this page
(Installation, Try the artificial data, Use your own data, Create an
RStudio project). If a heading is renamed or removed, the build stops and
names the link to fix.
-->

# epiviewVPD <img src="man/figures/logo.png" align="right" height="139" alt="epiviewVPD logo" />

::: ev-lead
epiviewVPD is an R package for mapping surveillance data and school vaccination
coverage data for vaccine preventable diseases (VPDs), with an option to
implement features in an interactive dashboard. It was developed by the
[Midwest Analytics and Disease Modeling Center
(MADMC)](https://www.sph.umn.edu/research/centers/midwest-analytics-and-disease-modeling/)
at the University of Minnesota School of Public Health. The package is based on
[Midwest EpiView: MMR Coverage and Measles](http://z.umn.edu/mmr-measles) and
Midwest EpiView: Chickenpox, which are dashboards displaying Minnesota
vaccination coverage and surveillance data that were designed in collaboration
with the Minnesota Department of Health.
:::

::: ev-repo
[[]{.fa-brands .fa-github aria-hidden="true"} View the GitHub repository](https://github.com/MADM-C/epiviewVPD){.btn .btn-primary .ev-repo-button}
[The code, example data files, and issue reports for epiviewVPD are in the GitHub repository.]{.ev-repo-note}
:::

::: ev-callout
<p class="ev-callout-label">Who should use epiviewVPD?</p>

epiviewVPD is primarily designed for state and local public health staff who
work with school vaccination coverage and VPD surveillance data, but the
package is available to anyone.

epiviewVPD requires R 4.5 or newer. RStudio is recommended. You can try the
package with the included artificial data or use CSV files with your own data.
A GitHub account is not required to install the R package.
:::

::: {.ev-callout .ev-start}
<p class="ev-callout-label">Start here</p>

New users should complete the following steps on this page, in order,
before using the separate guides:

1. **[Installation](#installation):** check the requirements and install epiviewVPD.
2. **[Try epiviewVPD with artificial data](#try-epiviewvpd-with-artificial-data):** run the core dashboard
   with the artificial data included in the package.
3. **[Use your own data](#use-your-own-data):** add your data files, configure the
   settings file, and run the dashboard with your data.

The guides below provide additional detail for these steps and for the
optional features.
:::

- **[Format Data](guides/data-format.md):** prepare and format your data files
  for use in epiviewVPD.
- **[Visualizations Without the Interactive
  Dashboard](guides/visualizations.md):** build each map, chart, and table and
  save as standalone files, separate from the dashboard.
- **[Configure Settings](guides/settings.md):** edit the settings file to set
  your state, enable optional features, and change the dashboard text and
  appearance.
- **[Additional Features](guides/adding-more.md):** extend the dashboard with
  child care programs, grade-level coverage, school districts, and other available data
  layers.
- **[Troubleshooting](guides/troubleshooting.md):** resolve installation and
  data errors, interpret warnings, and get help.

![The Dashboard tab with the artificial
data](man/figures/dashboard-coverage.jpg)

## What's in the interactive dashboard

epiviewVPD starts with a **core dashboard** that has three tabs: About,
Dashboard, and Summary Figures. Users have the option to add two more tabs:
Proximity Map and Resources. Features of each tab are outlined below:

| Dashboard Tab | What it displays |
|---|---|
| **About** | An explanation of what the dashboard shows, definitions, and notes about the data. Users have the option to write specific text for this page in the settings file. |
| **Dashboard** | A state-level map of vaccination coverage and historical cases by county, with filters for year. Users can select a county to zoom in and view the schools within that county. |
| **Summary Figures** | A table of school vaccination coverage for a selected county with a figure and table displaying historical cases by year and age group. Users can download vaccination and case data summaries as standalone reports. |
| **Proximity Map (Optional)** | A geospatial search tool that can be used to look up a school or address to identify nearby facilities with lower vaccination coverage. Results are displayed on a map and in a table, and can be downloaded as a PDF, CSV, or Excel file. |
| **Resources (Optional)** | A tab with resources for using the dashboard including FAQs and links to public health resources. |

::: ev-callout
It is recommended that users start by following the rest of the directions here and get the core dashboard working before 
adding in the additional tabs data. See the [Additional
Features](guides/adding-more.md) guide.
:::

## Installation

### Requirements

- R version 4.5 or newer. epiviewVPD may not install on older versions of R.
- An internet connection is required to install the package, draw the
  background maps, and download your state's county boundaries the first time
  the dashboard runs.
- RStudio is recommended because it includes Pandoc, which is required to
  download reports from the dashboard.

::: ev-callout
<p class="ev-callout-label">New to R?</p>

The following resources, from outside the epiviewVPD team, describe how to
install and maintain R and RStudio:

- [Installing R and RStudio](https://rstudio-education.github.io/hopr/starting.html),
  from *Hands-On Programming with R*
- [Updating R and R packages](https://rstats.wtf/maintaining-r), from *What
  They Forgot to Teach You About R*
- [Installing R packages from GitHub](https://remotes.r-lib.org/), from the
  documentation for the remotes package
- Downloads: [R](https://cran.r-project.org/) (CRAN) and
  [RStudio Desktop](https://docs.posit.co/ide/user/download.html) (Posit)
:::

### Install epiviewVPD

In the R Console, run:

```r
install.packages("remotes")
remotes::install_github("MADM-C/epiviewVPD", upgrade = "never")
```

The first line installs remotes, a tool for installing R packages from GitHub.
The second installs epiviewVPD and all additional R packages needed for
epiviewVPD to run. The first install can take several minutes if none of the
required R packages have been previously installed. If prompted to install
packages from source, enter `no`.

To update epiviewVPD, restart R and rerun the `install_github()` command before running any other code. If epiviewVPD was loaded when it was updated, restart R again before using it. For installation errors, see [Installation](guides/troubleshooting.md#installation) in the Troubleshooting guide.

## Try epiviewVPD with artificial data

Artificial data is included in the epiviewVPD package and can be used to test
various package functions. All of the artificial data is randomly generated,
including the state and county boundaries. In the R Console, run:

```r
library(epiviewVPD)
run_dashboard(data_dir = example_data_dir())
```

The dashboard opens in a new window. To stop the dashboard, press **Esc** in the
R Console or click **Stop**.

The core dashboard includes county and school vaccination coverage, historical
case data, summary figures, and an About tab. To view the optional features
with the artificial data (such as the Proximity Map), see
[View the full dashboard](guides/adding-more.md#view-the-full-dashboard) in the
Additional Features guide.

## Use your own data

Using epiviewVPD with your own data requires you to follow the data formatting
guidelines required by the package. To set up the interactive dashboard, also
prepare a settings file. The two guides below provide more detail for these
steps.

1. **[Format Data](guides/data-format.md):** save your data as CSV files with
   the file names, variables, and values that epiviewVPD requires.
2. **[Configure Settings](guides/settings.md):** copy the settings template
   into the project directory, set your state, and update the dashboard text and
   features to match your data.

### Create an RStudio project

Create an RStudio project for your work with epiviewVPD (**File > New Project**).
The project directory will serve as the working directory for the data files
and the settings file.

### Add data files

Create a folder named `app_data` in the project directory and add the following
CSV files:

| File | One row per | Required variables |
|---|---|---|
| `counties.csv` | County | `county_fips` or `county_name`, `enroll`, `full_vax_pct` |
| `schools.csv` | School | `school_id`, `school_name`, `latitude`, `longitude`, `enroll`, `full_vax_pct` |
| `cases.csv` | County, year, and age group | `county_fips` or `county_name`, `year`, `n_cases` |

File and variable names must match exactly, including capitalization. See the
[Format Data](guides/data-format.md) guide for variable definitions and
formatting requirements.

If working in Excel, save each sheet with **File > Save As > CSV UTF-8**. Excel drops
leading zeros from codes like `01001`, so check `county_fips` before saving.

### Build visualizations without the interactive dashboard with your own data

In the R Console, run the code below, replacing `"WI"` with your state's
two-letter code. epiviewVPD uses the state to download the county boundaries
from the U.S. Census if you have not supplied a boundary file.

```r
library(epiviewVPD)
data <- load_app_data("app_data", geography = list(state = "WI"))

build_coverage_map(data$counties)
build_coverage_table(schools = data$schools, table_type = "school")
```

To save the map and table, see [Save visualizations](guides/visualizations.md#save-visualizations)
in the Visualizations guide. You can build visualizations with the default
settings or [apply colors and labels from a settings file](guides/visualizations.md#use-your-own-data).

### Configure settings

Run the R code below in the R Console to copy the settings template to the project directory and open it:

```r
library(epiviewVPD)
file.copy(system.file("config", "template.R", package = "epiviewVPD"), "my_settings.R")
file.edit("my_settings.R")
```

In `my_settings.R`, locate the `geography` setting:

```r
# In my_settings.R:
geography = list(state = NULL, district_type = "unified"),
```

Replace `NULL` with your state's two-letter code in quotes, then save the file:

```r
# In my_settings.R:
geography = list(state = "WI", district_type = "unified"),
```

The dashboard downloads county boundaries from the U.S. Census the first time it
runs, so an internet connection is required.

The settings file also controls the dashboard title, footer, and text on the
About tab. These settings are optional. Settings marked `CHANGE` are the ones
most states will want to update. The [Configure Settings](guides/settings.md)
guide describes the available settings and how to edit the file.

At this point, the project directory should have the following file organization:

```text
my-dashboard/              Project directory
├── my-dashboard.Rproj     RStudio project file
├── my_settings.R          Settings file
└── app_data/              Data files
    ├── counties.csv
    ├── schools.csv
    └── cases.csv
```
### Run the dashboard

In the R Console, run:

```r
run_dashboard(data_dir = "app_data", config = "my_settings.R")
```

If data validation fails, see [Data
errors](guides/troubleshooting.md#data-errors) in the Troubleshooting guide for
common messages and what to do.

To run the dashboard in a later session, open the project and run:

```r
library(epiviewVPD)
run_dashboard(data_dir = "app_data", config = "my_settings.R")
```

To update the dashboard data, replace the files in `app_data` and rerun the
same code.

## Visualizations without the interactive dashboard

For users who are not interested in an interactive dashboard, each map, chart,
and table can be built in R and saved as a standalone file outside of the
dashboard.

```r
library(epiviewVPD)
data <- load_app_data(example_data_dir())

build_coverage_map(data$counties)
plot_epicurve(data$cases, counties = data$counties)
```

See [Visualizations Without the Interactive
Dashboard](guides/visualizations.md) for the full list of visualization
functions and for instructions on how to use your own data.

## Questions or problems?

::: ev-callout
See the [Troubleshooting](guides/troubleshooting.md) guide for common errors
and warnings.

- **Found a bug or something unclear?** Open an issue on [GitHub
  Issues](https://github.com/MADM-C/epiviewVPD/issues). Include the code you
  ran, the full error message, and the output of `R.version.string` and
  `packageVersion("epiviewVPD")`. Please don't attach real data; instead, use the
  included artificial data to show the problem.
- **Email:** Alternatively, you can email our team at
  [madmc@umn.edu](mailto:madmc@umn.edu)
:::

## License

MIT; see [LICENSE.md](LICENSE.md).
