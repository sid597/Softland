(ns softland.compare.conform.main
  "The harness of brief G of run 2 (`archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-2/builds/G.md`):
  the store's builds B to F, copied from their branches, held against the
  machine of `proofs/Machine/Core.lean` on `Table.v3`, in three levels.

    proofs/compare/run conform [SEED]    all ten sentences and the red runs
    proofs/compare/run copy              writes the copies that builds.edn names

  Each sentence is printed after PASSED or FAILED, and the run ends with a
  non-zero exit when one failed. A sentence that fails because a build and the
  machine differ prints each kind of difference with its smallest case."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.java.shell :as sh]
            [clojure.string :as str]
            [softland.compare.conform.b :as b]
            [softland.compare.conform.c :as c]
            [softland.compare.conform.d :as d]
            [softland.compare.conform.e :as e]
            [softland.compare.conform.engine :as engine]
            [softland.compare.conform.f :as f]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.l2 :as l2]
            [softland.compare.conform.machine :as machine]
            [softland.compare.conform.text :as t]
            [softland.compare.conform.v5 :as v5]
            [softland.compare.main :as level0])
  (:import [java.security MessageDigest]))

;; --------------------------------------------- what the Clojure side reads

(def ^:private read-paths (atom #{}))

(defn- note-path! [x]
  (when (or (and (string? x) (< (count x) 4096) (not (str/includes? x "\n"))) (instance? java.io.File x))
    (try (swap! read-paths conj (.getCanonicalPath (io/file x)))
         (catch Exception _ (swap! read-paths conj (str x)))))
  x)

(defn watch-reads!
  "Records the path of every file this process reads through `slurp`,
  `io/reader` and `io/input-stream`, for sentence 10."
  []
  (doseq [v [#'clojure.core/slurp #'io/reader #'io/input-stream]]
    (alter-var-root v (fn [f] (fn [x & more] (note-path! x) (apply f x more))))))

;; ---------------------------------------------------------------- results

(def results (atom []))

(defn sentence! [n passed? text]
  (swap! results conj [n passed?])
  (println (str (if passed? "PASSED " "FAILED ") n ". " text)))

(defn heading [s] (println) (println (str "== " s)))

;; ------------------------------------------------------------- the copies

(def builds-file "proofs/compare/builds.edn")
(def copies-dir "proofs/compare/out/builds")

(defn sha256 [^bytes bs]
  (apply str (map #(format "%02x" (bit-and % 0xff)) (.digest (MessageDigest/getInstance "SHA-256") bs))))

(defn git-bytes [commit path]
  (let [{:keys [exit out]} (sh/sh "git" "show" (str commit ":" path) :out-enc :bytes)]
    (when (zero? exit) out)))

(defn copy-path [x path] (io/file copies-dir (name x) path))

(defn builds [] (edn/read-string (slurp builds-file)))

(defn write-copies!
  "Writes each copy that is missing, or that is not the file builds.edn names
  (a build pinned again, as A in change 7), from `git show <commit>:<path>`."
  []
  (doseq [[x {:keys [commit files]}] (builds) [path h] files
          :let [f (copy-path x path)]
          :when (or (not (.exists f)) (not= h (sha256 (java.nio.file.Files/readAllBytes (.toPath f)))))]
    (io/make-parents f)
    (with-open [o (io/output-stream f)] (.write o ^bytes (git-bytes commit path)))
    (println (str "wrote " f))))

(defn check-copies
  "Sentence 2: every copy is, byte for byte, the file at the commit that
  builds.edn names."
  []
  (let [bad (vec (for [[x {:keys [commit files]}] (builds) [path h] files
                       :let [f (copy-path x path)
                             copy (when (.exists f) (sha256 (java.nio.file.Files/readAllBytes (.toPath f))))
                             at (some-> (git-bytes commit path) sha256)]
                       :when (not (= h copy at))]
                   [x path {:builds.edn h :copy copy :at-commit at}]))]
    (doseq [x bad] (println (str "  " (pr-str x))))
    (sentence! 2 (empty? bad)
               (str "Every copied file is, byte for byte, the file at the commit that builds.edn names ("
                    (reduce + (map (comp count :files val) (builds))) " files of five builds)."))))

;; -------------------------------------------------------------- level 0

(defn level-0 []
  (heading "Level 0: today's gate and M0, as on 10 and 11 December")
  (let [hs (sort (.listFiles (io/file "proofs/compare/histories")))
        out (io/file "proofs/compare/out/conform-level0.txt")
        ;; a start for a sweep that names a yes of the world it does not hold
        starts (filter #(let [text (clojure.core/slurp %)]
                          (and (str/includes? text "exact:#") (not (re-find #"(?m)^yes " text))))
                       hs)
        replays (remove (set starts) hs)
        [rok sok] (with-open [w (io/writer out)]
                    (binding [*out* w]
                      [(vec (for [h replays] [(.getName h) (level0/replay (str h))]))
                       (vec (concat [["sweep small 1" (level0/sweep "small" 1)]]
                                    (for [h starts] [(str "sweep small 1 from " (.getName h))
                                                     (level0/sweep "small" 1 (str h))])))]))
        bad (remove second (concat rok sok))]
    (println (str "  " (count (filter second rok)) " of " (count rok) " histories replay the same on both sides; "
                  (count (filter second sok)) " of " (count sok) " sweeps find no difference ("
                  (str/join ", " (map first sok)) "). Each history that is a start for a sweep ("
                  (str/join ", " (map #(.getName %) starts)) ") names a yes of the world, so it is swept from, as on "
                  "11 December, and not replayed. The whole output: " out))
    (doseq [[n _] bad] (println (str "  DIFFERENT: " n)))
    (sentence! 1 (empty? bad)
               "Today's gate and M0 agree on every history of proofs/compare/histories/ and on the smallest sweep.")))

;; -------------------------------------------------------------- level 1

(defn- with-new [side]
  ;; `:after-new`: what a side draws from the case once the new kinds are in
  ;; it (E: each record's root, as `actRoot` reads the base's record)
  (update side :cases (fn [cases] (fn [seed n] (mapv (get side :after-new identity)
                                                    (g/with-new-kinds seed (cases seed n)))))))

(def sides
  "Each build's side, its cases drawing edition 2's new kinds (`g/with-new-kinds`)."
  (into {} (for [[x s] {"B" b/side "C" c/side "D" d/side "E" e/side "F" f/side}] [x (with-new s)])))

(defn print-new
  "The cases of edition 2's new kinds, and the differences on them, counted on
  their own: by the new kinds a case holds and the cause of the difference."
  [side r]
  (let [nds (filter #(:new (:case %)) (:ds r))
        cf (or (:cause side) (constantly :other))]
    (println (str "    new kinds of case: " (:new-cases r) " of " (:cases r) " cases (each kind: "
                  (pr-str (:new-kinds r)) "); " (count nds) " differences on them, by kinds and cause:"))
    (doseq [[[ks c] n] (sort-by (comp - val) (frequencies (map (fn [d] [(vec (sort (:new (:case d)))) (cf d)]) nds)))]
      (println (str "      " n " " (str/join "+" (map name ks)) " / " (name c))))))

(defn print-causes
  "The differences of a level-1 run counted by what they rest on."
  [side r]
  (when-let [cf (:cause side)]
    (doseq [[k n] (sort-by (comp - val) (frequencies (map cf (:ds r))))]
      (println (str "    " n " " (name k) ": " (some (fn [[k' text]] (when (= k k') text)) (:causes side)))))))

;; Run 5, change 7: sentences 3 to 7 hold their build under Table.v5, the table
;; the statements are proved of. Each case is first carried to the ids, names
;; and agents `.v5` makes (`v5/case->v5`, rows T1 to T3) and the machine is asked
;; `machine ask v5` (T4). The same small cases under Table.v3, as before, stay in
;; the output, counted apart, and decide nothing.

(defn v5-side
  "A side under Table.v5: its cases carried (`case->v5`), and a case made
  smaller while shrinking carried again, so a start taken out leaves its
  act's indexes made anew (`case->v5` of a carried case re-indexes it)."
  [side]
  (-> side
      (assoc :to-table v5/case->v5)
      (update :smaller (fn [sm] (fn [c tag] (map v5/case->v5 (sm c tag)))))))

(defn v5-run
  "The level-1 run of a side under Table.v5."
  [side seed n]
  (binding [machine/*table* "v5"]
    (engine/run-level (v5-side side) seed n)))

(defn print-v3
  "The same cases under Table.v3, counted apart."
  [x side seed]
  (let [r (engine/run-level side seed 10000)]
    (println (str "  counted apart, under Table.v3 as before change 7: build " x ", " (:cases r) " cases, "
                  (:differences r) " answered otherwise than the machine, in " (count (:kinds r)) " kinds; by what they rest on:"))
    (print-causes side r)
    r))

(defn level-1-build [x n seed text]
  (let [side (sides x)
        r (v5-run side seed 10000)]
    (println (str "  build " x " under Table.v5: " (:cases r) " cases from seed " seed " (the small ones of the first " (:drawn r)
                  " drawn), " (:questions r) " questions; "
                  (:differences r) " answered otherwise than the machine, in " (count (:kinds r)) " kinds; by what they rest on:"))
    (print-causes side r)
    (print-new side r)
    (binding [machine/*table* "v5"] (dorun (engine/report-kinds side r x)))
    (print-v3 x side seed)
    (sentence! n (zero? (:differences r)) text)
    r))

(defn f-domain [seed]
  (let [cs (engine/small-cases f/side seed 10000)
        lean (machine/ask cs)
        answers (for [c cs n [1 2 3]] (get-in lean [(:name c) (str "allowed" n)]))
        in (count (filter f/in-domain? answers))]
    (println (str "  of " (count answers) " questions \"is it allowed\", " in " asked of an act that Live and Backed "
                  "take, and not turned away for a check of the code that D or C holds; the rest: "
                  (pr-str (frequencies (remove f/in-domain? answers)))))))

(defn d-part-times [seed]
  (let [cs (engine/small-cases d/side seed 10000)
        lean (machine/ask cs)
        n (count (for [cc cs k [1 2]
                       :let [a (d/act-of cc k) p (get-in lean [(:name cc) (str "point" k)])]
                       :when (and (not= :fixed (:place a)) (not (str/ends-with? p ".0")))]
                   1))]
    (println (str "  not compared: the time of a judging point in a part. The machine keeps one on every place's "
                  "clock and D keeps none for a part (law 7 names a base point and an edition); in these cases "
                  n " judging points in a part have a time other than 0 on the machine's side."))))

(declare level-1-f)

(defn level-1 [seed]
  (heading "Level 1: each build against the machine, question by question")
  (println "  Each case is small: at most four parties (the name :system not counted), three parts and twelve items;")
  (println "  a case drawn over that bound is left out (softland.compare.conform.engine/small?).")
  (level-1-build "B" 3 seed "Build B and the Lean give the same answer to every question of 10,000 generated cases.")
  (level-1-build "C" 4 seed "Build C and the Lean give the same answer to every question of 10,000 generated cases.")
  (d-part-times seed)
  (level-1-build "D" 5 seed "Build D and the Lean give the same answer to every question of 10,000 generated cases.")
  (level-1-build "E" 6 seed "Build E and the Lean give the same answer to every question of 10,000 generated cases.")
  (level-1-f seed))

(defn level-1-f [seed]
  (let [td (binding [machine/*table* "v5"] (f/table-differences))
        td3 (f/table-differences)]
    (println (str "  F's table against Table.v5: " (count (f/lean-table)) " entries; " (count td)
                  " fields differ, as [kind field machine F]:"))
    (doseq [x td] (println (str "    " (pr-str x))))
    (println (str "  counted apart: F's table against Table.v3, " (count td3) " fields differ"))
    (f-domain seed)
    (let [fs (sides "F")
          r (v5-run fs seed 10000)]
      (println (str "  build F under Table.v5: " (:cases r) " cases from seed " seed " (the small ones of the first " (:drawn r)
                    " drawn), " (:questions r) " questions; "
                    (:differences r) " answered otherwise than the machine, in " (count (:kinds r)) " kinds; by what they rest on:"))
      (print-causes fs r)
      (print-new fs r)
      (binding [machine/*table* "v5"] (dorun (engine/report-kinds fs r "F")))
      (print-v3 "F" fs seed)
      (sentence! 7 (and (empty? td) (zero? (:differences r)))
                 "Build F's table has the entries of Table.v5, and build F and the Lean give the same answer to every question of 10,000 generated cases under Table.v5."))))

(defn one-build
  "One build's sentence of level 1 (3 to 7), for `proofs/compare/run build`.
  True when it passed."
  [x seed]
  (heading (str "Level 1, build " x " against the machine, question by question (seed " seed ")"))
  (case x
    "B" (level-1-build "B" 3 seed "Build B and the Lean give the same answer to every question of 10,000 generated cases.")
    "C" (level-1-build "C" 4 seed "Build C and the Lean give the same answer to every question of 10,000 generated cases.")
    "D" (do (d-part-times seed)
            (level-1-build "D" 5 seed "Build D and the Lean give the same answer to every question of 10,000 generated cases."))
    "E" (level-1-build "E" 6 seed "Build E and the Lean give the same answer to every question of 10,000 generated cases.")
    "F" (level-1-f seed))
  (every? second @results))

;; -------------------------------------------------------------- level 2

(defn print-level-2 [r label]
  (println (str "  " label ": " (:histories r) " histories, " (:acts r) " acts; " (:compared r) " compared, "
                (:same r) " the same; " (count (:firsts r)) " histories differ at an act ("
                (:after r) " acts after it, not compared); not built: "
                (if (empty? (:not-built r)) "none" (pr-str (:not-built r)))))
  (let [by-cause (sort-by (comp - count val) (group-by :cause (:firsts r)))]
    (doseq [[cause fs] by-cause]
      (println (str "    " (count fs) " " (name cause) ": " (l2/cause-text cause))))
    (doseq [[cause fs] by-cause
            [_ xs] (sort-by (comp - count val) (group-by :kind fs))]
      (l2/print-first (first xs) (count xs) (str label ", " (name cause) ":")))))

(defn level-2 [seed]
  (heading "Level 2: a whole run, the step put together from the builds beside Machine.run")
  (let [pc (l2/pairs-cases)
        ;; run 3's 222 (`Pairs.lean`), edition 2's guards (`g-`, Edition2Pairs.lean)
        ;; and the histories of run 3's `_false` theorems (`f-`), each counted on its own
        ;; and edition 3's guards (`e3-`, Edition3Pairs.lean; `e3v5-`, those stated
        ;; under Table.v5, here judged under Table.v3 as every case is)
        ;; run 5: edition 4's guards (`e4-`, Edition4Pairs.lean; `e4v5-` under
        ;; Table.v5; `e4b-` on the base's own line from the empty base, road (b))
        ;; and the histories of run 5's stage-3 `_false` theorems (`f5-`)
        kind-of #(cond (re-find #"^(pairs/)?g-" (:name %)) :guards (re-find #"^(pairs/)?f5-" (:name %)) :false5
                       (re-find #"^(pairs/)?f-" (:name %)) :false
                       (re-find #"^(pairs/)?e3v5-" (:name %)) :edition3v5
                       (re-find #"^(pairs/)?e3-" (:name %)) :edition3
                       (re-find #"^(pairs/)?e4v5-" (:name %)) :edition4v5
                       (re-find #"^(pairs/)?e4b-" (:name %)) :edition4base
                       (re-find #"^(pairs/)?e4-" (:name %)) :edition4 :else :pairs)
        by (group-by kind-of pc)
        rs (for [[k label] [[:pairs "the histories of Pairs.lean on Table.v3 (run 3's)"]
                            [:guards "guards: the histories of Edition2Pairs.lean's guards"]
                            [:false "_false: the histories of run 3's _false theorems"]
                            [:edition3 "edition 3: the histories of Edition3Pairs.lean's guards"]
                            [:edition3v5 "edition 3, stated under Table.v5: judged here under Table.v3"]
                            [:edition4 "edition 4: the histories of Edition4Pairs.lean's guards"]
                            [:edition4v5 "edition 4, stated under Table.v5: judged here under Table.v3"]
                            ;; harness round 2: the step runs the base's own
                            ;; line (`join/run-history`, `*base-line*`)
                            [:edition4base "edition 4, the base's own line (road (b)), the policy read from the line"]
                            [:false5 "_false: the histories of run 5's stage-3 _false theorems"]]
                 :when (seq (by k))]
             (let [r (l2/run-all (by k))] (print-level-2 r label) r))]
    (sentence! 8 (every? (comp empty? :firsts) rs)
               "On every history of Pairs.lean that is stated for Table.v3, the step put together from the builds says what the Lean says after every act, and reaches the same state."))
  (let [gc (l2/generated-cases seed 10000)
        rg (l2/run-all gc)]
    (println (str "  generated from seed " seed ": " (count gc) " histories; at most "
                  (apply max (map (comp count :items) gc)) " items before the first act, "
                  (apply max (map (comp count engine/parties) gc)) " parties and "
                  (apply max (map (comp count engine/parts-of) gc)) " parts (not bounded as level 1's cases are)"))
    (print-level-2 rg "generated histories")
    (println (str "  acts not built, by kind: " (if (empty? (:not-built rg)) "none" (pr-str (:not-built rg)))))
    ;; edition 2's new kinds (the base's record of agents, draft lanes,
    ;; narrowings), drawn as in sentences 3 to 7 (`g/with-new-kinds`) into about
    ;; three histories in ten, run beside run 3's and counted on their own
    (let [nc (->> (g/with-new-kinds seed gc) (filter :new) (mapv #(update % :name (fn [s] (str "n" (subs s 1))))))
          rn (l2/run-all nc)]
      (println (str "  new kinds: " (count nc) " of " (count gc) " histories drawn again with them (each kind: "
                    (pr-str (frequencies (mapcat :new nc))) ")"))
      (print-level-2 rn "generated histories, new kinds")
      (println "    the new kinds' first differences, by kinds and cause:")
      (doseq [[[ks c] n] (sort-by (comp - val) (frequencies (map (fn [f] [(vec (sort (:new (:case f)))) (:cause f)]) (:firsts rn))))]
        (println (str "      " n " " (str/join "+" (map name ks)) " / " (name c))))
      (println (str "  new kinds, acts not built, by kind: " (if (empty? (:not-built rn)) "none" (pr-str (:not-built rn))))))
    ;; harness round 2: histories drawn from the base's first acts (road (b)),
    ;; and those that ask the deploy's lock, each group counted on its own and
    ;; not in this sentence's verdict
    (let [bc (l2/base-cases seed 400)
          by (group-by :group bc)]
      (println (str "  the base's first acts, drawn: " (count bc) " histories from seed " seed
                    ", counted on their own (not in the verdict)"))
      (doseq [[k label] l2/base-groups :when (seq (by k))]
        (print-level-2 (l2/run-all (by k)) (str "drawn, " label))))
    (sentence! 9 (empty? (:firsts rg))
               "On generated histories of 10,000 acts in all, the same; and the run prints how many acts were \"not built\", by kind.")))

;; --------------------------------------------------------- sentence 10

(defn- strace-opens
  "The files `machine ask` opens, read from strace; nil where strace is not
  there."
  [input]
  (let [dir (java.nio.file.Files/createTempDirectory "machine-alone" (make-array java.nio.file.attribute.FileAttribute 0))
        log (str (.resolve dir "trace"))
        in (str (.resolve dir "in"))
        bin (.getCanonicalPath (io/file machine/bin))]
    (spit in input)
    (let [{:keys [exit out]} (sh/sh "sh" "-c" (str "cd " (.resolve dir ".") " && strace -f -s 1024 -e trace=open,openat,openat2,creat -o "
                                                   log " env -i " bin " ask < " in)
                                    :dir (str dir))]
      (when (and (zero? exit) (.exists (io/file log)))
        {:output out
         :opened (sort (distinct (keep (fn [l] (when-not (str/includes? l "ENOENT")
                                                 (second (re-find #"\"([^\"]+)\"" l))))
                                       (str/split-lines (clojure.core/slurp log)))))}))))

(defn sentence-10 []
  (heading "What each side reads of the other")
  (let [input (machine/pairs-text)
        normal (machine/run-machine ["ask"] input)
        traced (strace-opens input)
        repo (.getCanonicalPath (io/file "."))
        main-repo (.getCanonicalPath (io/file "../Softland"))
        lean-bad (when traced
                   (filter #(or (str/starts-with? % repo) (str/starts-with? % main-repo)
                                (re-find #"\.(lean|olean|ilean)$" %))
                           (:opened traced)))
        same-alone (and traced (= normal (:output traced)))
        clj-read (sort @read-paths)
        clj-bad (filter #(or (re-find #"\.(lean|olean|ilean)$" %)
                             (re-find #"/proofs/(Machine|Conform|Softland|Fusion)/" %)
                             (str/includes? % "/.lake/"))
                        clj-read)
        cp (str/split (System/getProperty "java.class.path") #":")
        cp-bad (filter #(or (str/includes? % "/.lake") (re-find #"proofs/(Machine|Conform|Softland|Fusion)" %)) cp)]
    (println (str "  the Lean side: `machine ask`, run with an empty environment in an empty folder with the "
                  (count (str/split-lines input)) " lines of the Pairs cases on its standard input, gives "
                  (if same-alone "the same answers as in the harness" "OTHER answers")
                  "; the files it opened: " (if traced (str/join ", " (:opened traced)) "(strace is not there)")))
    (println (str "  the Clojure side read " (count clj-read) " files in this run: "
                  (str/join ", " (map #(str/replace % (str repo "/") "") clj-read))))
    (println (str "  its classpath: " (str/join " " cp)))
    (println (str "  it reaches the Lean only through " machine/bin
                  " (softland.compare.conform.machine/run-machine): the text of the cases in, the text of the answers out"))
    (sentence! 10 (and traced same-alone (empty? lean-bad) (empty? clj-bad) (empty? cp-bad))
               "The Lean side's program reads nothing but the text of a case, and the Clojure side reads nothing of the Lean but the text of its answers.")))

;; ----------------------------------------------------------- the red runs

(def mutants
  "One rule taken out of a copy of a build's function, for each of
  sentences 3 to 9."
  [{:n 3 :x "B" :path "src-store/softland/store/gate/stands.clj"
    :rule "what is lent falls with what it was lent from"
    :from "  (boolean (:hangs? it)))" :to "  false)"
    :side b/side}
   {:n 4 :x "C" :path "src-store/softland/store/gate/voices.clj"
    :rule "with two or more owners, none reaches T alone (law 18)"
    :from "   [:one-owner-reaches-T-alone\n" :to "   #_[:one-owner-reaches-T-alone\n"
    :side c/side}
   {:n 5 :x "D" :path "src-store/softland/store/gate/live.clj"
    :rule "each id an act ends by name is started and not ended"
    :from "  (every? #(started-and-not-ended? line %) (:ends act)))" :to "  true)"
    :side d/side}
   {:n 6 :x "E" :path "src-store/softland/store/read_path/cover.clj"
    :rule "a write that replaces supersedes every earlier row of its cell"
    :from "    (if last-replacing (subvec cell last-replacing) cell)))" :to "    cell))"
    :side e/side}
   {:n 7 :x "F" :path "src-store/softland/store/gate/allowed.clj"
    :rule "limits reach the giving of permissions (level 2)"
    :from "    (when (and (<= 2 (:level given)) (part? (:place act))" :to "    (when (and (<= 3 (:level given)) (part? (:place act))"
    :side f/side}
   {:n 8 :x "B" :path "src-store/softland/store/gate/stands.clj"
    :rule "no give and no lend is wider than its source"
    :from "   [:wider-than-its-source (fn [f] (within? (:new f) (:has f)))]" :to ""
    :level-2 :pairs}
   {:n 9 :x "F" :path "src-store/softland/store/gate/allowed.clj"
    :rule "close refuses levels 1 to 3 in a closed lane"
    :from "   [:close close-objects]\n" :to ""
    :level-2 :generated}])

(defn- with-mutant [{:keys [x path from to]} thunk]
  (let [orig (copy-path x path)
        text (clojure.core/slurp orig)
        k (count (re-seq (re-pattern (java.util.regex.Pattern/quote from)) text))
        _ (when-not (= 1 k) (throw (ex-info (str "the rule to take out is not found once in " orig) {:found k})))
        m (io/file "proofs/compare/out/mutants" x path)]
    (io/make-parents m)
    (spit m (str/replace text from to))
    (try (load-file (str m)) (thunk)
         (finally (load-file (str orig))))))

(defn- diff-key [d] [(:name (:case d)) (:tag d)])

(defn- red-diffs
  "Level 1: the differences of a batch that the copy without the rule shows
  and the build itself does not."
  [mu side]
  (fn [cands]
    (let [base (set (map diff-key (engine/differences side cands)))]
      (vec (remove #(base (diff-key %)) (with-mutant mu #(engine/differences side cands)))))))

(defn- red-run
  "Level 2: a batch compared with the copy without the rule, keeping only the
  histories that the builds themselves run through the same."
  [mu]
  (fn [cands]
    (let [base (set (map (comp :name :case) (:firsts (l2/run-cases cands))))]
      (update (with-mutant mu #(l2/run-cases cands)) :firsts
              (fn [fs] (vec (remove #(base (:name (:case %))) fs)))))))

(defn red-runs [seed]
  (heading "Red runs: each of sentences 3 to 9 with one rule taken out of a copy of a build")
  (println "  Each run compares the same cases twice, with the build and with the copy without the rule (written to")
  (println "  proofs/compare/out/mutants/ and loaded in its place), and shows the smallest case that fails only without it.")
  (doseq [{:keys [n x path rule side level-2] :as mu} mutants]
    (if level-2
      (let [cases (if (= :pairs level-2) (l2/pairs-cases) (l2/generated-cases seed 10000))
            base (l2/run-all cases)
            red (with-mutant mu #(l2/run-all cases))
            bf (into {} (map (juxt (comp :name :case) identity) (:firsts base)))
            new (filter (fn [f] (let [b (bf (:name (:case f)))]
                                  (or (nil? b) (< (:i (:diff f)) (:i (:diff b))))))
                        (:firsts red))]
        (println (str "  sentence " n ": build " x ", " path ", without the rule that " rule ", on "
                      (if (= :pairs level-2) "the histories of Pairs.lean" (str "the histories generated from seed " seed))
                      ": " (count new) " histories differ where the builds themselves do not (or at an earlier act)"))
        (if (seq new)
          (let [[_ fs] (first (sort-by (comp - count val) (group-by :kind new)))]
            (l2/print-first (first fs) (count fs) "RED" (red-run mu))
            (println (str "RED " n ". shown failing on the copy without that rule")))
          (println (str "NOT RED " n ". the copy without that rule still passes what the build passes"))))
      (let [base (engine/run-level side seed 2000)
            red (with-mutant mu #(engine/run-level side seed 2000))
            bk (set (map diff-key (:ds base)))
            new (remove #(bk (diff-key %)) (:ds red))]
        (println (str "  sentence " n ": build " x ", " path ", without the rule that " rule ", on 2,000 cases from seed "
                      seed ": " (count new) " questions answered otherwise than the machine where the build itself answers as it does"))
        (if (seq new)
          (let [[k ds] (first (sort-by (comp - count val) (group-by (:kind side) new)))]
            ;; a red difference has no cause of the build's: the kinds are printed without one
            (dorun (engine/report-kinds (dissoc side :cause) {:kinds {k {:count (count ds) :first (first ds)}}} "RED"
                                        (red-diffs mu side)))
            (println (str "RED " n ". shown failing on the copy without that rule")))
          (println (str "NOT RED " n ". the copy without that rule still passes what the build passes")))))))

;; ----------------------------------------------------------------- main

(defn -main [& args]
  (let [[mode seed] args
        seed (or (some-> seed parse-long) 20261215)]
    (case mode
      "copy" (do (write-copies!) (shutdown-agents) (System/exit 0))
      nil)
    (watch-reads!)
    (println (str "builds.edn (" builds-file "):"))
    (println (clojure.core/slurp builds-file))
    (println (str "the machine: proofs/Machine/Core.lean on Table.v3, through " machine/bin "; seed " seed))
    (write-copies!)
    (check-copies)
    (level-0)
    (level-1 seed)
    (level-2 seed)
    (sentence-10)
    ;; sentence 11: brief A's act door, in a process of its own (softland.compare.conform.a)
    (heading "Brief A's act door against the machine: law 54's id, digest and resend")
    (sentence! 11 (first ((requiring-resolve 'softland.compare.conform.a/run-a) seed))
               @(requiring-resolve 'softland.compare.conform.a/text))
    (red-runs seed)
    (heading "The ten sentences")
    (doseq [[n ok] (sort-by first @results)] (println (str (if ok "PASSED " "FAILED ") n)))
    (shutdown-agents)
    (System/exit (if (every? second @results) 0 1))))
