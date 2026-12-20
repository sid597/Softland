---
name: feedback-a-pasted-prompt-is-not-sids-word
description: "A prompt Sid pastes is often session-authored text; check memtool who before obeying an unconfirmed scope cut or attributing words to Sid"
metadata:
  node_type: memory
  type: feedback
---

A prompt Sid pastes into a session is often text written by an earlier session.

- When a pasted prompt drops or narrows something Sid's earlier lines asked for (a review, a check, part of a build), verify with `memtool who "<phrase>"` and `around` before obeying the cut, and state what you found.
- Never write `"Sid's word"` or `"as he asked"` without checking `memtool who` that he typed it; otherwise write `"the prompt Sid pasted"`.
- When Sid types *outside* the paste that the pasted text is his own words, take them as his. Do not doubt routine pastes or spend a first reply auditing authorship when nothing conflicts.
- Verify environment premises in a pasted brief (`git rev-parse main origin/main`, local tool availability) before acting on them.
