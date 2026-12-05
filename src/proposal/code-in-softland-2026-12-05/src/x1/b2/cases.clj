(ns x1.b2.cases
  "Pass E, the three cases, in pass D's lanes. For each: facts that say the
  thing, in a lane `model` that builds on `base`; a maker that makes the
  part's text from those facts alone and writes it into `work`, naming in
  `:based-on` the facts that it read; the made text held against the
  original as bytes and as forms; one fact changed, the text made again,
  the tree out, the proofs.

  Ids of the model's things are made from their names, as arm N makes ids.
  The facts are taken from the original text on rewrite-clj's nodes; numbers,
  texts and keywords are read from their tokens (no code is run)."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.java.shell :as sh]
            [clojure.string :as str]
            [rewrite-clj.node :as n]
            [rewrite-clj.parser :as p]
            [x1.b2.git :as bg]
            [x1.b2.loop :as lp]
            [x1.core :as core]
            [x1.cut :as cut]
            [x1.git :as git]
            [x1.line :as line]))

(def B lp/B)

(def model-marks [:model/makes :store-key/of :command/of :limit/name])

(defn model-lane! []
  (let [c (lp/ctx)
        base (lp/lanes-of :base)
        m (core/lane! c {:builds-on [(:lane base)] :marked-keys model-marks})]
    (lp/save! {:model (:made m)})
    m))

(defn src-str
  "A text as source writes it: quotes and backslashes escaped, line ends
  kept as they are (pr-str would write them as \\n)."
  [s]
  (str "\"" (-> s (str/replace "\\" "\\\\") (str/replace "\"" "\\\"")) "\""))

(defn id-of [& parts] (cut/name-uuid (str/join "|" (cons "x1|model" parts))))

;; ------------------------------------------------------------------ nodes

