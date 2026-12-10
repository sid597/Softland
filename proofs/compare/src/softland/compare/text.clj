(ns softland.compare.text
  "The exchange format between M0 (`proofs/Softland/M0/Text.lean`) and the
  store's gate, read and written here. Line by line, and dumb: no library on
  the Lean side.

  An act is one line:

    x<n> <who> <lane> <permission or -> | <e> <k> <v or -> | ...

  Ids: `system`, `base`, `anyone`, `anyone-signed-in`, `person.N`,
  `agent.N`, `run.N` are the keywords of those names; `nN` is the keyword
  `:nN`; `uN` is a UUID whose last twelve hex digits are N. The act-id
  `xN` is `[lane uuid]`, with a UUID of its own form.

  Keys: `depot`, `permission`, `who-may-read-acts`, `builds-on`,
  `marked-keys`, `limits` are the store keys `:softland.store/...`; any
  other key is an id, a plain key.

  Values: a permission `P(h=<holder>,a=<allows>,c=<covers>,by=<giver>[,under=uN][,lent=uN])`,
  where allows is `see+write+give:see/write/give/owner/everyone+owner` or a
  part of it (`all` is the owner's), and covers is `dg:<lane>` or
  `exact:#k`, the digest of the file's k-th `yes` act; `streaming`,
  `microbatch`; `members`, `everyone`; `L{}` and `L{facts=N}`, a lane's
  limits; `lanes:N`, the builds-on value `[:nN]`; `keys:N`, the marked-keys
  value `#{:nN}`; `vN`, the string \"vN\".

  The rows of a record are lines too, sorted:

    fact <lane> <e> <k> <value | cleared | used>
    owner <lane> uN
    holder <lane> <holder> uN
    answer <lane> xN"
  (:require [clojure.edn :as edn]
            [clojure.string :as str]
            [softland.store.door.digest :as digest]
            [softland.store.record.rows :as rows])
  (:import [java.util UUID]))

;; ------------------------------------------------------------------- ids

(defn uuid-of [n] (UUID/fromString (format "00000000-0000-4000-8000-%012x" (long n))))
(defn act-uuid-of [n] (UUID/fromString (format "00000000-0000-4000-9000-%012x" (long n))))

(defn- uuid-n
  "N of a UUID of the form `uuid-of`, or nil."
  [^UUID u prefix]
  (let [s (str u)]
    (when (str/starts-with? s prefix)
      (Long/parseLong (subs s (count prefix)) 16))))

(def ^:private named {"system" :system "base" :base "anyone" :anyone "anyone-signed-in" :anyone-signed-in})

(defn parse-id [s]
  (or (get named s)
      (when-let [[_ kind n] (re-matches #"(person|agent|run)\.(\d+)" s)] (keyword (str kind "." n)))
      (when-let [[_ n] (re-matches #"n(\d+)" s)] (keyword (str "n" n)))
      (when-let [[_ n] (re-matches #"u(\d+)" s)] (uuid-of (Long/parseLong n)))
      (throw (ex-info (str "not an id: " s) {}))))

(def ^:dynamic *names*
  "For the store's fixture: a map from each id that it holds to its token."
  nil)

(def ^:dynamic *values*
  "For the store's fixture: for each kind of value (`value-kind`), a map from
  the one text of a value to its token."
  nil)

(defn id-text
  "The token of an id, or nil for one that the format has no name for."
  [x]
  (cond
    (and *names* (contains? *names* x)) (get *names* x)
    (uuid? x) (some->> (uuid-n x "00000000-0000-4000-8000-") (str "u"))
    (keyword? x) (let [k (if (namespace x) nil (name x))]
                   (cond
                     (nil? k) nil
                     (contains? #{"system" "base" "anyone" "anyone-signed-in"} k) k
                     (re-matches #"(person|agent|run)\.\d+" k) k
                     (re-matches #"n\d+" k) k
                     :else nil))
    :else nil))

(def store-keys
  {"depot" :softland.store/depot "permission" :softland.store/permission
   "who-may-read-acts" :softland.store/who-may-read-acts "builds-on" :softland.store/builds-on
   "marked-keys" :softland.store/marked-keys "limits" :softland.store/limits})

(def store-key-text (into {} (map (fn [[t k]] [k t])) store-keys))

(defn parse-key [s] (or (get store-keys s) (parse-id s)))
(defn key-text [k] (or (get store-key-text k) (id-text k)))

;; ------------------------------------------------------------- values

(def ^:private give-words ["see" "write" "give" "owner" "everyone"])

(def owner-allows {:see true :write :all :give #{:see :write :give :owner :everyone} :owner true})

(defn parse-allows [s]
  (cond
    (= "all" s) owner-allows
    (= "none" s) {}
    :else (reduce (fn [m w]
                    (cond
                      (= "see" w) (assoc m :see true)
                      (= "write" w) (assoc m :write :all)
                      (= "owner" w) (assoc m :owner true)
                      (str/starts-with? w "give:") (assoc m :give (into #{} (map keyword) (str/split (subs w 5) #"/")))
                      :else (throw (ex-info (str "not allows: " s) {}))))
                  {} (str/split s #"\+"))))

(defn allows-text [a]
  (let [parts (cond-> []
                (:see a) (conj "see")
                (:write a) (conj "write")
                (seq (:give a)) (conj (str "give:" (str/join "/" (filter #(contains? (:give a) (keyword %)) give-words))))
                (:owner a) (conj "owner"))]
    (if (empty? parts) "none" (str/join "+" parts))))

(defn fake-hex
  "A digest that no act has: for `exact:hN`."
  [n]
  (format "%064x" (biginteger n)))

(defn parse-covers [yeses s]
  (cond
    (str/starts-with? s "dg:") [:default-group (parse-id (subs s 3))]
    (str/starts-with? s "exact:#") [:exact-act (or (get yeses (Long/parseLong (subs s 7)))
                                                    (throw (ex-info (str "no yes " s) {})))]
    (str/starts-with? s "exact:h") [:exact-act (fake-hex (bigint (subs s 7)))]
    :else (throw (ex-info (str "not covers: " s) {}))))

(defn covers-text [hexes [kind x]]
  (if (= :default-group kind)
    (str "dg:" (id-text x))
    (cond
      (get hexes x) (let [k (get hexes x)] (if (number? k) (str "exact:#" k) (str "exact:" k)))
      (str/starts-with? x (apply str (repeat 40 "0"))) (str "exact:h" (BigInteger. ^String x 16))
      :else (str "exact:?" x))))

(defn parse-perm [yeses s]
  (let [inner (subs s 2 (dec (count s)))
        fields (into {} (map (fn [p] (let [[k v] (str/split p #"=" 2)] [k v]))) (str/split inner #","))]
    (cond-> {:holder (parse-id (get fields "h"))
             :allows (parse-allows (get fields "a"))
             :covers (parse-covers yeses (get fields "c"))
             :given-by (parse-id (get fields "by"))}
      (get fields "under") (assoc :under (parse-id (get fields "under")))
      (get fields "lent") (assoc :lent-from (parse-id (get fields "lent"))))))

(defn perm-text [hexes p]
  (str "P(h=" (id-text (:holder p)) ",a=" (allows-text (:allows p)) ",c=" (covers-text hexes (:covers p))
       ",by=" (id-text (:given-by p))
       (when-let [u (:under p)] (str ",under=" (id-text u)))
       (when-let [l (:lent-from p)] (str ",lent=" (id-text l)))
       ")"))

(defn parse-val [yeses s]
  (cond
    (#{"streaming" "microbatch" "members" "everyone"} s) (keyword s)
    (= "L{}" s) {}
    (str/starts-with? s "L{facts=") {:facts (Long/parseLong (subs s 8 (dec (count s))))}
    (str/starts-with? s "P(") (parse-perm yeses s)
    (str/starts-with? s "lanes:") [(keyword (str "n" (subs s 6)))]
    (str/starts-with? s "keys:") #{(keyword (str "n" (subs s 5)))}
    (re-matches #"v\d+" s) s
    :else (throw (ex-info (str "not a value: " s) {}))))

(defn val-text
  "The token of a value under its key, read back from what a row holds. nil
  for a value that the format has no token for."
  [hexes k v]
  (case k
    :softland.store/permission (when (map? v) (perm-text hexes v))
    (:softland.store/depot :softland.store/who-may-read-acts) (when (keyword? v) (name v))
    :softland.store/limits (when (map? v)
                             (cond (empty? v) "L{}"
                                   (= [:facts] (keys v)) (str "L{facts=" (:facts v) "}")
                                   :else (str "L" (pr-str v))))
    :softland.store/builds-on (when (and (vector? v) (= 1 (count v)))
                                (some->> (id-text (first v)) (re-matches #"n(\d+)") second (str "lanes:")))
    :softland.store/marked-keys (when (and (set? v) (= 1 (count v)))
                                  (some->> (id-text (first v)) (re-matches #"n(\d+)") second (str "keys:")))
    (when (and (string? v) (re-matches #"v\d+" v)) v)))

;; ---------------------------------------------------------------- acts

(defn parse-fact [yeses s]
  (let [[e k v] (str/split (str/trim s) #" +")]
    (cond-> {:e (parse-id e) :k (parse-key k)}
      (not= "-" v) (assoc :v (parse-val yeses v)))))

(defn parse-body
  "A maker's act, without act-id and time."
  [yeses s]
  (let [[head & facts] (str/split s #" \| ")
        [who lane p] (str/split (str/trim head) #" +")]
    (cond-> {:version 1 :who (parse-id who) :lane (parse-id lane)
             :facts (mapv #(parse-fact yeses %) facts)}
      (not= "-" p) (assoc :permission (parse-id p)))))

(defn parse-act
  "`x<n> <body>`: [n act]."
  [yeses s]
  (let [[x rest] (str/split s #" " 2)]
    [(Long/parseLong (subs x 1)) (parse-body yeses rest)]))

(defn thing
  "The act as it arrives on a depot: with its act-id and the door's time."
  [act act-uuid]
  (assoc act :act-id [(:lane act) act-uuid] :door-time 0))

(defn yes-hex
  "The digest that the gate makes of the act that a yes names."
  [act]
  (digest/hex-of-the-act act))

;; -------------------------------------------------------- the record

(defn value-kind
  "Which of `*values*` holds the token of a value under the key."
  [k]
  (case k
    :softland.store/builds-on :lanes
    :softland.store/marked-keys :keys
    (:softland.store/permission :softland.store/depot :softland.store/who-may-read-acts
     :softland.store/limits) nil
    :plain))

(defn- row-text [hexes k row]
  (cond
    (some? (:value row)) (or (get-in *values* [(value-kind k) (:value row)])
                             (val-text hexes k (rows/value-of row))
                             (str "?" (:value row)))
    (some? (:by-index row)) "cleared"
    :else "used"))

(defn record-lines
  "The rows of an in-memory record (`softland.store.record.in-memory`) that
  M0 keeps, as sorted lines. `act-n` gives the N of an act's UUID, or nil
  to leave the answers out."
  [record hexes act-n]
  (sort
   (concat
    (for [[k row] (:facts record)
          :let [[lane e key] (rows/place-of-key k)]]
      (str "fact " (id-text lane) " " (id-text e) " " (key-text key) " " (row-text hexes key row)))
    (for [[lane-text ids] (:owners record)
          id ids]
      (str "owner " (id-text (rows/id-of-text lane-text)) " " (id-text id)))
    (for [[k _] (:by-holder record)
          :let [[lane holder p] (str/split k #" ")]]
      (str "holder " (id-text (rows/id-of-text lane)) " " (id-text (rows/id-of-text holder)) " "
           (id-text (rows/id-of-text p))))
    (when act-n
      (for [[k _] (:answers record)
            :let [[lane u] (str/split k #" ")]]
        (str "answer " (id-text (rows/id-of-text lane)) " x" (act-n (UUID/fromString u))))))))

(defn diff-lines
  "`+line` and `-line`, sorted, as M0 gives them."
  [before after]
  (let [b (set before) a (set after)]
    (sort (concat (map #(str "+" %) (remove b after))
                  (map #(str "-" %) (remove a before))))))

(defn join-lines [ls] (str/join " ; " ls))
