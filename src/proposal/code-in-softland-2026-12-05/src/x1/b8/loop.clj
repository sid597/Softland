(ns x1.b8.loop
  "Pass D, the loop: \"kept\" in a lane `base`, changes as acts in a lane
  `work` that builds on it, the tree brought out of the store, the store's
  proofs run on it. Each step is a command; what the lanes are is kept in
  scratch (state.edn), so that a later JVM finds them and lends them to its
  own run again (a run is one sitting).

  Ids are arm N's: made from path, kind and name (`x1.cut/part-ids-n`)."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.java.shell :as sh]
            [clojure.pprint :as pp]
            [clojure.string :as str]
            [softland.command.client :as client]
            [x1.core :as core]
            [x1.cut :as cut]
            [x1.git :as git]
            [x1.b2.git :as bg]
            [x1.line :as line])
  (:import [java.util UUID]))

(def B "/tmp/claude-0/s/224808294213/scratchpad/b8")
(def url (or (System/getenv "X1_URL") "http://localhost:8800"))
(def state-file (or (System/getenv "X1_STATE") (str B "/state.edn")))
(def out-dir "src/proposal/code-in-softland-2026-12-05/runs/pass-d")
(def proofs-sh "src/proposal/code-in-softland-2026-12-05/src/x1/b2/proofs.sh")

;; ------------------------------------------------------------------ state

(defn state [] (if (.isFile (io/file state-file)) (edn/read-string (slurp state-file)) {}))
(defn save! [m] (spit state-file (pr-str (merge (state) m))))

(defn record!
  "Appends one result to runs/pass-d/log.edn (one EDN map per line)."
  [m]
  (.mkdirs (io/file out-dir))
  (let [m (assoc m :at (str (java.time.Instant/now))
                 :loadavg (first (java.nio.file.Files/readAllLines (java.nio.file.Paths/get "/proc/loadavg" (make-array String 0)))))]
    (spit (str out-dir "/log.edn") (str (pr-str m) "\n") :append true)
    (pp/pprint m)
    m))

(def ^:dynamic *ctx* nil)

