# Builds the guide website into docs/.
#
# Run from the top folder of the epiviewVPD repository (where DESCRIPTION is):
#   source("pkgdown/build-site.R")
#
# The website does not update by itself. After editing README.md or a guide,
# rerun this script and commit docs/ together with the edit. To add a guide,
# list it in the README's guide list, in _pkgdown.yml (under articles: and in
# the Guides menu), and in GUIDE_BADGES below.
#
# Input:  README.md (home page), guides/*.md (one page per guide),
#         _pkgdown.yml (menus and page order), pkgdown/extra.css (look),
#         man/ (function help pages).
# Output: docs/, the finished website.
#
# pkgdown builds guide pages only from .Rmd files in vignettes/, so the guides
# are copied there as .Rmd for the build, and the README is copied to
# pkgdown/index.md as the home page. Both copies are deleted afterwards, so
# edit README.md and guides/, never vignettes/ or pkgdown/index.md.
#
# The website copies differ from the GitHub files in a few ways:
#   - wording that refers to the README refers to the website instead
#     (WEBSITE_WORDING below); the build stops if "README" is left anywhere
#   - the README's "What's in this repository" section and its "This README
#     describes how to install..." paragraph are left out
#   - the README's list of guides is shown as cards, its first paragraph as
#     a larger introduction followed by a GitHub repository button
#     (GITHUB_BUTTON_TEXT) and a "Start here" box (START_HERE), and two
#     sections as callout boxes
#   - GitHub notes ("> [!IMPORTANT]" and the like) are shown as callout boxes
#   - a guide's list of links to its own sections is left out; the website
#     shows them in the "On this page" sidebar
#
# The site is built into docs-build/ and replaces docs/ only when the whole
# build works, so a failed build leaves docs/ as it was.

# Wording changed on the website: text in README.md or guides/ = website text.
WEBSITE_WORDING <- c(
  "This README describes" = "This website describes",
  "while this README provides" = "while this page provides",
  "section of the README" = "section of the home page",
  "in the README" = "on the home page"
)

# Label on each guide card of the home page, by guide file name.
GUIDE_BADGES <- c(
  "data-format" = "Guide",
  "settings" = "Guide",
  "adding-more" = "Optional",
  "visualizations" = "Optional",
  "troubleshooting" = "Help"
)

# "Start here" box on the home page, below the introduction (Markdown).
START_HERE <- c(
  "New users should complete the following steps on this page, in order,",
  "before using the separate guides:",
  "",
  "1. **[Installation](#installation):** check the requirements and install epiviewVPD.",
  "2. **[Try the artificial data](#try-the-artificial-data):** run the core dashboard",
  "   with the artificial data included in the package.",
  "3. **[Use your own data](#use-your-own-data):** add your data files, configure the",
  "   settings file, and run the dashboard with your data.",
  "",
  "The guides below provide additional detail for these steps and for the",
  "optional features."
)

# Button on the home page, below the introduction, to the GitHub repository.
# The address is the navbar's GitHub link in _pkgdown.yml.
GITHUB_BUTTON_TEXT <- "View the GitHub repository"
GITHUB_NOTE <- paste(
  "The code, example data files, and issue reports for epiviewVPD are in",
  "the GitHub repository."
)

# Input:  none (reads _pkgdown.yml)
# Output: HTML lines for the home page's GitHub button
github_button <- function() {
  config <- yaml::read_yaml("_pkgdown.yml")
  url <- config$navbar$components$github$href
  if (is.null(url)) stop("_pkgdown.yml has no navbar GitHub link (navbar: components: github: href).")
  c('<div class="ev-repo">',
    paste0('<a class="btn btn-primary ev-repo-button" href="', url, '">',
           '<span class="fa-brands fa-github" aria-hidden="true"></span> ',
           html_escape(GITHUB_BUTTON_TEXT), '</a>'),
    paste0('<span class="ev-repo-note">', html_escape(GITHUB_NOTE), '</span>'),
    "</div>")
}

# Input:  lines of a README or guide
# Output: the lines with WEBSITE_WORDING applied
website_wording <- function(lines) {
  for (from in names(WEBSITE_WORDING)) {
    lines <- gsub(from, WEBSITE_WORDING[[from]], lines, fixed = TRUE)
  }
  lines
}

