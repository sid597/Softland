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

## Part 2

Not started. It waits on `R5/sitting-3-answers.md` on `main` and on the
commit of this part (`launch A2b`).
