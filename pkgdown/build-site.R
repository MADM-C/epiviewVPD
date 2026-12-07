# Builds the guide website into docs/.
#
# Run from the top folder of the epiviewVPD repository (where DESCRIPTION is):
#   source("pkgdown/build-site.R")
#
# The website does not update by itself. After editing the home page, a guide
# or a website page, rerun this script and commit docs/ together with the
# edit. To add a guide, list it in the home page's guide list, in
# _pkgdown.yml (under articles: and in the Guides menu), and in GUIDE_BADGES
# below. To add a page only the website has, save it as pkgdown/pages/name.md
# (first line "# Title") and list it in _pkgdown.yml under articles:.
#
# Input:  pkgdown/home.md (home page; website only, README.md is not used),
#         guides/*.md (one page per guide, shared with GitHub),
#         pkgdown/pages/*.md (pages only the website has, if any),
#         _pkgdown.yml (menus and page order), pkgdown/extra.css (look),
#         man/ (function help pages).
# Output: docs/, the finished website.
#
# pkgdown builds article pages only from .Rmd files in vignettes/, so the
# guides and website pages are copied there as .Rmd for the build, and
# pkgdown/home.md is copied to pkgdown/index.md as the home page. The copies
# are deleted afterwards, so never edit vignettes/ or pkgdown/index.md.
#
# The website copies differ from the source files in a few ways:
#   - in the guides, wording that refers to the README refers to the website
#     instead (WEBSITE_WORDING below), and links to the README go to the home
#     page; the build stops if "README" is left anywhere, or if the home page
#     lacks a section that the home page, a guide or a page links to
#   - the home page's notes for editors (<!-- ... -->) are left out, and its
#     list of guides is shown as cards
#   - GitHub notes ("> [!IMPORTANT]" and the like) are shown as callout boxes
#   - a guide's list of links to its own sections is left out; the website
#     shows them in the "On this page" sidebar
#
# The site is built into docs-build/ and replaces docs/ only when the whole
# build works, so a failed build leaves docs/ as it was.

# Wording changed in the guides on the website: text in guides/ = website text.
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
  "visualizations" = "Guide",
  "troubleshooting" = "Help"
)

# Input:  lines of a guide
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
         paste(left, collapse = ", "), "). In a guide, add the wording to ",
         "WEBSITE_WORDING in pkgdown/build-site.R; elsewhere, reword it.",
         call. = FALSE)
  }
}

# Input:  text of pkgdown/home.md
# Output: the text without notes for editors (<!-- ... -->); each note is
#         replaced by its line breaks, so line numbers stay the same
drop_notes <- function(text) {
  m <- gregexpr("(?s)<!--.*?-->", text, perl = TRUE)
  regmatches(text, m) <- lapply(regmatches(text, m), function(x) gsub("[^\n]", "", x))
  if (grepl("<!--", text, fixed = TRUE)) {
    stop("pkgdown/home.md has a note (<!--) without a closing -->.", call. = FALSE)
  }
  text
}

# Input:  the built home page (docs-build/index.html), the home page source
#         lines, and the guide and website page files
# Output: none; stops if a link goes to a section of the home page that it
#         doesn't have: "](#name)" in pkgdown/home.md, or "../README.md#name"
#         in a guide or page (on the website, that link goes to the home page)
check_home_sections <- function(index_html, home, files) {
  html <- paste(readLines(index_html, encoding = "UTF-8"), collapse = "\n")
  ids <- sub('^id="(.*)"$', "\\1", regmatches(html, gregexpr('id="[^"]+"', html))[[1]])
  sources <- c(list("pkgdown/home.md" = home),
               setNames(lapply(files, readLines, encoding = "UTF-8"), files))
  for (file in names(sources)) {
    text <- paste(sources[[file]], collapse = "\n")
    pattern <- if (file == "pkgdown/home.md") "\\]\\(#[^)[:space:]]+\\)" else "README\\.md#[^)[:space:]]+"
    wanted <- unique(sub("\\)$", "", sub("^.*#", "", regmatches(text, gregexpr(pattern, text))[[1]])))
    missing <- setdiff(wanted, ids)
    if (length(missing)) {
      stop(file, " links to the section #", missing[1], " of the home page, ",
           "but the home page has no heading with that link name. Check the ",
           "heading in pkgdown/home.md, or change the link.", call. = FALSE)
    }
  }
}

