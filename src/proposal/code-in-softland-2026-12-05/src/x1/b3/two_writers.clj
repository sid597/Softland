(ns x1.b3.two-writers
  "Builder 3: two writers on one file, six cases, beside git.

  Settings: S-fresh (one lane `shared` over `base`, holding nothing at the
  places), S-held (the same, after a third write put a fact at each place),
  L (a lane each, `l1` and `l2`, over `base`), and git (two branches and a
  merge, in a scratch repository).

  Each writer reads what it will change, then writes. Both read before
  either writes. An act carries `:based-on` {fact-id stamp} of what its
  writer read, and names in `:replaces` the fact it read when that fact is
  of the act's own lane, except R2 in case 6."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.command.client :as client]
            [x1.core :as core]
            [x1.cut :as cut]
            [x1.git :as git]
            [x1.line :as line])
  (:import [java.util UUID]))

(def the-file "src-store/softland/store/door/text.clj")
(def scratch "/tmp/claude-0/s/224808294213/scratchpad/b3")
(def url "http://localhost:8900")

;; ------------------------------------------------------------------ edits

(defn- edit
  "Replaces `from` by `to` in `s` once; throws when `from` is not there
  exactly once, so that an edit never silently does nothing."
  [s from to]
  (let [i (str/index-of s from)]
    (when (or (nil? i) (not= i (str/last-index-of s from)))
      (throw (ex-info "the edit's text is not there exactly once" {:from from})))
    (str (subs s 0 i) to (subs s (+ i (count from))))))

;; A writer's change: {:part name :from text :to text} for a part's text,
;; {:part name :name new-name} for a part's name, {:new {:kind :name :text}}
;; for a part after the last.
(def cases
  {1 {:says "two different functions, far apart: hex (R1), utf8-count (R2)"
      :r1 [{:part "hex" :from "\"Two lower-case digits for each byte." :to "\"Two lower-case hex digits for each byte (R1)."}]
      :r2 [{:part "utf8-count" :from "\"How many bytes the UTF-8 of a string has," :to "\"How many bytes the UTF-8 of a string has (R2),"}]}
   2 {:says "the same function, two ways: double-text"
      :r1 [{:part "double-text" :from "(defn- double-text\n  [x]" :to "(defn- double-text\n  \"R1: the text of a double.\"\n  [x]"}]
      :r2 [{:part "double-text" :from "(defn- double-text\n  [x]" :to "(defn- double-text\n  \"R2: a double, as text.\"\n  [x]"}]}
   3 {:says "both add a function after the last part"
      :r1 [{:new {:kind :defn :name "r1-added" :text "\n(defn r1-added [] 1)\n"}}]
      :r2 [{:new {:kind :defn :name "r2-added" :text "\n(defn r2-added [] 2)\n"}}]}
   4 {:says "two neighbouring functions, one gap between: written-whole? (R1), none (R2)"
      :r1 [{:part "written-whole?" :from "(instance? Double x))))" :to "(double? x))))"}]
      :r2 [{:part "none" :from "(defn- none\n" :to "(defn- none ;; R2\n"}]}
   5 {:says "R1 renames double-text to double-as-text (def, its caller scalar-text, the part's name); R2 adds a call of double-text in none"
      :r1 [{:part "double-text" :from "(defn- double-text\n" :to "(defn- double-as-text\n"}
           {:part "double-text" :name "double-as-text"}
           {:part "scalar-text" :from "(double-text x)" :to "(double-as-text x)"}]
      :r2 [{:part "none" :from "  [_]\n  nil)" :to "  [_]\n  (when false (double-text 0.0)))"}]}
   6 {:says "as case 2, but R2 names nothing that it replaces"
      :careless-r2 true
      :r1 [{:part "double-text" :from "(defn- double-text\n  [x]" :to "(defn- double-text\n  \"R1: the text of a double.\"\n  [x]"}]
      :r2 [{:part "double-text" :from "(defn- double-text\n  [x]" :to "(defn- double-text\n  \"R2: a double, as text.\"\n  [x]"}]}})

(defn apply-to-text
  "A writer's changes on a whole file's text (for git): text edits in the
  file; a new part appended at the end; a name change is in the text."
  [text changes]
  (reduce (fn [t {:keys [from to new]}]
            (cond new (str t (:text new))
                  from (edit t from to)
                  :else t))
          text changes))

;; ------------------------------------------------------------------ git

(defn sh! [dir & args]
  (let [p (-> (ProcessBuilder. ^java.util.List (vec args))
              (.directory (io/file dir))
              (.redirectErrorStream true)
              (.start))
        out (slurp (.getInputStream p))]
    {:exit (.waitFor p) :out out}))

