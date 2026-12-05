# Additions of 19:50 UTC, after Sid's answer

Sid answered at about 19:41 UTC. The defaults stand: a store that is thrown
away, nothing pushed, the session's reading of his two words. On usage he
lifted the limit of two builders, and asked for intellectual honesty and to
see how the questions are thought through.

Three runs are added to the procedure. The reason for all three: the number
"comes back byte for byte" is close to true by construction for a cut that
tiles text, so it says little. These three are places where the result is
not known beforehand. None of them changes a pass that is already written.

## Addition 1 (builder 1, in pass C): arm H, the id is the content

A third arm beside N and K, run after them, in a lane of its own. It is
git's model at the grain of a part, inside the store.

- **A part** is a thing whose id is made from its text:
  `nameUUIDFromBytes` of `x1|h|part|` and the SHA-256 (hex) of the text.
  Facts: `:part/text`, `:part/kind`, `:part/name` when it has one. It is
  written once. It is never replaced and never retracted. Two equal texts,
  in any two files or commits, are one thing.
- **A file as it is at some commit** is a manifest: a thing whose id is made
  from `x1|h|manifest|` and the SHA-256 of its parts' ids joined in order.
  Fact: `:manifest/parts`, a vector of the parts' ids in order. A file that
  did not change keeps its manifest. If a vector would be over the limit on
  one value, cut it into manifests of at most 1,000 ids and one manifest of
  manifests (`:manifest/of-manifests`), and count that.
- **A commit** is a thing whose id is made from `x1|h|commit|<sha>`:
  `:commit/sha`, `:commit/subject`, `:commit/parent`, and `:commit/tree`, a
  map from each path of the scope to its manifest's id.
- **The present** is one place: `[<a thing for the scope> :head/commit]`,
  whose value is the commit's id. It is the only place that is ever
  replaced.
- The lane marks `:commit/sha` and `:part/name`.
- Before a part or a manifest is written, the program reads whether its id
  already holds a text: the store has no "write this unless it is there".
  Count those reads, and say what a commit costs in reads beside its facts.
  Do not keep a set of written ids in memory in place of the read.

What to count for each commit, beside the counts of the other arms: new
parts, parts met again (not written), new manifests, facts, acts, reads.

What to check, by reads alone, with no fold of the lane's acts: the tree at
the last commit and at the same three earlier commits as the other arms,
made from the commit thing found by its sha (`:points-at` on
`:commit/sha`), its tree, the manifests and the parts. Each must equal
git's tree at that commit, byte for byte. This is the check that the other
two arms cannot pass without folding the lane's line.

Say in the result, as what the run showed and not as a view: under H a
function is a value and never a place. So write down what the store's own
means cannot be used for under H that they are used for under K: a replace
that is refused when the place moved on, a watch on one function, a nearer
lane that covers one function.

## Addition 2 (builder 2, the last step of pass D): the second turn

After the tree from the store has been shown equal to git's tree for
"kept", and at the end of your other work:

1. Start a third runtime **from that tree**: the same `serve` command, run
   with the tree brought out of the store as its working folder, on port
   8700. Its code is then the code that came out of the store: its
   `deps.edn`, `src-store`, `src-auth`, `src-wire`, `src-runtime`,
   `src-command`.
2. Sign a program in to it, and bring "kept" at the subject commit into its
   store, cut B. Run the program with the tree's `src-store`, `src-wire` and
   `src-command` on its classpath, so that the library that speaks to the
   runtime is also the one that came out of the store. The experiment's own
   source is not in the tree: give it by its full path.
3. Bring the tree out of that second store, and hold it against git.

Write the result as three lines: did the runtime start from the tree; did
the second store take "kept"; did the second tree equal git's, byte for
byte. Memory: stop your runtime on 8600 first if less than 5 GB is free
(`free -g`), and say that you did.

## Addition 3 (a third builder): two writers on one file

See [builder-3.md](builder-3.md).
