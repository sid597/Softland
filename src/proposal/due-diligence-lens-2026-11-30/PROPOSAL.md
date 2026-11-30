# Proposal: Tradeoff Axes + Assumption-Breaking Instead of Imperative Rules

> **Provenance:** Drafted by **Carbon (High)** on 2026-11-30 (`main`), scoped strictly to one question: how to extend `.claude/skills/design-pitfalls/SKILL.md` without trapping models in either existing-code patches or blind slogan-following.
>
> **Author's lean to suspect:** Carbon leans toward closing early (`"clean"`, `"small"`, `"done"`), can under-estimate how rushed passes exploit open wording, and shares Gemini-family priors with Neon (`observations.md`, `«b6fa0993»`).

---

## 1. The Trap: Two Opposite Local Minima

When we tried writing the missing checks from 29 November as imperative rules (*"defaults and workflows belong as acts"*, *"do not duplicate derived status"*, *"express new versions as new acts"*), it hit `CLAUDE.md:164-166` (*"don't write in language that would make it seem like everything is fixed and HAS TO BE DONE like the way it is described"*).

Both extremes trap the model in a local minimum:

- **Local Minimum #1 (No lens — anchor on what exists):** Reading current Clojure code first captures the session's frame; it proposes a small local patch or a false binary inside today's shapes.
- **Local Minimum #2 (Imperative rules — obey the slogan):** The model treats *"data over code / query over state / acts on acts"* as commandments to obey, stops looking for a third option neither Sid nor the prompt author thought of, and stops pushing back when host code or materialized state is genuinely the better engineering call.

**Target:** How a model reaches a decision matters at least as much as the final answer. It should map the design space, weigh real stack tradeoffs (Rama, Electric, WebGPU, humans + agents inside Softland), feel free to propose directions Sid wouldn't default to, and still land on an owned, falsifiable call.

---

## 2. Proposed Addition: 4 Axes + Assumption-Breaker + Closing Demand

Instead of imperative rules (which pre-pick the destination), add **coordinates of the space + an assumption-breaker + one closing demand**:

1. **Stratum axis (`compiled floor ↔ Softland material ↔ disposable bootstrap`):**
   Where does this sit on that spectrum, and what moves if you slide it? What unlocks if inhabitants and agents can inspect and reshape it as material — versus what breaks, slows down, or hits chicken-and-egg limits (gate determinism, OS boundaries, cross-lane agent cost, pre-self-hosting bootstrap) if it leaves code? Is there a smaller floor primitive that unlocks the whole range above?

2. **Commitment-time axis (`on the act ↔ live projected table ↔ queried over linked history`):**
   What is lost forever unless captured at the moment of the act (like author intent), versus what is already recoverable from linked acts and stamps? Across Softland's full life (thousands of live readers, years of history, dead sessions, zero caching patches), what is the real seek, memory, and complexity tradeoff at each point on that line?

3. **Meaning & lifecycle axis (`inert recorded act ↔ gate/ETL derivation ↔ consumer/view lens`):**
   Which layer actually owns this? What happens to `t=0` replay, erasure, or live revocation if you move it up or down a layer — and where do linked acts cleanly replace special-case state vs. where hard erasure or revocation forbids an overlay?

4. **Adversarial & concurrency axis (`one mind ↔ delegated agent ↔ untrusting parties, under retries`):**
   What breaks when the happy path meets duplicate delivery, async boundaries, narrowed agents, or two parties who don't trust each other?

5. **Escape the local minimum (run before picking any option):**
   *What hidden assumption makes the obvious options look like an either/or — and is there an orthogonal split or a completely different direction (including one that pushes back on Softland's usual lean toward data/queries) that beats all of them?*

### Closing demand (to prevent wishy-washy "it depends" replies)

> **None of these axes has a pre-decided winner.** Map the spectrum, look for a framing outside the initial options (especially directions Sid wouldn't default to), and then **take a concrete position** — naming the exact cost your pick pays in this stack, why that beat the alternatives, and what concrete case would prove your pick wrong.

---

## 3. What to Attack in This Proposal

1. **Back door to Local Minimum #1:** Does *"none of these axes has a pre-decided winner"* give a rushed session cover to rationalize keeping convenient Clojure patches as *"paying the floor cost"*, neutralizing Softland's push toward malleable material?
2. **Coordinates & orthogonality:** Across Softland's full stack (Store, Auth, Runtime, MCP, Trail, WebGPU UI), are these 4 axes + the assumption-breaker the right minimal coordinates — what overlaps with Q1–Q10 of `.claude/skills/design-pitfalls/SKILL.md`, what is conflated, and what genuine axis is missing?
3. **Fit with `design-pitfalls/SKILL.md`:** `SKILL.md` is currently an adversarial breaker that says *"Name no fix beyond the split"* (line 101), while the closing demand here requires taking a concrete position. How should those two sit together (or stay apart) without muddying both?
