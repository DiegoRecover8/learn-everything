---
name: add
description: Learn Everything — load study materials (PDF, Word, PowerPoint, Jupyter notebooks, photos, text) and build or extend the roadmap.
argument-hint: "[file or folder]"
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash, PowerShell, Glob, AskUserQuestion
---

# Adding materials

Each file is read **once**. You turn it into study notes saved in the data folder, and from then on everything works from those notes. The original is never needed again and never modified.

**Basics.** The script is `python3 "${CLAUDE_PLUGIN_ROOT}/scripts/le.py"` (written `le.py` below; type the full command each time, never through a shell variable such as `$LE`, which zsh does not split into words). On Windows, or if `python3` or a `<<'JSON'` payload fails, follow "On Windows, or when `python3` fails" in `../learn/SKILL.md`: the `run` command from `le.py status`, and payloads written to a file and passed with `--in`. It prints JSON; errors come as `{"error": ...}` on stderr. The rules in `../learn/SKILL.md` ("Rules that always apply") hold here too. Run `le.py status` first if you do not know the learner's language yet; if there is no profile, follow `../setup/SKILL.md` first. If `exams` lists several and you do not know which one the materials are for, ask, then use `--exam <slug>` on every command.

Supported: PDF, DOCX, PPTX, IPYNB (Jupyter), RTF, JPG, PNG, WEBP, GIF, TXT, MD, CSV.

## 1. Get the files

Use whatever the learner already gave you:

