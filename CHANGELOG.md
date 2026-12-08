# Changelog

All notable changes are listed here. The project follows [semantic versioning](https://semver.org).

## Unreleased

## 0.3.1 — 2026-12-08

### Fixed

- **Windows.** The skills used `python3` and `<<'JSON'` payloads, which fail on Windows: `python3` is often missing there, and PowerShell has no heredocs. Now `le.py status` prints `run`, the exact command for that computer's Python, every payload command takes `--in <file.json>` (written with the Write tool, works in any shell), and payloads are read as UTF-8 whatever the console's encoding. The session-start hook goes through `scripts/le.sh`, which tries `python3`, `python` and `py -3`.
- **Formulas.** Equations made with the Word or PowerPoint equation editor were dropped from `le.py extract`. They now come out as LaTeX (`$…$`, or `$$…$$` on their own line): fractions, powers, indices, roots, sums, integrals, brackets, accents and matrices. In PDFs, pages where formulas probably came out garbled are listed in `formula_pages`, with the command to render them so Claude writes them from the image.
- **Materials named, not numbered.** Explanations and questions cited materials as `s1`, `s2`… Now `le.py notes` and the session files name each one by its title and file name (`Redes neuronales (redes.ipynb), cell 4`), and the skills cite them that way.
- **The right option is no longer usually A.** Stored multiple-choice questions come with their options shuffled, and each session file has `answer_slots`, random positions for the right option of the new questions (and true or false for new true-or-false ones), so every letter comes up about as often.

### Added

- `le.py date`: today's date and weekday from the computer's clock, a calendar of the coming months, and dates checked with their weekday (`le.py date 20/1 +30 +2m`). Setup uses it for the exam date instead of working dates out from memory, and `le.py status` includes `today`.

## 0.3.0 — 2026-11-30

### Added

- **Past exams as models for mock exams.** When you load a past or sample exam, it is saved as an exam model (`"role": "exam"` in `le.py source add`) instead of study material. `/learn:exam` then offers a mock with the same format: number of questions, sections, types, scoring, penalties and time. `le.py mock` lists the models, and the dashboard marks them.
- **Recommended mock exams in the plan.** With an exam date, the plan recommends a mock 4 weeks, 2 weeks, 1 week and 2 days before the exam (`plan.mocks`). On those days `/learn` offers the mock first, the session-start lines mention it and the dashboard shows it. It stays optional.
- **The full plan before you confirm it.** When a roadmap is built, Claude first previews it with `le.py roadmap set --dry-run` and shows every unit and topic with its weight, topics per day, the day the syllabus is done (`learn_until`), the review-only days (`review_days`), the daily reviews and the recommended mock dates. Nothing is saved until you say yes.
- **Delete the whole profile** from `/learn:data` (`le.py reset --confirm everything`): the learner, XP, streak, achievements and every exam go to `.trash/`, after an explicit confirmation.

### Changed

- **More feedback on wrong answers.** A wrong answer now gets the correct answer, why yours does not work, why the right one does, and an example or a trick to remember it. A right answer still gets one short line.
- **The content map is an interactive tree.** Units fold and unfold, with "Expand all" and "Collapse all" and a progress bar per unit. Big exams open only the unit you are on, and the choice is remembered. The roadmap folds by unit the same way. With many or long topics, the old map broke its connecting lines and could grow past 10,000 pixels.
- Saving a session no longer shows "now record" or the command name: Claude says a short "💾 Saving your session…" in your language.
- True-or-false questions offer exactly two options. The free-text choice that Claude Code adds to every question cannot be removed, so an answer typed there is graded as well.

## 0.2.3 — 2026-11-19

### Fixed

- `plugin.json` listed `hooks/hooks.json`, which Claude Code already loads on its own, so the hooks file was declared twice and could be reported as a duplicate. The extra entry is gone.

## 0.2.2 — 2026-11-18

### Fixed

- A true-or-false question whose answer came as the text `"false"` instead of `false` made the whole session fail to save. Both forms are accepted now.
- Commands could fail on macOS (zsh) when Claude kept the script path in a shell variable, or edited the notes with `sed -i`. The skills now say to type the command in full, and to append notes with `cat >>` and fix them with the Edit tool.

### Added

- Demo video at the top of the README.

## 0.2.1 — 2026-11-17

### Fixed

- **PDFs no longer need poppler.** `le.py extract` reads the text of a PDF page by page with poppler if it is installed, macOS's own PDF reader otherwise, or a built-in reader as a last resort, and `le.py render` turns pages with figures or scans into images. Nothing has to be installed, and reading text instead of page images uses far fewer tokens.
- **Setup showed only four languages.** A question can hold four options at most, so the six languages are now split into the most likely ones plus "🌍 More languages".
- **"Type the exact date" was hard to find.** Setup no longer points to the hidden "Other" choice: questions that may need typing (exact date, name, minutes) have an explicit "✏️" option.
- **After changing the language, most of the dashboard stayed in the old one.** The unit, topic and material names were written in the first language. Setup now offers to translate them (`le.py labels show` / `labels set`), keeping all progress, and new roadmaps are always written in the learner's language.
- The dashboard said "+ 1 new topics".

### Added

- **Choose the exam when you start.** With several exams, `/learn` asks which one to study (with days left and today's work for each), and what to do: today's plan, a review or a mock exam.
- **Several sessions in parallel.** Each conversation sticks to its exam (`--exam` on every command), and writes take turns through a lock, so two windows studying different subjects never lose XP or streak days.
- **`/learn:review`**: review a topic, a unit, everything from one material, or your weakest topics, due or not. It is also offered at the end of each session.
- **"Review" buttons in the dashboard**, on each topic and material: they copy the command (`/learn:review fisica-ii t3`) to paste into Claude Code.
- **One dashboard per exam, with a switcher** at the top to jump between them.
- The session-start lines mention your other exams.
- **Jupyter notebooks (.ipynb)** and **RTF** files as materials.
- Long extracted texts are saved to a file to read in parts, instead of being cut off.
- README: "Do I need to know how to code?" in the FAQ.
- Banner at the top of the README and the plugin icon (`.claude-plugin/icon.png`).

## 0.2.0 — 2026-11-16

### Changed

- **The plugin is now called `learn`**, so every action has its own command and they all show up when you type `/learn`: `/learn:setup`, `/learn:add`, `/learn:exam`, `/learn:dashboard`, `/learn:data`. `/learn` still runs the daily session. To update from 0.1: `claude plugin uninstall learn-everything@learn-everything`, `claude plugin marketplace update learn-everything`, `claude plugin install learn@learn-everything`. Study data is not affected.
- **Setup asks everything with clickable options**: name, level, exam name, exam date, daily time, goal, format and where your materials are. "Other" is always there to type your own answer.
- **The language is asked first, with flags**, and every question after it comes in that language.
- **Education levels work worldwide**: secondary school, university, postgraduate, and professional or competitive exams (certifications, licences, *oposiciones*).
- **Dashboard re-organised**: achievements take one row of badges with the next one to unlock (the full list opens on demand), and a new "Your focus" card shows your strongest and weakest topics.
- The README is ready for a public repository, in English and Spanish.

### Added

- **Content map** in the dashboard: every unit and topic with its key concepts, coloured by progress.
- **Recap when you come back**: the session-start lines and the opening of each `/learn` session show what you covered last time, your strong and weak topics, your progress and today's plan.
- **Easier ways to add materials**: drag and drop, pasting photos or text in the chat, and `le.py find`, which lists recent study files in Downloads, Desktop and Documents to pick from.
- A notice before reading materials that the first read can take a few minutes and only happens once.
- **Six languages** for the dashboard, status lines and achievements: English, Spanish, French, German, Italian and Portuguese, in `scripts/i18n/` (one JSON file per language).
- `le.py notes <topic>` prints only the pages of the notes a topic needs.
- Renaming an exam, including its folder (`"rename": true` in `le.py init`), and naming an exam after its materials.
- `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, issue and pull request templates, and a GitHub Actions workflow that runs the tests.

### Token use

- The five action commands are not loaded into Claude's context until you type them.
- Study sessions and mock exams read the notes of one topic (about a tenth of a 40-page file) instead of whole files.
- Command output is compact JSON (`roadmap show` is about 40% smaller).

### Removed

- The old dashboard screenshot (a new one will come with the demo video).

## 0.1.0 — 2026-11-16

First version.

- One skill, `/learn`, with `setup`, `add`, `exam`, `dashboard` and `data` actions.
- Material ingestion (PDF, DOCX, PPTX, images, text) with hash-based deduplication and saved study notes.
- Roadmap of units and topics, and a daily plan that adapts to the exam date and daily intensity.
- Eight exercise types, SM-2 spaced repetition, mock exams.
- Streak with freezes, XP, levels and 16 achievements.
- Self-contained HTML dashboard with the roadmap map, activity, accuracy and review forecast.
- Backups before every write, export, restore, and delete-to-trash.