# Input:  lines of a guide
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
#         ("- **[Title](articles/name.html):** what it covers") as cards.
#         An item may link to a section of the home page instead
#         ("- **[Title](#section):** ..."); its card is labeled "Optional".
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
    "^- \\*\\*\\[(.+?)\\]\\((articles/[a-z-]+\\.html|#[a-z0-9-]+)\\):\\*\\* (.+)$", items))

  cards <- vapply(parts, function(p) {
    if (length(p) != 4) stop("Couldn't read the guide list in pkgdown/home.md: ", items[1])
    name <- sub("^articles/(.*)\\.html$", "\\1", p[3])
    badge <- if (startsWith(p[3], "#")) "Optional"
             else if (name %in% names(GUIDE_BADGES)) GUIDE_BADGES[[name]] else "Guide"
    badge_class <- if (badge %in% c("Optional", "Help")) "ev-badge ev-badge-optional" else "ev-badge"
    text <- p[4]
    text <- paste0(toupper(substr(text, 1, 1)), substring(text, 2))
    paste0('<a class="ev-card" href="', p[3], '">',
           '<span class="', badge_class, '">', badge, '</span>',
           '<span class="ev-card-title">', html_escape(p[2]), '</span>',
           '<span class="ev-card-text">', html_escape(text), '</span></a>')
  }, character(1))

  # A blank line between cards keeps each one its own block in the grid
  c(lines[seq_len(start - 1)], '<div class="ev-steps">', "",
    as.vector(rbind(cards, "")), "</div>", lines[-seq_len(end)])
}

build_guide_site <- function() {
  if (!file.exists("DESCRIPTION") || !dir.exists("guides")) {
    stop("Run this from the top folder of the epiviewVPD repository.")
  }
  if (dir.exists("vignettes") || file.exists("pkgdown/index.md")) {
    stop("vignettes/ or pkgdown/index.md already exists. Both are made and ",
         "deleted by this script; delete them (pkgdown/home.md, guides/ and ",
         "pkgdown/pages/ hold the real text) and run again.")
  }
  if (!file.exists("pkgdown/home.md")) {
    stop("pkgdown/home.md (the website's home page) is missing.")
  }
  if (!requireNamespace("pkgdown", quietly = TRUE)) {
    stop('Install pkgdown first: install.packages("pkgdown")')
  }

  guides <- list.files("guides", pattern = "\\.md$", full.names = TRUE)
  pages <- list.files("pkgdown/pages", pattern = "\\.md$", full.names = TRUE)
  page_names <- sub("\\.md$", "", basename(c(guides, pages)))
  if (anyDuplicated(page_names)) {
    stop("A guide and a website page share the name ",
         page_names[anyDuplicated(page_names)], ".md; rename one of them.")
  }
  page_pattern <- paste(page_names, collapse = "|")

  dir.create("vignettes")
  on.exit(unlink(c("vignettes", "pkgdown/index.md", "docs-build"), recursive = TRUE),
          add = TRUE)

  # Home page: pkgdown/home.md with its links changed to the website's pages.
  # guides/name.md and pages/name.md -> articles/name.html,
  # man/figures -> reference/figures. Notes for editors are left out.
  home <- readLines("pkgdown/home.md", encoding = "UTF-8")
  home <- strsplit(drop_notes(paste(home, collapse = "\n")), "\n", fixed = TRUE)[[1]]
  home_source <- home
  home <- gsub(paste0("\\]\\((guides|pages)/(", page_pattern, ")\\.md"), "](articles/\\2.html", home)
  home <- gsub("(#[a-z_]+?)(csv|geojson)\\)", "\\1-\\2)", home, perl = TRUE)
  home <- gsub("man/figures/", "reference/figures/", home, fixed = TRUE)
  home <- gsub("](LICENSE.md)", "](LICENSE.html)", home, fixed = TRUE)
  check_no_readme(home, "pkgdown/home.md")
  home <- github_alerts(home)
  home <- guide_cards(home)
  writeLines(home, "pkgdown/index.md", useBytes = TRUE)

  # Guides and website pages: name.md -> vignettes/name.Rmd. The first "# "
  # line becomes the page title. Links to other guides or pages (.md) become
  # links to their pages (.html), links to the README go to the home page,
  # and screenshots point to where pkgdown puts man/figures.
  for (guide in c(guides, pages)) {
    lines <- readLines(guide, encoding = "UTF-8")
    title_line <- grep("^# ", lines)[1]
    if (is.na(title_line)) stop(guide, " has no '# Title' line.")
    title <- sub("^# ", "", lines[title_line])
    body <- lines[-title_line]

    body <- gsub(paste0("\\]\\((", page_pattern, ")\\.md"), "](\\1.html", body)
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
  check_home_sections("docs-build/index.html", home_source, c(guides, pages))

  # Each guide or website page has a "Source:" link; point it at the real
  # file (guides/name.md or pkgdown/pages/name.md), since vignettes/ exists
  # only during the build.
  for (src in c(guides, pages)) {
    name <- sub("\\.md$", "", basename(src))
    page <- file.path("docs-build/articles", paste0(name, ".html"))
    html <- readLines(page, encoding = "UTF-8")
    html <- gsub(paste0("vignettes/", name, ".Rmd"), src, html, fixed = TRUE)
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
