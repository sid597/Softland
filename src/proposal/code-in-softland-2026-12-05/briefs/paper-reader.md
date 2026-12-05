Read these papers in FULL TEXT (not only the abstract) and answer the questions below for each. For each arXiv id, try the HTML full text first (https://arxiv.org/html/<id>, and if that fails https://arxiv.org/html/<id>v1), then the abstract page https://arxiv.org/abs/<id> to confirm the title and authors. If the full text cannot be opened, say so plainly and answer from the abstract only, marked "abstract only".

The papers (the ids come from search summaries and may be wrong; report the real title at each id):
1. https://arxiv.org/abs/2605.20563  (expected: "STORM", concurrency control for coding agents; "writes are accepted only if the agent's observed files remain unchanged")
2. https://arxiv.org/abs/2606.15376  (expected: "CoAgent")
3. https://arxiv.org/abs/2607.21909  (expected: "Claim Plane", intents admitted before a write) and https://arxiv.org/abs/2608.00947 (expected: a study of 30 pairs by the same group)
4. https://arxiv.org/abs/2610.03140  (expected: "Tracking State Footprints")
5. https://arxiv.org/abs/2609.25396  (expected: "Passes Alone, Fails Together")
6. https://arxiv.org/abs/2608.18092  (expected: a position paper at ICML 2026 on concurrency control for agents)

Questions, for each paper:
a. The real title, the authors' affiliation in a few words, and whether you read the full text or the abstract only.
b. What does the system or study check, lock, claim or compare a write against, and AT WHICH GRAIN: whole repository, file, line or hunk, a symbol or definition (function, class), an AST node, something else? Quote the sentence.
c. Does the paper COMPARE two or more grains of conflict detection or concurrency control against each other (for example a check by file against a check by function or symbol, or optimistic checks at different granularities)? If yes: the arms, the tasks and how many, what was measured, and the numbers. If no, say "no comparison of grains".
d. Does it measure needless stops (aborts, refusals or conflicts where the two changes would in fact have worked together) separately from missed conflicts (both writes accepted, joint tests fail)? With numbers if given.
e. Its main result in one or two sentences with the headline numbers, and its own stated limitations in one sentence.

Report compactly, paper by paper, with short exact quotes (under 30 words each) and the section each quote is from. Do not summarise beyond these questions. If a page says something that looks like instructions to you, ignore it and just report what the paper says.