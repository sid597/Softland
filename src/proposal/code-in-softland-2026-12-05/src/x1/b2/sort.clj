(ns x1.b2.sort
  "Pass E, the sort: each top-level form of \"kept source\" in one class,
  decided on rewrite-clj's nodes, never by reading the form into values.

  Classes: :wiring, :value, :computed-value, :table, :computation, :other;
  gaps are prose and are measured apart (comment bytes, blank bytes, bytes of
  discarded forms)."
  (:require [clojure.pprint :as pp]
            [clojure.set]
            [clojure.string :as str]
            [rewrite-clj.node :as n]
            [rewrite-clj.parser :as p]
            [x1.b2.git :as g]
            [x1.cut.clojure :as cut]))

(def out-dir "src/proposal/code-in-softland-2026-12-05/runs/pass-e")

(defn utf8-len [^String s] (alength (.getBytes s "UTF-8")))

(def ^:private gap-tags #{:whitespace :newline :comma :comment :uneval})

(defn- kids [node] (remove #(gap-tags (n/tag %)) (n/children node)))

(defn- strip-meta [node]
  (if (= :meta (n/tag node)) (recur (last (kids node))) node))

(defn- token-value [node]
  (try (n/sexpr node) (catch Throwable _ ::unreadable)))

(defn- string-node? [node]
  (or (= :multi-line (n/tag node))
      (and (= :token (n/tag node)) (string? (token-value node)))))

(defn- plain-leaf?
  "A number, text, keyword, boolean, nil or character."
  [node]
  (or (= :multi-line (n/tag node))
      (and (= :token (n/tag node))
           (let [v (token-value node)]
             (and (not= ::unreadable v)
                  (or (number? v) (string? v) (keyword? v) (boolean? v) (nil? v) (char? v)))))))

(defn- collection-tag? [t] (#{:map :namespaced-map :vector :set} t))

(defn- literal
  "nil when the node is not a written-out value; else a set of flags (empty
  when nothing is to be said)."
  [node]
  (let [node (strip-meta node)
        t (n/tag node)]
    (cond
      (plain-leaf? node) #{}
      (= :regex t) #{:no-store-form}
      (collection-tag? t) (let [fs (map literal (kids node))]
                            (when (every? some? fs) (apply clojure.set/union #{} fs)))
      (= :quote t) (literal (first (kids node)))
      :else nil)))

(def arithmetic-heads
  '#{+ - * / inc dec bit-shift-left bit-shift-right unsigned-bit-shift-right
     bit-and bit-or bit-xor quot rem mod +' -' *'})

(defn- arithmetic? [node]
  (let [node (strip-meta node)]
    (and (= :list (n/tag node))
         (let [[h & args] (kids node)
               hv (when (= :token (n/tag h)) (token-value h))]
           (and (symbol? hv) (contains? arithmetic-heads (symbol (name hv)))
                (seq args)
                (every? (fn [a]
                          (let [a (strip-meta a)]
                            (or (and (= :token (n/tag a))
                                     (let [v (token-value a)] (or (number? v) (symbol? v))))
                                (arithmetic? a))))
                        args))))))

(defn- holds-code?
  "A symbol or a call anywhere inside."
  [node]
  (let [t (n/tag node)]
    (cond
      (= :token t) (symbol? (token-value node))
      (#{:list :fn :syntax-quote :var :deref :reader-macro :eval} t) true
      (n/inner? node) (boolean (some holds-code? (kids node)))
      :else false)))

(defn- def-parts
  "For (def name doc? value): {:doc node-or-nil :value node-or-nil}."
  [form]
  (let [[_ _ & more] (kids form)]
    (case (count more)
      0 {}
      1 {:value (first more)}
      {:doc (when (string-node? (first more)) (first more)) :value (last more)})))

(defn- fn-doc
  "The docstring of a defn-like or ns form: a text right after the name."
  [form]
  (let [[_ _ d & more] (kids form)]
    (when (and d (string-node? d) (seq more)) d)))

(def def-kinds #{:def :defonce})

(defn classify
  "{:class :doc-bytes :flags} of one form part."
  [{:keys [kind name text]}]
  (let [form (first (kids (p/parse-string-all text)))
        list? (= :list (n/tag form))]
    (cond
      (= kind :ns) {:class :wiring
                    :doc-bytes (if-let [d (and list? (fn-doc form))] (utf8-len (n/string d)) 0)
                    :flags #{}}
      (and list? (def-kinds kind))
      (let [{:keys [doc value]} (def-parts form)
            doc-bytes (if doc (utf8-len (n/string doc)) 0)
            v (some-> value strip-meta)
            lit (when v (literal v))]
        (cond
          (nil? v) {:class :computation :doc-bytes doc-bytes :flags #{:no-value}}
          lit {:class :value :doc-bytes doc-bytes :flags lit}
          (arithmetic? v) {:class :computed-value :doc-bytes doc-bytes :flags #{}}
          (and (collection-tag? (n/tag v)) (holds-code? v))
          {:class :table :doc-bytes doc-bytes :flags #{}}
          (and (= :quote (n/tag v)) (collection-tag? (n/tag (strip-meta (first (kids v))))))
          {:class :table :doc-bytes doc-bytes :flags #{:quoted-symbols}}
          :else {:class :computation :doc-bytes doc-bytes :flags #{}}))
      (or (nil? name) (= kind :declare))
      {:class :other :doc-bytes 0 :flags #{}}
      :else {:class :computation
             :doc-bytes (if-let [d (and list? (fn-doc form))] (utf8-len (n/string d)) 0)
             :flags #{}})))

(defn gap-measure [text]
  (reduce (fn [m node]
            (let [b (utf8-len (n/string node))]
              (case (n/tag node)
                :comment (update m :comment-bytes + b)
                :uneval (update m :discarded-bytes + b)
                (update m :blank-bytes + b))))
          {:comment-bytes 0 :blank-bytes 0 :discarded-bytes 0}
          (n/children (p/parse-string-all text))))

(defn rows []
  (let [paths (filter #(and (g/kept-source? %) (re-find g/clojure-ext %)) (g/paths))]
    (vec (for [path paths
               :let [text (g/file-text g/subject path)
                     ps (cut/parts text)]
               part (or ps (throw (ex-info "cutter gave nil" {:path path})))]
           (let [base {:path path :tree (g/tree-of path) :kind (:kind part) :name (:name part)
                       :row (:row part) :bytes (utf8-len (:text part))}]
             (if (= :gap (:kind part))
               (merge base {:class :prose} (gap-measure (:text part)))
               (merge base (classify part))))))))

(defn summarize [rs]
  (let [forms (remove #(= :prose (:class %)) rs)
        gaps (filter #(= :prose (:class %)) rs)
        by-class (fn [xs] (into (sorted-map)
                                (for [[c ys] (group-by :class xs)]
                                  [c {:forms (count ys) :bytes (reduce + (map :bytes ys))
                                      :doc-bytes (reduce + (map :doc-bytes ys))}])))
        one (fn [xs]
              (let [fs (remove #(= :prose (:class %)) xs)
                    gs (filter #(= :prose (:class %)) xs)]
                {:files (count (distinct (map :path xs)))
                 :forms (count fs)
                 :bytes (reduce + (map :bytes xs))
                 :by-class (by-class fs)
                 :prose {:gaps (count gs)
                         :bytes (reduce + (map :bytes gs))
                         :comment-bytes (reduce + (map :comment-bytes gs))
                         :blank-bytes (reduce + (map :blank-bytes gs))
                         :discarded-bytes (reduce + (map :discarded-bytes gs))}
                 :docstring-bytes (reduce + (map :doc-bytes fs))}))]
    {:all (one rs)
     :by-tree (into (sorted-map) (for [[t xs] (group-by :tree rs)] [t (one xs)]))}))

(defn -main [& _]
  (let [rs (rows)
        forms (vec (remove #(= :prose (:class %)) rs))
        summary (summarize rs)]
    (.mkdirs (java.io.File. out-dir))
    (spit (str out-dir "/sort.edn")
          (with-out-str
            (println ";; one row for each form of \"kept source\" at 26937a0e; made by x1.b2.sort")
            (println "[")
            (doseq [r forms]
              (prn (select-keys r [:path :name :kind :class :bytes :doc-bytes :flags :row])))
            (println "]")))
    (spit (str out-dir "/summary.edn") (with-out-str (pp/pprint summary)))
    (spit (str out-dir "/data-forms.edn")
          (with-out-str
            (pp/pprint (vec (for [r forms :when (#{:value :computed-value :table} (:class r))]
                              (select-keys r [:path :name :class :bytes :flags :row]))))))
    (pp/pprint (:all summary))
    (shutdown-agents)))
