# isabelcachola.com

Personal and teaching site for Isabel Cachola, built with Jekyll and served by GitHub Pages from the `master` branch.

Almost everything you'll edit is content in YAML or Markdown. The design (layouts, styles) rarely needs touching.

## Where content lives

| Content | File |
|---|---|
| Name, title, email, profile links, **current term** | `_config.yml` (`author.*`, `current_term`) |
| About text and the "Saying my name" callout | `_pages/home.md` |
| Research areas on the home page | `_data/research_areas.yml` |
| Publications | `_publications/<yyyy-mm-dd>-<slug>.md`, one per paper |
| News (home page and `/news/`) | `_data/news.yml`, newest first |
| Courses | `_data/courses/<slug>.yml` plus a stub in `_teaching/<slug>.md` |
| Header links | `_data/navigation.yml` |
| PDFs and other downloads | `files/` (the CV is `files/Academic_CV.pdf`) |
| Colours, fonts, spacing | `_sass/_tokens.scss` only |

## How to

### Add a paper

1. Copy an existing file in `_publications/` and rename it `<yyyy-mm-dd>-<short-slug>.md`.
2. Set `date`, which decides the year heading. Set `title`, `authors` and `venue`, plus `venue_short` if the venue name is long.
3. Fill in only the link fields you have: `paperurl`, `arxiv`, `github`, `demo`, `slides` and `bib`. A `paperurl` on `doi.org` is labelled **DOI**; any other is labelled **Paper**.
4. Mark equal contribution with `*` and equal advising with `^` in `authors`. Your name is bolded automatically.

### Add news

Add an item at the **top** of `_data/news.yml`:

```yaml
- year: 2027
  category: Award          # Award, Press, Interview, Talk, Release, Milestone...
  text: "Our paper [Title](https://...) won ..."
```

Links in news open in a new tab automatically. The home page shows the newest five.

### Set up a new term

About 15 minutes per course once you have the syllabus and schedule.

1. Copy last term's `_data/courses/<slug>.yml` to the new slug, e.g. `cosc3337-spring-2027.yml`. `cosc3337-fall-2026.yml` documents every field.
2. Update `slug`, `term` (e.g. `spring-2027`), `term_label`, `start`, room, time, office hours, **`canvas_url`**, `syllabus`, the `schedule` and `assignments` dates, and `reminder`.
3. Add the stub `_teaching/<slug>.md`:

   ```yaml
   ---
   title: "Database Theory and Applications (COSC 3337, Spring 2027)"
   course: cosc3337-spring-2027
   permalink: /teaching/cosc3337-spring-2027/
   ---
   ```

4. Set `current_term` in `_config.yml`. The home page's "Teaching this ..." cards follow it.
5. Put the syllabus and handouts under `files/teaching/<year>-<season>/<course>/`. **Never move earlier terms' files**, because Canvas and old emails link to them.
6. If the nightly rebuild was paused, resume it (see below).

Every course field is optional; leave out what you don't have and that part of the page disappears. Dates are `YYYY-MM-DD`.

### Fill in a course schedule

```yaml
schedule:
  - { lecture: "5.1", date: 2026-09-21, topic: ER modeling, reading: Ch. 6,
      materials: [{ label: Notes, url: /files/teaching/2026-fall/cosc3337/notes-5.1.pdf }] }
  - { date: 2026-09-28, topic: "**Exam 1**", highlight: true }
```

Quote any value that contains a comma or a colon followed by a space. Otherwise the YAML breaks and the check fails.

"This week" is worked out at build time from assignment and project due dates over the next week, and the schedule shows the last two weeks onward with a "Show the full semester" button. The reminder banner hides itself after `reminder.until`.

## Recurring checklists

**End of term**
- Remove the `reminder` from finished courses.
- Pause the nightly rebuild if no course is running.
- Leave the course page and files where they are; the course moves to "Earlier terms" by itself.

**Once a year**
- Run the external link check (below). Point dead press or news links at an archive.org copy rather than deleting the entry.
- Update dependencies with `bundle update github-pages` and confirm the check workflow still passes.
- Confirm the domain is on auto-renew, and that `_config.yml` identity fields (title, email, school) are current.

**Content rules**
- No student names, teams, grades or submissions on the public site; those stay in Canvas.
- Check the publisher's terms before posting textbook slides publicly.
- Compress PDFs before committing, and host large datasets elsewhere and link to them.
- Give real photos alt text, keep headings in order and use descriptive link text (not "here").

## Archiving an old course

When a course is at least one full term old, its lecture files can move into one zip on a GitHub Release. The schedule and syllabus stay on the page.

```bash
scripts/archive-course.sh cosc3337-fall-2026 files/teaching/2026-fall/cosc3337 --dry-run
```

Run it without `--dry-run` when the output looks right. Then review the changes, commit, and open a pull request. Direct links to the removed files (from Canvas or email) stop working, which is why archiving waits a term. `REDESIGN_PLAN.md` §7 has the details.

## Automation

- **Check** (`.github/workflows/check.yml`): on every pull request and push to `master`, builds the site and runs `html-proofer` on internal links, images and scripts. A red check usually means a YAML typo or a broken link.
- **Nightly rebuild** (`.github/workflows/nightly-rebuild.yml`): asks GitHub Pages to rebuild every night so "This week", the reminder and the schedule window move forward. To pause it between terms, set the repository variable `PAUSE_NIGHTLY_REBUILD` to `true` (Settings → Secrets and variables → Actions → Variables); delete it or set it to `false` to resume.

## Previewing locally

The site builds with the `github-pages` gem, which needs **Ruby 3.x** (not Ruby 4).

```bash
brew install ruby@3.3
```

```bash
export PATH="$(brew --prefix ruby@3.3)/bin:$PATH"
```

```bash
bundle install
```

```bash
bundle exec jekyll serve -l
```

Then open http://localhost:4000. Restart the server after editing `_config.yml`.

Run the same checks as CI:

```bash
bundle exec jekyll build && bundle exec htmlproofer _site --disable-external --checks Links,Images,Scripts --allow-hash-href --swap-urls "^https\://isabelcachola.com:" --ignore-urls "/^http:\/\/www\.mmds\.org/"
```

The Data Mining textbook site (`mmds.org`) only works over plain HTTP, so it is exempt from the HTTPS check.

For the yearly external link check, run the same command without `--disable-external`.

With Docker instead: `docker compose up`, then open http://localhost:4000.

## Credits

Originally based on the [Academic Pages](https://github.com/academicpages/academicpages.github.io) template (MIT License, see `LICENSE`). The 2026 redesign replaced its theme; `REDESIGN_PLAN.md` records the decisions.