- **Paths** in the command or the message. A file or folder dragged into the terminal arrives as its path (spaces may be escaped with `\`).
- **Attached files**: an attached file whose path you can see is a path like any other.
- **Images or text pasted into the chat** with no file behind them: they are already in the conversation. Go to step 4 and register them with `"pasted": true`.

If there is nothing yet, ask with AskUserQuestion:

- "📎 Drag them here": tell them to drag the files or a whole folder into this window and press Enter.
- "🔍 Find recent files": run `le.py find`. It lists recent supported files in Downloads, Desktop and Documents (`le.py find <folder>` searches elsewhere). Show them as a short numbered list (file name, folder, date) and let them answer with numbers, "all" or a folder. Files with `known: true` are already loaded.
- "📋 Paste them in the chat": photos (Ctrl+V) or text.

## 2. Check what is new

```bash
le.py source check "<file or folder>" ["<another>" ...]
```

Folders are scanned recursively. Each file comes back as `new`, `known` (already loaded, skip it), `unsupported` or `not_found`. If everything is `known`, say so and stop.

**Past or model exams.** A past exam, a sample exam or a teacher's practice exam is not study material: it shows what the real exam looks like. If a file looks like one (its name says exam, examen, parcial, final, test, convocatoria, model…, or its pages are numbered questions with points), or the learner says so, confirm with AskUserQuestion: "📝 It's an exam model" / "📚 It's study material". Exam models are registered with `"role": "exam"` (step 4) and used by `/learn:exam` to build mock exams with the same format.

**Before reading, warn the learner**, in their language and in one or two lines: how many files you are about to read, that this first read can take a few minutes (longer for long PDFs), and that it happens only once, because later sessions use the notes you save. Then start without waiting for an answer.

## 3. Read each new file

| Type | How |
|---|---|
| PDF | `le.py extract "<file>"` (see below). Do not open the PDF with the Read tool: on some computers it needs extra software, and page images cost many more tokens than text |
| DOCX, PPTX, IPYNB, RTF | `le.py extract "<file>"` prints the text (notebooks: Markdown, code and outputs, with `[cell N]` marks). If it reports `embedded_images` that matter (diagrams, plots, formulas as pictures), rerun with `--media "<home>/.cache/media/<file name>"` and Read them |
| Image | Read tool. Photos of handwritten notes or a whiteboard are fine |
| TXT, MD, CSV | Read tool |

**PDFs.** `le.py extract` needs nothing installed: it uses poppler if present, macOS's own PDF reader, or a built-in one.

- It prints the text with a `[p. N]` mark per page, then a `--- le.py:` line with the page count. When the text is too long for one output, it saves it and prints `text_file` instead: read that file with the Read tool in parts (offset and limit), never all at once.
- For a very long PDF you can also go in chunks: `--pages 1-40`, `--pages 41-80`…
- `little_text` lists pages with almost no text: scans, photos, slides that are mostly pictures. Turn the ones that matter into images with the `render` command it suggests (`le.py render "<file>" --pages 4,9-11`, at most 20 per call) and Read each image. Do the same for any page whose text mentions a figure, chart, diagram or formula that did not come through.
- A scanned PDF (every page in `little_text`) is read entirely through `render`, 20 pages at a time.

If a page is unreadable (bad scan, blurred photo), say which one and carry on. Do not guess its content. For several files, give a one-line progress note between files ("2 of 5 done").

## 4. Register the file

```bash
le.py source add <<'JSON'
{"path": "/abs/path/tema1.pdf", "title": "Tema 1: Electrostática", "summary": "One or two sentences on what it covers.", "pages": 24}
JSON
```

For pasted material, send `{"pasted": true, "title": "...", "summary": "..."}` instead of `path`. Write `title` and `summary` in the learner's language (the dashboard lists them).

For an exam model add `"role": "exam"`, and make the `summary` describe its format: "Final exam, June 2024: 30 multiple-choice questions, −0.33 per wrong answer, 60 minutes". The same call with `"role"` on a file already loaded changes its role.

It returns the source `id` (for example `s1`) and `notes_path`. The id is internal: it is how the roadmap and the questions point to the material. The learner never sees it, so give every material a `title` they recognise (for a notebook, its topic or the name of the file), and when you mention a material to them, use that title or the file name, never `s1`.

## 5. Write the notes

Write the notes with the Write tool to `notes_path`. These notes replace the original, so they must be **complete and faithful**, not a summary of a summary:

- Follow the structure of the original, with headings.
- Keep every definition, formula, law, date, name, list, classification and worked example.
- **Formulas in LaTeX**, inline between `$…$` and on their own line between `$$…$$`, with every symbol, index and exponent. Word and PowerPoint equations already come out of `le.py extract` as LaTeX: keep them as they are. In PDFs, text extraction garbles formulas (fractions split over lines, missing symbols, odd characters): `le.py extract` lists those pages in `formula_pages` with a `render_formulas` command. Render them, read each image, and write the formulas from the image, not from the extracted text. Do the same for any other page where a formula looks broken. In notebooks, Markdown cells keep their LaTeX: copy it as it is.
- Describe diagrams and figures in words: what they show and why they matter.
- Mark where things come from with `[p. 12]`, `[slide 7]` or `[cell 4]` at the start of each page's content (keep the marks `le.py extract` printed), so that `le.py notes` can later pull out just the pages a topic needs.
- Keep the wording of anything likely to be asked literally (definitions, articles of a law).
- Do not add content that is not in the file. Do not leave out content because it looks secondary.
- Use the language of the original.

For a long file, write the notes as you go instead of holding the whole document in memory: the first part with the Write tool, then each next part appended in Bash with `cat >> "<notes_path>" <<'EOF'` … `EOF`. In PowerShell there is no `cat >>` heredoc: add each next part with the Edit tool instead (replace the last line of the file with itself followed by the new part). To change something already written (a heading, a page range), use the Edit tool. Do not use `sed -i`: it takes different arguments on macOS and Linux and fails on one of them.

**Notes of an exam model.** Copy every question faithfully, with its number, points and options, plus the instructions, the scoring rules, the time allowed and the answers or solutions if the file has them. Start the notes with a short `## Format` section: number of questions, sections, types, scoring, penalties, time.

Repeat steps 3 to 5 for each new file.

## 6. Build or update the roadmap

When all files are in, propose the roadmap. If one already exists, get it with `le.py roadmap show` and extend it; do not start over.

- **Units** are the big blocks (3 to 8). **Topics** are what one study sitting can cover (roughly 15 to 30 minutes each).
- Order topics so that each one builds on the previous ones.
- `weight`: how much the topic matters in the exam. 1 is normal, 2 is important, 3 is central. Use the learner's hints (past exams, what the teacher stressed) when the materials give them.
- `sources`: where the topic is covered, each starting with the source id and with page ranges whenever you know them: `"s1 p.3-8"`, `"s2 slide 4-9"`, `"s3"` (whole file).
- `summary`: one sentence on what the topic covers.
- `concepts`: 3 to 6 key terms, a few words each. They make up the content map of the dashboard.
- Write unit and topic names, summaries and concepts **in the learner's language**, whatever the language of the materials: the dashboard shows them. The notes themselves stay in the original language.
- Cover everything in the materials. Do not add topics the materials do not cover.
- Exam models (`"role": "exam"`) are not topics. Use them only to set weights: a topic that comes up often in past exams weighs more.

**Preview the plan before asking.** Send the proposal with `--dry-run` first. It saves nothing and returns the plan that roadmap would give:

```bash
le.py roadmap set --dry-run <<'JSON'
{"units": [ ...the same payload as below... ]}
JSON
```

Then show the learner the proposal **in detail**, so they know exactly what they are agreeing to. Use this layout, in their language, with every number taken from the `--dry-run` output (`plan`, `exam`):

```
🗺️ Roadmap: 5 units · 18 topics
  1. Electrostática (4 topics)
     • Ley de Coulomb ★★ · Campo eléctrico ★★ · Potencial ★★★ · Condensadores ★
  2. …

📅 Study plan
  • Exam: 20 Jan 2027 → 52 days left · 30 min a day
  • New topics: 1 a day (new_per_day), all studied by 3 Jan (learn_until)
  • Review only: the last 10 days (review_days)
  • Every day: up to 20 reviews (review_cap) of what is due
  • 📝 Recommended mock exams: 23 Dec · 6 Jan · 13 Jan · 18 Jan (mocks.dates)
  • Goal: high mark · format: mixed
```

★ marks the weight (★ normal, ★★ important, ★★★ central). With no exam date, give `finish_estimate` instead of the date lines and say mocks are not scheduled. If `overload` is true, say plainly that the plan is tight and what would fix it (more minutes a day, a later date, or dropping low-weight topics). If `would_drop_cards` is more than 0, name the topics in `topics_with_cards_removed` and say their questions would be deleted.

Then ask with AskUserQuestion: "✅ Looks good, save it", "✏️ Change topics or weights", "⏱️ Change daily time or date". Change what they ask (time and date through `le.py init`, see `../setup/SKILL.md`), preview again, and only save when they confirm:

```bash
le.py roadmap set <<'JSON'
{"units": [
  {"name": "Electrostática", "topics": [
    {"name": "Ley de Coulomb", "weight": 2, "sources": ["s1 p.1-6"], "summary": "Fuerza entre cargas puntuales.",
     "concepts": ["carga puntual", "constante de Coulomb", "superposición"]},
    {"name": "Campo eléctrico", "weight": 2, "sources": ["s1 p.7-15"], "summary": "Campo creado por distribuciones de carga.",
     "concepts": ["líneas de campo", "dipolo", "distribuciones continuas"]}
  ]}
]}
JSON
```

Topics that keep their name (or carry their `id`) keep their progress. If the command refuses because a removed topic has questions, keep that topic, or ask the learner before using `--drop`.

If the exam still has a provisional name (the learner chose "Name it from my materials" in setup), propose two or three names drawn from the materials with AskUserQuestion, then save the choice with `le.py init` and `"exam": {"slug": "<slug>", "name": "<name>", "rename": true}`.

## 7. Close

Tell the learner in two or three lines: how many files (and exam models) and topics, and that the plan they confirmed is saved. Do not repeat the whole plan. Then offer to start the first session now (`/learn`).