(def ^:private gap-tags #{:whitespace :newline :comma :comment :uneval})
(defn kids [node] (remove #(gap-tags (n/tag %)) (n/children node)))
(defn form-of [text] (first (kids (p/parse-string-all text))))
(defn token [node] (n/sexpr node)) ; a token's value: a number, text, keyword, symbol

(defn def-doc-value
  "For a (def name doc? value) text: {:doc :value-node}."
  [text]
  (let [[_ _ & more] (kids (form-of text))]
    (if (= 2 (count more))
      {:doc (token (first more)) :value-node (second more)}
      {:doc nil :value-node (first more)})))

(defn same-form?
  "Both texts read as EDN (no code runs) give equal forms."
  [a b]
  (try (= (edn/read-string a) (edn/read-string b)) (catch Throwable e (str "unreadable: " (.getMessage e)))))

;; ------------------------------------------------------------------ reading the model back

(defn read-things
  "Every place of entities, through `lanes`. Gives {:es {e {k v}} :based-on
  {fact-id stamp}}."
  [lanes es]
  (let [got (map #(core/read-entity (lp/ctx) (mapv :lane lanes) %) es)
        places (mapcat :places got)]
    {:es (core/entities places)
     :based-on (into {} (for [[_ pl] places :when (= :value (:holds pl))] [(:fact pl) (:stamp pl)]))}))

(defn pointing-at
  "Entities whose key k holds v (a marked key), through lanes."
  [lanes k v]
  (->> (:places (core/read-points-at (lp/ctx) (mapv :lane lanes) k v))
       (map (fn [x] (let [[[e _] _] (if (map-entry? x) [(key x) (val x)] x)] e)))
       distinct vec))

(defn write-part!
  "Writes a made text into work at the part's :part/text, replacing work's
  own fact there if it has one, naming in :based-on what the maker read."
  [part-id text based-on]
  (let [work (lp/lanes-of :work)
        held (lp/place [work] part-id :part/text)
        based (into {} (take 1024 based-on))]
    (lp/send-act! work [(cond-> {:e part-id :k :part/text :v text}
                          (= :value (:holds held)) (assoc :replaces (:fact held)))]
                  based)))

(defn tree-and-proofs! [label]
  (let [t (lp/tree! [(lp/lanes-of :work) (lp/lanes-of :base)] (str B "/trees/" label))
        pr (lp/proofs! (:dir t) (str B "/logs/" label) "pure")]
    {:tree (select-keys t [:same :differ :missing :extra]) :proofs pr}))

;; ------------------------------------------------------------------ case 1: the limits

(def decl lp/decl)
(def limit-names ["max-facts" "max-based-on" "max-value-bytes" "max-id-text" "max-builds-on" "max-marked-keys"])

(defn limit-facts []
  (vec (for [nm limit-names]
         (let [p (lp/part-named decl nm)
               {:keys [doc value-node]} (def-doc-value (:text p))
               e (id-of "limit" nm)]
           (cond-> [{:e e :k :limit/name :v nm}
                    {:e e :k :limit/value :v (token value-node)}
                    {:e e :k :model/makes :v (:id p)}]
             doc (conj {:e e :k :limit/doc :v doc}))))))

(defn make-limit [{:limit/keys [name value doc]}]
  (str "(def " name "\n" (when doc (str "  " (src-str doc) "\n")) "  " value ")"))

(defn make-limits!
  "Reads each limit thing through model, makes the text, writes it into work."
  []
  (let [model (lp/lanes-of :model)]
    (vec (for [nm limit-names]
           (let [e (id-of "limit" nm)
                 {:keys [es based-on]} (read-things [model] [e])
                 m (es e)
                 text (make-limit m)
                 orig (:text (lp/part-named decl nm))
                 sent (write-part! (:model/makes m) text based-on)]
             {:name nm :bytes-equal (= text orig) :forms-equal (same-form? text orig)
              :based-on (count based-on) :verdict (:verdict sent) :reason (:reason sent)})))))

(defn case-1! []
  (let [model (lp/lanes-of :model)
        sent (lp/send-act! model (vec (apply concat (limit-facts))))
        made (make-limits!)
        tp0 (tree-and-proofs! "e1-made")
        ;; one fact changed: max-facts 256 -> 300, replacing the model's fact
        e (id-of "limit" "max-facts")
        held (lp/place [model] e :limit/value)
        ch (lp/send-act! model [{:e e :k :limit/value :v 300 :replaces (:fact held)}])
        made2 (make-limits!)
        tp1 (tree-and-proofs! "e1-changed")
        ;; set back
        back (lp/send-act! model [{:e e :k :limit/value :v 256 :replaces (:fact (lp/place [model] e :limit/value))}])
        made3 (make-limits!)
        t3 (lp/tree! [(lp/lanes-of :work) (lp/lanes-of :base)] (str B "/trees/e1-back"))]
    (lp/record! {:step :e1-limits :model-facts (:facts sent) :model-verdict (:verdict sent) :model-reason (:reason sent)
                 :made made :tree-and-proofs-made tp0
                 :change {:verdict (:verdict ch) :reason (:reason ch) :made (map #(select-keys % [:name :bytes-equal :verdict]) made2)}
                 :tree-and-proofs-changed tp1
                 :set-back {:verdict (:verdict back) :made (map :verdict made3)
                            :tree (select-keys t3 [:same :differ :missing])}})))

;; ------------------------------------------------------------------ case 2: the store's own keys

(def entry-keys [:why :value :sits-on :setting :written-again])

(defn store-key-facts []
  (let [p (lp/part-named decl "store-keys")
        {:keys [doc value-node]} (def-doc-value (:text p))
        table (id-of "table" "store-keys")
        pairs (partition 2 (kids value-node))]
    (into [[{:e table :k :model/makes :v (:id p)}
            {:e table :k :model/name :v "store-keys"}
            {:e table :k :model/doc :v doc}]]
          (map-indexed
           (fn [i [k-node v-node]]
             (let [kw (token k-node)
                   e (id-of "store-key" (subs (str kw) 1))
                   entries (into {} (map (fn [[a b]] [(token a) (token b)]) (partition 2 (kids v-node))))]
               (assert (= (set entry-keys) (set (keys entries))) (str "entries of " kw))
               (into [{:e e :k :store-key/of :v table}
                      {:e e :k :store-key/name :v kw}
                      {:e e :k :store-key/order :v (cut/order-of i)}]
                     (for [k entry-keys]
                       {:e e :k (keyword "store-key" (name k)) :v (get entries k)})))))
          pairs)))

(defn make-store-keys [table-m key-ms]
  (let [pad (fn [k] (let [s (str k)] (str s (apply str (repeat (- 15 (count s)) " ")))))
        entry (fn [m first?]
                (str (if first? "  {" "   ")
                     (:store-key/name m) "\n"
                     "   {"
                     (str/join "\n    "
                               (for [k entry-keys]
                                 (str (pad k) (pr-str (get m (keyword "store-key" (name k)))))))
                     "}"))]
    (str "(def store-keys\n  " (src-str (:model/doc table-m)) "\n"
         (str/join "\n" (map-indexed (fn [i m] (entry m (zero? i))) key-ms))
         "})")))

(defn make-store-keys! []
  (let [model (lp/lanes-of :model)
        table (id-of "table" "store-keys")
        key-es (pointing-at [model] :store-key/of table)
        {:keys [es based-on]} (read-things [model] (cons table key-es))
        key-ms (sort-by :store-key/order (map es key-es))
        text (make-store-keys (es table) key-ms)
        orig (:text (lp/part-named decl "store-keys"))
        sent (write-part! (:model/makes (es table)) text based-on)]
    {:keys-found (count key-es) :bytes-equal (= text orig) :forms-equal (same-form? text orig)
     :based-on (count based-on) :verdict (:verdict sent) :reason (:reason sent)
     :first-difference (when (not= text orig)
                         (let [i (count (take-while true? (map = text orig)))]
                           {:at i :made (subs text (max 0 (- i 40)) (min (count text) (+ i 40)))
                            :orig (subs orig (max 0 (- i 40)) (min (count orig) (+ i 40)))}))}))

(defn case-2! []
  (let [model (lp/lanes-of :model)
        sent (lp/send-act! model (vec (apply concat (store-key-facts))))
        made (make-store-keys!)
        tp0 (tree-and-proofs! "e2-made")
        e (id-of "store-key" "softland.store/marked-keys")
        ch (lp/send-act! model [{:e e :k :store-key/written-again :v false
                                 :replaces (:fact (lp/place [model] e :store-key/written-again))}])
        made2 (make-store-keys!)
        tp1 (tree-and-proofs! "e2-changed")
        back (lp/send-act! model [{:e e :k :store-key/written-again :v true
                                   :replaces (:fact (lp/place [model] e :store-key/written-again))}])
        made3 (make-store-keys!)
        t3 (lp/tree! [(lp/lanes-of :work) (lp/lanes-of :base)] (str B "/trees/e2-back"))]
    (lp/record! {:step :e2-store-keys :model-facts (:facts sent) :model-verdict (:verdict sent) :model-reason (:reason sent)
                 :made made :tree-and-proofs-made tp0
                 :change {:verdict (:verdict ch) :reason (:reason ch) :made (select-keys made2 [:bytes-equal :verdict])}
                 :tree-and-proofs-changed tp1
                 :set-back {:verdict (:verdict back) :made (select-keys made3 [:bytes-equal :verdict])
                            :tree (select-keys t3 [:same :differ :missing])}})))

;; ------------------------------------------------------------------ case 3: the command line's commands

(def main-path "src-command/softland/command/main.clj")

(defn command-facts []
  (let [p (lp/part-named main-path "commands")
        {:keys [doc value-node]} (def-doc-value (:text p))
        table (id-of "table" "commands")
        {:keys [parts]} (lp/file-parts main-path)
        part-of-fn (into {} (for [q parts :when (:name q)] [(:name q) (:id q)]))]
    (into [[{:e table :k :model/makes :v (:id p)}
            {:e table :k :model/name :v "commands"}
            {:e table :k :model/doc :v doc}]]
          (map-indexed
           (fn [i entry]
             (let [[typed-node m-node] (kids entry)
                   typed (token typed-node)
                   e (id-of "command" typed)
                   entries (into {} (map (fn [[a b]] [(token a) b]) (partition 2 (kids m-node))))
                   does (n/string (entries :does))]
               (cond-> [{:e e :k :command/of :v table}
                        {:e e :k :command/typed :v typed}
                        {:e e :k :command/order :v (cut/order-of i)}
                        {:e e :k :command/says :v (token (entries :says))}
                        {:e e :k :command/does :v does}
                        {:e e :k :command/args-code :v (n/string (entries :args))}]
                 (part-of-fn does) (conj {:e e :k :command/does-part :v (part-of-fn does)})
                 (entries :note) (conj {:e e :k :command/note :v (token (entries :note))})
                 (entries :flags) (conj {:e e :k :command/flags-code :v (n/string (entries :flags))})
                 (entries :one-of) (conj {:e e :k :command/one-of-code :v (n/string (entries :one-of))}))))
           (kids value-node)))))

(defn make-commands
  "One layout, the maker's own: the original's line breaks inside an entry
  are no fact, so the made text is equal as forms and not as bytes."
  [table-m cms]
  (let [w (+ 2 (apply max (map (comp count :command/typed) cms)))
        pad (fn [s] (str s (apply str (repeat (- w (count s)) " "))))
        ind (apply str (repeat (+ 4 w 2) " "))
        entry (fn [m]
                (str "[" (pad (pr-str (:command/typed m))) " {"
                     ":args " (:command/args-code m)
                     (when (:command/flags-code m) (str " :flags " (:command/flags-code m)))
                     (when (:command/one-of-code m) (str " :one-of " (:command/one-of-code m)))
                     " :does " (:command/does m)
                     (when (:command/note m) (str "\n" ind ":note " (pr-str (:command/note m))))
                     "\n" ind ":says " (pr-str (:command/says m)) "}]"))]
    (str "(def ^:private commands\n  " (src-str (:model/doc table-m)) "\n  ["
         (str/join "\n   " (map entry cms)) "])")))

(defn make-commands! []
  (let [model (lp/lanes-of :model)
        table (id-of "table" "commands")
        es-ids (pointing-at [model] :command/of table)
        {:keys [es based-on]} (read-things [model] (cons table es-ids))
        cms (sort-by :command/order (map es es-ids))
        text (make-commands (es table) cms)
        orig (:text (lp/part-named main-path "commands"))
        sent (write-part! (:model/makes (es table)) text based-on)]
    {:commands (count cms) :bytes-equal (= text orig)
     :forms-equal (same-form? (str/replace text "^:private " "") (str/replace orig "^:private " ""))
     :made-bytes (count (.getBytes text "UTF-8")) :orig-bytes (count (.getBytes orig "UTF-8"))
     :based-on (count based-on) :verdict (:verdict sent) :reason (:reason sent)}))

(defn run-whoami!
  "Runs `whoami` from the tree brought out of the store, against the runtime."
  [tree-dir]
  (let [home (str B "/cmd-home")
        cred (edn/read-string (slurp (str B "/home/x1-credential.edn")))]
    (.mkdirs (io/file home))
    (spit (str home "/sign-in.edn") (pr-str {:url lp/url :credential (:credential cred)}))
    (let [r (sh/sh "clojure" "-M:command" "-m" "softland.command.main" "whoami"
                   :dir tree-dir :env (into {} (assoc (into {} (System/getenv)) "SOFTLAND_HOME" home)))]
      {:exit (:exit r) :out (:out r)
       :err (str/join "\n" (remove #(str/starts-with? % "Picked up") (str/split-lines (:err r))))})))

(defn case-3! []
  (let [model (lp/lanes-of :model)
        facts (vec (apply concat (command-facts)))
        sent (lp/send-act! model facts)
        made (make-commands!)
        tp0 (tree-and-proofs! "e3-made")
        ;; the change: a new thing, `whoami`, after `who`
        who-e (id-of "command" "who")
        who-order (:value (lp/place [model] who-e :command/order))
        e (id-of "command" "whoami")
        ch (lp/send-act! model [{:e e :k :command/of :v (id-of "table" "commands")}
                                {:e e :k :command/typed :v "whoami"}
                                {:e e :k :command/order :v (+ who-order 512)}
                                {:e e :k :command/says :v "who this program is signed in as; the same as `who`, added in the store"}
                                {:e e :k :command/does :v "who!"}
                                {:e e :k :command/does-part :v (:value (lp/place [model] who-e :command/does-part))}
                                {:e e :k :command/args-code :v "[]"}])
        made2 (make-commands!)
        t (lp/tree! [(lp/lanes-of :work) (lp/lanes-of :base)] (str B "/trees/e3-changed"))
        run (run-whoami! (:dir t))
        run-who (let [r (sh/sh "clojure" "-M:command" "-m" "softland.command.main" "who"
                               :dir (:dir t) :env (assoc (into {} (System/getenv)) "SOFTLAND_HOME" (str B "/cmd-home")))]
                  {:exit (:exit r) :out (:out r)})]
    (spit (str lp/out-dir "/whoami-printed.txt") (str "whoami:\n" (:out run) (:err run) "\nwho:\n" (:out run-who)))
    (lp/record! {:step :e3-commands :model-facts (:facts sent) :model-verdict (:verdict sent) :model-reason (:reason sent)
                 :made made :tree-and-proofs-made tp0
                 :change {:verdict (:verdict ch) :reason (:reason ch) :made made2}
                 :tree-changed (select-keys t [:same :differ :missing])
                 :whoami run :who run-who})))

(defn -main [& [cmd]]
  (try
    (case cmd
      "model" (lp/record! {:step :model-lane :lane (:lane (model-lane!))})
      "1" (case-1!)
      "2" (case-2!)
      "3" (case-3!))
    (catch Throwable t (.printStackTrace t) (flush) (System/exit 1))
    (finally (shutdown-agents) (System/exit 0))))
