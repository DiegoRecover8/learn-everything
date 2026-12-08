# Exercises: types, asking, grading

## Question types

Every question is stored as a card. `topic`, `type`, `prompt` and `answer` are required; `explanation` (why the answer is right) and `source` (`"s1 p.9"`) are strongly recommended. `source` keeps the internal id so the script can find the notes; when you show a source to the learner, name the material (the session file gives it as `source` for stored questions and `source_names` for new topics, and `le.py notes` prints `cite as "…"`), never `s1`.

| `type` | What it is | `answer` | Extra fields |
|---|---|---|---|
| `mcq` | Multiple choice, one correct | the correct option, copied exactly | `options`: 3 or 4 strings |
| `multi` | Multiple choice, several correct | list of correct options | `options`: 4 to 6 strings |
| `tf` | True or false | `true` or `false` | — |
| `cloze` | Fill the gap. The prompt marks it with `___` | the missing text | `accepted`: other valid wordings |
| `short` | Short answer: a word, a number, one sentence | the expected answer | `accepted`: other valid wordings |
| `essay` | Open question: explain, compare, solve a problem | a model answer | `rubric`: the key points a full answer must contain |
| `order` | Put steps or items in order | list in the correct order | — |
| `match` | Pair two columns | list of `[left, right]` pairs | — |

Favour the types that match the exam:

| `exam_type` | Mostly | Also |
|---|---|---|
| `test` | `mcq`, `multi`, `tf` | `cloze` |
| `essay` | `essay`, `short` | `cloze`, `order` |
| `problems` | `essay` (worked problems), `short` (numeric result) | `mcq` |
| `oral` | `short`, `essay` | `tf` |
| `mixed` | a balance of all | — |

## Writing good questions

- Take them from the notes. One idea per question.
- Ask for understanding and application, not only recall: "what happens if…", "why…", "which case applies…".
- Wrong options must be plausible: the mistakes a real student makes.
- Do not give the answer away in the prompt.
- **Where the right option goes.** Writers tend to put the right answer first, and learners pick up on it. The session file has `answer_slots`, chosen at random by the script: `mcq_correct` says which letter (A to D) the right option takes in each new multiple-choice question you write, in order (first new question, first letter; with 3 options, skip any D), and `tf_answers` says whether each new true-or-false statement should be true or false. Follow them, so the right answer lands evenly on every letter and true and false come up about as often. Questions from the bank already come with their options shuffled: ask them in the order given.
- For `cloze`, hide the key term, not a filler word.
- For problems, use the data and notation of the materials, with new numbers.

## Asking

One question at a time, then wait.

- `mcq`, `tf`: use AskUserQuestion with the options, so the learner can click, in the order decided above (do not move the right one to the top). Do not mark any option as recommended and do not put hints in the descriptions. For `tf`, the options are exactly "✅ True" and "❌ False" (in the learner's language), nothing else.
- AskUserQuestion always adds its own free-text choice ("Other") at the end. You cannot remove it, so do not mention it and never add an option of your own like "Other" or "I don't know". If the learner types there anyway, grade what they wrote (for a `tf`, "verdadero", "V", "yes" and so on count as true).
- `multi`: AskUserQuestion with `multiSelect`.
- `cloze`, `short`, `essay`, `order`, `match`: ask in the conversation and let them type. For `order` and `match`, show the items shuffled.

Show a light progress cue ("Question 3 of 8"). If the learner says "I don't know", do not push: count it as quality 0 and explain.

## Grading: quality 0 to 5

The script schedules the next review from this number, so grade honestly.

| Quality | Meaning |
|---|---|
| 5 | Correct, sure and immediate |
| 4 | Correct, with some hesitation or a slip in wording |
| 3 | Correct with effort, or right after a small hint, or mostly complete |
| 2 | Wrong or incomplete, but the right idea was close |
| 1 | Wrong; recognised the answer once shown |
| 0 | Blank or no idea |

3 or more counts as correct. Below 3 the question comes back tomorrow.

- `mcq`, `tf`, `multi`, `order`, `match`: correct is 5 (or 4 if they said they guessed); wrong is 1. A `multi`, `order` or `match` that is mostly right is 2.
- `cloze`, `short`: accept `answer`, anything in `accepted`, and any wording that means the same. Ignore accents, capitals and small typos unless spelling is the point. For numbers, accept sensible rounding and require the unit if the exam does.
- `essay`: compare against `rubric`. All key points and well reasoned: 5. One minor point missing: 4. About two thirds: 3. About half: 2. Less: 1.

## Feedback

Right after each answer. How much depends on the result: a right answer needs little, a wrong one is where the learning happens.

**Right (quality 3 or more): brief.**

```
✅ Correct! One sentence with the reason, not just the fact.
📄 Tema 1, p. 9
```

Do not over-explain. If it was right but shaky (quality 3), add the one detail that would have made it sure.

**Wrong or incomplete (quality 2 or less): explain properly.** Spend the extra tokens here; it is what the learner needs.

```
❌ Not quite.
✔️ Correct answer: …
🔍 Why your answer doesn't work: what their choice actually describes, or the step where the reasoning went wrong.
💡 Why the correct one is right: the rule or definition from the notes, in two or three sentences.
🧩 Example or trick to remember it: a short case, a contrast table of the two ideas they mixed up, or a memory hook.
📄 Tema 1, p. 9
```

- Start from what they got right, if anything, and name the exact mistake. If it is a classic confusion, name it ("this mixes up field and potential").
- For `mcq` and `tf`, also say in one line why the option they picked is tempting but wrong.
- For `essay`: list which rubric points were covered and which were missing, and show in one or two sentences how the missing ones would be written.
- For problems: show the step where it went off, then the correct step.
- Keep it to about 6 to 10 lines. If they still look lost, offer to go over the idea again from the notes before the next question.
- Never just say "wrong". Never mock. Never inflate a wrong answer into a right one.
