# isabelcachola.com redesign: implementation plan

Source: `isabelcachola-redesign-handoff.zip` (HANDOFF.md, 5 reference pages, 10 screenshots).
The reference HTML is the visual and content spec, not production code.

---

## 1. Tech stack

| Layer | Choice | Why |
|---|---|---|
| Generator | **Jekyll on GitHub Pages**, as today | The handoff asks for the same stack. No new hosting, and CNAME stays as it is. |
| Build | **Classic GitHub Pages build** (the `github-pages` gem, no Actions workflow) | This is how the site builds now. It permits only whitelisted plugins, so the design works without custom Ruby. Course pages are therefore one small stub file each plus a data file (see §4), not generated from data alone. |
| Templates | New `_layouts/` (`base`, `page`, `home`, `course`) and `_includes/` written from scratch | The AcademicPages / Minimal Mistakes layouts get removed, not restyled. |
| Styles | One SCSS entry (`assets/css/main.scss`) plus a few partials. Design tokens become CSS custom properties. `rem` units throughout | Jekyll's built-in Sass is enough, so there's no Node build. |
| Fonts | Google Fonts: Gloock, Newsreader (400/600/italic), Hanken Grotesk (500/700), Damion, with `display=swap` | As specified in the handoff. |
| JS | One vanilla `assets/js/site.js` (~30 lines): the Menu toggle with `aria-expanded`, and "Show the full semester" | Drops jQuery, Plotly and `main.min.js`. |
| Plugins kept | `jekyll-sitemap`, `jekyll-feed`, `jekyll-redirect-from`, `jekyll-seo-tag` (added) | All on the Pages whitelist. Gist, paginate and jemoji go. |
| Local dev | Existing Docker / devcontainer / `bundle exec jekyll serve` | Unchanged. |
| QA | `html-proofer` in a GitHub Actions check on every PR (build + internal links + alt text); manual axe / Lighthouse pass; visual comparison to `shots/` at 1280px and 390px | Checks only; deployment stays the classic Pages build. See §6. |

## 2. Information architecture and URLs

| Route | Source | Notes |
|---|---|---|
| `/` | `_pages/home.md` → `layout: home` | Hero, About, Research, Teaching (current term), News (latest 5) |
| `/publications/` | `_publications/` collection | Grouped by year of `date`, newest first |
| `/news/` | `_data/news.yml` | New page |
| `/teaching/` | `_data/courses/*.yml` + `_teaching/` stubs | Current term first, then "Earlier terms" |
| `/teaching/<slug>/` | `_teaching/<slug>.md` → `layout: course` | One per course offering |
| `/cv/` | → `files/Academic_CV.pdf` | The nav has CV but there's no mockup. Proposed: link the PDF directly and keep `/cv/` as a redirect. **Confirm.** |

**Course slug convention:** the handoff says `<course>-<term>` (e.g. `cosc3337-fall-2026`), but the existing pages are `<term>-<course>` (`2022-fall-computers-as-authors`). Proposal: use `<course>-<term>` for new courses, and keep the two old ones at their current URLs, re-laid-out, so no links break.

