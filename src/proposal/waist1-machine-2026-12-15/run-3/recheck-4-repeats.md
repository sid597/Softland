# Re-check of the sort, slice 4 of 4: the repeats and "Nothing left"

Written 15 December 2026 by one reviewing session. Every line is a session's;
nothing here is his, and each mark below is his to turn. The ledger is not
changed.

- **Rows checked:** 53 of 53.
- **Rows whose mark I would change:** 8 (K007, K056, K109, K114, K171, K210,
  K216, K245). By new mark: fault 3 (K171, K245, K210's table half), his 2
  (K007; K109's lane half), same as another row 1 (K114, as K020), theirs 1
  (K056), later 1 (K216, as its own row).
- **Rows whose mark holds but whose point the question leaves out:** 5
  (K049 and K075 under Q8 line 4; K166 and K174 under Q11 row 5; K206 under
  Q8 line 7).
- **Sources opened:** 13 sources of rows (`check-laws-v3.md`, `shapes.md`,
  `mend-core-report.md`, `gate-1-report.md`, `reprove-report.md`,
  `fusion-report.md`, `reconcile-report.md`, `MORNING.md`, and the B, C, D, E,
  F and G reports on their branches), and beside them `proofs/LAWS.md`,
  `proofs/Machine/Core.lean`, F's `src-store/softland/store/intents.clj` on
  `path2/allowed-intents`, `src-store/softland/store/act.clj`, and
  `src-store/README.md` (the 2 December ruling). The record was searched
  twice (releases; the sitting's answers): it shows Q7 found not his, in a
  session's text that he pasted (‹d1f48af4›); his answers to the other
  questions were not read, so a root that turned is not followed here.

Held first against decision-sitting 1, 2, 3 and design-pitfalls 3, 7, 11,
then the rest; and against `CLAUDE.md`, "Who decides what". "DS" is
`.agents/skills/decision-sitting/SKILL.md`, "DP" is
`.agents/skills/design-pitfalls/SKILL.md`. Sources are under R2 unless named.

| id | mark now | mark it should be | test or question, by page and number | why, with one case in plain words (at most three sentences) | source opened |
|---|---|---|---|---|---|
| K007 | same as K001 | his, a line of Q8 | DS 15; `CLAUDE.md`, "what a session draws from his yes is not written as his" | Section K's line (LAWS.md:440) says law 21's answering acts "become an 'I am here' or any voice of hers (stated)", but what was stated at P4 was the wider "any taken act of hers on the fixed path"; Q4 asks which reading and never mentions this line, and Q8 line 8 mends only the opening. Case: Sid picks (a) at Q4, and a session reading section K next week takes "I am here or a voice" as a line stated to him, though Asha's clock rule was a session's wording. Question: "Section K's line on law 21 is tagged '(stated)' though nothing like it was stated: does it follow your Q4 answer, and lose '(stated)'?" | `check-laws-v3.md:42` (item 6); LAWS.md:440 |
| K109 | same as K043 | split: the act-id half same as K043; the lane half his, a line of Q9 | DS 6, 11; DP 4 | Gate-1's line names two ids, and Q9 asks only the act's. Law 55 makes a lane's id "from its maker (law 54)", and `shapes.md` makes it "the same way" (§14, lines 734 and 780: one hash of the maker and a pick), yet nobody has asked its bytes or length, and Q9 weighs "the lane inside the id" at today's "up to 256 characters", a form law 55 already retires (today a lane's id may be any keyword or a UUID, `src-store/softland/store/act.clj:376`). Case: every act of Asha's names her lane for good, and every citation that crosses lanes carries it (Q9's own option), so the lane id's form is a door that opens one way like the act id's, and Q9's cost of "inside" may be wrong by sixteen times. Question: "Is a lane's id, like an act's, one 16-byte hash of its maker and a pick, and does that change your answer on whether the lane sits inside the act id?" | `gate-1-report.md:383`; `shapes.md:728-780` |
| K171, K245 | same as K037 | same as K037 for the form; a fault for the default meanwhile | DS 14, 3; `CLAUDE.md`, the floor and "the smallest default"; DP 11 | Until something kept says whose an agent is, the Lean lends to any agent with no right to give, and B asks `:own-agent?` "default yes, so by default the two agree" (B-report, "For Sid"): law 24 breaks by leaking, and Q5 names no default for the meanwhile (its "until then" covers only the making act). Case: Asha holds see on "plans" with no right to give and lends it to Ben's agent scout; today that is taken and Ben reads plans through scout, which is Q5's own second trace, live now. The fault: meanwhile the default is "not her own", unless something kept says the agent is hers, as the base record written by hand already does for the making act; that needs no word of his. | B-report `path2/stands`, "For Sid"; `MORNING.md:214` |
| K210 | same as K003 | split: the laws half same as K003; the table half a fault | DP 1, 2; DS 3 | F's entry form has no column for one owner's give: it "rides on `:give`", the holder's right to give of law 24, while Core.lean keeps it apart as `ownerGive` (F-report, item 1). Q3 recommends that one owner's give stay a default a lane may raise, and a default needs its own entry to be set. Case: Asha, Ben and Cy set "an owner gives a permission" to two of three in their lane; on F's form that number either has no place or also binds Dee, who gives from a permission she holds, though the two powers are set by different people. | F-report `path2/allowed-intents`, "For Sid" 1 |
| K216 | same as K025 | later, as its own row (not Q7's question) | DP 3; DS 4, 6, 8 | Another question that shares a word: Q7 asks who checks a release across lanes (and the record shows Q7 was then found not to be his, ‹d1f48af4›, a paste of «8bb4f0dd»); this asks what a release is, inside one lane as well (part to part, out to the network). Law 45 already says "the release is lent, and ends when the see it was lent from ends", which a lend from her see gives by law 25 (`shapes.md`), while Core.lean and F keep `release` as a kind of its own with a row of its own (Core.lean:174, :1798): a kind where a value of the right would do. Case: Asha releases part "raw" to "summary" in lane 1 for a stored reaction; none runs before the interpreters are merged (as K024's note has it), so no release is kept before then and the form waits; the brief that writes the act's kinds should not take Core.lean's separate kind as given. | F-report, "For Sid" 4; LAWS.md law 45; Core.lean |
| K114 | later, "Nothing left" | same as K020 (a cost of Q2's option B) | DS 11 | The note answers "one act in two places", but the source says the two proofs rest on where acts sit: a removal by silence starts an owner state on the fixed path, "while a change of the policy or of a person's record sits there and not on the fixed path". Q2's option B puts the policy and the keys on the base's fixed path, and its list of costs leaves out that `aPolicyChangeTakesTOrAHand` and `aKeyIsRevokedByItsPersonOrByT` then need another argument. Case: Ben, alone after a removal by silence, changes the base's policy; under B the proof that this takes T loses its ground. | `reprove-report.md:148-153` |
| K056 | later, "Nothing left" | theirs | DS 1, 3; DP 11 | The row's own words make it theirs: "which rows are intents is the part's own matter, as data". The default lives in code, as inputs of F's `intents.clj` (`defaults`: an intent is a row whose `:holds` has `:intent`; its answer is the row's `:result-of`); what is missing for a part to choose is a stored rule that says which rows are intents. Case: Asha's part "mail" treats every row it holds as an intent, Ben's part marks some; today both get the default fixed in F's code. | `shapes.md:895-899`; `intents.clj` on `path2/allowed-intents` |
| K049, K075 | same as K013 | same as K013; Q8 line 4 leaves a point out (his) | DS 2, 3; DP 11, 7 | Line 4 adds three items to law 9's closed list ("holds sign-in ways, caps and global rules"), but run 3's own sort puts more into the base's policy: the door's two distances (K017's note), the numbers of the ceilings (K033, K155, K158), the rule on adding a key (K016's note), and each default of Q3 if a base may set it; F-report item 4 already finds two numbers of the policy with no kind. Case: Asha's base sets a door distance in its policy, and law 9 says the policy holds no such thing, so each new number becomes another change of a law. Question: "Does law 9 list what the policy holds, or say it holds the base's rules and numbers, as data, these being today's?" | `mend-core-report.md:280`; F-report "For Sid" 4; LAWS.md law 9 |
| K166, K174 | same as K055 | same as K055; Q11 row 5 leaves a point out (his) | DS 13, 2, 4; DP 5, 7 | Row 5's "what the other costs" gives only the machine's cost ("an item that changes after it starts, which the machine does not have"); what the recommended reading costs people is not shown, and the third road is missing: law 25's "capped by what its lenders hold now", read at each decision, which today's store does (`allows-now`, B-report), or a permission as an item in a slot (`shapes.md` §9). Case: Asha narrows Ben's write from five parts to three; read as an end and a new permission, every lend Ben made from it falls (law 26: "nothing lent from the old one comes back"), on the three parts too, and his agents stop mid-run. The change-in-place line is a session's derivation (`shapes.md:572`), so the row should say so. | B-report "For Sid"; `reconcile-report.md:538`; `shapes.md:563-575` |
| K206 | same as K093 | same as K093; Q8 line 7 leaves a point out (his) | DP 1, 2; DS 1, 8 | Q8 line 7 says an agent's refused act is read by "the person who answers for the agent" and that "the machine does it already"; in the machine one field of the record, `root` (Core.lean:1604, from `actRoot` at :711: the top of the chain of the first right the act names), decides both whose count the act goes to, which run 3 sorted as theirs to set (K085), and who reads its refusal (:1677), which law 40's "by nobody else" makes a floor; whose agent it is (Q5) is a third fact, one per agent. Case: Asha, who holds the right to give, lends see on "plans" to Ben's agent scout; scout's write is refused, and the machine shows it to Asha and not to Ben, whose agent it is; a lane that changes whose count a borrower's act goes to would also change who reads its refusals. Question: "Who reads an agent's refused act: the person whose agent it is (Q5), or the person its count goes to?" | E-report `path2/read-cover-fence`, "For Sid"; Core.lean:680-720, 1600-1677 |

**Checked, and nothing found:** K008, K011, K012, K014, K046, K047, K048,
K051, K052, K057, K064, K070, K072, K074, K078, K082, K084, K099, K110, K112,
K116, K147, K148, K153, K161, K162, K163, K167, K173, K178, K181, K184, K186,
K188, K195, K196, K199, K200, K221, K246.

Notes on some of these, none of which changes a mark:

- **K014.** The note says Q8 "puts to him each wording he did not see"; it
  puts eight. The mark holds because `check-laws-v3.md` found every other
  changed wording follows what was put ("All other changed laws and lines
  follow what was put and answered").
- **K052, K008.** Law 55 has a lane born owned by the person whose agent
  made it, and the 2 December ruling calls it a draft. They agree: the store's
  draft is already his, and "nothing in the store moves work from a draft
  into his lane" (`src-store/README.md:1668`). Q6's claim that the backdoor
  cannot open today rests on that.
- **K074.** Core.lean draws "signed in" from every vault entry started, ended
  or not (Core.lean:1629), so erasing an entry ends no standing, as the note
  says.
- **K196.** D's report read the Lean before the mend; the mended core asks a
  release in the landing lane (Core.lean:999-1021), which is Q7's B, as Q7
  says.
- **K148.** The fusion's one read needs that no open challenge ends alone
  (its own note, `fusion-report.md:201`); in Core.lean an answer closes every
  earlier challenge at once (`openChallenges`, Core.lean:860), so the
  condition holds. A cost of the fusion, not a point for him.
- **K116.** The reprove report says "the build will say so": a new kind or
  starter (Q2, Q6) breaks the walk at `lake build`, so nothing is lost.