# Input:  lines of the website copy of a page, and its file name
# Output: none; stops if a line still mentions the README in its text
check_no_readme <- function(lines, file) {
  text <- gsub("\\]\\([^)]*\\)", "]", lines)   # ignore link addresses
  left <- grep("README", text)
  if (length(left)) {
    stop(file, " still mentions the README on the website (line ",
         paste(left, collapse = ", "), "). Add the wording to ",
         "WEBSITE_WORDING in pkgdown/build-site.R.", call. = FALSE)
  }
}

# Input:  lines, and the heading text of a "## " section
# Output: the lines without that section (up to the next "## " heading)
drop_section <- function(lines, heading) {
  start <- which(lines == paste("##", heading))
  if (!length(start)) return(lines)
  later <- grep("^## ", lines)
  end <- c(later[later > start], length(lines) + 1)[1] - 1
  lines[-(start:end)]
}

# Input:  lines, and a regular expression for the first line of a paragraph
# Output: the lines without that paragraph (and the blank line after it)
drop_paragraph <- function(lines, first) {
  start <- grep(first, lines)[1]
  if (is.na(start)) return(lines)
  blank <- which(!nzchar(trimws(lines)))
  end <- c(blank[blank > start], length(lines))[1]
  lines[-(start:end)]
}

# Input:  lines, and a regular expression for the first line of a block
#         (a paragraph, or a heading plus everything up to the next "## ")
# Output: the lines with that block wrapped in <div class="...">
wrap_block <- function(lines, first, class, section = FALSE) {
  start <- grep(first, lines)[1]
  if (is.na(start)) return(lines)
  if (section) {
    later <- grep("^## ", lines)
    end <- c(later[later > start], length(lines) + 1)[1] - 1
    start <- start + 1   # keep the heading outside the box
  } else {
    blank <- which(!nzchar(trimws(lines)))
    end <- c(blank[blank > start], length(lines) + 1)[1] - 1
  }
  c(lines[seq_len(start - 1)],
    paste0('<div class="', class, '">'), "", lines[start:end], "", "</div>",
    lines[-seq_len(end)])
}

# Input:  lines of a README or guide
# Output: the lines with GitHub notes (a quote starting with "> [!NOTE]",
#         "> [!TIP]", "> [!IMPORTANT]", "> [!WARNING]" or "> [!CAUTION]",
#         which GitHub shows as a colored box) as callout boxes, since
#         pkgdown would show them as a plain quote with "[!NOTE]" in it
github_alerts <- function(lines) {
  repeat {
    start <- grep("^> ?\\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\\]\\s*$", lines)[1]
    if (is.na(start)) return(lines)
    kind <- tolower(sub("^> ?\\[!([A-Z]+)\\].*$", "\\1", lines[start]))
    end <- start
    while (end < length(lines) && startsWith(lines[end + 1], ">")) end <- end + 1
    body <- sub("^> ?", "", lines[seq_len(end - start) + start])
    label <- paste0(toupper(substr(kind, 1, 1)), substring(kind, 2))
    lines <- c(lines[seq_len(start - 1)],
               paste0('<div class="ev-callout ev-callout-', kind, '">'),
               paste0('<p class="ev-callout-label">', label, '</p>'), "",
               body, "", "</div>",
               lines[-seq_len(end)])
  }
}

# Input:  lines of a guide
# Output: the lines without lists that only link to sections of the same
#         page ("- [Features](#features)"), which the website already shows
#         in its "On this page" sidebar
drop_section_lists <- function(lines) {
  is_item <- grepl("^- \\[[^]]+\\]\\(#[^)]+\\)\\s*$", lines)
  runs <- rle(is_item)
  ends <- cumsum(runs$lengths)
  starts <- ends - runs$lengths + 1
  drop <- integer(0)
  for (i in which(runs$values & runs$lengths >= 2)) {
    drop <- c(drop, starts[i]:ends[i])
    # the blank line after the list, so no double gap is left
    if (ends[i] < length(lines) && !nzchar(trimws(lines[ends[i] + 1]))) {
      drop <- c(drop, ends[i] + 1)
    }
  }
  if (length(drop)) lines[-drop] else lines
}

html_escape <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}

