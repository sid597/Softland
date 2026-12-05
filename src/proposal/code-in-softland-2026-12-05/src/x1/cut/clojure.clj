(ns x1.cut.clojure
  "Cut B for Clojure and EDN: the parts that tile a file.

  `parts` takes the text of a `.clj`, `.cljc`, `.cljs` or `.edn` file and
  gives a vector of `{:kind :name :text :row}`, one for each top-level form
  and one of kind `:gap` for what lies between two forms. The texts joined
  in order are the input, character for character; when that does not hold,
  or the parser cannot read the file, it gives nil.

  It reads no code and runs none: rewrite-clj's parser builds nodes, and
  nothing is evaluated."
  (:require [clojure.string :as str]
            [rewrite-clj.node :as n]
            [rewrite-clj.parser :as p]
            [softland.store.act :as act]))

(def ^:private gap-tags
  "Node tags that are not forms: blank space, commas, line comments, and a
  discarded form (`#_`)."
  #{:whitespace :newline :comma :comment :uneval})

(defn- gap-node? [node] (contains? gap-tags (n/tag node)))

(defn- form-children
  "The children of a node that are no gap."
  [node]
  (remove gap-node? (n/children node)))

(defn- strip-meta
  "The node under any metadata: `^:private x` is `x`."
  [node]
  (if (= :meta (n/tag node))
    (recur (last (form-children node)))
    node))

(defn- symbol-name
  "The name of a token node's symbol, or nil."
  [node]
  (when (= :token (n/tag node))
    (let [v (try (n/sexpr node) (catch Throwable _ nil))]
      (when (symbol? v) (name v)))))

(defn- head-symbol
  "The first symbol of a list node, or nil."
  [node]
  (when (= :list (n/tag node))
    (when-let [h (first (form-children node))]
      (symbol-name (strip-meta h)))))

(defn- kind-of
  [node]
  (let [tag (n/tag node)]
    (case tag
      :list (if-let [s (head-symbol node)]
              (let [k (keyword s)]
                (if (act/readable-keyword? k) k :form))
              :form)
      (:map :namespaced-map) :map
      :vector :vector
      :set :set
      :token :token
      :reader)))

(defn- defined-name
  "The text of a node that names a thing, metadata passed over."
  [node]
  (when node
    (let [t (strip-meta node)]
      (when (= :token (n/tag t)) (n/string t)))))

(defn- name-of
  [node kind]
  (when (= :list (n/tag node))
    (let [[_ second-node third-node :as cs] (form-children node)
          k (name kind)]
      (cond
        (= kind :ns) (defined-name second-node)
        (= kind :defmethod) (when-let [nm (defined-name second-node)]
                              (if third-node
                                (str nm " " (n/string third-node))
                                nm))
        (= kind :declare) (let [names (keep defined-name (rest cs))]
                            (when (seq names) (str/join " " names)))
        (str/starts-with? k "def") (defined-name second-node)
        :else nil))))

(defn- line-count
  [^String s]
  (loop [i 0 c 0]
    (let [j (.indexOf s "\n" (int i))]
      (if (neg? j) c (recur (inc j) (inc c))))))

(defn- group
  "Top-level nodes into runs: consecutive gap nodes are one run, each form a
  run of its own."
  [nodes]
  (reduce (fn [acc node]
            (let [g? (gap-node? node)
                  last-run (peek acc)]
              (if (and g? last-run (:gap? last-run))
                (conj (pop acc) (update last-run :nodes conj node))
                (conj acc {:gap? g? :nodes [node]}))))
          [] nodes))

(defn parts
  "The parts of a Clojure or EDN text, or nil when it cannot be read or the
  parts would not join back to the text."
  [^String text]
  (try
    (let [root (p/parse-string-all text)
          runs (group (n/children root))
          out (loop [[r & more] runs row 1 acc []]
                (if-not r
                  acc
                  (let [t (apply str (map n/string (:nodes r)))
                        part (if (:gap? r)
                               {:kind :gap :name nil :text t :row row}
                               (let [node (first (:nodes r))
                                     kind (kind-of node)]
                                 {:kind kind :name (name-of node kind) :text t :row row}))]
                    (recur more (+ row (line-count t)) (conj acc part)))))]
      (when (= text (apply str (map :text out)))
        out))
    (catch Throwable _ nil)))