**URL preservation:**
- `/about/` and `/about.html` keep redirecting to `/` (already set via `redirect_from`).
- `/publication/<slug>` detail pages: **Decided: drop them.** Stop emitting them (`output: false`); each old URL redirects to `/publications/#<slug>`, and each list entry is anchored by that id.
- `files/teaching/2026-fall/cosc3337/**` and every other `files/` path **stay where they are**. Canvas likely links to them.
- Pages to delete: talks, talkmap, portfolio, markdown guide, archive and taxonomy pages, `terms`, `non-menu-page`, `cv-json`. None are in the nav. Each one gets a redirect to `/` only if it was ever linked (I'll check before deleting).

## 3. Phases

Each phase ends with: `jekyll build` passes; side-by-side check against `shots/` at 1280px and 390px; no horizontal scroll at 390px; keyboard-only pass; one PR.

**Phase 0: Branch setup and scaffolding**
- Add `REDESIGN_PLAN.md`, `vendor/` and other non-site files to `exclude` in `_config.yml`.
- Update `_config.yml` identity: bio, location (Austin, TX), email (stedwards.edu), LinkedIn, Scholar, Semantic Scholar, GitHub. It still says JHU / Baltimore.

**Phase 1: Foundation (design system and shell)**
- Delete the theme `_layouts`, `_includes` and `_sass`. Write `base.html` (head, SEO, fonts, skip link, wine nav bar, footer) and `page.html` (ballet-pink title band plus content column).
- `_sass/`: `_tokens.scss` (colors, type scale, 4px radius, 1120px column, 32px padding), `_base.scss`, `_nav.scss`, `_buttons.scss`, `_band.scss`, `_tables.scss` (horizontal scroll inside their own box), `_cards.scss`, `_decor.scss` (tape, stars, photo frames, all `aria-hidden`).
- Nav: About, Research → `/publications/`, Teaching, News, CV. Collapses behind a "Menu" button under 640px (media query). Active-page underline in rose.
- Focus rings in wine or raspberry, tap targets ≥ 44px, links underlined in body text.
- Add the PR check workflow (`jekyll build` + `html-proofer`), so later phases are checked as they land (§6).
- *Done in Phase 1 rather than Phase 6:* the template demo pages (talks, talkmap, portfolio, markdown guide, archives, terms, sitemap page, cv-json) were removed with the theme, since they depended on it. `/cv/` now redirects to `files/Academic_CV.pdf` (the old page was the template's placeholder CV).

**Phase 2: Home page**
- Hero with Damion "hello, I'm", the name in Gloock, the tagline, one raspberry button (View my courses), a wine button (Publications), and a profile-link row. Tilted photos with tape and stars, using `images/` (placeholder frames until the photos arrive).
- About section plus the "Saying my name" callout, with text from the current `about.md`, trimmed as in the mockup.
- Research: intro plus 3 area cards from `_data/research_areas.yml`.
- "Teaching *this fall*": cards for courses whose `term` matches `site.current_term`, so the heading and cards change when one config value changes.
- News: `site.data.news | slice: 0, 5`.

**Phase 3: Publications**
- Year headings from `date | date: "%Y"`, newest first. Each entry: title, authors with "Isabel Cachola" bolded and `*`/`^` kept, venue, award badge, and link row (Paper/DOI, ArXiv, GitHub, Demo, Slides, Bib).
- Label rule: `paperurl` displays as **DOI** when it points to `doi.org`, otherwise **Paper**.
- Long author lists (the Semantic Scholar platform paper has about 48 names): show the first 6, then "… et al." with a `<details>` to expand. **Confirm**, or show the full list.

**Phase 4: News**
- `/news/` page: year groups, a category label per item, and links.
- The homepage News section reads from the same file. `about.md`'s inline news list is removed.

**Phase 5: Teaching index and course sites (largest phase)**
- `_layouts/course.html`: its own header (course name; Syllabus, Schedule, Lectures, Assignments, Project, Resources; a Canvas button), reminder banner, breadcrumb, instructor / class / office-hours trio, "This week" and "Start here" callouts, schedule table (shows the current window, with "Show the full semester" expanding to all rows), assignments table, project milestone cards, and footer. No decoration.
- "This week" is computed at build time from schedule dates, with an optional manual override in data. Because the site is static, it only updates on rebuild, so a nightly scheduled rebuild runs during term (§6).
- `/teaching/`: groups courses by term, with a course card per offering (days, quick links, "Course site"), then "Earlier terms".
- Migrate `2022-fall-computers-as-authors` and `2024-fall-artificial-intelligence` into data and the course layout, at the same URLs.
- Every field the course layout reads is optional, so older course data files keep building (§6).
- The course layout supports **archived mode** (§7): schedule and syllabus stay, per-lecture files are replaced by one downloadable zip. Add `scripts/archive-course.sh`. Build and test the option only; no real course is archived (§7).
- Build COSC 3337 from the mockup. Stub COSC 3340 and 3352 with whatever content you provide.

**Phase 6: Cleanup and launch**
- Remove `talkmap*`, `markdown_generator/`, `_data/comments`, `_data/cv.json` + `scripts/` (if the CV is now just the PDF), `package.json` and jQuery, unused `images/themes`, and the old theme `assets/`.
- Add redirects (§2). Run html-proofer, a Lighthouse/axe pass (target AA, and the contrast pairs listed in the handoff), and a 200%-zoom check. Update README with the data-entry guide (§4) and the maintenance checklists (§6).
- Merge to `master`, check the live site, and submit the sitemap.

## 4. Data entry

### Where content lives

| Content | File | Shape |
|---|---|---|
| Identity, profile links, current term | `_config.yml` | `author.*`, `current_term: fall-2026` |
| About text, pronunciation callout | `_pages/home.md` (front matter + Markdown body) | prose |
| Research areas | `_data/research_areas.yml` | `- title, blurb` |
| Publications | `_publications/<yyyy-mm-dd>-<slug>.md` (existing) | existing fields; see cleanup below |
| News | `_data/news.yml` | `- year, category, html` |
| Courses | `_data/courses/<slug>.yml` + `_teaching/<slug>.md` | see below |

### Course data file (one per offering)

```yaml
# _data/courses/cosc3337-fall-2026.yml
code: COSC 3337
title: Databases
term: fall-2026            # matches site.current_term
term_label: Fall 2026
school: St. Edward's University
blurb: Relational design, SQL, storage and transactions, …
days: Mon / Wed
time: "[TIME]"
room: "[ROOM]"
office: "[OFFICE LOCATION]"
office_hours: "[DAYS AND TIMES]"
booking_url: …
canvas_url: …
syllabus: /files/teaching/2026-fall/cosc3337/syllabus.pdf
textbook: Silberschatz, Korth and Sudarshan, *Database System Concepts*, 7th ed.
reminder: { text: "...", link: "#project", until: 2026-12-08 }
this_week: []              # optional manual override
schedule:
  - { lecture: "13.2", date: 2026-11-30, topic: Transactions, reading: Ch. 17, materials: [{ label: Notes, url: … }, { label: Activity, url: … }] }
  - { date: 2026-12-02, topic: "Exam 2", note: "covering Lectures 7.1–13.2", review: …, highlight: true }
assignments:
  - { id: HW 1, topic: Relational algebra and intro to SQL, due: …, materials: [{ label: PDF, url: … }] }
project:
  intro: …
  handout: …
  milestones:
    - { due: 2026-10-11 23:59, title: Checkpoint 1, desc: Groups and idea proposal }

# Only after the course is archived (§7):
# archived: true
# archive_zip: https://github.com/isabelcachola/isabelcachola.github.io/releases/download/course-cosc3337-fall-2026/cosc3337-fall-2026.zip
# archive_size: 4.2 MB
```

The live reference is `_data/courses/cosc3337-fall-2026.yml`, which documents every field. The matching stub in `_teaching/` is a few lines of front matter: `title`, `course: cosc3337-fall-2026` and `permalink: /teaching/cosc3337-fall-2026/` (the course layout comes from `_config.yml`).

### Migrations I'll do

1. **News:** move the list from `about.md` into `news.yml`, including the **three 2026 items** that aren't in the mockup (dissertation, St. Edward's, HCOMP Best Paper). This means the homepage "latest five" will start with those, not the mockup's 2024 item. The mockup's category labels (Press / Interview / Award / Talk / Release) are drafts; I'll give the 2026 items labels (Milestone? Award) for you to confirm.
2. **Publications cleanup:** strip trailing periods from `authors`, `title` and `awards`; fix the multi-line `authors` value on Semantic Reader; trim the double space in the shot-selection authors. The four `[FULL AUTHOR LIST]` placeholders in the mockup **are already complete in the repo**, so no input is needed there. Year grouping uses `date`, which already matches the mockup (the filename dates on two files differ but aren't used).
3. **Old courses:** turn the 2022 and 2024 Markdown pages into data files and the course layout.

### How-tos (go into README)

- **Add a paper:** copy an existing `_publications/*.md`, set `date` (controls the year group), and fill the link fields you have.
- **Add news:** add an item to the top of `_data/news.yml`.
- **New term:** copy last term's course YAML, update dates and links, add the 3-line stub, and set `current_term` in `_config.yml`.

## 5. Needs your input

**Blocks a phase:**
- COSC 3340 Intro AI and COSC 3352 Data Mining: Canvas URLs, syllabus, schedule, and days (Phase 5). Neither is in the repo yet.
- Course slug convention and keeping the old URLs (§2).
- What CV links to: the PDF (proposed), or a page.

**Can ship as placeholders and be filled later:**
- Portrait and second photo; office location, class time and room, office hours, booking link.
- COSC 3337 lecture numbers and dates, HW 1–3 due dates, handout PDFs.
- Research-area one-liners (3); past-course list; news category labels; long author-list display.

## 6. Long-term maintenance

Most ongoing work is content, not design. These rules keep that work cheap and stop the site from going stale or breaking without anyone noticing.

### Guardrails (built in during the phases)

| Guardrail | What it does | Phase |
|---|---|---|
| **Check on every pull request** (`.github/workflows/check.yml`) | Runs `jekyll build` and `html-proofer` (internal links, missing alt text) on each PR and each push to `master`. A YAML typo fails the check visibly instead of leaving the live site stuck on an old version. Deployment is unchanged; this only checks. | 1 |
| **Nightly rebuild during term** (`.github/workflows/nightly-rebuild.yml`) | A scheduled job asks Pages to rebuild each night, so "This week", the reminder banner and the visible schedule window move forward without a push. It can be paused between terms. | 5 |
| **Dates entered once** | "This week" and the visible schedule window are computed from `schedule` and `assignments` dates. `reminder.until` hides the banner automatically. `this_week` is an override only. | 5 |
| **Course layout stays backward compatible** | Every field the course layout reads is optional, with a sensible default or a hidden section. Old course data files (2022, 2024, 2026…) must keep building unchanged when the layout gains features. Archived terms are never edited for layout's sake. | 5 |
| **Styles in one place** | Colors, type and spacing live only in `_sass/_tokens.scss`. Content files (Markdown/YAML) carry no inline styles or classes beyond the documented few. | 1 |
| **Short plugin list** | Only the four whitelisted plugins, so a future move from the classic Pages build to an Actions build is a config change, not a rewrite. | 1, 6 |
| **Docker stays working** | The Dockerfile and devcontainer remain the supported way to preview, so local Ruby versions never matter. | 6 |

### Recurring checklists (go into README)

**Each new term** (about 15 minutes per course once materials exist)
1. Copy last term's `_data/courses/<slug>.yml` to the new slug; update `term`, dates, room, office hours, **Canvas URL**, syllabus link.
2. Add the 3-line `_teaching/<slug>.md` stub.
3. Set `current_term` in `_config.yml`.
4. Put new handouts under `files/teaching/<year>-<term>/<course>/`. Never move earlier terms' files.
5. Resume the nightly rebuild if it was paused.

**End of term**
- Clear the `reminder`, and pause the nightly rebuild if no other course is running.
- Leave the course page and files in place; it moves to "Earlier terms" automatically.
- Archive its files no sooner than one full term later (§7).

**Once a year**
- Run the external link check (`html-proofer` with external links on). Point dead press or news links to archive.org copies rather than deleting entries.
- Accept or review dependency updates (`bundle update github-pages`), and check that the check workflow still passes.
- Confirm the domain is on auto-renew and that the identity fields in `_config.yml` (title, email, school) are current.

### Content rules

- **Students:** no student names, teams, grades or project assignments on the public site; those stay in Canvas.
- **Third-party material:** check the publisher's terms before posting textbook slides publicly; add the required credit line, or post them only in Canvas.
- **File size:** compress PDFs before committing, and host large datasets elsewhere and link to them. GitHub Pages has a soft site limit of about 1 GB and serves no file stored in Git LFS.
- **Accessibility when adding content:** alt text on real photos; headings in order (no skipped levels); descriptive link text (not "here").

### Known external dependencies

| Dependency | Risk | Mitigation |
|---|---|---|
| GitHub Pages classic build / `github-pages` gem | Old Jekyll version pinned; GitHub could change or retire the build | Keep plugins minimal; switching to an Actions build is a contained change |
| Google Fonts | Third-party request; the service could change | Optional: self-host the four font families under `assets/fonts/` |
| Canvas URLs | Change every term | On the term checklist |
| Google Translate pronunciation link | Fragile; its UI changes | Optional: replace with a short self-hosted audio clip |
| Press/news links | Link rot over the years | Yearly link check; archive.org fallbacks |

## 7. Archiving old courses

An optional, per-course step that moves a finished course's lecture files off the site. **The course page stays at the same URL with its schedule and syllabus; the notes, slides, activities, handouts and datasets become one downloadable zip.**

### What stays and what moves

| Stays on the site | Moves into the zip |
|---|---|
| Course page at its existing URL, header, course details | Lecture notes and slides |
| Full schedule table (dates, topics, readings) | Activities and review guides |
| Assignments table (topics, due dates) and project milestones | Homework handouts, starter files, datasets (`.sql`, `.csv`, …) |
| **Syllabus PDF** (stays in `files/`, linked as before) | Project handout |
| | A copy of the syllabus, so the zip is complete on its own |

### Where the zip lives

A **GitHub Release** on this repo, one per course offering, tagged `course-<slug>` (e.g. `course-cosc3337-fall-2026`), with the zip as its only asset. Release assets don't count toward the repo or Pages site size, are free and permanent, and can be up to 2 GB each.

### How an archived course page looks

The data file gains three fields (`archived: true`, `archive_zip`, `archive_size`), and the course layout switches mode:

- **Archive notice** in place of the reminder banner: "This course ran in Fall 2026 and is archived. Lecture materials are in one download." Followed by a **"Download course materials (zip, 4.2 MB)"** button, the page's one raspberry button.
- **Schedule table:** the Materials column is replaced by an "In archive" note on rows that had files, so topics and readings remain readable.
- **Assignments table:** the Handout and Submit columns are dropped.
- **Hidden:** the "This week" callout, the Canvas button and links, and the "Show the full semester" toggle (the full semester shows by default).
- **Unchanged:** the header, nav (minus Canvas), instructor block, syllabus link and project milestones.
- On `/teaching/`, the course is listed under "Earlier terms" with an "Archived" label.

The data file keeps its original file paths. The layout just stops linking them when `archived: true`, so un-archiving means restoring the files and removing the three fields.

### Steps (scripted)

`scripts/archive-course.sh <slug> <files-dir>` does steps 1–4; you review and merge.
1. Zip `<files-dir>` (e.g. `files/teaching/2026-fall/cosc3337/`) into `<slug>.zip`, with the syllabus included and a short `README.txt` (course, term, contents).
2. Create the release `course-<slug>` and upload the zip (`gh release create`).
3. Delete the folder from `files/`, except the syllabus PDF.
4. Add `archived`, `archive_zip` and `archive_size` to the course's data file.
5. Open a PR. The check workflow (§6) confirms nothing on the site still links to the removed files.

### Timing and caveats

- **Archive no sooner than one full term after the course ends.** Canvas pages and old emails link straight to `files/...` PDFs. A page can be redirected, but a direct PDF link on GitHub Pages cannot, so **those links will break**. Waiting until the Canvas course is closed limits the damage.
- **Archiving shrinks the published site, not the repo.** Git keeps every file ever committed. Reducing the repo itself needs a one-time history rewrite and force-push, which is a separate, deliberate decision (the repo is 124 MB today, mostly from a committed `vendor/` folder, an old `_site/` build and a 13 MB `profile.png`, not course files).
- **Decided: no course is archived during the redesign.** Phase 5 builds archived mode and the script only; all current course files, including Fall 2022, stay in place. Archived mode is tested with a local fixture course, not by archiving a real one.