# Input:  home page lines
# Output: the lines with the bulleted list of guides
#         ("- **[Title](articles/name.html):** what it covers") as cards
guide_cards <- function(lines) {
  item <- "^- \\*\\*\\[.*\\]\\(articles/"
  start <- grep(item, lines)[1]
  if (is.na(start)) return(lines)
  end <- start
  while (end < length(lines) && nzchar(trimws(lines[end + 1]))) end <- end + 1

  # Join each item's wrapped lines into one
  items <- character(0)
  for (line in trimws(lines[start:end])) {
    if (startsWith(line, "- ")) items <- c(items, line)
    else items[length(items)] <- paste(items[length(items)], line)
  }
  parts <- regmatches(items, regexec(
    "^- \\*\\*\\[(.+?)\\]\\(articles/([a-z-]+)\\.html\\):\\*\\* (.+)$", items))

  cards <- vapply(parts, function(p) {
    if (length(p) != 4) stop("Couldn't read the guide list in README.md: ", items[1])
    badge <- if (p[3] %in% names(GUIDE_BADGES)) GUIDE_BADGES[[p[3]]] else "Guide"
    badge_class <- if (badge %in% c("Optional", "Help")) "ev-badge ev-badge-optional" else "ev-badge"
    text <- p[4]
    text <- paste0(toupper(substr(text, 1, 1)), substring(text, 2))
    paste0('<a class="ev-card" href="articles/', p[3], '.html">',
           '<span class="', badge_class, '">', badge, '</span>',
           '<span class="ev-card-title">', html_escape(p[2]), '</span>',
           '<span class="ev-card-text">', html_escape(text), '</span></a>')
  }, character(1))

  # A blank line between cards keeps each one its own block in the grid
  c(lines[seq_len(start - 1)], '<div class="ev-steps">', "",
    as.vector(rbind(cards, "")), "</div>", lines[-seq_len(end)])
}

# Input:  home page lines
# Output: the lines with the first paragraph under the title made a larger
#         introduction, followed by the GitHub button and the START_HERE box
home_intro <- function(lines) {
  title <- grep("^# ", lines)[1]
  start <- which(nzchar(trimws(lines)) & seq_along(lines) > title)[1]
  blank <- which(!nzchar(trimws(lines)))
  end <- blank[blank > start][1] - 1
  c(lines[seq_len(start - 1)],
    '<div class="ev-lead">', "", lines[start:end], "", "</div>", "",
    github_button(), "",
    '<div class="ev-callout ev-start">',
    '<p class="ev-callout-label">Start here</p>', "",
    START_HERE, "", "</div>",
    lines[-seq_len(end)])
}