(defn git-case
  "A scratch repository with the file at the subject; R1's edit on branch
  r1, R2's on r2, both from that commit; then on r1, `git merge r2`."
  [n]
  (let [dir (io/file scratch "git" (str "case-" n))
        _ (when (.exists dir) (sh! scratch "rm" "-rf" (str dir)))
        _ (.mkdirs dir)
        d (str dir)
        base-text (git/sh "show" (str git/subject ":" the-file))
        f (io/file dir the-file)
        g (fn [& a] (apply sh! d "git" "-c" "user.name=x1" "-c" "user.email=x1@example.com" a))
        {:keys [r1 r2]} (cases n)]
    (g "init" "-q" "-b" "main")
    (io/make-parents f) (spit f base-text)
    (g "add" ".") (g "commit" "-q" "-m" "the file at the subject")
    (g "checkout" "-q" "-b" "r1") (spit f (apply-to-text base-text r1)) (g "commit" "-q" "-am" "R1")
    (g "checkout" "-q" "main") (g "checkout" "-q" "-b" "r2") (spit f (apply-to-text base-text r2)) (g "commit" "-q" "-am" "R2")
    (g "checkout" "-q" "r1")
    (let [m (g "merge" "--no-edit" "r2")
          merged (slurp f)]
      {:case n :merge-exit (:exit m) :merge-said (str/trim (:out m))
       :merged-text merged
       :conflict? (not= 0 (:exit m))})))

;; ------------------------------------------------------------------ the line

(defonce state (atom {}))

(defn ctx [] (:ctx @state))

(defn lane-retry!
  "`core/lane!`, waiting and calling again when the runtime says ten lanes
  in sixty seconds have been made. The wait counts as nothing."
  [c opts]
  (loop [n 0]
    (let [r (try (core/lane! c opts) (catch clojure.lang.ExceptionInfo e e))]
      (if (instance? Exception r)
        (if (< n 20)
          (do (println "lane! said:" (pr-str (ex-data r)) "- waiting 10 s") (flush)
              (Thread/sleep 10000) (recur (inc n)))
          (throw r))
        r))))

(defn send-act!
  "One act as the run of `c`, into `lane` (a lane map with that run's
  permission), with `:based-on`. Gives what the runtime said, whole."
  [c lane facts based-on]
  (let [run (:run c)
        act (cond-> {:version 1 :who (:who run) :lane (:lane lane)
                     :permission (:permission lane) :facts facts}
              (seq based-on) (assoc :based-on based-on))
        act-id (UUID/randomUUID)
        got (line/say! (:conn run) {:word :send :act act :act-id act-id :wait-ms 30000})]
    {:act-id act-id :facts facts :based-on based-on :said got
     :verdict (get-in got [:answer :answer]) :reason (get-in got [:answer :reason])
     :stamp (get-in got [:answer :stamp])}))

(defn short-place [p]
  (when p (select-keys p [:holds :lane :fact :stamp])))

;; ------------------------------------------------------------------ a writer