(defn ctx []
  (or *ctx* (alter-var-root #'*ctx* (fn [_] (core/open! {:url url :home (str B "/home")})))))

(defn lane-for
  "{:lane :permission} for a lane kept in state, lent to this JVM's run."
  [k]
  (let [made (get (state) k)
        c (ctx)]
    (when-not made (throw (ex-info "no such lane in state" {:k k})))
    {:lane (:made made) :permission (line/lend! (:line c) (:run c) made)}))

(def lanes-of (memoize lane-for)) ; one lend per lane per JVM (not a cache of facts)

(defn ms-since [t0] (- (System/currentTimeMillis) t0))

;; ------------------------------------------------------------------ ids

(defn file-parts
  "The parts of a path at the subject, with arm N's ids and order numbers."
  [path]
  (let [text (bg/file-text git/subject path)
        ps (:parts (cut/parts path text))
        ids (cut/part-ids-n path ps)]
    {:fid (cut/file-id-n path) :text text
     :parts (mapv (fn [i p id] (assoc p :id id :order (cut/order-of i) :index i)) (range) ps ids)}))

(defn part-named [path nm]
  (let [{:keys [fid parts]} (file-parts path)
        p (first (filter #(= nm (:name %)) parts))]
    (when-not p (throw (ex-info "no part" {:path path :name nm})))
    (assoc p :fid fid :next (get parts (inc (:index p))))))

;; ------------------------------------------------------------------ acts

(defn send-act!
  "One act as the run, with :based-on when given. Gives the log line."
  [lane facts & [based-on]]
  (let [run (:run (ctx))
        act (cond-> {:version 1 :who (:who run) :lane (:lane lane) :permission (:permission lane) :facts facts}
              (seq based-on) (assoc :based-on based-on))
        act-id (UUID/randomUUID)
        got (line/say! (:conn run) {:word :send :act act :act-id act-id :wait-ms 30000})]
    {:act-id act-id :facts (count facts) :answer got
     :verdict (get-in got [:answer :answer]) :reason (get-in got [:answer :reason])}))

(defn place [lanes e k]
  (:place (core/read-place (ctx) (mapv :lane lanes) e k)))

;; ------------------------------------------------------------------ trees and proofs

(defn tree! [lanes dir]
  (sh/sh "rm" "-rf" dir)
  (let [t0 (System/currentTimeMillis)
        p (core/project! (ctx) (mapv :lane lanes) dir)
        t1 (System/currentTimeMillis)
        c (core/compare! dir git/subject :kept)]
    {:dir dir :made (count (:made p)) :not-made (:not-made p) :reads (:reads p) :places (:places p)
     :ms {:project (- t1 t0) :read (get-in p [:ms :read]) :write (get-in p [:ms :write]) :compare (ms-since t1)}
     :same (count (:same c)) :differ (:differ c) :missing (:missing c) :extra (:extra c)}))

(defn proofs! [dir log-dir which]
  (let [{:keys [out err]} (sh/sh "bash" proofs-sh dir log-dir which)]
    (vec (for [l (str/split-lines out) :when (seq l)]
           (let [[p pass fail code secs] (str/split l #"\t")
                 failed (when (not= "0" fail)
                          (->> (str/split-lines (slurp (str log-dir "/" p ".log")))
                               (filter #(str/starts-with? % "FAILED")) (take 10) vec))]
             (cond-> {:proof p :passed (parse-long pass) :failed (parse-long fail) :exit (parse-long code)
                      :s (parse-double secs)}
               failed (assoc :failed-sentences failed)))))))

;; ------------------------------------------------------------------ steps

(defn setup! []
  (let [c (ctx)
        t0 (System/currentTimeMillis)
        base (core/lane! c {:marked-keys (cut/marks :b)})
        imp (core/import! c {:scope :kept :cut :b :arm :n :lane base
                             :log-file (str B "/base-import-log.edn")})
        work (core/lane! c {:builds-on [(:lane base)] :marked-keys (cut/marks :b)})]
    (save! {:base (:made base) :work (:made work)})
    (record! {:step :setup :base (:lane base) :work (:lane work)
              :files (count (:files imp)) :acts-sent (:acts-sent imp)
              :verdicts (frequencies (map line/verdict (:logs imp)))
              :reasons (frequencies (keep line/reason (:logs imp)))
              :checked-not-sent (:checked-not-sent imp)
              :facts (reduce + (map :facts (:logs imp)))
              :ms (assoc (:ms imp) :all (ms-since t0))})))

(defn tree-0! []
  (let [lanes [(lanes-of :work) (lanes-of :base)]
        t (tree! lanes (str B "/trees/t0"))]
    (record! {:step :tree-0 :tree t})))

(defn proofs-0! [which]
  (record! {:step :proofs-0 :which which
            :from-store (proofs! (str B "/trees/t0") (str B "/logs/t0") which)}))

(defn control! [which]
  (record! {:step :control :which which
            :control (proofs! (str B "/control") (str B "/logs/control-" which) which)}))

;; the three changes

(def decl "src-store/softland/store/door/declaration.clj")
(def stamp "src-store/softland/store/gate/stamp.clj")

(defn change-text! [label path nm f]
  (let [work (lanes-of :work) base (lanes-of :base)
        p (part-named path nm)
        new-text (f (:text p))
        _ (assert (not= new-text (:text p)) "the change changes nothing")
        t0 (System/currentTimeMillis)
        held (place [work] (:id p) :part/text)
        sent (send-act! work [(cond-> {:e (:id p) :k :part/text :v new-text}
                                (and held (= :value (:holds held))) (assoc :replaces (:fact held)))])
        t-act (ms-since t0)
        t (tree! [work base] (str B "/trees/" (name label)))
        pr (proofs! (:dir t) (str B "/logs/" (name label)) "pure")]
    (record! {:step label :path path :name nm :part (:id p)
              :replaces (when (= :value (:holds held)) (:fact held))
              :verdict (:verdict sent) :reason (:reason sent)
              :ms-act t-act :tree (dissoc t :dir) :proofs pr})))

(defn set-back-text! [label path nm]
  (let [work (lanes-of :work) base (lanes-of :base)
        p (part-named path nm)
        held (place [work] (:id p) :part/text)
        sent (send-act! work [(cond-> {:e (:id p) :k :part/text :v (:text p)}
                                (:fact held) (assoc :replaces (:fact held)))])
        t (tree! [work base] (str B "/trees/" (name label)))]
    (record! {:step label :path path :name nm :replaces (:fact held) :verdict (:verdict sent) :reason (:reason sent)
              :tree (select-keys t [:same :differ :missing :extra :ms])})))

(def new-defn
  "\n\n(defn stamp-after-next\n  \"The stamp after the next one. Added in the store, as an act in a lane\n  that builds on the kept tree.\"\n  [last-stamp]\n  (next-stamp (next-stamp last-stamp)))")

(defn new-part-id [] (cut/name-uuid (str "x1|part|" stamp "|defn|stamp-after-next|0")))

(defn add-fn! []
  (let [work (lanes-of :work) base (lanes-of :base)
        p (part-named stamp "next-stamp")
        nxt (:next p)
        order (quot (+ (:order p) (:order nxt)) 2)
        pid (new-part-id)
        n-held (place [work base] (:fid p) :file/parts)
        t0 (System/currentTimeMillis)
        sent (send-act! work [{:e pid :k :part/of :v (:fid p)}
                              {:e pid :k :part/order :v order}
                              {:e pid :k :part/kind :v :defn}
                              {:e pid :k :part/name :v "stamp-after-next"}
                              {:e pid :k :part/text :v new-defn}
                              {:e (:fid p) :k :file/parts :v (inc (:value n-held))}])
        t-act (ms-since t0)
        t (tree! [work base] (str B "/trees/c3"))
        pr (proofs! (:dir t) (str B "/logs/c3") "pure")]
    (record! {:step :c3-add-fn :part pid :order order :between [(:order p) (:order nxt)]
              :verdict (:verdict sent) :reason (:reason sent) :ms-act t-act
              :tree (dissoc t :dir) :proofs pr})))

(defn remove-fn! []
  (let [work (lanes-of :work) base (lanes-of :base)
        p (part-named stamp "next-stamp")
        pid (new-part-id)
        held (fn [e k] (place [work] e k))
        facts (vec (concat
                    (for [k [:part/of :part/order :part/kind :part/name :part/text]]
                      {:e pid :k k :replaces (:fact (held pid k))})
                    ;; :file/parts back to the base's count, replacing work's fact
                    [{:e (:fid p) :k :file/parts :v (:value (place [base] (:fid p) :file/parts))
                      :replaces (:fact (held (:fid p) :file/parts))}]))
        sent (send-act! work facts)
        t (tree! [work base] (str B "/trees/c3-back"))]
    (record! {:step :c3-set-back :how "a retract of each fact of the new part in work, replacing it; :file/parts written again with the base's count"
              :verdict (:verdict sent) :reason (:reason sent)
              :tree (select-keys t [:same :differ :missing :extra :ms])})))

;; undo, on one part (max-facts)

(defn undo! []
  (let [work (lanes-of :work) base (lanes-of :base)
        p (part-named decl "max-facts")
        changed (str/replace (:text p) "256" "300")
        read-both (fn [] (let [pl (place [work base] (:id p) :part/text)]
                           (select-keys pl [:holds :value :lane :fact :stamp])))
        say (fn [what] (let [r (read-both)]
                         {:what what :through-work-and-base (update r :value #(some-> % (subs 0 (min 60 (count %)))))
                          :equals-base-text (= (:value r) (:text p))}))
        ;; 0. a change in work
        h0 (place [work] (:id p) :part/text)
        s0 (send-act! work [(cond-> {:e (:id p) :k :part/text :v changed} (:fact h0) (assoc :replaces (:fact h0)))])
        r0 (say "after the change (300) in work")
        ;; 1. the base's text written again in work
        s1 (send-act! work [{:e (:id p) :k :part/text :v (:text p) :replaces (:fact (place [work] (:id p) :part/text))}])
        r1 (say "1. the base's text written again in work")
        ;; 2. a retract in work (after the change once more)
        s2a (send-act! work [{:e (:id p) :k :part/text :v changed :replaces (:fact (place [work] (:id p) :part/text))}])
        s2 (send-act! work [{:e (:id p) :k :part/text :replaces (:fact (place [work] (:id p) :part/text))}])
        r2 (say "2. a retract in work")
        t2 (tree! [work base] (str B "/trees/undo-retract"))
        ;; 3. a read through base alone
        r3 (let [pl (place [base] (:id p) :part/text)]
             {:what "3. a read through base alone" :holds (:holds pl) :lane (:lane pl)
              :equals-base-text (= (:value pl) (:text p))})
        t3 (tree! [base] (str B "/trees/undo-base-alone"))
        ;; leave work as the base: write the base text over the retract
        s4 (send-act! work [{:e (:id p) :k :part/text :v (:text p) :replaces (:fact (place [work] (:id p) :part/text))}])]
    (record! {:step :undo :part (:id p)
              :verdicts (mapv :verdict [s0 s1 s2a s2 s4]) :reasons (mapv :reason [s0 s1 s2a s2 s4])
              :reads [r0 r1 r2 r3]
              :tree-after-retract (select-keys t2 [:made :same :differ :missing :not-made])
              :tree-through-base-alone (select-keys t3 [:made :same :differ :missing :not-made])})))

;; a read kept live

(defn watch! []
  (let [work (lanes-of :work) base (lanes-of :base)
        run (:run (ctx))
        p (part-named decl "max-facts")
        got (atom [])
        t0 (System/currentTimeMillis)
        note (fn [which] (fn [m] (swap! got conj {:watch which :ms (ms-since t0)
                                                   :message (pr-str (if (:changed m)
                                                                      {:changed (count (:changed m))
                                                                       :holds (map (comp (juxt :holds :lane) val) (:changed m))}
                                                                      (if (:anew m) {:anew (count (get-in m [:anew :places] (:anew m)))} m)))})))
        q (fn [asks lanes] {:asks asks :asker (:who run) :lanes (mapv :lane lanes)})
        w1 (client/watch (:conn run) (q [:place (:id p) :part/text] [work base]) (note :place))
        w2 (client/watch (:conn run) (q [:range [#uuid "00000000-0000-0000-0000-000000000000"] [#uuid "ffffffff-ffff-ffff-ffff-ffffffffffff"]] [work]) (note :range-of-work))
        _ (Thread/sleep 3000)
        t-write (ms-since t0)
        h (place [work] (:id p) :part/text)
        s1 (send-act! work [{:e (:id p) :k :part/text :v (str/replace (:text p) "256" "300") :replaces (:fact h)}])
        _ (Thread/sleep 5000)
        s2 (send-act! work [{:e (:id p) :k :part/text :v (:text p) :replaces (:fact (place [work] (:id p) :part/text))}])
        _ (Thread/sleep 5000)]
    (record! {:step :watch :opened {:place w1 :range-of-work w2} :wrote-at-ms t-write
              :verdicts [(:verdict s1) (:verdict s2)]
              :arrived @got})))

;; the time of a turn

(defn one-file!
  "One file made from reads of its parts alone: what points at the file under
  :part/of, then each part's entity."
  [lanes path dir]
  (let [t0 (System/currentTimeMillis)
        fid (cut/file-id-n path)
        pts (core/read-points-at (ctx) (mapv :lane lanes) :part/of fid)
        ids (distinct (map (fn [x] (let [[[e _] _] (if (map-entry? x) [(key x) (val x)] x)] e)) (:places pts)))
        es (into {} (for [id ids] [id (core/entities (:places (core/read-entity (ctx) (mapv :lane lanes) id)))]))
        text (->> (vals es) (map #(first (vals %))) (filter #(= fid (:part/of %)))
                  (sort-by :part/order) (map :part/text) (apply str))
        f (io/file dir path)]
    (io/make-parents f) (spit f text :encoding "UTF-8")
    {:ms (ms-since t0) :reads (+ 1 (count ids)) :points-at-keys (keys pts)
     :same (= (bg/file-text git/subject path) text)}))

(defn turns! []
  (let [work (lanes-of :work) base (lanes-of :base)
        p (part-named decl "max-facts")
        rows (vec (for [i (range 3)]
                    (let [v (if (even? i) "300" "256")
                          h (place [work] (:id p) :part/text)
                          t0 (System/currentTimeMillis)
                          s (send-act! work [(cond-> {:e (:id p) :k :part/text :v (str/replace (:text p) "256" v)}
                                               (= :value (:holds h)) (assoc :replaces (:fact h)))])
                          t-act (ms-since t0)
                          t (tree! [work base] (str B "/trees/turn"))
                          one (one-file! [work base] decl (str B "/trees/turn-one"))
                          pr (proofs! (:dir t) (str B "/logs/turn") "act-proof")]
                      {:turn i :value v :verdict (:verdict s) :ms-act t-act
                       :ms-tree-whole (get-in t [:ms :project]) :tree-reads (:reads t)
                       :ms-one-file (:ms one) :one-file-reads (:reads one) :one-file-same-as-git-at-subject (:same one)
                       :act-proof (first pr)})))
        ;; set back to the base text
        h (place [work] (:id p) :part/text)
        s (send-act! work [{:e (:id p) :k :part/text :v (:text p) :replaces (:fact h)}])]
    (record! {:step :turns :rows rows :set-back (:verdict s)})))

(defn -main [& [cmd & args]]
  (try
    (case cmd
      "setup" (setup!)
      "tree-0" (tree-0!)
      "proofs-0" (proofs-0! (or (first args) "all"))
      "control" (control! (or (first args) "door-proof"))
      "c1" (change-text! :c1-value decl "max-facts" #(str/replace % "256" "300"))
      "c1-back" (set-back-text! :c1-set-back decl "max-facts")
      "c2" (change-text! :c2-fn-text stamp "next-stamp" #(str/replace % "(unchecked-inc (long last-stamp))" "(unchecked-inc (unchecked-inc (long last-stamp)))"))
      "c2-back" (set-back-text! :c2-set-back stamp "next-stamp")
      "c3" (add-fn!)
      "c3-back" (remove-fn!)
      "undo" (undo!)
      "watch" (watch!)
      "turns" (turns!))
    (catch Throwable t (.printStackTrace t) (flush) (System/exit 1))
    (finally (shutdown-agents) (System/exit 0))))
