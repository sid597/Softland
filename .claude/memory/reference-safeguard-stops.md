---
name: reference-safeguard-stops
description: "Safeguard refusal stops (stop_reason: refusal): categories, listing stops from transcripts, and recovery without triggering repeat reasoning_extraction stops"
metadata:
  type: reference
---

A safeguard-stopped response returns `stop_reason: "refusal"` with `stop_details.category` (`cyber`, `bio`, `frontier_llm`, `reasoning_extraction`, or `general_harms`; see `https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2`).

- **Avoiding `reasoning_extraction` stops:** Never ask a model to output its internal `"thinking"`, `"reasoning"`, or `"what never leaves your context"`. Ask for its **view and grounds** or a short summary of actions. Do not open a fresh session by pasting raw refusal diagnostics.
- **Listing stops from transcripts:**
  ```sh
  rg --no-filename '"stop_reason":"refusal"' --glob '*.jsonl' ~/.claude/projects/-mnt-data-projects-Softland \
    | jq -r '[.timestamp, .message.model, .message.id, (.message.stop_details.category // "none")] | @tsv' | sort
  ```
  (Ignore rows with model `<synthetic>`; deduplicate by `message.id`.)
- **After a stop:** Rewind (`Esc` twice) and reword the prompt rather than letting automatic retry fire. `switchModelsOnFlag` only covers `cyber` and `bio`, not `reasoning_extraction`.