(defn writer-reads
  "What a writer reads before it writes: for each change, the part (by its
  name, through the writer's lanes) and the place it will write. Gives the
  plan: [{:change :pid :k :read place :new-text}] and the file's parts as
  read."
  [c lanes changes]
  (let [fid (core/file-id c lanes the-file)
        ps (core/file-parts c lanes fid)
        by-name (fn [nm] (let [hits (filter #(= nm (:name %)) ps)]
                           (when (not= 1 (count hits)) (throw (ex-info "a part's name is not one part" {:name nm :hits (count hits)})))
                           (first hits)))]
    {:fid fid
     :parts-read (count ps)
     :plan (mapv (fn [{:keys [part from to name new] :as ch}]
                   (cond
                     new (let [lastp (last ps)
                               order-place (get (:places lastp) [(:id lastp) :part/order])]
                           {:change ch :new true :last-order (:order lastp)
                            :read order-place})
                     name (let [p (by-name part)]
                            {:change ch :pid (:id p) :k :part/name :v name
                             :read (:place (core/read-place c lanes (:id p) :part/name))})
                     :else (let [p (by-name part)]
                             {:change ch :pid (:id p) :k :part/text :v (edit (:text p) from to)
                              :read (:place (core/read-place c lanes (:id p) :part/text))})))
                 changes)}))

(defn writer-facts
  "The facts and `:based-on` from a writer's reads. `:replaces` names the
  read fact when it is of the writer's own lane, unless `careless?`."
  [own-lane {:keys [fid plan]} careless?]
  (let [facts (vec (mapcat (fn [{:keys [new change pid k v read last-order]}]
                             (if new
                               (let [pid (UUID/randomUUID)]
                                 (cut/part-facts fid pid (+ last-order 1024) (:new change)))
                               [(cond-> {:e pid :k k :v v}
                                  (and (not careless?) (= own-lane (:lane read)) (:fact read))
                                  (assoc :replaces (:fact read)))]))
                           plan))
        based-on (into {} (keep (fn [{:keys [read]}] (when (:fact read) [(:fact read) (:stamp read)]))) plan)]
    {:facts facts :based-on based-on}))

;; ------------------------------------------------------------------ reading the result

(defn parts-summary
  "The file's parts through `lanes`, for the record: order, kind, name, the
  lane whose text won, and the text's first line."
  [c lanes]
  (let [fid (core/file-id c lanes the-file)
        ps (core/file-parts c lanes fid)]
    {:count (count ps)
     :orders-tied (->> ps (map :order) frequencies (filter #(< 1 (val %))) (map key) vec)
     :parts (mapv (fn [p]
                    (let [tp (get (:places p) [(:id p) :part/text])]
                      [(:order p) (:kind p) (:name p) (:lane tp) (:stamp tp)
                       (first (str/split-lines (or (:text p) "<no text>")))]))
                  ps)}))

(defn reads-as-clojure? [text]
  (let [c (cut/parts the-file text)]
    {:cutter (:cutter c) :fell-back? (:fell-back? c) :parts (count (:parts c))
     :nil-part? (boolean (some nil? (:parts c)))}))

(defn bring-out!
  "The whole tree through `lanes`, from reads alone, into
  scratch/trees/<tag>. Gives the file's text and what project! said."
  [c lanes tag]
  (let [dir (str scratch "/trees/" tag)]
    (sh! scratch "rm" "-rf" dir)
    (let [p (core/project! c lanes dir)
          text (slurp (io/file dir the-file))]
      {:dir dir :made (count (:made p)) :not-made (:not-made p) :reads (:reads p)
       :file-text text
       :file-sha256 (line/sha256-hex text)})))

;; ------------------------------------------------------------------ raised

(def cl-file (str scratch "/cl-sign-in.edn"))

(defn raised
  "The command line's own `raised` (`softland.command.main/raised!`), run
  in this JVM as the reader run, with `--lanes`. It reads the kept
  credential from a file of its own; `::leave-file` keeps it from writing
  that file or replacing the secret."
  [e k lanes]
  (let [f (requiring-resolve 'softland.command.main/raised!)]
    (f {:as cl-file :run (:session (:run (ctx))) :lanes (vec lanes)
        :softland.command.main/leave-file true}
       [e k])))

;; ------------------------------------------------------------------ setup

(defn setup!
  []
  (let [c (core/open! {:url url :home (str scratch "/home-x1")})
        _ (spit cl-file (pr-str {:url url :credential (:credential (:line c))}))
        base (lane-retry! c {:marked-keys (cut/marks :b)})
        imp (core/import! c {:scope ["src-store" "test-store" "deps.edn"] :cut :b :lane base})
        r1 (core/another-run! c "R1")
        r2 (core/another-run! c "R2")
        third (core/another-run! c "third")]
    (swap! state assoc :ctx c :base base :r1 r1 :r2 r2 :third third
           :import {:acts (count (:logs imp))
                    :accepted (count (filter #(= :accepted (line/verdict %)) (:logs imp)))
                    :refused (frequencies (keep line/reason (:logs imp)))
                    :files (count (:files imp))})
    (:import @state)))

;; ------------------------------------------------------------------ one case, one setting

(defn run-s
  "Setting S, fresh or held. Gives the record of the case. With
  `r2-first?`, both still read first, and R2's act is sent before R1's."
  ([n held?] (run-s n held? false))
  ([n held? r2-first?]
  (let [{:keys [ctx base r1 r2 third]} @state
        {:keys [careless-r2] :as cs} (cases n)
        shared (lane-retry! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :b)})
        lanes [(:lane shared) (:lane base)]
        lend (fn [c] (core/lend! c base) (core/lend! c shared))
        s1 (lend r1) s2 (lend r2)
        pre (when held?
              ;; a third write puts, at each place that R1 or R2 will
              ;; change, the base's own value, into `shared`
              (let [s3 (lend third)
                    plan (concat (:plan (writer-reads third lanes (:r1 cs))) (:plan (writer-reads third lanes (:r2 cs))))
                    facts (->> plan (remove :new)
                               (map (fn [{:keys [pid k]}]
                                      {:e pid :k k :v (get-in (core/read-place third [(:lane base)] pid k) [:place :value])}))
                               distinct vec)]
                (when (seq facts) (send-act! third s3 facts {}))))
        rd1 (writer-reads r1 lanes (:r1 cs))
        rd2 (writer-reads r2 lanes (:r2 cs))
        w1 (writer-facts (:lane shared) rd1 false)
        w2 (writer-facts (:lane shared) rd2 (boolean careless-r2))
        [a1 a2] (if r2-first?
                  (let [a2 (send-act! r2 s2 (:facts w2) (:based-on w2))
                        a1 (send-act! r1 s1 (:facts w1) (:based-on w1))]
                    [a1 a2])
                  [(send-act! r1 s1 (:facts w1) (:based-on w1))
                   (send-act! r2 s2 (:facts w2) (:based-on w2))])
        out (bring-out! ctx lanes (str "case-" n "-" (if held? "s-held" "s-fresh") (when r2-first? "-r2-first")))]
    {:case n :setting (if held? :s-held :s-fresh) :r2-first? r2-first? :shared (:lane shared)
     :pre (when pre (select-keys pre [:verdict :reason :stamp]))
     :r1-read (mapv (comp short-place :read) (:plan rd1))
     :r2-read (mapv (comp short-place :read) (:plan rd2))
     :r1 (dissoc a1 :said) :r2 (dissoc a2 :said)
     :parts (parts-summary ctx lanes)
     :out (dissoc out :file-text)
     :file-text (:file-text out)
     :reads-as-clojure (reads-as-clojure? (:file-text out))})))

(defn run-l
  "Setting L: a lane each. The result read through l1,l2,base and through
  l2,l1,base; and the command line's `raised` at each changed place."
  [n]
  (let [{:keys [ctx base r1 r2]} @state
        cs (cases n)
        l1 (lane-retry! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :b)})
        l2 (lane-retry! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :b)})
        _ (core/lend! r1 base) _ (core/lend! r2 base)
        s1 (core/lend! r1 l1) s2 (core/lend! r2 l2)
        rd1 (writer-reads r1 [(:lane l1) (:lane base)] (:r1 cs))
        rd2 (writer-reads r2 [(:lane l2) (:lane base)] (:r2 cs))
        w1 (writer-facts (:lane l1) rd1 false)
        w2 (writer-facts (:lane l2) rd2 (boolean (:careless-r2 cs)))
        a1 (send-act! r1 s1 (:facts w1) (:based-on w1))
        a2 (send-act! r2 s2 (:facts w2) (:based-on w2))
        o12 [(:lane l1) (:lane l2) (:lane base)]
        o21 [(:lane l2) (:lane l1) (:lane base)]
        out12 (bring-out! ctx o12 (str "case-" n "-l-12"))
        out21 (bring-out! ctx o21 (str "case-" n "-l-21"))
        places (distinct (concat (keep (fn [f] (when (:v f) (when-not (#{:part/of :part/order :part/kind} (:k f)) [(:e f) (:k f)]))) (:facts w1))
                                 (keep (fn [f] (when (:v f) (when-not (#{:part/of :part/order :part/kind} (:k f)) [(:e f) (:k f)]))) (:facts w2))))
        rz (vec (for [[e k] places
                      lanes [[(:lane base) (:lane l1) (:lane l2)] [(:lane l1) (:lane l2)] [(:lane l2) (:lane l1)]]]
                  {:place [e k] :lanes lanes :said (raised e k lanes)}))]
    {:case n :setting :l :l1 (:lane l1) :l2 (:lane l2) :base (:lane base)
     :r1-read (mapv (comp short-place :read) (:plan rd1))
     :r2-read (mapv (comp short-place :read) (:plan rd2))
     :r1 (dissoc a1 :said) :r2 (dissoc a2 :said)
     :parts-12 (parts-summary ctx o12) :parts-21 (parts-summary ctx o21)
     :out-12 (dissoc out12 :file-text) :out-21 (dissoc out21 :file-text)
     :file-text-12 (:file-text out12) :file-text-21 (:file-text out21)
     :same-file-both-orders? (= (:file-text out12) (:file-text out21))
     :reads-as-clojure-12 (reads-as-clojure? (:file-text out12))
     :reads-as-clojure-21 (reads-as-clojure? (:file-text out21))
     :raised rz}))

(defn replace-base-fact-once!
  "Once: an act in a fresh `shared` that names the base's fact in
  `:replaces`."
  []
  (let [{:keys [ctx base r1]} @state
        shared (lane-retry! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :b)})
        lanes [(:lane shared) (:lane base)]
        _ (core/lend! r1 base)
        s1 (core/lend! r1 shared)
        rd (writer-reads r1 lanes (:r1 (cases 2)))
        {:keys [pid k v read]} (first (:plan rd))
        a (send-act! r1 s1 [{:e pid :k k :v v :replaces (:fact read)}] {(:fact read) (:stamp read)})]
    {:read (short-place read) :act (dissoc a :said) :said (:said a)}))