build_guide_site <- function() {
  if (!file.exists("DESCRIPTION") || !dir.exists("guides")) {
    stop("Run this from the top folder of the epiviewVPD repository.")
  }
  if (dir.exists("vignettes") || file.exists("pkgdown/index.md")) {
    stop("vignettes/ or pkgdown/index.md already exists. Both are made and ",
         "deleted by this script; delete them (README.md and guides/ hold ",
         "the real text) and run again.")
  }
  if (!requireNamespace("pkgdown", quietly = TRUE)) {
    stop('Install pkgdown first: install.packages("pkgdown")')
  }

  guide_names <- sub("\\.md$", "", list.files("guides", pattern = "\\.md$"))
  guide_pattern <- paste(guide_names, collapse = "|")

  dir.create("vignettes")
  on.exit(unlink(c("vignettes", "pkgdown/index.md", "docs-build"), recursive = TRUE),
          add = TRUE)

  # Home page: README.md with its links changed to the website's pages.
  # guides/name.md -> articles/name.html, man/figures -> reference/figures.
  home <- readLines("README.md", encoding = "UTF-8")
  home <- gsub(paste0("\\]\\(guides/(", guide_pattern, ")\\.md"), "](articles/\\1.html", home)
  home <- gsub("man/figures/", "reference/figures/", home, fixed = TRUE)
  home <- gsub("](LICENSE.md)", "](LICENSE.html)", home, fixed = TRUE)
  home <- website_wording(home)
  home <- drop_section(home, "What's in this repository")
  # The "Start here" box says the same
  home <- drop_paragraph(home, "^This website describes how to install")
  check_no_readme(home, "README.md")
  home <- github_alerts(home)
  home <- home_intro(home)
  home <- guide_cards(home)
  home <- wrap_block(home, "^It is recommended", "ev-callout")
  home <- wrap_block(home, "^## Questions or problems", "ev-callout", section = TRUE)
  writeLines(home, "pkgdown/index.md", useBytes = TRUE)

  # Guides: guides/name.md -> vignettes/name.Rmd. The first "# " line becomes
  # the page title. Links to other guides (.md) become links to their pages
  # (.html), links to the README go to the home page, and screenshots point
  # to where pkgdown puts man/figures.
  for (guide in list.files("guides", pattern = "\\.md$", full.names = TRUE)) {
    lines <- readLines(guide, encoding = "UTF-8")
    title_line <- grep("^# ", lines)[1]
    if (is.na(title_line)) stop(guide, " has no '# Title' line.")
    title <- sub("^# ", "", lines[title_line])
    body <- lines[-title_line]

    body <- gsub(paste0("\\]\\((", guide_pattern, ")\\.md"), "](\\1.html", body)
    body <- gsub("](../README.md", "](../index.html", body, fixed = TRUE)
    body <- gsub("](../man/figures/", "](../reference/figures/", body, fixed = TRUE)
    # Headings named after files, such as `cases.csv`: GitHub's anchor is
    # #casescsv, the website's is #cases-csv.
    body <- gsub("(#[a-z_]+?)(csv|geojson)\\)", "\\1-\\2)", body, perl = TRUE)
    body <- website_wording(body)
    check_no_readme(body, guide)
    body <- github_alerts(body)
    body <- drop_section_lists(body)

    header <- c(
      "---",
      # Single-quoted YAML: a ' inside the title is written as ''.
      paste0("title: '", gsub("'", "''", title), "'"),
      "output: rmarkdown::html_vignette",
      "vignette: >",
      paste0("  %\\VignetteIndexEntry{", title, "}"),
      "  %\\VignetteEngine{knitr::rmarkdown}",
      "  %\\VignetteEncoding{UTF-8}",
      "---",
      ""
    )
    out <- file.path("vignettes", sub("\\.md$", ".Rmd", basename(guide)))
    writeLines(c(header, body), out, useBytes = TRUE)
  }

  unlink("docs-build", recursive = TRUE)
  pkgdown::build_site(
    override = list(destination = "docs-build", "llm-docs" = FALSE),
    preview = FALSE, new_process = TRUE
  )

  # Each guide page has a "Source:" link; point it at guides/name.md, since
  # vignettes/ exists only during the build.
  for (page in file.path("docs-build/articles", paste0(guide_names, ".html"))) {
    html <- readLines(page, encoding = "UTF-8")
    html <- gsub(paste0("vignettes/(", guide_pattern, ")\\.Rmd"), "guides/\\1.md", html)
    writeLines(html, page, useBytes = TRUE)
  }

  # The home page sidebar's section list is headed "Table of contents"; call
  # it "On this page", as on the guide pages.
  home_page <- readLines("docs-build/index.html", encoding = "UTF-8")
  home_page <- sub("<h2 data-toc-skip>Table of contents</h2>",
                   "<h2 data-toc-skip>On this page</h2>", home_page, fixed = TRUE)
  writeLines(home_page, "docs-build/index.html", useBytes = TRUE)

  # GitHub Pages: .nojekyll makes it serve the files as they are.
  file.create("docs-build/.nojekyll")

  # The build worked: replace docs/ with the new site. The old docs/ is kept
  # as docs-old/ until the new one is in place, and put back if that fails.
  unlink("docs-old", recursive = TRUE)
  if (dir.exists("docs") && !file.rename("docs", "docs-old")) {
    stop("Couldn't move the old docs/ aside. Close any program using docs/ ",
         "and run again.")
  }
  if (!file.rename("docs-build", "docs")) {
    file.rename("docs-old", "docs")
    stop("Couldn't rename docs-build/ to docs/. Close any program using ",
         "docs/ and run again.")
  }
  unlink("docs-old", recursive = TRUE)

  message("\nWebsite built in docs/. To look at it, run:\n",
          '  browseURL("docs/index.html")')
}

build_guide_site()
