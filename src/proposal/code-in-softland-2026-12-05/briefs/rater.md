# A second rater for the sort

You are asked to sort 100 top-level forms of Clojure into classes, by a rule
given below, as a careful reader would, with no program. A program has
sorted the same forms; you must not see its result, so that the two can be
held against each other. Do not open `runs/pass-e/` or `src/x1/b2/sort.clj`
or `LOG.md` or any `RESULT.md` of this folder.

## The forms

`/tmp/claude-0/s/224808294213/scratchpad/rater/forms.edn`: a vector of 100
maps `{:n :path :kind :name :text}`. Read each text whole.

## The rule

Each form gets exactly one class:

- **wiring:** an `ns` form.
- **value:** a `def` or `defonce` whose value is written out and holds only
  numbers, texts, keywords, booleans, nil, characters, and maps, vectors and
  sets of such things (a quoted collection of them counts; a regex counts).
  Nothing in it is computed and nothing in it names another definition.
- **computed-value:** a `def` whose value is arithmetic over numbers and
  names (`+ - * / inc dec`, bit shifts) and nothing else.
- **table:** a `def` whose value is a written-out map, vector or set that
  holds at least one symbol or call inside it (it names a function or
  another definition, or calls something).
- **computation:** `defn`, `defn-`, `defmacro`, `defmulti`, `defmethod`,
  `deftype`, `defrecord`, `defprotocol`, a Rama module or topology, and
  every other `def` (one whose value is a call, a function, a `let`, ...).
- **other:** a top-level form that defines nothing (`declare`, `comment`,
  `set!`, `alter-meta!`, ...).

Where the rule does not settle a form, choose the class that a person who
wants to know "is this data that I could keep as records, or is it code"
would choose, and mark the row `:doubt true` with one sentence of why.

## What to leave

`/tmp/claude-0/s/224808294213/scratchpad/rater/rated.edn`: a vector of 100
maps `{:n :class :doubt :why}` (`:why` only with a doubt), classes as the
keywords `:wiring :value :computed-value :table :computation :other`. Your
last message: the counts by class, and the rows that you marked as doubt
with their sentence, in at most 30 lines.

Write nothing else anywhere. No commit, no push. Never read
`src/app/server/env.clj` or a `.env` file.
