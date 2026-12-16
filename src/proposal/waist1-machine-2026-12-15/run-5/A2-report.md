# A2 · The review's changes to the act and its door: the report

Written by the session that made the changes (Opus 5.5, no subagent), on the
brief `run-5/A2-act-door-changes.md` on `main`. Branch `path2/act-door`,
worktree `/mnt/data/projects/Softland-path2-act-door`, from `945f0dda` (brief
A's build as the review read it). Paths are from `/mnt/data/projects/Softland`;
`R4` and `R5` are `src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`;
"the review" is `R4/night/act-door-review.md`, and its breaks are B1 to B9.

A session does not judge its own build. A fresh session should read the diff
(`git diff 945f0dda..path2/act-door`) before brief H stands on it or Sid
merges it.

## Part 1: what waits on no answer

Done on 16 December 2026. Each change below was shown red once: a sentence
was written into a proof before the code changed, and the proof was run
again after. The one exception is a note, which no check holds.

### The changes

| | Change | Proof and sentence | Red line: what the proof printed before the change | Commit |
|---|---|---|---|---|
| N5 | `declaration/stray-reason` tests the sign-in's party against `:who` before it holds the act id to `:who`. A thing whose sign-in names another party, or none, is a stray (`:sender-not-who-signed-in`), answered under no id (B5). | Door proof, new: "A thing whose sign-in names another party than its :who is a stray, answered under no id, so nobody else can use her id (law 54): …" | `got: [nil nil nil true nil nil nil]` where `[nil :sender-not-who-signed-in :sender-not-who-signed-in true :sender-not-who-signed-in :sender-not-who-signed-in :sender-not-who-signed-in]` was expected. Zed's two things carried her act id (`true`), and neither was a stray. Nor was a thing with no sign-in, a sign-in that is text, or a sign-in that names nobody. | `4c33430d` |
| N7 | A key of small order is no key. The key's form (`:key-hex`) and `signature/fault` both refuse each 32-byte text whose y, with the sign bit left out, is one of libsodium's seven: 0, 1, p − 1, the two y of order 8, p and p + 1. That is fourteen texts in all (B7). | Door proof, new: "A key of small order is no key: the fourteen texts of 32 bytes …" | `got: [#{:ok} #{nil :signature-does-not-hold} [nil nil nil] :ok]` where `[#{:payload-not-of-its-kind} #{:key-malformed} [:key-malformed :key-malformed :key-malformed] :ok]` was expected. The form took all fourteen texts in a key. One signature (R the key `01` and 31 zero bytes, S zero) held over her act's digest for at least one of them. For the key `01…00` it held over three digests: her act, her act with another pick, and an "I am here". | `d1e0fe11` |
| N8 | The door appends no keyword that does not read back as itself (`act/readable-keyword?`), wherever it sits. The walk of the ceilings stops at it, and the door says `:read-the-act` (B8). | Door proof, new: "The door appends no keyword whose printed form does not read back as the same keyword, wherever it sits: …" | `got: [[:appended :appended :appended :appended :appended :appended] :malformed :appended]` where the six were to be `{:could-not :read-the-act}`. The six: `(keyword nil "a/b")` and a keyword with a space in a row's value; `(keyword nil "x/y")` as a key of `:based-on`; `(keyword "n/s" "y")` in a set; `(keyword nil "note.a/b")` as an entity; a keyword with a space in her signature. The gate's check gave `:malformed` both before and after. | `e08da8d3` |
| B9 | A row that gives `:v nil` together with the slot says two states, and is refused, as sentence 7 says. A row that gives `:v nil` alone is still a row with no state. | Act proof, sentence 7 (`[A 7]`), with two rows added to its list: `{:v nil :is :hide}` and `{:v nil :is :inherit}` | Its words for the two new rows were `:ok :ok`, where `:row-says-two-states` was expected twice (39 passed, 1 failed). | `6ce5e03d` |
| B9 | An id or a word in a setting's or a piece's value is held to the length of an id (`:id-text`, 256), as a row's key is. Before, it was held to a value's token (`:token-text`, 65,536). | Door proof, new: "An id or a word in a setting's or a piece's value is held to the length of an id …" | `got: [:appended :appended :appended :appended :appended :appended]`, where the first three were to be `{:could-not :fit-the-ceilings, :ceiling :id-text}`. These were a marked key of 256 letters and one of 60,000 in a setting's value, and a sign-in way of 256 letters in a piece's value (31 passed, 1 failed). | `158845ea` |
| B9 | The note on the door's time (`declaration/time-part`) now says that law 21's silence clock reads it. It used to say that no rule of the code reads it. | None: it is a note. | None | `85fca1ff` |
| | Three of the notes above are wrapped again to the tree's width. No code changed. | | | `60c9cfc0` |

I also ran the review's own script b3 again on this tree, with Rama's jar on
the path and no cluster. Two of its eight values are now turned away with
`:read-the-act`: the keyword that has no namespace and a slash in its name,
and the keyword with a space. The other six print as they did, each with one
digest.

### The proofs at the last commit of part 1

Both were run in the worktree at `60c9cfc0`, and each exits 0:

- `clojure -M:store -m softland.store.act-proof`: "Checks: 40 passed, 0
  failed, 0 errors, in 12 groups." The base's id is still
  `854baadd-043a-8101-a02d-6512de3ba73c`, and an act's id is still
  `e2a6cc9a-965b-8c4f-a6f2-6b4fcc1ba36f`.
- `clojure -M:store -m softland.store.door-proof`: "Checks: 32 passed, 0
  failed, 0 errors, in 8 groups." At `945f0dda` it was 28; the four new
  sentences above make the difference.

Sentences `[A 1]` to `[A 22]` each print `PASSED`, and so do the four new
ones. Sentence 7 now holds two more rows.

One sentence of the door proof now reads differently. "The gate's check of
the record …" no longer says that the check refuses a record whose sign-in
names another party. It says instead that this is the test for a stray, not
the check's: `:sender-not-who-signed-in` is now a stray's word, and none of
the check's reasons.

### Every change beyond the brief

From `git diff --stat 945f0dda..60c9cfc0`:

```
 src-store/softland/store/act.clj              | 25 ++++---
 src-store/softland/store/door.clj             | 15 +++--
 src-store/softland/store/door/README.md       |  4 +-
 src-store/softland/store/door/ceilings.clj    | 37 ++++++++---
 src-store/softland/store/door/declaration.clj | 93 +++++++++++++++------------
 src-store/softland/store/door/digest.clj      | 11 ++--
 src-store/softland/store/door/signature.clj   | 46 ++++++++++++-
 src-store/softland/store/door/words.clj       |  2 +-
 test-store/softland/store/act_proof.clj       |  3 +-
 test-store/softland/store/door_proof.clj      | 74 ++++++++++++++++++++-
 10 files changed, 232 insertions(+), 78 deletions(-)
```

These are the changes the brief did not name:

1. **N5: the check keeps no rule of its own.** `declaration/rules` and the
   code behind it, `rule-checks`, held one rule: `:signed-in-is-the-sender`.
   A gate tests for a stray first, as `check` requires. With the test now in
   `stray-reason`, that gate never reaches the rule. Had the rule been kept,
   it would have answered a stray with a refusal under the id, which is the
   very harm of B5. The word `:sender-not-who-signed-in` therefore moved from
   the check's reasons to the stray words. Two notes in `door.clj` became
   false and were rewritten: they now say that such a thing is a stray, and
   that this is the only case in which the door sends a stray.
2. **N5: where the test sits among the stray tests.** It comes after
   `:no-act-id` and `:act-id-malformed`, and before
   `:act-id-not-made-from-the-act`. I read "first" as "before the act id is
   held to `:who`", since that test alone would accept any `:who`. A thing
   with no act id stamp still gets `:no-act-id`.
3. **N7: both places.** The review offered either `:key-hex` or
   `signature/fault`. Both now refuse, from one list kept in
   `signature.clj`, and `act.clj` now requires
   `softland.store.door.signature`.
4. **N8: the test is in the walk of the ceilings, not in
   `digest/readable-hex-of`,** where the review put it. That function gets
   the text in pieces, and a keyword's text can sit inside a piece beside
   other text. To tell such a keyword it would have to read the door's own
   text again, or walk the thing a second time. The walk of the ceilings is
   the one walk of the door that meets each keyword before the digest. Its
   `:unreadable` now covers such a keyword, so the door's word is
   `:read-the-act`. The text of that word in `words.clj`, step 3 of the
   door's README and a note on `readable-hex-of` now say so.

   The gate's check runs the same walk first, so it now stops at such a
   keyword at the walk. I checked its word with a scratch script (below),
   against this tree and against the walk of `945f0dda`. For nine places
   such a keyword can sit, it said `:malformed` before as well, with one
   exception: a keyword with a space in a part of her signature that is not
   declared was `:unknown-part`, and is now `:malformed`.
5. **N8: what it costs.** These timings are from this desktop, with JDK 21,
   a scratch script (below) and a warm-up, five runs each. They are sizes,
   not measures.

   | Thing | The walk, before | after | The door's whole step, before | after |
   |---|---|---|---|---|
   | a set of 380 keywords of 65,534 characters, in `:based-on` (near the most that fits under a thing's 25,165,824 bytes) | 0.1 to 0.2 ms | 82.2 to 82.6 ms | 91.0 to 107.5 ms | 182.7 to 188.1 ms |
   | a million keywords of 2 to 7 characters, in a list under one key of `:based-on` | 60.9 to 65.1 ms | 118.5 to 149.0 ms | 188.6 to 237.4 ms | 259.6 to 267.8 ms |

   The walk now runs the form's test of a keyword, a regular expression, on
   every keyword. The text of the digest runs the same test again later, and
   the gate's check pays for the walk too. A faster test that gives the same
   answers would cut both costs: one pass over the letters below U+0080, and
   the regular expression for the rest. It is not made here, because the
   door's cost is N3's, in part 2.
6. **B9, `:v nil`: the form's engine gains one option, `:nil-kept`.** With
   it, a part she gave as nil holds nil in the one form, so a rule can tell
   it apart from a part she left out. Only a row's `:v` has the option, and
   `:each-row-says-a-state` reads a nil `:v` as no value. A row that gives
   `:v nil` is refused either way: with no state if it stands alone, with
   two if the slot is beside it. So no act that a gate takes holds one.
   `act/content` of such an act now holds the nil, so its content digest is
   no longer that of the same act without it.
7. **B9, an id in a setting's value: a piece's value is held too.** The walk
   counted everything under the key `:value` as a value. That key belongs to
   a setting and to a piece of the policy. In edition 1 both hold only ids,
   words of the form and numbers, never a free value. So `:value` left the
   walk's value slots, and both a setting's and a piece's value are now held
   to 256.

### Left out, and why

- **The door turning away a thing whose `:who` is not the party who signed
  in.** The door holds both and could give a word for this, so that no such
  stray reaches a depot, where it would be kept for good. It was not asked
  for, and it changes what the door appends. N5 alone stops the harm of B5.
  It is one step and one word, for brief H or a later change.
- **N7: decoding the point.** A key is still accepted if its 32 bytes name
  no point of the curve, or give a y past the prime. No signature holds for
  such a key, so it harms nobody but the one who records it. Refusing it
  would cost a modular power for each key, and an act can hold up to 1,024
  keys.
- **N8: a faster test of a keyword.** See item 5 above.
- **Part 2's changes** (N1, N2, N3, N4, N6, the place for "everyone", and
  the sign-in stamp of the base's first acts) wait on
  `R5/sitting-3-answers.md`.

### What comes to Sid from part 1

- **No change of part 1 widens what edition 1 takes.** N7, N8 and the two
  B9 changes each take less than before. They now refuse a key of small
  order, a keyword that does not read back, a row with `:v nil` and the
  slot, and a long id in a setting's value. A later list of fields can take
  each of these again (law 6). N5 changes no stored byte: the depot keeps
  such a thing whatever a gate says, and the only change is whether it is
  answered under an id.
- **A session's lines inside the form, each his to stop:**
  - A thing whose sign-in names another party than its `:who` is a stray,
    not a refusal.
  - A key is refused for small order by libsodium's list of seven y, and a
    text that names no point is accepted.
  - A nil `:v` beside the slot counts as two states.
  - A setting's or a piece's value holds no keyword longer than an id.
- **A cost, in numbers:** the test of keywords at the door, item 5 above.

### Forms of `R4/shapes.md` that change

- "A session's lines inside a form, each his to stop", item 8 (lines 182 to
  187): "the gate refuses an act in which they differ" becomes "a thing in
  which they differ is a stray, answered under no id".
- Section 6, the key (line 375): `{:public <bytes> :scheme :ed25519}`,
  which must not be of small order.
- Section 6, the setting (line 371) and the piece of the policy (line 373):
  `:value <value>`, in which a keyword is held to the length of an id, as a
  row's key is.

### The harness

The harness's sentence for the act door, on `path2/conformance`, reads this
branch at `945f0dda`: `proofs/compare/builds.edn`, `:A`. This session did not
move it. It is to be run again at this branch's last commit.

What follows I found by reading, not by a run.

- **It no longer loads against this branch.**
  `proofs/compare/src/softland/compare/conform/a_door.clj:85-86` reads the
  private var `declaration/rule-checks` for `:signed-in-is-the-sender`, and
  N5 removed that var. Its `id-ok` (line 111) should become
  `(nil? (declaration/stray-reason arrived))`, which now covers the
  sender's half too.
- **The result should stay the same.** Its things carry the sender's half
  of the machine's id in `:who`, and the act's sender in the sign-in. The
  two differ exactly where `Act.idOk` is false. Before N5, the sender rule
  caught those; after it, the stray test does.
- **What only a run can show** is whether N7 or N8 moves a case. That would
  take a keyword in the machine's cases that does not read back.

### What was run, read and assumed

- **Run:**
  - Both proofs at each commit of part 1, in the worktree.
  - The review's b3 on the worktree, with `-M:store-module` (Rama's jar, no
    cluster).
  - Four scratch scripts, below. They test which keys of small order the
    JDK accepts and which encodings decode; which keywords Rama's
    serializer gives back as given; the cost of the keyword test; and the
    gate's check of such keywords against the old walk and the new.
  - No cluster was started and no lock taken.
- **Read:**
  - The review, whole, and brief A2.
  - Every file changed above.
  - Laws 21 and 58.
  - The core's `Act.idOk` and `Line.answer` (`af839ec6`).
  - The lines of `R4/shapes.md` named above.
  - The harness's `a_door.clj` and `builds.edn`.
- **Assumed:**
  - That a depot's record goes through Nippy as Rama's jar has it, as the
    review assumed.
  - That brief H's gate tests for a stray before it reads its record of ids
    and before `check`, as `check`'s note requires.
- **Not run:**
  - The harness.
  - Brief H's gates.
  - The store's other proofs, which have failed at compile since brief A
    (A's report, "Brief H's proofs that now fail").

### The scratch scripts

Each was run from the worktree with
`clojure -M:store -e '(load-file "<script>")'`. The one that needs Nippy was
run with `-M:store-module` instead. The scripts sat in the session's scratch
folder and are copied here whole, since that folder does not last.

<details><summary>Which keywords Rama's serializer gives back as given (-M:store-module)</summary>

```clojure
(require '[taoensso.nippy :as nippy] '[softland.store.act :as act])
(def cases
  [["no ns, slash in name" (keyword nil "a/b")]
   ["ns with slash" (keyword "n/s" "y")]
   ["space" (keyword "a b")]
   ["ns space" (keyword "n s" "y")]
   ["empty name" (keyword nil "")]
   ["empty ns" (keyword "" "a")]
   ["name /" (keyword nil "/")]
   ["ns a, name /" (keyword "a" "/")]
   ["name starts with digit" (keyword "1a")]
   ["colon inside" (keyword "a:b")]
   ["devanagari mark" (keyword "क्ष")]
   ["comma" (keyword "a,b")]
   ["quote" (keyword "a\"b")]
   ["hash first" (keyword "#a")]
   ["readable :a/b" :a/b]
   ["readable :a" :a]
   ["lone surrogate" (keyword (str "a" (char 0xd834)))]
   ["name with two slashes, no ns" (keyword nil "a/b/c")]
   ["ns a, name b/c" (keyword "a" "b/c")]])
(doseq [[what k] cases]
  (let [back (nippy/thaw (nippy/freeze k))]
    (println (format "%-32s readable? %-5s | back as given? %-5s | back: ns %s name %s"
                     what (act/readable-keyword? k) (and (= k back) (= (namespace k) (namespace back)) (= (name k) (name back)))
                     (pr-str (namespace back)) (pr-str (name back))))))
(shutdown-agents)
```

It printed:

```
no ns, slash in name             readable? false | back as given? false | back: ns "a" name "b"
ns with slash                    readable? false | back as given? false | back: ns "n" name "s/y"
space                            readable? false | back as given? true  | back: ns nil name "a b"
ns space                         readable? false | back as given? true  | back: ns "n s" name "y"
empty name                       readable? false | back as given? true  | back: ns nil name ""
empty ns                         readable? false | back as given? true  | back: ns "" name "a"
name /                           readable? false | back as given? true  | back: ns nil name "/"
ns a, name /                     readable? false | back as given? true  | back: ns "a" name "/"
name starts with digit           readable? false | back as given? true  | back: ns nil name "1a"
colon inside                     readable? false | back as given? true  | back: ns nil name "a:b"
devanagari mark                  readable? false | back as given? true  | back: ns nil name "क्ष"
comma                            readable? false | back as given? true  | back: ns nil name "a,b"
quote                            readable? false | back as given? true  | back: ns nil name "a\"b"
hash first                       readable? false | back as given? true  | back: ns nil name "#a"
readable :a/b                    readable? true  | back as given? true  | back: ns "a" name "b"
readable :a                      readable? true  | back as given? true  | back: ns nil name "a"
lone surrogate                   readable? false | back as given? false | back: ns nil name "a?"
name with two slashes, no ns     readable? false | back as given? false | back: ns "a" name "b/c"
ns a, name b/c                   readable? false | back as given? true  | back: ns "a" name "b/c"
```

Four keywords come back as other keywords: two with a slash in a name that
has no namespace, one with a slash in its namespace, and one with half of a
surrogate pair. Every keyword that does not read back is now turned away by
the door, these four among them. As the brief asks, the rule is broader than
what Nippy changes.

</details>

<details><summary>The keys of small order, and what the JDK does with them</summary>

```clojure
(require '[softland.store.door.signature :as signature])
(import '[java.math BigInteger] '[java.util HexFormat])
(def p (.subtract (.shiftLeft BigInteger/ONE 255) (BigInteger/valueOf 19)))
(defn m [x] (.mod ^BigInteger x p))
(defn inv [x] (.modPow ^BigInteger x (.subtract p (BigInteger/valueOf 2)) p))
(def d (m (.multiply (BigInteger/valueOf -121665) (inv (BigInteger/valueOf 121666)))))
(defn le->int [^bytes b] (let [r (byte-array 32)] (dotimes [i 32] (aset-byte r i (aget b (- 31 i)))) (BigInteger. 1 r)))
(defn int->le [^BigInteger y sign]
  (let [be (.toByteArray y) out (byte-array 32)]
    (dotimes [i (min 32 (alength be))] (aset-byte out i (aget be (- (dec (alength be)) i))))
    (when (= 1 sign) (aset-byte out 31 (unchecked-byte (bit-or 0x80 (aget out 31)))))
    out))
(defn hexs [^bytes b] (.formatHex (HexFormat/of) b))
;; affine twisted Edwards addition, a = -1
(defn add [[x1 y1] [x2 y2]]
  (let [dxy (m (.multiply d (m (.multiply (m (.multiply x1 x2)) (m (.multiply y1 y2))))))
        x3 (m (.multiply (m (.add (.multiply x1 y2) (.multiply y1 x2))) (inv (m (.add BigInteger/ONE dxy)))))
        y3 (m (.multiply (m (.add (.multiply y1 y2) (.multiply x1 x2))) (inv (m (.subtract BigInteger/ONE dxy)))))]
    [x3 y3]))
(defn sqrt-ratio [u v]
  ;; x = u v^3 (u v^7)^((p-5)/8)
  (let [v3 (m (.multiply v (m (.multiply v v)))) v7 (m (.multiply v3 (m (.multiply v3 v))))
        x (m (.multiply (m (.multiply u v3)) (.modPow (m (.multiply u v7)) (.divide (.subtract p (BigInteger/valueOf 5)) (BigInteger/valueOf 8)) p)))
        vx2 (m (.multiply v (m (.multiply x x))))]
    (cond (= vx2 (m u)) x
          (= vx2 (m (.negate u))) (m (.multiply x (.modPow (BigInteger/valueOf 2) (.divide (.subtract p BigInteger/ONE) (BigInteger/valueOf 4)) p)))
          :else nil)))
(defn decode [^bytes b]
  (let [y0 (le->int b) sign (if (.testBit y0 255) 1 0) y (.clearBit y0 255)]
    (when (< (.compareTo y p) 0)
      (let [u (m (.subtract (.multiply y y) BigInteger/ONE)) v (m (.add (.multiply d (.multiply y y)) BigInteger/ONE))]
        (when-let [x (sqrt-ratio u v)]
          (cond (and (zero? (.signum x)) (= 1 sign)) nil
                (not= sign (if (.testBit x 0) 1 0)) [(m (.negate x)) y]
                :else [x y]))))))
(def identity-pt [BigInteger/ZERO BigInteger/ONE])
(defn times8 [pt] (let [p2 (add pt pt) p4 (add p2 p2)] (add p4 p4)))
(def y8a (le->int (.parseHex (HexFormat/of) "26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05")))
(def y8b (le->int (.parseHex (HexFormat/of) "c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a")))
(println "y8a + y8b = p ?" (= (m (.add y8a y8b)) BigInteger/ZERO))
(def ys {"0" BigInteger/ZERO "1" BigInteger/ONE "p-1" (.subtract p BigInteger/ONE) "y8a" y8a "y8b" y8b})
(doseq [[nm y] ys sign [0 1]]
  (let [b (int->le y sign) pt (decode b)]
    (println nm "sign" sign (hexs b) "| decodes:" (some? pt) "| [8]P = O:" (when pt (= (times8 pt) identity-pt))
             "| order 1 or 2 (P or 2P = O):" (when pt (or (= pt identity-pt) (= (add pt pt) identity-pt))))))
;; non-canonical: y = p, p+1 (both representable)
(doseq [[nm y] {"p" p "p+1" (.add p BigInteger/ONE)} sign [0 1]]
  (println nm "sign" sign (hexs (int->le y sign)) "| decodes per RFC 8032:" (some? (decode (int->le y sign)))))
;; What the JDK does: verify with each small-order key a signature R=S... try the signature of R = key bytes, S = 0
(def digest-a (byte-array 32 (byte 7)))
(def digest-b (byte-array 32 (byte 9)))
(doseq [[nm y] (merge ys {"p" p "p+1" (.add p BigInteger/ONE)}) sign [0 1]]
  (let [k (hexs (int->le y sign))
        key {:scheme :ed25519 :public k}
        sig {:key nil :bytes (str k (apply str (repeat 64 "0")))}
        idsig {:key nil :bytes (str (hexs (int->le BigInteger/ONE 0)) (apply str (repeat 64 "0")))}]
    (println nm "sign" sign "fault, R=A S=0:" (signature/fault key digest-a sig) (signature/fault key digest-b sig)
             "| R=identity S=0:" (signature/fault key digest-a idsig) (signature/fault key digest-b idsig))))
;; A random real key decodes and is not of small order
(let [kp (.generateKeyPair (java.security.KeyPairGenerator/getInstance "Ed25519"))
      h (signature/public-hex (.getPublic kp)) pt (decode (.parseHex (HexFormat/of) h))]
  (println "a JDK key decodes:" (some? pt) "| [8]P = O:" (= (times8 pt) identity-pt)))
(println "64 a's decodes as a point?" (some? (decode (.parseHex (HexFormat/of) (apply str (repeat 64 "a"))))))
(shutdown-agents)
```

It printed the following before N7:

```
y8a + y8b = p ? true
0 sign 0 0000000000000000000000000000000000000000000000000000000000000000 | decodes: true | [8]P = O: true | order 1 or 2 (P or 2P = O): false
0 sign 1 0000000000000000000000000000000000000000000000000000000000000080 | decodes: true | [8]P = O: true | order 1 or 2 (P or 2P = O): false
1 sign 0 0100000000000000000000000000000000000000000000000000000000000000 | decodes: true | [8]P = O: true | order 1 or 2 (P or 2P = O): true
1 sign 1 0100000000000000000000000000000000000000000000000000000000000080 | decodes: false | [8]P = O: nil | order 1 or 2 (P or 2P = O): nil
p-1 sign 0 ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f | decodes: true | [8]P = O: true | order 1 or 2 (P or 2P = O): true
p-1 sign 1 ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff | decodes: false | [8]P = O: nil | order 1 or 2 (P or 2P = O): nil
y8a sign 0 26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05 | decodes: true | [8]P = O: true | order 1 or 2 (P or 2P = O): false
y8a sign 1 26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc85 | decodes: true | [8]P = O: true | order 1 or 2 (P or 2P = O): false
y8b sign 0 c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a | decodes: true | [8]P = O: true | order 1 or 2 (P or 2P = O): false
y8b sign 1 c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac03fa | decodes: true | [8]P = O: true | order 1 or 2 (P or 2P = O): false
p sign 0 edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f | decodes per RFC 8032: false
p sign 1 edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff | decodes per RFC 8032: false
p+1 sign 0 eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f | decodes per RFC 8032: false
p+1 sign 1 eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff | decodes per RFC 8032: false
0 sign 0 fault, R=A S=0: :signature-does-not-hold nil | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
0 sign 1 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold nil
1 sign 0 fault, R=A S=0: nil nil | R=identity S=0: nil nil
1 sign 1 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
p-1 sign 0 fault, R=A S=0: :signature-does-not-hold nil | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
p-1 sign 1 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
y8a sign 0 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
y8a sign 1 fault, R=A S=0: nil :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
y8b sign 0 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: nil nil
y8b sign 1 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
p sign 0 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
p sign 1 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
p+1 sign 0 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
p+1 sign 1 fault, R=A S=0: :signature-does-not-hold :signature-does-not-hold | R=identity S=0: :signature-does-not-hold :signature-does-not-hold
a JDK key decodes: true | [8]P = O: false
64 a's decodes as a point? true
```

Eight of the fourteen texts decode, and they are the eight points of small
order. The other six do not decode: y 1 and y p − 1 with the sign bit set,
and the four texts past the prime.

Before N7, the JDK accepted a forged signature with S zero for six of the
eight that decode, though only two digests and two forgeries were tried.
For the identity and for one key of order 8 it held on both digests; for
four others, on one. It accepted none for the six texts that do not decode.

A key from the JDK's own generator decodes and is not of small order. So
does the act proof's key of 32 bytes of `aa`.

</details>

<details><summary>The cost of the test of a keyword</summary>

```clojure
(require '[softland.store.door.additions :as additions]
         '[softland.store.door.ceilings :as ceilings]
         '[softland.store.door.ids :as ids])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def base {:version 1 :who asha :lane (ids/lane-id asha (u 1)) :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(defn ms [f] (let [t0 (System/nanoTime) got (f)] [(/ (- (System/nanoTime) t0) 1e6) got]))
(defn through [thing] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}}))
(dotimes [_ 200] (through base))
(def kws (assoc base :based-on (into #{} (map (fn [i] (keyword (format "%s%05d" (apply str (repeat 65529 "v")) i)))) (range 380))))
(def small-kws (assoc base :based-on {:seen (vec (map (fn [i] (keyword (str "k" i))) (range 1000000)))}))
(doseq [[label thing] [["380 keywords of 65,535 letters" kws] ["1,000,000 keywords of 2 to 7 letters" small-kws]]]
  (dotimes [_ 2] (ceilings/over thing) (through thing))
  (let [walks (mapv (fn [_] (first (ms #(ceilings/over thing)))) (range 5))
        doors (mapv (fn [_] (first (ms #(through thing)))) (range 5))]
    (println label "| the walk (ceilings/over), ms:" (mapv #(format "%.1f" %) walks) "| the door's whole step, ms:" (mapv #(format "%.1f" %) doors)
             "|" (if (:could-not (through thing)) (dissoc (through thing) :appended) :appended))))
(shutdown-agents)
```

The script's label says 65,535 letters, but each keyword is 65,534: 65,529
v and five digits. Before N8 it was run twice. The first time, the million
keywords sat straight in `:based-on`, and its count ceiling of 4,096 turned
them away; hence the one map around them in the script as it stands. The
lines it printed, with "before" and "after" added at the start of each line
here:

```
before 380 keywords of 65,535 letters | the walk (ceilings/over), ms: [0.2 0.1 0.1 0.1 0.1] | the door's whole step, ms: [107.2 107.5 105.1 91.2 91.8] | :appended
before 380 keywords of 65,535 letters | the walk (ceilings/over), ms: [0.2 0.1 0.1 0.1 0.1] | the door's whole step, ms: [107.3 107.2 106.7 103.6 91.0] | :appended
before 1,000,000 keywords of 2 to 7 letters | the walk (ceilings/over), ms: [60.9 63.0 65.1 64.9 64.9] | the door's whole step, ms: [237.4 231.5 190.3 191.8 188.6] | :appended
after 380 keywords of 65,535 letters | the walk (ceilings/over), ms: [82.6 82.3 82.2 82.2 82.4] | the door's whole step, ms: [182.7 183.2 188.1 183.6 184.7] | :appended
after 1,000,000 keywords of 2 to 7 letters | the walk (ceilings/over), ms: [148.8 149.0 144.2 119.4 118.5] | the door's whole step, ms: [259.6 267.8 261.2 262.2 262.8] | :appended
```

</details>

<details><summary>The gate's check of such a keyword, with the walk of this tree and with the walk of 945f0dda</summary>

`old_ceilings.clj` holds the output of
`git show 945f0dda:src-store/softland/store/door/ceilings.clj`, saved in the
scratch folder. Loading it over the new namespace gives the check the old
walk.

```clojure
(require '[softland.store.act :as act]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.ceilings :as ceilings])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def lane (ids/lane-id asha (u 1)))
(def her-act {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes]
              :stands-on [(u 3)] :based-on {(u 61) 41}
              :facts [{:e :note-17 :k :title :v "Groceries, Friday" :replaces (u 60)}]})
(defn stamped [x who]
  (assoc x :act-id (ids/act-id asha lane (u 2)) :door-time 1 :rules-edition 1 :base-point 0
           :signed-in {:who who :verifier (u 40) :at 12}))
(def spaced (keyword "person.a b"))
(def slash (keyword nil "a/b"))
(def space (keyword "a b"))
(def cases {"1 a :who with a space" (stamped (assoc her-act :who spaced) spaced)
            "2 a row's :e with a space" (stamped (assoc-in her-act [:facts 0 :e] (keyword "note a")) asha)
            "3 slash in a row's value" (stamped (assoc-in her-act [:facts 0 :v] slash) asha)
            "4 space in a row's value" (stamped (assoc-in her-act [:facts 0 :v] space) asha)
            "5 a key of :based-on" (stamped (assoc her-act :based-on {(keyword nil "x/y") 1}) asha)
            "6 in a set in a row's value" (stamped (assoc-in her-act [:facts 0 :v] {:a #{(keyword "n/s" "y")}}) asha)
            "7 an entity" (stamped (assoc-in her-act [:facts 0 :e] (keyword nil "note.a/b")) asha)
            "8 her signature" (stamped (assoc her-act :signature {:key (u 71) :bytes "00" :odd space}) asha)
            "9 a value in :based-on" (stamped (assoc her-act :based-on {:seen [space]}) asha)})
(defn words [] (into (sorted-map) (map (fn [[k v]] [k [(ceilings/over v) (:refuse (declaration/check v))]])) cases))
(println "at this tree:" (words))
(load-file "<the scratch folder>/old_ceilings.clj")
(println "with the walk of 945f0dda:" (words))
(shutdown-agents)
```

At `60c9cfc0` it printed `[:unreadable :malformed]` for each of the nine
cases. With the walk of `945f0dda` it printed `[nil :malformed]` for each,
except case 8, her signature, which was `[nil :unknown-part]`.

</details>

## Part 2: what sitting 3 answered

Done on 16 December 2026, on the section "For A2, part 2" of
`R5/sitting-3-answers.md` (`78af95c7` on `main`), which stands over the
brief's list where they differ. Each change was shown red once. For most,
a sentence was written into a proof first and seen to fail. For N3 and N4,
the new proofs were also run on a scratch copy of the tree. N3's copy was
the branch at `9c88e467`. N4's copy changed the review's three lines.
The one change with no red is a note on `:give`, which no check holds.

A session does not judge its own build. A fresh session should read the
diff (`git diff 48550e64..dd521caa`, and the whole of
`git diff 945f0dda..path2/act-door`) before brief H stands on it or Sid
merges it.

### The changes

| | Change | Proof and sentence | Red line: what the proof printed before the change | Commit |
|---|---|---|---|---|
| N1 | `act/content` writes an item that the act itself starts by its place in the act: its index, a whole number from 0, where an id of the form (`:uuid`, `:id`) names it. Its `:ends` and its place are written so too. A value is not renamed. The act as she sends it keeps the hash ids (line 4). | Door proof, new, after `[A 13]`: "An item that the act itself starts is named in its content by its place in the act, not by its id …" | `got [3 [#uuid "3c1a9faa…" #uuid "…0021"] true true #uuid "3c1a9faa…" false]` where `[1 [0 (u 33)] true false 0 true]` was expected. That is three content digests for one change from Asha with pick 2, Asha with pick 3 and Zed with pick 2, and the seat named Ben's ownership by its hash id. | `78e73e73` |
| N2 | `:based-on` is a map from a 16-byte id to a whole number from 0 to 2^62 − 1, at most 4,096 entries, left out or empty allowed, nothing else (line 2). The door appends no other: a new word, `:take-its-based-on`. The gate's check refuses it `:based-on-not-ids-to-whole-numbers`. No second ceiling: see "Left out". | Act proof: `[A 9]` written again (4 taken, 12 refused), and a new sentence that its whole numbers are of fixed width. Door proof: `[A 9, the record]` written again; the setting's sentence (a keyword of 300 letters in `:based-on` is now held to `:id-text`); the door's eleven words. | Act proof 38 passed, 2 failed; door proof 30 passed, 3 failed: the sentences named. | `9c88e467` |
| N3 | The door's whole step takes about a tenth of a second on the heaviest thing within every ceiling, and on turning one away (line 3). The three numbers change: a new count of parts, `:parts` 65,536; the bits of a number at the door, `:number-bits` 256 (it was 217,706); and the bytes counted as the text will cost, never fewer. Faster paths that change no byte make up the rest: see "Every change beyond the page". | Door proof: `[A 18]` with `:parts`; `[A 19]` with the review's two inputs; new: the heaviest things within every ceiling, held under 250 ms with each time printed; new: the bytes counted are never fewer than the text's; new, a guard: a string's text is `pr-str`'s and `escape-of` is `char-escape-string` for all 65,536 units. Act proof, new guards: the keyword tables and the pattern agree on 147,854 names; `stripped` is the JDK's on 659 decimals. | The new proofs on the tree at `9c88e467`: door proof 33 passed, 3 failed. `[A 19]`: 255.6 ms and 188.0 ms to turn away the review's two inputs. The heaviest within: 1,930.9, 2,152.4, 436.9 and 489.2 ms. Bytes never fewer than the text's: `[nil × 8]` where `[:thing-bytes × 8]` was expected. The act proof passed whole there: its two new sentences are guards that hold before and after by design, and so does the door proof's guard on a string's text. | `cea6ac54` |
| Stamp | The sign-in way of a sign-in is the id of a sign-in way or the word `:deploy` (answer B). The door stamps what its caller gives it; the form takes `:deploy` on any record; whether it is good is a gate's rule. `:stamp-the-sign-in` says so. | Door proof, new: "The sign-in way of a sign-in is the id of a sign-in way or the word :deploy …" | `got [[nil nil] [false false] [4 × {:could-not :stamp-the-sign-in}]]` where `[[:deploy :deploy] [true true] …]` was expected: the door would not stamp `:deploy`, and the gate's check took no record that held it. | `7adbd11c` |
| `:give` | The `rights` def says what `:give` passes: the holder's rights to a named party, a person, an agent or a run. Giving to everyone is apart from it, and only an owner does it, a gate's rule (law 24; line 7). The permission's form does not change. No other note, README or sentence of brief A's files said what `:give` passes. | None: it is a note. | None | `6bd0edff` |
| N6 | An act that only takes away and an "I am here" each need room under a number of their own in the window, 64 each when the pace leaves the kind out (`pacing/free-pace`), which her other acts do not use up. A thing is of either kind only when its bytes, as the ceilings count them, are 8,192 at most (`free-bytes`), it carries no `:based-on`, an "I am here" is `{}`, and it is an act of the form with nothing else. Any other thing that looks like one is paced as any act (B6). | Door proof: `[A 22]` written again (the kinds' own numbers, and a flood of a million other acts beside them); new: the review's P1 and its kin. | `[A 22]`: `[true × 7]` for the kinds' own numbers, where `[true false true false true false true]` was expected. P1: every thing got a free kind (`[:takes-away :takes-away :i-am-here :i-am-here :takes-away :takes-away :takes-away]`) and room at a pace of zero, where each was to be `:other` with no room. | `b2987f60` |
| N4 | Both proofs hold the bytes kept for good as literals. The act proof holds an id of each kind, the base's and an agent's party. The door proof holds the base's id, her act's id, the one text of a fixed act that holds a value of each class, its law 54 digest and its content digest, RFC 8032's first signature by the JDK, and the signature of that act's digest by the RFC's first key. A second sentence pins the texts of fifteen doubles, 2e23 among them, and that the JVM is 21 or later. The store writes no text of a double; its page requires JDK 21 or later and says why. | Act proof: the ids sentence, with literals. Door proof, new: "The bytes kept for good are held to literals (B4) …" and "The text of a double is the JVM's Double/toString …". | On a scratch copy with the review's three lines changed (`softland/ID/`, `SHA-512/256`, `#id`): act proof 41 passed, 1 failed, the base's id `6fd55c97-9108-8652-91f3-3059364a6fc2`; door proof 39 passed, 1 failed, the literals. Before N4 both passed whole there (B4). The doubles' sentence holds on this JVM before and after: this machine has no JDK older than 21, so it was not shown red. | `dd521caa` |

N4 came last, as the brief says, so no later change could move a byte
that the literals pin.

### The proofs at the last commit

Both were run in the worktree at `dd521caa`, and each exits 0:

- `clojure -M:store -m softland.store.act-proof`: "Checks: 42 passed, 0
  failed, 0 errors, in 12 groups." Part 1 ended at 40. Three sentences
  were added (fixed width in `:based-on`, the keyword tables, `stripped`)
  and one was taken out ("what bounds :based-on is that it is a value the
  store can hold", which N2 made false).
- `clojure -M:store -m softland.store.door-proof`: "Checks: 40 passed, 0
  failed, 0 errors, in 8 groups." Part 1 ended at 32. Eight sentences were
  added: N1's; the `:deploy` stamp; the heaviest within; bytes never
  fewer; a string's text; N6's P1; the literals; the doubles.

Sentences `[A 1]` to `[A 22]` each print `PASSED`. Of them, `[A 9]`,
`[A 9, the record]`, `[A 18]`, `[A 19]` and `[A 22]` say other things than
at part 1's end, as the table says. The heaviest within printed, at
`dd521caa`: a set of 65,436 numbers of 256 bits 72.4 ms; a set of as many
decimals of 256 bits that end in 64 zeros 82.6 ms; a string of 25,161,824
letters 75.6 ms; a set of 65,436 strings of 381 letters alike but for
their last six 141.2 ms (each the middle of three).

### N3: the numbers, before and after

Each line is one thing just under the ceilings of its tree, in one row's
`:v` of an act. "Door" is `additions/prepared`, the door's whole step,
three runs after one to warm. The gate's check is `declaration/check` of
the record, once. All on Sid's desktop (Ryzen 9 9900X, JDK 21.0.13.1,
`-Xmx4g`), in one JVM a script, each run after a full GC. The scripts are
below.

**Before**, at `9c88e467` (the ceilings: no count of parts, 217,706 bits,
bytes counted as the text has them or fewer):

| Thing just under a ceiling | Door, ms | Gate's check, ms |
|---|---|---|
| 1,024 rows, each a set of 2,990 whole numbers | 866–967 | 1,369 |
| 32,000 chains of 255 vectors | 707–711 | 1,498 |
| 1,024 rows with an entity and a key of 255 letters | 5.5–7.3 | 7.3 |
| a set of 380 keywords of 65,534 letters | 189 | 279 |
| 383 whole numbers of 217,706 bits | 2,013–2,164 | 6.2 (refused) |
| 383 decimals of 65,500 digits that end in 64 zeros | 841–897 | 854 |
| 446,000 decimals of a 1 and 64 zeros, a frame's worth | 996–1,013 | 1,134 |
| 8,300,000 such decimals, the bytes ceiling's worth | 18,259–18,506 | 20,172 |
| one string of the bytes ceiling less 1,000 letters | 258–266 | 264 |
| one string of quotes, as long | 272–276 | 264 |
| a set of 3,100,000 whole numbers of 7 digits | 2,761–3,003 | 3,504 |
| a set of 2,890 vectors of 2,890 zeros, alike but for the last | 2,651–2,728 | 3,004 |
| 6,280,000 doubles | 582–619 | 858 |
| over: 14,900,000 one-digit numbers, a frame's worth | 258–297 to turn away | |
| over: 9,900,000 empty vectors | 191–194 to turn away | |

**After**, at `dd521caa` (`:parts` 65,536, `:number-bits` 256, bytes
counted as the text will cost):

| Thing just under a ceiling | Door, ms | Gate's check, ms |
|---|---|---|
| one string of the bytes ceiling's worth | 72–79 | 85 |
| one string of quotes, half the bytes ceiling's worth | 77–80 | 89 |
| a vector of whole numbers of 7 digits, the parts' worth | 5–7 | 66 |
| a set of whole numbers of 7 digits, the parts' worth | 33–35 | 106 |
| a set of whole numbers of 19 digits, the parts' worth | 31–34 | 54 |
| a map of whole numbers to whole numbers, the parts' worth | 20–25 | 50 |
| sets of vectors of 8 to 2,048 zeros, alike but for the last | 8–25 | 12–31 |
| a map whose keys are vectors of 33 zeros, alike but for the last | 23–24 | 25 |
| **a set of 65,436 strings of 381 letters, alike but for the last six** | **157–165** | 177 |
| a vector of doubles, the parts' worth | 7–9 | 33 |
| a set of doubles, the parts' worth | 39–49 | 57 |
| a vector of 65,436 whole numbers of 256 bits | 45–66 | 61 |
| a set of 65,436 whole numbers of 256 bits | 87–96 | 97 |
| a vector of 65,436 decimals of a 1 and 64 zeros | 40–50 | 50 |
| a set of 65,436 decimals, i and 64 zeros | 100–107 | 102 |
| a vector of 65,436 decimals of 256 bits that end in 64 zeros | 53–57 | 49 |
| a set of as many such decimals | 85–117 | 95 |
| a set of 380 keywords of 65,534 letters | 99 | 132 |
| 1,024 rows, each a set of whole numbers, the parts' worth | 15–20 | 30 |
| chains of 255 vectors, the parts' worth | 6 | 16 |
| over: 14,900,000 one-digit numbers | 2–7 to turn away (`:parts`) | |
| over: 9,900,000 empty vectors | 2–3 to turn away (`:parts`) | |
| over: 800 decimals of a 1 and 10,000 zeros, in 800 rows | 0.1 to turn away (`:number-bits`) | |

**How the numbers were chosen.** At `:parts` 131,072 with 256 bits, the
sets of numbers and decimals took 150 to 210 ms, and the set of strings
205; at 65,536, every thing bound by the parts is near 100 ms or under. At
1,024 bits and 131,072 parts, a set of 80,000 numbers of 1,024 bits took
322 ms; in the profile, a set of numbers of 512 bits took 240 to 253 ms
at 131,072, and the time grows faster than the bits. 256 bits is 77
digits: a hash of 256 bits, an amount of money, a measurement. 65,536
parts is 64 for each fact at the count of facts' ceiling.

**What stays over the tenth of a second, and what would meet it.** The
set of strings that are alike but for their last six letters, which fills
the bytes and the parts together: 157 to 165 ms in the full run, 131 to
141 alone. Its time is the sort of the set by the texts of its parts,
which compares their long common start, and grows with the bytes. Bound
by the bytes of one thing, it is left as it is, since that number is not
to be lowered. Measured alone at other ceilings, not changed:

| Ceiling tried | Door, ms |
|---|---|
| bytes of one thing 25,165,824 (today) | 131–141 |
| bytes 16,777,216 (16 MiB) | 91–99 |
| bytes 12,582,912 (12 MiB) | 79–85 |
| bytes 8,388,608 (8 MiB) | 62–68 |
| parts 32,768, bytes as today | 102–112 |

So **16 MiB of bytes for one thing would meet the bound; halving the parts
would not.** A faster sort would be the other road: a sort of Strings by
the JDK was 10 to 20 % faster on 65,536 texts (3 ms), too little for a
second order, and was taken out ("Left out"). The decimal sets sit at
85 to 117 ms, about the bound.

### Every change beyond the page

From `git diff --stat 48550e64..dd521caa`:

```
 src-store/README.md                           |   9 +
 src-store/softland/store/act.clj              | 144 +++++++++++++--
 src-store/softland/store/door.clj             |  16 +-
 src-store/softland/store/door/README.md       |  26 +--
 src-store/softland/store/door/additions.clj   |  37 ++--
 src-store/softland/store/door/ceilings.clj    | 181 ++++++++++++------
 src-store/softland/store/door/declaration.clj |  12 +-
 src-store/softland/store/door/digest.clj      |  16 +-
 src-store/softland/store/door/pacing.clj      |  98 +++++++---
 src-store/softland/store/door/text.clj        |  74 ++++++--
 src-store/softland/store/door/words.clj       |  13 +-
 test-store/softland/store/act_proof.clj       |  88 ++++++---
 test-store/softland/store/door_proof.clj      | 252 +++++++++++++++++++++++---
 13 files changed, 754 insertions(+), 212 deletions(-)
```

Beyond what the answers name:

1. **Faster paths that change no byte** (N3). The things bound by the
   bytes, which are not to be lowered, could meet the bound only if the
   door's step on each byte cost less:
   - `text/escape-of`, and `quoted`, which copies the runs between escaped
     characters: the text of a 25 MB string 400 ms → some tens. The
     door proof holds both to `pr-str` and `char-escape-string`.
   - `text/quoted-count`: a string's bytes as its text will cost, with no
     text made.
   - `act/token?`, two tables of ASCII that `token-pattern` itself makes,
     and the pattern for any other name: 25 M letters 64 ms → 11. A
     keyword is read three times in the door's step. The act proof holds
     the tables to the pattern.
   - `act/stripped` takes the JDK's way for a number whose lowest bit set
     is below the eighth (fewer than eight zeros), and the powers for any
     other, whatever its size. It was by size, under 256 bits. A 1 and 64
     zeros: JDK 2.0 µs, powers 0.43 µs. The act proof holds it to the
     JDK's on 659 decimals.
2. **A new word of the door, `:take-its-based-on`** (N2): "the door
   appends nothing" needed a word for it. The door has eleven words.
3. **A new reason of a gate, `:too-many-parts-for-the-store`** (N3): the
   gate's check of a thing that reached its depot without a door, over the
   new count.
4. **`:based-on` is not under `value-slots`** (N2): it holds ids and
   numbers and no value, so a keyword in it is held to `:id-text`.
5. **`act/based-on?`**, public, for the door (N2).
6. **`ceilings/small?`, and the walk takes its bytes ceiling as an
   argument** (N6): the pacing's test of a thing that is small, at a cost
   bounded by 8 KiB whatever the thing's size. `pacing.clj` now requires
   the act and the ceilings.
7. **The pacing gives no room when its counts cannot be read** (N6). It
   gave room to the two kinds before. With a number of their own, a count
   it cannot read is a fault of its caller, and passing it would open the
   flood that B6 is about.
8. **The door's `:number-bits` is 256, under the form's bound**
   (`act/max-number-bits`, 217,706, unchanged). A number between them is
   of the form, and is turned away at the door and by a gate's check
   before its form is read. Law 49 says a ceiling is "raised by a new
   release and never lowered". This one is lowered before any release, on
   sitting 3's word that the bits of a number change. A later release can
   raise it up to the form's bound with no change of form.

### Left out, and why

- **A second ceiling on the bytes of `:based-on`.** A run showed no need.
  4,096 entries, each a random UUID and 2^62 − 1, took the door 7 to 9 ms,
  and the thing's text is 266,492 bytes. The count bounds the bytes, as
  sitting 3 said it would.
- **A sort of Strings by the JDK** (`sort-texts!`, tried in N3). It was
  10 to 20 % faster on 65,536 texts, 3 ms, too little for a second order
  to keep beside the text's own. It was taken out before the commit, and
  I took out the note that said "about half the time", which no run had
  measured.
- **Lowering the bytes of one thing, of one act or of one value, or the
  count of facts.** Sitting 3 forbade it. What would meet the bound is
  above.
- **A lane's size numbers, a field on a voice, and the place for
  "everyone".** Sitting 3: not added, and dropped.
- **A formatter of a double in the store.** Sitting 3: none.
- **The doubles' sentence shown red.** This machine has no JDK older than
  21 (`/usr/lib/jvm` holds 21 alone).
- **A sentence on the door's time for the set of strings alike at 100
  ms.** The sentence on the heaviest within holds 250 ms and prints each
  time. A bound of 100 would fail on that set by the bytes, and nothing
  of this part may lower them.

### What comes to Sid from part 2

- **N3's numbers:**
  - `:parts` 65,536, new: a frame's worth of one-digit numbers is turned
    away in about 5 ms, where it took 256.
  - `:number-bits` 256, from 217,706: 77 digits.
  - Bytes counted as the text will cost, or more: a double counts 24, a
    string its quotes and each escaped character as two, a number the
    most digits of its bits. A thing whose text is just within 24 MiB can
    now be turned away, since its count is higher.
  - One thing stays over the target: a set of strings that are alike, at
    the bytes ceiling, takes some 130 to 165 ms. **The bytes of one thing
    at 16 MiB would meet it** (91 to 99 ms); it is his to say.
- **N6's numbers:** 64 of each of the two kinds in a window, when the
  pace leaves the kind out, and 8,192 bytes for a thing of either kind,
  some 170 ids with her signature. A taking away that ends more is paced
  as any act, and can be sent as several.
- **What fixes bytes that no answer covers, each a session's, his to
  stop:**
  - In the content, an item of the act's own is written as its index, a
    whole number from 0 (line 4 says "by its place"; the form of the
    place is mine). An id there can only be a UUID, so no other value is
    read as a place.
  - Two new words that an answer carries: the door's
    `:take-its-based-on`, and a gate's `:too-many-parts-for-the-store`.
  - What a part is, for `:parts`: each collection and each part that is
    no collection counts one, a map's key and its value each one.
- **Item 8 above**: the door's bits are lowered before any release.

### Forms of `R4/shapes.md` that change

The page on `main` already holds most of part 2: `:based-on` (line 251),
`:signed-in` with `:deploy` (line 333), the content with an item of the
act's own written by its place (line 366), and an "I am here" as `{}`
(line 390). What differs from it:

- "A session's lines inside a form", item 8 (line 202): "`:verifier` is
  the id of a piece of the base's policy, the sign-in way" does not name
  `:deploy`. Line 333 does.
- Section 5, the content (line 366): the place of an item of the act's
  own is its index in the act, a whole number from 0.
- No line of the page names a ceiling's number. Law 49's row (line 489)
  stands. `:parts` 65,536 and `:number-bits` 256 are new numbers of the
  door, not forms of a record.

### The harness

The harness's sentence for the act door, on `path2/conformance`, reads this
branch at `945f0dda`: `proofs/compare/builds.edn`, `:A`. This session did not
move it. **It is to be run again at this branch's last commit**, whose code is as at
`dd521caa`: the commit after it adds this report alone.

Part 1's finding stands: `a_door.clj` reads the private var
`declaration/rule-checks`, which N5 removed, so it does not load against
this branch until brief H's first part mends it. Part 2 can move a case in
these ways, which only a run can show. I did not read the harness again
for part 2.

- A case with a `:based-on` of another form is now turned away at the
  door (`:take-its-based-on`).
- A case that holds a number of more than 256 bits, or more than 65,536
  parts, is turned away by the ceilings.
- A case whose content names an item of the act's own has another
  content digest (N1).
- A case of the base's first acts can now carry `:deploy` in its
  sign-in.

### What was run, read and assumed

- **Run:**
  - Both proofs at each commit of part 2, in the worktree.
  - Both proofs on two scratch copies, made with `git archive <commit>
    src-store test-store deps.edn`:
    - **N3's copy, at `9c88e467`.** With the new proofs; `escape-of`
      stood in as `char-escape-string`, which it did not have; and
      `:parts 65536` given to its ceilings, which its walk does not read,
      so that the new sentences could build their things.
    - **N4's copy, at `b2987f60`.** With the new proofs and the review's
      three lines changed.
  - The scratch scripts below: the measures before and after, the
    profile, the strings at other ceilings, the sort, the strip, the
    pacing's count, the literals, `:based-on` at its count.
  - No cluster was started and no lock taken.
- **Read:**
  - Sitting 3's answers, whole for part 2.
  - The brief's list.
  - The review's B4 and B6.
  - Laws 24, 49 and 58.
  - `R4/shapes.md` at the lines named.
  - Every file changed.
- **Assumed:**
  - That the times of one JVM on this machine stand for the door's. The
    order in which a JVM meets things moves them: the set of keywords
    took 139 ms alone and 440 ms after the others, before the keyword
    tables.
  - That a refusal word an answer carries may be kept, so that its
    spelling fixes bytes.
- **Not run:**
  - The harness.
  - Brief H's gates.
  - The store's other proofs, which have failed at compile since brief A.

### The scratch scripts

Each was run from the worktree with `clojure -M:store -i <script>` or
`clojure -M:store -e '(load-file "<script>")'`; the measure after was run
with `(def candidate {:parts P :number-bits NB})` first to try other
numbers. They sat in the session's scratch folder and are copied here whole,
since that folder does not last.

<details><summary>The harness: the door's whole step and the gate's check on one heavy thing (loaded by the measures) (harness.clj)</summary>

```clojure
;; The door's whole step and the gate's check on one heavy thing at a time.
(require '[softland.store.act :as act]
         '[softland.store.door.additions :as additions]
         '[softland.store.door.ceilings :as ceilings]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.ids :as ids])
(import '[java.util UUID] '[java.math BigDecimal BigInteger])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def lane (ids/lane-id asha (u 1)))
(def base {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(defn in-a-row [v] (assoc base :facts [{:e :n :k :t :v v}]))
(defn ms [f] (let [t0 (System/nanoTime) got (f)] [(/ (- (System/nanoTime) t0) 1e6) got]))
(defn through [thing] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}}))
(defn said [ready] (if (:could-not ready) (dissoc ready :appended) :appended))
(defn run [label make]
  (System/gc)
  (let [thing (make)
        _ (through thing)                                   ; once, so that the JIT has met its classes
        times (mapv (fn [_] (System/gc) (first (ms #(through thing)))) (range 3))
        ready (through thing)
        [gate-ms checked] (if (:could-not ready) [nil nil] (ms #(declaration/check (:thing ready))))]
    (println (format "T %-74s door %8.1f %8.1f %8.1f ms %s | gate's check %s" label (times 0) (times 1) (times 2) (pr-str (said ready))
                     (if gate-ms (format "%8.1f ms %s" gate-ms (if (contains? checked :ok) ":ok" (pr-str (:refuse checked)))) "-")))
    (flush)))
(dotimes [_ 300] (through base) (declaration/check (:thing (through base))))
(println "the ceilings:" (pr-str ceilings/ceilings) "| JDK" (System/getProperty "java.version"))
```

</details>

<details><summary>The measure before, at 9c88e467 (before.clj)</summary>

```clojure
(load-file "/tmp/claude-1000/s/101820796490/scratchpad/a2/harness.clj")
(def ten-64 (.pow BigInteger/TEN 64))
(def B (:thing-bytes ceilings/ceilings))
(run "facts: 1,024 rows, each a set of 2,990 whole numbers"
     #(assoc base :facts (mapv (fn [i] {:e (keyword (str "n" i)) :k :t :v (into #{} (range (* i 10000) (+ (* i 10000) 2990)))}) (range 1 1025))))
(run "depth: 32,000 chains of 255 vectors in one value"
     #(in-a-row (mapv (fn [i] (loop [v i d 0] (if (< d 255) (recur [v] (inc d)) v))) (range 32000))))
(run "id-text: 1,024 rows with an entity and a key of 255 letters"
     #(assoc base :facts (mapv (fn [i] {:e (keyword (str (apply str (repeat 250 "e")) i)) :k (keyword (apply str (repeat 255 "k"))) :v 1}) (range 1024))))
(run "token-text: a set of 380 keywords of 65,534 letters"
     #(in-a-row (into #{} (map (fn [i] (keyword (format "%s%05d" (apply str (repeat 65529 "v")) i)))) (range 380))))
(run "number-bits: 383 whole numbers of 217,706 bits"
     #(in-a-row (mapv (fn [i] (.add (.shiftLeft BigInteger/ONE (int (dec act/max-number-bits))) (BigInteger/valueOf (inc (* 2 i))))) (range 383))))
(run "trailing-zeros: 383 decimals of 65,500 digits, 64 zeros"
     #(in-a-row (mapv (fn [i] (BigDecimal. (.multiply ten-64 (.add (.pow BigInteger/TEN 65435) (BigInteger/valueOf (inc (* 10 i))))))) (range 383))))
(run "trailing-zeros: 446,000 decimals of a 1 and 64 zeros (a frame's worth)"
     #(in-a-row (mapv (fn [_] (BigDecimal. ^BigInteger ten-64)) (range 446000))))
(run "trailing-zeros: 8,300,000 such decimals (the bytes ceiling's worth)"
     #(in-a-row (mapv (fn [_] (BigDecimal. ^BigInteger ten-64)) (range 8300000))))
(run "thing-bytes: one string of the ceiling less 1,000 letters"
     #(in-a-row (apply str (repeat (- B 1000) "b"))))
(run "thing-bytes: one string of quotes, the ceiling less 1,000 of them"
     #(in-a-row (apply str (repeat (- B 1000) "\""))))
(run "thing-bytes: a set of 3,100,000 whole numbers of 7 digits"
     #(in-a-row (into #{} (range 1000000 4100000))))
(run "thing-bytes: a set of 2,890 vectors of 2,890 zeros, alike but for the last"
     #(in-a-row (into #{} (map (fn [i] (conj (vec (repeat 2889 0)) i))) (range 2890))))
(run "thing-bytes: 6,280,000 doubles"
     #(in-a-row (mapv (fn [j] (- (/ (+ 1.0 j) 3.0e300))) (range 6280000))))
(run "over thing-bytes, fits a frame: 14,900,000 one-digit numbers"
     #(in-a-row (vec (repeat 14900000 7))))
(run "over thing-bytes, fits a frame: 9,900,000 empty vectors"
     #(in-a-row (vec (repeat 9900000 []))))
(shutdown-agents)
```

</details>

<details><summary>The measure after, at any numbers (the table at dd521caa is this script with no candidate) (after.clj)</summary>

```clojure
;; Heavy things just under the ceilings as they are set, so that candidate numbers can be tried:
;; clojure -M:store -e '(def candidate {:parts P :number-bits NB}) (load-file ".../after.clj")'
(load-file "/tmp/claude-1000/s/101820796490/scratchpad/a2/harness.clj")
(when-let [c (resolve 'user/candidate)] (alter-var-root #'ceilings/ceilings merge @c))
(println "measured with:" (pr-str (select-keys ceilings/ceilings [:parts :number-bits :thing-bytes :trailing-zeros])))
(def P (- (:parts ceilings/ceilings) 100))
(def B (- (:thing-bytes ceilings/ceilings) 4000))
(def NB (:number-bits ceilings/ceilings))
(defn digits [bits] (+ 2 (long (Math/floor (* bits 0.30102999566398120)))))
(def ten-64 (.pow BigInteger/TEN 64))
(defn big [i] (.add (.shiftLeft BigInteger/ONE (int (dec NB))) (BigInteger/valueOf (inc (* 2 i)))))
(defn check-within [label thing] (when-let [o (ceilings/over thing)] (println "  NOT WITHIN:" label o)))
(defn cs [label make] (run label (fn [] (let [t (make)] (check-within label t) t))))
(cs "one string of the bytes ceiling's worth"                #(in-a-row (apply str (repeat B "b"))))
(cs "one string of quotes, half the bytes ceiling's worth"   #(in-a-row (apply str (repeat (quot B 2) "\""))))
(cs "a vector of whole numbers of 7 digits, the parts' worth" #(in-a-row (vec (range 1000000 (+ 1000000 P)))))
(cs "a set of whole numbers of 7 digits, the parts' worth"   #(in-a-row (into #{} (range 1000000 (+ 1000000 P)))))
(cs "a set of whole numbers of 19 digits, the parts' worth"  #(in-a-row (into #{} (map (fn [i] (+ 1000000000000000000 (* 7919 i)))) (range P))))
(cs "a map of whole numbers to whole numbers, the parts' worth" #(in-a-row (into {} (map (fn [i] [(+ 1000000 i) i])) (range (quot P 2)))))
(doseq [L [8 33 64 256 2048]]
  (cs (str "a set of vectors of " L " zeros, alike but for the last")
        #(in-a-row (into #{} (map (fn [i] (conj (vec (repeat (dec L) 0)) i))) (range (quot P (inc L)))))))
(cs "a map whose keys are vectors of 33 zeros, alike but for the last"
      #(in-a-row (into {} (map (fn [i] [(conj (vec (repeat 32 0)) i) i])) (range (quot P 36)))))
(let [S (- (quot B P) 3)]
  (cs (str "a set of strings of " S " letters, alike but for the last five, the parts' worth")
        #(in-a-row (into #{} (map (fn [i] (str (apply str (repeat (- S 6) "s")) (format "%06d" i)))) (range P)))))
(cs "a vector of doubles, the parts' worth"                  #(in-a-row (mapv (fn [j] (- (/ (+ 1.0 j) 3.0e300))) (range (min P (quot B 25))))))
(cs "a set of doubles, the parts' worth"                     #(in-a-row (into #{} (map (fn [j] (- (/ (+ 1.0 j) 3.0e300)))) (range (min P (quot B 25))))))
(let [n (min P (quot B (+ 3 (digits NB))))]
  (cs (str "a vector of " n " whole numbers of " NB " bits") #(in-a-row (mapv big (range n))))
  (cs (str "a set of " n " whole numbers of " NB " bits")    #(in-a-row (into #{} (map big) (range n)))))
(let [n (min P (quot B (+ 17 (digits 213))))]
  (cs (str "a vector of " n " decimals of a 1 and 64 zeros")  #(in-a-row (mapv (fn [_] (BigDecimal. ^BigInteger ten-64)) (range n))))
  (cs (str "a set of " n " decimals, i and 64 zeros")         #(in-a-row (into #{} (map (fn [i] (BigDecimal. (.multiply ten-64 (BigInteger/valueOf (inc (* 10 i))))))) (range n)))))
(let [bits-left (- NB 213) n (min P (quot B (+ 17 (digits NB))))]
  (cs (str "a vector of " n " decimals of " NB " bits that end in 64 zeros")
        #(in-a-row (mapv (fn [i] (BigDecimal. (.multiply ten-64 (.add (.shiftLeft BigInteger/ONE (int (- bits-left 2))) (BigInteger/valueOf (inc (* 10 i))))))) (range n)))))
(let [bits-left (- NB 213) n (min P (quot B (+ 17 (digits NB))))]
  (cs (str "a set of " n " decimals of " NB " bits that end in 64 zeros")
        #(in-a-row (into #{} (map (fn [i] (BigDecimal. (.multiply ten-64 (.add (.shiftLeft BigInteger/ONE (int (- bits-left 2))) (BigInteger/valueOf (inc (* 10 i)))))))) (range n)))))
(cs "a set of 380 keywords of 65,534 letters"
      #(in-a-row (into #{} (map (fn [i] (keyword (format "%s%05d" (apply str (repeat 65529 "v")) i)))) (range 380))))
(cs "1,024 rows, each a set of whole numbers, the parts' worth"
      #(assoc base :facts (mapv (fn [i] {:e (keyword (str "n" i)) :k :t :v (into #{} (range (* i 10000) (+ (* i 10000) (- (quot P 1024) 8))))}) (range 1 1025))))
(cs "chains of 255 vectors, the parts' worth"               #(in-a-row (mapv (fn [i] (loop [v i d 0] (if (< d 255) (recur [v] (inc d)) v))) (range (quot P 257)))))
(run "over: 14,900,000 one-digit numbers, a frame's worth"   #(in-a-row (vec (repeat 14900000 7))))
(run "over: 9,900,000 empty vectors"                          #(in-a-row (vec (repeat 9900000 []))))
(run "over: 800 decimals of a 1 and 10,000 zeros, in 800 rows" #(assoc base :facts (vec (map-indexed (fn [i d] {:e (keyword (str "n" i)) :k :t :v d}) (map (fn [i] (BigDecimal. (.multiply (.pow BigInteger/TEN 10000) (BigInteger/valueOf (inc i))))) (range 800))))))
(shutdown-agents)
```

</details>

<details><summary>The profile of the keyword set and of a set of numbers of 256 bits, by stage (prof2.clj)</summary>

```clojure
(load-file "/tmp/claude-1000/s/101820796490/scratchpad/a2/harness.clj")
(require '[softland.store.door.text :as text] '[softland.store.door.digest :as digest])
(defn t3 [label f] (dotimes [_ 2] (f)) (let [ts (mapv (fn [_] (first (ms f))) (range 3))] (println (format "  %-46s %s" label (mapv #(format "%.1f" %) ts))) (flush)))
(def kws (into #{} (map (fn [i] (keyword (format "%s%05d" (apply str (repeat 65529 "v")) i)))) (range 380)))
(def kw-thing (in-a-row kws))
(println "a set of 380 keywords of 65,534 letters")
(t3 "readable-keyword? over the 380" #(every? act/readable-keyword? kws))
(t3 "re-matches over the 380" #(every? (fn [k] (re-matches @#'act/token-pattern (name k))) kws))
(t3 "ceilings/over" #(ceilings/over kw-thing))
(t3 "text/text" #(text/text kw-thing))
(t3 "text of the set alone" #(text/text kws))
(t3 "text of a vector of them" #(text/text (vec kws)))
(t3 "digest/readable-hex-of" #(digest/readable-hex-of kw-thing))
(t3 "the door" #(through kw-thing))
(def nums (into #{} (map (fn [i] (.add (.shiftLeft BigInteger/ONE 255) (BigInteger/valueOf (inc (* 2 i)))))) (range 130972)))
(println "a set of 130,972 whole numbers of 256 bits")
(t3 "ceilings/over" #(ceilings/over (in-a-row nums)))
(t3 "text of the set" #(text/text nums))
(t3 "text of a vector" #(text/text (vec nums)))
(t3 "toString of each" #(doseq [n nums] (.toString ^BigInteger n)))
(t3 "sort of the toStrings" #(java.util.Arrays/sort ^objects (into-array Object (map str nums))))
(t3 "digest/readable-hex-of" #(digest/readable-hex-of (in-a-row nums)))
(t3 "the door" #(through (in-a-row nums)))
(shutdown-agents)
```

</details>

<details><summary>The set of strings alike at other ceilings (strings-at.clj)</summary>

```clojure
;; The set of strings alike, at other bytes ceilings, to say what would meet 100 ms (not a change: the bytes are not lowered).
(load-file "/tmp/claude-1000/s/101820796490/scratchpad/a2/harness.clj")
(def P (- (:parts ceilings/ceilings) 100))
(doseq [mib [25165824 16777216 12582912 8388608]]
  (with-redefs [ceilings/ceilings (assoc ceilings/ceilings :thing-bytes mib)]
    (let [B (- mib 4000) S (- (quot B P) 3)]
      (run (str "bytes " mib ": a set of " P " strings of " S " letters alike but for the last six")
           #(in-a-row (into #{} (map (fn [i] (str (apply str (repeat (- S 6) "s")) (format "%06d" i)))) (range P)))))))
(with-redefs [ceilings/ceilings (assoc ceilings/ceilings :parts 32768)]
  (let [P 32668 B (- (:thing-bytes ceilings/ceilings) 4000) S (- (quot B P) 3)]
    (run (str "parts 32,768: a set of " P " strings of " S " letters alike but for the last six")
         #(in-a-row (into #{} (map (fn [i] (str (apply str (repeat (- S 6) "s")) (format "%06d" i)))) (range P)))))))
(shutdown-agents)
```

</details>

<details><summary>The sort by the text's comparator against the JDK's sort of Strings (sortcmp.clj)</summary>

```clojure
(require '[softland.store.door.text :as text])
(import '[java.util Arrays Comparator])
(def by-text @#'text/by-text)
(defn bench [label mk]
  (let [ts (vec (for [_ (range 8)]
                  (let [^objects a (mk) t0 (System/nanoTime)]
                    (label a)
                    (/ (- (System/nanoTime) t0) 1e6))))]
    (subvec ts 3)))
(doseq [[nm mk] [["65,536 texts of 7-digit numbers" #(into-array Object (shuffle (map str (range 1000000 1065536))))]
                 ["65,536 texts of 256-bit numbers" #(into-array Object (shuffle (map (fn [i] (str (.add (.shiftLeft BigInteger/ONE 255) (BigInteger/valueOf (inc (* 2 i)))))) (range 65536))))]
                 ["65,536 quoted strings of 381 letters alike" #(into-array Object (shuffle (map (fn [i] (str "\"" (apply str (repeat 375 "s")) (format "%06d" i) "\"")) (range 65536))))]]]
  (println nm)
  (println "  by-text   " (bench (fn [^objects a] (Arrays/sort a ^Comparator by-text)) mk))
  (println "  natural   " (bench (fn [^objects a] (Arrays/sort a)) mk)))
```

</details>

<details><summary>The JDK's strip against stripped on a 1 and 64 zeros (it prints ns, though its words say µs) (strip.clj)</summary>

```clojure
(require '[softland.store.act :as act])
(def xs (vec (for [i (range 10000)] (BigDecimal. (.multiply (.pow BigInteger/TEN 64) (BigInteger/valueOf (inc (* 10 i))))))))
(defn per [f] (dotimes [_ 20] (doseq [x xs] (f x)))
  (let [t0 (System/nanoTime)] (dotimes [_ 20] (doseq [x xs] (f x))) (/ (- (System/nanoTime) t0) 200000.0)))
(println "JDK stripTrailingZeros, µs each:" (per #(.stripTrailingZeros ^BigDecimal %)))
(println "act/stripped, µs each:" (per act/stripped))
```

</details>

<details><summary>The keyword tables over 25 M letters (kw.clj)</summary>

```clojure
(require '[softland.store.act :as act])
(set! *warn-on-reflection* true)
(require '[softland.store.act :as act] :reload)
(def kws (into #{} (map (fn [i] (keyword (format "%s%05d" (apply str (repeat 65529 "v")) i)))) (range 380)))
(dotimes [_ 3] (let [t0 (System/nanoTime) r (every? act/readable-keyword? kws)] (println r (/ (- (System/nanoTime) t0) 1e6) "ms")))
(println (mapv act/readable-keyword? [:a :a/b (keyword nil "a/b") (keyword "1a") (keyword "a'") (keyword "'a") :ü (keyword "a b")]))
```

</details>

<details><summary>:based-on at its count, 4,096 entries (basedon.clj)</summary>

```clojure
(require '[softland.store.door.additions :as additions]
         '[softland.store.door.ids :as ids]
         '[softland.store.door.text :as text])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def base {:version 1 :who asha :lane (ids/lane-id asha (u 1)) :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(defn ms [f] (let [t0 (System/nanoTime) got (f)] [(/ (- (System/nanoTime) t0) 1e6) got]))
(defn through [thing] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}}))
(dotimes [_ 200] (through base))
(let [r (java.util.Random. 7)
      full (assoc base :based-on (into {} (map (fn [_] [(UUID. (.nextLong r) (.nextLong r)) 4611686018427387903])) (range 4096)))]
  (dotimes [_ 3] (through full))
  (let [times (mapv (fn [_] (first (ms #(through full)))) (range 5))]
    (println "based-on of 4,096 entries, each a random UUID and 2^62 - 1: door ms" (mapv #(format "%.1f" %) times)
             "| bytes of the thing's one text:" (text/utf8-count (text/text full))
             "|" (if (:could-not (through full)) (:could-not (through full)) :appended))))
(shutdown-agents)
```

</details>

<details><summary>The most ids a free taking away holds, and the cost of telling a big one (free.clj)</summary>

```clojure
(require '[softland.store.door.pacing :as pacing] '[softland.store.door.ids :as ids])
(import '[java.util UUID])
(defn u [n] (UUID. 0 n))
(def ending {:version 1 :who :person.asha :lane (ids/lane-id :person.asha (u 1)) :pick (u 2) :place [:part :notes]
             :stands-on [(u 3)] :facts [] :ends [] :based-on {} :signature {:key (u 71) :bytes (apply str (repeat 128 "a"))}})
(println "most ends with her signature and one stands-on:"
         (last (filter #(= :takes-away (pacing/kind-of-act (assoc ending :ends (mapv (fn [i] (u (+ 100 i))) (range %))))) (range 1 400))))
(let [t (assoc ending :ends (mapv (fn [i] (u (+ 100 i))) (range 1024)) :stands-on (mapv (fn [i] (u (+ 5000 i))) (range 1024)))]
  (dotimes [_ 5] (pacing/kind-of-act t))
  (let [t0 (System/nanoTime)] (dotimes [_ 1000] (pacing/kind-of-act t)) (println "kind of a taking away of 2,048 ids, µs each:" (/ (- (System/nanoTime) t0) 1e6))))
```

</details>

<details><summary>The values that N4's literals pin (n4.clj)</summary>

```clojure
(require '[softland.store.door.ids :as ids] '[softland.store.door.digest :as digest] '[softland.store.door.text :as text]
         '[softland.store.door.signature :as signature] '[softland.store.door.additions :as additions] '[softland.store.act :as act])
(import '[java.util UUID HexFormat] '[java.security KeyFactory Signature] '[java.security.spec PKCS8EncodedKeySpec])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(println "ids" (mapv str [(ids/act-id asha (u 1) (u 2)) (ids/lane-id asha (u 2)) (ids/agent-id asha (u 2)) (ids/run-id asha (u 2)) (ids/item-id (u 9) 0) ids/base-lane]))
(println "party" (mapv str [(ids/party :agent (ids/agent-id asha (u 7)))]))
(def fixed
  {:version 1 :who asha :lane (ids/lane-id asha (u 1)) :pick (u 2) :place [:part :notes]
   :stands-on [(u 3)] :based-on {(u 61) 41}
   :facts [{:e :note-17 :k :title :v "Groceries, \"Friday\"\n日本 😀" :replaces (u 60)}
           {:e :note-17 :k :each
            :v [nil true false "" :word :ns/word (u 7) -42 Long/MAX_VALUE 12345678901234567890N
                (biginteger -98765432109876543210N) 2.0E23 -0.5 0.1 1.500M -2E+70M #{2 1 "b" "a"} {:b [2] :a {nil 1}}]}]
   :ends []})
(println "parse" (keys (act/parse fixed)))
(def ready (additions/prepared fixed {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}}))
(println "word" (:could-not ready))
(println "text" (pr-str (text/text (digest/what-was-sent fixed))))
(println "law54" (:digest ready) (digest/hex-of fixed))
(println "content" (digest/content-hex fixed))
(def hf (HexFormat/of))
(def seed "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60")
(def priv (.generatePrivate (KeyFactory/getInstance "Ed25519") (PKCS8EncodedKeySpec. (.parseHex hf (str "302e020100300506032b657004220420" seed)))))
(defn sign [^bytes m] (let [s (doto (Signature/getInstance "Ed25519") (.initSign priv) (.update m))] (.formatHex hf (.sign s))))
(println "rfc1" (sign (byte-array 0)))
(def sig (sign (digest/digest fixed)))
(println "sig" sig)
(println "fault" (signature/fault {:scheme :ed25519 :public "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a"} (digest/digest fixed) {:key (u 71) :bytes sig}))
(println "doubles" (pr-str (mapv #(text/text %) [2.0E23 1.0E23 0.1 (/ 1.0 3) 1.0E-7 1.0E7 123456.789 4.9E-324 Double/MAX_VALUE -0.0 9.223372036854776E18 1.0E-5 0.001 5.0E-324 2.2250738585072014E-308 1.0E21 1.0E22 8.41E21 9.007199254740993E15])))
(println "jdk" (.feature (Runtime/version)))
```

</details>

## Part 3: RA2's six named changes

Done on 16 December 2026 by one session (Opus 5.5, no subagent), on the brief
`R5/A2c-review-changes.md` on `main`, after `RA2`'s read of
`git diff 945f0dda..path2/act-door` (`R5/A2-read.md`, verdict "Merge after
the named changes"). From `c65e9157` ("A2 part 2 done:"). Sid's answers of
16 December to that read's questions 1 to 3 hold here: `:thing-bytes` stays
at 25,165,824 (24 MiB); `:parts` 65,536 and `:number-bits` 256; the pacing's
64 a window and 8,192 bytes, with change 3. All six changes are made, in
`RA2`'s order. None was found wrong. Each was shown red once before its code
changed, and its code and its sentence went in one commit.

A session does not judge its own build. A fresh session should read
`git diff c65e9157..path2/act-door` before brief H stands on it or Sid
merges it.

### The changes

| | Change | Proof and sentence | Red line: what the proof printed before the change | Commit |
|---|---|---|---|---|
| 1 | No code. The door proof's fixed act gains a set of two vectors, a set of two sets, a set of two maps of two keys, and a map keyed by two vectors and two maps. Each part's text is longer than 64 characters and alike to another's past the 64th (a stem of 68 UTF-16 units with a quote, a new line and 😀 in it). One pair ends in U+1F600 and U+FF61, so UTF-16 order and code-point order disagree. A second fixed thing, which no gate takes, holds a list, a symbol, a ratio, bytes, NaN, −Infinity and two keywords that do not read back. Each sits where the walk writes it as it meets it, and again inside a set or a key. Its text and law 54 digest are pinned, and the door's word, `:read-the-act`. One new sentence holds the eleven ceilings, `ceiling-order`, `:value-bytes`, `:act-bytes`, `free-pace` and `free-bytes` to literals. The bytes sentence gains 64 doubles of 24 characters each. | Door proof: "The bytes kept for good are held to literals (B4) …", written again with new literals; new: "The numbers are held to literals …"; "The bytes that the ceilings count are never fewer …", with one thing more. | `RA2`'s `mutate.py` on scratch copies. At `c65e9157`, 17 one-line changes pass both proofs, 42 and 40, as `RA2` found. With change 1's proof, 16 of them fail the door's proof. The first try left [26] passing, a map inside a set left unsorted: its maps had one key each. They have two now. The 17th, [37], a row's key renamed, is change 4's. | `e874bc98` |
| 2 | `text/compare-by-pieces`: where a piece of each text meets, the run both still hold is compared by `String.regionMatches`, and the walk goes past it when alike. Where they differ, the order is `String.compareTo` of the two runs, which are of one length. A substring that is a whole piece is that piece, not a copy. Sentence 19 now says it holds a thing over a ceiling, turned away before any digest. A thing turned away after its digest costs the whole step, which the next sentence times. | Door proof: "The door's whole step on the heaviest things within every ceiling …" gains a set of 32,718 vectors of one string, a map of 21,812 such vectors as keys, and the 17 rows a gate takes. The rows' gate's check is `:ok` and held under the same 250 ms. "[A 19] The door turns away a thing over a ceiling …", words only. | On the code before: vectors 787.8 ms, map 752.0 ms, 17 rows 382.0 ms, the gate's check 403.0 ms, each over 250. `got … [:appended false] [:appended false] [:appended false] [:ok false]`. (The load was 13.9 to 15.7 then, from my own mutation runs. The timings below were taken at 2 to 5.) | `6a2e5f3b` |
| 3 | `pacing/room-under`, new, names the counts that an act takes up, or nil. A taking away or an "I am here" has room under its own number, `[kind]`, or else under `:acts`, `[:acts]`, where the caller counts it. A making act takes up `[:acts :lanes-made]`, any other act `[:acts]`. `room?` is `(some? (room-under …))`. A pace or a sent that is no map, or that holds one of the four as anything but a whole number of fixed width not below zero, gives no room. So does a count or a number that the test reads and that is not there. `of-its-kind?` reads a `:signature` to its form (`declaration/shapes`, `:signature`). | Door proof, three new: "The number of its own is room for the two kinds, not a ceiling on them …"; "A pace or a count that cannot be read gives no room, never room …"; "A thing with a :signature of another form …". `[A 22]`'s flood now holds a count of 0 for each kind. | `got [false false false false false false true true]` where the 65th taking away and the 65th "I am here", with room under `:acts`, were to be `true`. Of 16 paces and counts that cannot be read, 14 gave room: `[true false true true true true true true true false true true true true true true …]`. Four things with junk under `:signature` were `:takes-away` or `:i-am-here`. | `9d0934e7` |
| 4 | The act's form marks each part that holds an item's id, or an id that the sender chooses and that can be one, `:names-an-item`. The marked parts: a seat's `:ownership`, a permission's and a right's `:from`, a narrowing's `:of`, a voice's `:under`, a challenge's `:against`, a row's `:replaces`, `:e` and `:k`, the place, a cover, and `:ends`. `conform` renames an own item's id only inside such a part. Each part says it again for what is inside it, and `:plain-key` joins the id leaves. `whose-agent`'s `:pick` is not marked. `parse` is unchanged: the mark is read only when `content` declares its own items. | Door proof, new: "An own item is renamed by the part that holds it, as the form declares …". Ten places from three senders, and the pick. | `got … [3 #uuid "3c1a9faa-…"] …` for a row's `:k`, where `[1 0]` was expected; the pick's three acts had two contents, and the pick was written 0. | `3d25fdb0` |
| 5 | `declaration/check` calls `stray-reason` first and gives `{:stray word}`, apart from `{:refuse reason}`. Then it walks the ceilings over the record without the door's five stamps, which is what the door walked. The stray test has held the act id to a UUID and the sign-in's party to the walked `:who`. The shape holds the other stamps to their form next. | Door proof, two new: "The gate's check gives a stray's word itself, first …"; "The door and the gate's check hold one thing to one ceiling …". The sentence on the record's check says the stray's word is no refusal. | Zed's thing under Asha's `:who`, and her act bit for bit sent by Zed: `{:ok …}`. At the edge: `[[:appended :too-many-parts-for-the-store] … [:appended :thing-too-large-for-the-store] …]`, where `:ok` and `:value-too-large-for-the-store` were expected. | `df973fd7` |
| 6 | `text/check-double-text!` throws an `ex-info` naming the text written and JDK 21 when its function writes 2e23 as other than `2.0E23`. The namespace calls it with `Double/toString` as it loads. `src-store/README.md`'s JDK paragraph says so. | Door proof, new: "The store does not load on a JVM that writes a double as another text …". | The proof did not compile: `No such var: text/check-double-text!`. Not run on JDK 17 or 18, which this machine lacks. The sentence gives the test JDK 17's text of 2e23 in place of the JVM's. | `1679f930` |

### `git diff --stat c65e9157..HEAD`

At the last commit of code, `1679f930`:

```
 src-store/README.md                           |   4 +-
 src-store/softland/store/act.clj              |  65 ++++---
 src-store/softland/store/door/README.md       |   2 +-
 src-store/softland/store/door/declaration.clj |  56 ++++--
 src-store/softland/store/door/pacing.clj      | 109 +++++++----
 src-store/softland/store/door/text.clj        |  44 ++++-
 test-store/softland/store/door_proof.clj      | 262 +++++++++++++++++++++++---
 7 files changed, 423 insertions(+), 119 deletions(-)
```

The commit "A2c done:" adds this part to `R5/A2-report.md` and nothing else.

### The proofs at the last commit

Both run in the worktree at `1679f930`, the code of the last commit, at a
load of 4.2 of 24, each exiting 0:

- `clojure -M:store -m softland.store.act-proof`: "Checks: 42 passed, 0
  failed, 0 errors, in 12 groups." No sentence of it changed.
- `clojure -M:store -m softland.store.door-proof`: "Checks: 48 passed, 0
  failed, 0 errors, in 8 groups." Part 2 ended at 40. Eight sentences were
  added: the numbers (change 1); the room of the two kinds, a pace or a
  count that cannot be read, a signature of another form (change 3); an own
  item by the part that holds it (change 4); a stray's word from the check,
  one ceiling for the door and the check (change 5); the JVM's double at
  load (change 6). Written again: the literals and the bytes counted (change
  1), the heaviest within and `[A 19]`'s words (change 2), `[A 22]`'s flood
  (change 3), the record's check, words only (change 5).
- Both again under JDK 24.0.1: 42 and 48, each whole.

Every new sentence printed `FAILED`, or for change 6 did not compile, on
the code before its change (the table above). The heaviest within, at
`1679f930`, middle of three: numbers 74.6, decimals 76.8, the string 99.3,
the set of strings 154.4, the vectors 183.5, the map 157.2, the 17 rows
107.0 ms, and their gate's check 125.6 ms.

### Change 2: the door and the gate's check, before and after

One thing in one JVM (`m2.clj`, below), on a scratch copy of the tree at
`e874bc98` (before) and at change 2 (after): the door's whole step
(`additions/prepared`) three runs after one to warm, then the gate's check
of the record (`declaration/check`) three runs after one to warm, a full GC
before each. The one-minute load beside each, on 24 threads. Sid's desktop,
JDK 21.0.13.1, `-Xmx4g`, 16 December. Chrome was running beside it.

| A thing within every ceiling, in one row's `:v` | Door before, ms | Door after, ms | Gate's check before, ms | Gate's check after, ms | Load before / after |
|---|---|---|---|---|---|
| A set of 65,436 strings of 381 letters alike but for the last six | 143, 139, 137 | 149, 140, 147 | 186, 188, 184 (refused, value over 1 MiB) | 187, 194, 193 (refused) | 2.16 / 2.99 |
| A set of 32,718 vectors, each of one string of 761 letters alike | 674, 670, 670 | 181, 159, 154 | 747, 694, 733 (refused) | 213, 196, 185 (refused) | 2.15 / 3.63 |
| The same, 190 letters outside the first plane | 455, 438, 429 | 198, 173, 170 | 469, 441, 430 (refused) | 173, 175, 165 (refused) | 2.70 / 3.50 |
| A map of 21,812 keys, each a vector of one string of 1,141 letters alike, to 1 | 662, 683, 653 | 155, 136, 127 | 710, 709, 690 (refused) | 203, 163, 157 (refused) | 2.98 / 3.50 |
| What a gate takes: 17 rows, each a set of 1,900 vectors of one string of 539 letters | 346, 338, 350 | 97, 103, 87 | 381, 360, 361, `:ok` | 118, 139, 124, `:ok` | 3.54 / 4.98 |

**The worst door step: 683 ms before (the map), 198 ms after (the vectors
of letters outside the first plane).** The door proof's own run after,
middle of three at load 3.2: 188.8, 166.3 and 109.8 ms, and the gate's
check of the 17 rows 136.2 ms. A set of strings (no collection inside a
set) did not move. Its parts are compared by the JDK already. What a gate
takes now meets the store's "about 100 ms of a gate's work"
(`declaration/text-ceilings`) within its factor of two, for the check
alone. A gate that takes the digest again adds the door's step.

**No byte moved.** Change 1's literals hold on the new code. `RA2`'s r7
writes the same 3,000 lines on the code before and after, whose SHA-256 is
`7963d1bdaf5e46508fa825d47218bae16db5d31052819ff04c9b4354f0574670` on both
and on `RA2`'s run: 3,000 collections whose texts go past the 64th
character, of strings, keywords, vectors, sets, maps and lists, with
escapes and letters outside the first plane.

### Zero bytes moved for act 1 or an id

- **The tip's own proofs on the final code.** On a scratch copy with
  `test-store` from `c65e9157` and `src-store` from the last commit, the
  act proof passes 42 of 42. That includes its sentence of the ids of this
  edition, fixed for good. The door proof passes 39 of 40, and its literals
  sentence is among the 39: the base's id, her act's id, the old fixed act's
  one text, its law 54 digest, its content digest and both signatures. The
  one that fails is `[A 22]`, whose flood of a million acts holds no count
  of either kind. Change 3 reads that as no room, by design.
- **`RA2`'s r6, 17,093 lines** (texts, digests, contents, parses, checks,
  kinds and room of a corpus of every kind of act), at `c65e9157` and at
  the last commit. No text, digest, content, parse, door word or kind
  moves. 25 lines of `check` move: each is a stray (Zed under Asha's
  `:who`, a sign-in that is missing or names another, no act id), which
  `check` now gives `{:stray word}` (change 5). 7,086 lines of `room`
  move, all change 3's. 6,907 are r6's fourth pace, `nil` and `nil`, which
  gave room. 177 are a making act under a pace or a sent with no
  `:lanes-made`. 2 are the taking away and the "I am here", whose 65th now
  has room under `:acts`.
- **Change 4 moves the content digest of exactly two kinds of act.** `RA2`'s
  r1, before and after: of its 30 lines, two differ. A row whose key is an
  own item now has one content from every sender, `0` in the key. A
  "whose agent" whose `:pick` equals an own item's id keeps the id. The
  fixed act's content literal does not move. Neither act is in r6's corpus.

### Every change beyond the brief

- **`room-under` is new.** Change 3 says the caller counts a free kind
  under `:acts` when it is taken that way. A caller needs to know which way
  it was taken. `room-under` says, as the counts to add one to, and `room?`
  is its boolean. Nothing calls either yet.
- **A pace that bounds nothing is now a number.** Before, `:acts` or
  `:lanes-made` left out of a pace bounded nothing. Now a number that the
  test reads and that is not there gives no room, as the brief asks ("a
  missing pace/count where required"). A pace that is no map, `nil`
  included, gives no room, even for a free kind whose own number has a
  default. A caller that means no bound gives `Long/MAX_VALUE`. Two
  defaults stay: a kind left out of the pace is `free-pace`'s, and a count
  that is not read need not be there. `[A 22]`'s flood gains a count of 0
  for each kind to match.
- **Which parts are marked in change 4, and why the place and a cover
  are.** By its role, a part's id in the place and in a cover is an id
  "as an entity's is" (`act.clj`, `:place`). A row's entity can be an item,
  so both are marked as `:e` is. That keeps the place, a cover and
  `:ends` renamed as they were, so no content moves for them. The core
  renames fewer: a start's `src` and `replaces` and a seat's id, nothing in
  `ends`, a voice's `under` or a place (`RA2`, Break 6, from
  `Core.lean:1250-1277` at `af839ec6`). Each difference is on an act that no
  gate takes. Making the store rename what the core does and no more is a
  further change, which no one has asked for.
- **Change 5's word for a stray is the stray test's own**, one of the first
  four `stray-reasons`. `:lane-of-the-other-gate` stays the gate's, which
  needs a read of its record.
- **Notes changed with the code:** the docstrings of `pacing` (its
  namespace, `free-pace`, `free-bytes`, `of-its-kind?`), `act/shapes`,
  `conform`, `id-leaves`, `content`, `declaration` (its namespace, `check`),
  `text/double-text`; the line for `declaration.clj` in
  `src-store/softland/store/door/README.md`; the JDK paragraph of
  `src-store/README.md`, which is above every "Decisions of …" section.
  `free-pace` and `free-bytes` say that Sid said yes on 16 December, where
  they said "Sid's to stop".
- **Mutations of the new code** (`mutate.py`'s list, extended; below):
  thirteen one-line changes to changes 2 to 6. Each fails a proof at the last commit. That counts [48], whose door proof
loops without end and was stopped at 900 s. Of `RA2`'s 47, every one that
still applies fails a proof there. [37], a row's key renamed by adding
`:plain-key` to the id leaves, no longer applies: its line is gone, and [53]
to [55] stand in its place.

| | One-line change | What failed |
|---|---|---|
| 47 | change 2: the order of two runs that differ, reversed | the literals |
| 48 | change 2: the walk skips one unit past a run that is alike | the door's proof did not end in 900 s |
| 49 | change 3: no room under `:acts` once the number of its own is used | the room of the two kinds |
| 50 | change 3: a count that is not there is none sent | a pace or a count that cannot be read |
| 51 | change 3: a pace or a sent is read without the test of its four | the same |
| 52 | change 3: her signature is not read to its form | a signature of another form |
| 53 | change 4: a row's key is not marked | an own item by the part that holds it |
| 54 | change 4: whose-agent's pick is marked | the same |
| 55 | change 4: every part renames, as before | the same |
| 56 | change 5: the check tests for no stray | a stray's word from the check |
| 57 | change 5: the check walks the stamps too | one ceiling for the door and the check |
| 58 | change 6: the load test asks for JDK 17's text | the door's proof does not load (the act's proof does not load `text.clj`, and passes) |
| 59 | change 6: the load test takes any text | the JVM's double at load |

### What comes to Sid from part 3

Nothing to decide. The three numbers he confirmed are as he said and are
now held by literals. The door's worst step on a thing within every ceiling
is under 0.2 s, where it was 0.68 s.

### For brief H and the callers, not for Sid

- **`declaration/check` gives a third form, `{:stray word}`**, with
  neither `:ok` nor `:refuse`. A gate keeps a stray's digest under that
  word and answers nothing. `gate/walk.clj` on this branch still reads
  `{:ok …}` or `{:refuse …}`. It also calls `declaration/held-to`, which this
  branch's declaration no longer has. That is H's to wire, as it was before
  part 3.
- **The pacing's callers** give `room-under` a count for every kind it
  reads, give a pace as a map, and add one to each count it names.
- **Two digests of one act.** After change 2, the gate's check of the
  heaviest act a gate takes is 118 to 139 ms. A gate that takes the digest
  again, as today's does, adds the door's 87 to 103 ms.

### `R4/shapes.md` §5, once read against change 4 (not edited here)

§5's row for the content says: "with an item of the act's own written by
its place in the act and not by its id". After change 4 it could say: "with
the id of an item of the act's own written as its place in the act, where
the form says a part holds an item's id: a seat, a permission's or a
right's `:from`, a narrowing's `:of`, a voice's `:under`, a challenge's
`:against`, a row's `:replaces`, entity and key, the place, a cover and
`:ends`; not in a pick, and nothing inside a value". That file is another
session's.

### What was run, read and assumed

- **Run.** Both proofs in the worktree after each change, and at the last
  commit at low load and on JDK 24.0.1 (`~/.jdks/openjdk-24.0.1`).
  `RA2`'s `mutate.py`, 47 changes, on scratch copies at `c65e9157` (the 17
  that passed, again), at change 1 and at the last commit. Thirteen more
  of mine at the last commit. `RA2`'s r1 and r7 before and after, r4 after,
  r6 at `c65e9157` and after change 4 and at the last commit. My `m2.clj`
  before and after change 2. Every scratch copy was made with `tar` from
  the worktree or `git archive c65e9157`. No cluster, no lock, no `rm`.
- **Read whole:** `R5/A2-read.md`'s "What comes to Sid", the breaks, "The
  named changes", the scripts I ran; `text.clj`, `ceilings.clj`,
  `pacing.clj`, `declaration.clj`, the door's proof; of `act.clj`, its
  shapes, its engine and `content`; `src-store/CLAUDE.md`; `R4/shapes.md`
  §§4 to 6. **Not read:** the core (`RA2`'s lines on it are cited as
  theirs); brief H's gate past the lines that call `check`.
- **Assumed.** That `RA2`'s 17 surviving mutations were the right list to
  close; the new code has its own thirteen. That the load, the one-minute
  figure the JVM gives, is the measure the brief means. Some lines were
  taken while Chrome and my own runs kept it at 2 to 5 of 24.

### The scratch scripts

`RA2`'s scripts are in `R5/A2-read.md`: r1, r4, r6, r7 and `mutate.py` ran
as they are there, with `<scratch>` filled in and, for `mutate.py`, the
copy and its folder read from the environment (`TIP`, `TAG`).

<details><summary>m2.clj: the door and the gate's check on one heavy thing</summary>

```clojure
;; A2c, change 2: the door's whole step and the gate's check on one heavy thing, each three times after
;; one to warm, a full GC before each, with the one-minute load beside them. `(def only :k)` before the
;; load names the thing; one thing a JVM.
(require '[softland.store.door.additions :as additions]
         '[softland.store.door.ceilings :as ceilings]
         '[softland.store.door.declaration :as declaration]
         '[softland.store.door.ids :as ids])
(import '[java.util UUID] '[java.math BigDecimal BigInteger])
(defn u [n] (UUID. 0 n))
(def asha :person.asha)
(def base {:version 1 :who asha :lane (ids/lane-id asha (u 1)) :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
           :facts [{:e :n :k :t :v 1}]})
(defn one [v] (assoc base :facts [{:e :n :k :t :v v}]))
(defn through [thing] (additions/prepared thing {:door-time 5 :base-point (fn [_] 1) :signed-in {:who asha :verifier (u 40) :at 0}}))
(defn ms [f] (System/gc) (let [t0 (System/nanoTime) got (f)] [(/ (- (System/nanoTime) t0) 1e6) got]))
(defn load1 [] (format "%.2f" (.getSystemLoadAverage (java.lang.management.ManagementFactory/getOperatingSystemMXBean))))
(def P (- (long (:parts ceilings/ceilings)) 100))
(def B (- (long (:thing-bytes ceilings/ceilings)) 4000))
(defn alike [c n i] (str (apply str (repeat (- n 6) c)) (format "%06d" i)))
(def things
  {:strings [(str "a set of " P " strings of " (- (quot B P) 3) " letters alike but for the last six")
             #(one (into #{} (map (fn [i] (alike "s" (- (quot B P) 3) i))) (range P)))]
   :vectors [(str "a set of " (quot P 2) " vectors, each of one string of " (- (quot B (quot P 2)) 8) " letters alike")
             #(one (into #{} (map (fn [i] [(alike "s" (- (quot B (quot P 2)) 8) i)])) (range (quot P 2))))]
   :vectors-4 [(str "a set of " (quot P 2) " vectors, each of one string of " (quot (- (quot B (quot P 2)) 8) 4) " letters outside the first plane alike")
               #(one (into #{} (map (fn [i] [(alike "😀" (quot (- (quot B (quot P 2)) 8) 4) i)])) (range (quot P 2))))]
   :map [(str "a map of " (quot P 3) " keys, each a vector of one string of " (- (quot B (quot P 3)) 12) " letters alike, to 1")
         #(one (into {} (map (fn [i] [[(alike "s" (- (quot B (quot P 3)) 12) i)] 1])) (range (quot P 3))))]
   :rows [(str "17 rows, each a set of 1900 vectors of one string of " (- (quot 1040000 1900) 8) " letters alike")
          #(assoc base :facts (mapv (fn [r] {:e (keyword (str "n" r)) :k :t :v (into #{} (map (fn [i] [(alike "s" (- (quot 1040000 1900) 8) i)])) (range 1900))}) (range 17)))]})
(let [k @(resolve 'user/only)
      [label make] (get things k)
      thing (make)
      _ (ms #(through thing))
      door (mapv (fn [_] (first (ms #(through thing)))) (range 3))
      ready (through thing)
      record (:thing ready)
      _ (ms #(declaration/check record))
      gate (mapv (fn [_] (ms #(declaration/check record))) (range 3))
      word (let [c (second (first gate))] (if (contains? c :ok) :ok (:refuse c)))]
  (println (format "%-96s | door %s ms %s | gate's check %s ms %s | load %s"
                   label (pr-str (mapv #(Math/round (double %)) door)) (if (:could-not ready) (pr-str ready) ":appended")
                   (pr-str (mapv #(Math/round (double (first %))) gate)) word (load1))))
(shutdown-agents)
```

</details>

<details><summary>The thirteen mutations of the new code, appended to mutate.py's list</summary>

```python
 ("A2c 2: the order of two runs that differ, reversed", D+"door/text.clj", '(.compareTo (.substring pa (int ia) (int (+ ia n)))\n                              (.substring pb (int ib) (int (+ ib n))))', '(.compareTo (.substring pb (int ib) (int (+ ib n)))\n                              (.substring pa (int ia) (int (+ ia n))))'),
 ("A2c 2: the walk skips one unit past a run that is alike", D+"door/text.clj", '(recur pa (+ ia n) pb (+ ib n))', '(recur pa (+ ia n 1) pb (+ ib n 1))'),
 ("A2c 3: no room under :acts once the number of its own is used", D+"door/pacing.clj", "(under? :acts (get pace :acts)) [:acts]\n                                     :else nil)", ":else nil)"),
 ("A2c 3: a count that is not there is none sent", D+"door/pacing.clj", "(let [n (get sent k)]", "(let [n (get sent k 0)]"),
 ("A2c 3: a pace or a sent is read without the test of its four", D+"door/pacing.clj", "(when (and (readable? sent) (readable? pace))", "(when true"),
 ("A2c 3: her signature beside it is not read to its form", D+"door/pacing.clj", "(or (nil? (get thing :signature))", "(or true"),
 ("A2c 4: a row's key is not marked", D+"act.clj", ":row-key-in-the-stores-namespace :names-an-item true}", ":row-key-in-the-stores-namespace}"),
 ("A2c 4: whose-agent's pick is marked", D+"act.clj", ":whose-agent [:parts [:agent :borrower-party] [:pick :uuid]]", ":whose-agent [:parts [:agent :borrower-party] [:pick :uuid {:names-an-item true}]]"),
 ("A2c 4: every part renames, as before", D+"act.clj", "(get declared ::names-an-item) (contains? id-leaves shape)", "(contains? id-leaves shape)"),
 ("A2c 5: the check tests for no stray", D+"door/declaration.clj", "(if-let [stray (stray-reason thing)]", "(if-let [stray nil]"),
 ("A2c 5: the check walks the stamps too", D+"door/declaration.clj", "(ceilings/over (apply dissoc thing stamp-parts))", "(ceilings/over thing)"),
 ("A2c 6: the load test asks for JDK 17's text", D+"door/text.clj", '(when-not (= "2.0E23" written)', '(when-not (= "1.9999999999999998E23" written)'),
 ("A2c 6: the load test takes any text", D+"door/text.clj", '(when-not (= "2.0E23" written)', '(when-not true'),
```

</details>

<details><summary>lit.clj: the values of one case of the door's proof, printed as literals</summary>

```clojure
;; prints the got of one case of the door's proof, as literals, one per line
(require 'softland.store.door-proof)
(let [cases @(resolve (symbol "softland.store.door-proof" (first *command-line-args*)))
      i (Long/parseLong (second *command-line-args*))
      [_ f _] (nth cases i)]
  (doseq [x (f)] (println (pr-str x))))
(shutdown-agents)
;; run: clojure -M:store lit.clj digest-cases 0
```

</details>
