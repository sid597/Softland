(ns softland.store.record.rows
  "A row of a part as the index holds it, and the keys that a part's rows
  stand under. Pure code, and the one place for both sides: the gate's fold
  makes the rows and their keys (`softland.store.gate.seam/index-writes`), the
  read path the two ends of what it reads.

  The index holds of each part two runs, each in the order of a cell's text
  (`cell-text`, the ids of `[entity key]`) and then of `:at`, so a cell's
  rows are neighbours, an entity's cells too, and a whole part is one run:

    [:live part]   the rows that no later one has taken the place of, with
                   their values. A push watches this run and no other
    [:ever part]   every row the part ever had, with no value in it: the
                   value is the item's, under the judge's `[:started id]`

  A row is

    {:id :at :rights :e :k :state :text or :apart :replaces :who :time :beside}

  `:at` is how many acts the part had taken with rows in them when this one
  was, its own act among them: the part's own number, that a reader of the
  part may be told (law 36). `:rights` is the rights point it was written
  under (`seam/rights-writes`): a position of the line, which never leaves
  the read path. `:state` is `:value`, `:hide` or `:inherit` (law 38).
  `:beside` is how many live rows its cell had when it was written, itself
  among them. `:apart` stands where the value's text does not: how many
  characters it has."
  (:require [clojure.edn :as edn]
            [softland.store.act :as act]
            [softland.store.door.text :as text]))

(def text-at-hand
  "The longest text of a value that a row of the live run holds itself, in
  characters. A value can be 1 MiB (brief A's ceiling), and a push or a page
  of some hundred of those is more than a task or a process should be handed
  at once; what is longer stays with its item, and is read one by one."
  65536)

(def rows-of-a-cell
  "How many live rows of one cell the live run keeps, the newest. A write that
  replaces none is kept beside the others (law 39), so a cell can have any
  number of them; every one is in `[:ever part]`, and `:beside` says how many
  there are."
  16)

;; ----------------------------------------------------------------- the keys

(defn- at-text [at]
  (let [s (Long/toString (long at))] (str (subs "0000000000000000000" (count s)) s)))

(defn cell-text
  "The text of a cell `[entity key]`, which its rows' keys begin with: the
  one text of each id, each ended by a space, in brackets. The space puts an
  id before every other that begins with its text, as an index in the order
  of places must (RH3 P1-2): `[:e :user ]` before `[:e :user-1 ]`, where the
  text of `[:e :user]` put `]`, which stands after `-`, `/`, the digits and
  the capitals, in its place. An id's text holds no character below `!`, and
  a space only in a UUID's own, at the same place in each. It reads back as
  `[entity key]` (`place-of-cell`). An index made before H4m holds its rows
  under the text of `[entity key]`, which reads miss: it is made again from
  the depots, and not mended in place."
  [[e k]] (str "[" (text/text e) " " (text/text k) " ]"))

(defn row-key [place at] (str (cell-text place) " " (at-text at)))

(defn cell-of-key
  "The text of the cell that a row's key is in."
  [row-key]
  (subs row-key 0 (- (count row-key) 20)))

(defn place-of-cell
  "`[entity key]` of a cell's text."
  [cell]
  (edn/read-string cell))

;; Two ends of a run, the first in it and the last not. Every text of a cell
;; begins with `[`, a space ends each of its ids and its text in a row's key,
;; no text of an id holds a space outside a UUID's own, which is the same in
;; each, and `!` is the character after the space.

(defn ends-of-a-cell [cell] [(str cell " ") (str cell "!")])

(defn- start-of [end]
  (case (count end)
    1 (str "[" (text/text (first end)) " ")
    2 (str (cell-text end) " ")))

(defn- after [end]
  (let [s (start-of end)] (str (subs s 0 (dec (count s))) "!")))

(def whole-part ["[" "\\"])

(defn ends-of
  "The ends of what a query's word asks of one part: a place, an entity, or
  all from one place to another, both in it. An end of a range is `[entity]`,
  `[entity key]`, `:first` or `:last`."
  [[word a b]]
  (case word
    :place (ends-of-a-cell (cell-text [a b]))
    :entity [(start-of [a]) (after [a])]
    :range [(if (= :first a) (first whole-part) (start-of a)) (if (= :last b) (second whole-part) (after b))]))

(defn after-the-cell "The first key after every row of a cell." [cell] (str cell "!"))

(defn at-or-before "The end of a cell's rows up to `at`, that one among them." [cell at] (str cell " " (at-text at) "!"))

;; ----------------------------------------------------------------- the rows

(defn row
  "The row of an item that starts one, as the live run holds it. `said` is
  what its act and its part say of it: `:at :rights :who :time :beside`."
  [{:keys [id slot replaces payload]} said]
  (let [[_ [_ v]] payload
        ^String s (when (vector? v) (second v))]
    (cond-> (merge {:id id :e (first slot) :k (second slot) :replaces replaces :state (if (vector? v) :value v)} said)
      (and s (<= (.length s) (long text-at-hand))) (assoc :text s)
      (and s (< (long text-at-hand) (.length s))) (assoc :apart (.length s)))))

(defn with-no-text
  "The same as the run of all that a part ever said holds it."
  [row]
  (if-let [^String s (:text row)] (-> row (dissoc :text) (assoc :apart (.length s))) row))

(defn text-of-item "The text of the value that an item starts; nil when it has none." [item]
  (let [[_ [_ v]] (:payload item)] (when (vector? v) (second v))))

(defn with-text [row s] (-> row (dissoc :apart) (assoc :text s)))

;; ------------------------------------------------------- what a text says

(defn value-of
  "`[:value v]` of a value's text, in the value's one form; `[:not-a-value]`
  for a text that is none. A gate writes no such text, and a read does not
  throw on one."
  [s]
  (try (let [v (edn/read-string s)]
         (if (act/value? v) [:value (act/normal-value v)] [:not-a-value]))
       (catch Throwable _ [:not-a-value])))
