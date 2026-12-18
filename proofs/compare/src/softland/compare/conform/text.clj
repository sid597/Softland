(ns softland.compare.conform.text
  "The text of a case: the one thing the store's builds and the machine
  (`proofs/Conform/Text.lean`) share. A case is written here, read by the
  program `machine`, and its answers are read back here. Nothing of the Lean
  is read but those answers.

  The harness keeps a case as data shaped like the machine's own values, and
  each build's namespace turns that data into the build's forms:

    party    :person.N :agent.N :reaction.N :system          text pN aN rN sys
    place    [:part N] :fixed :policy [:rec N]                text partN fixed policy recN
    stamp    {:base b :edition e :time t}                     text b.e.t
    act id   [:picked party n] [:caused party act-id]         text P.party.n C.party.<id>
    right    {:part p :see :write :give}
    row val  [:value n] :hide :inherit
    rule     [:vmax n] [:rmax n] [:big over n] [:stale m]
    owners   {:seats [{:id :person :weight}] :T :timer :signatures}, and where it
             says them :voice {:dies-with-state :taken-back :lent} and :stops
    body     [:none] [:right r] [:row val digest based-on] [:owners os]
             [:rule r] [:num n] [:person n] [:piece kind]
    payload  [:body body] or [:names content under], content {:place :starts :ends}
    start    {:id :kind :holder :payload :slot :src :hangs :replaces}
    item     a start with :place and :stamp
    act      {:n :id :who :way :at :key :place :stamp :stands :ends :cause :starts}
    policy   {:ways :keys :maxlends :signedin :cap :global :lanesbyright :makers}
    judged   {:act n :verdict :taken|[:refused why] :point stamp :root party}

  The format, line by line, is in `proofs/Conform/Text.lean`."
  (:refer-clojure :exclude [agent])
  (:require [clojure.string :as str]))

;; ------------------------------------------------------------------ words

(defn party-text [p]
  (cond
    (= :system p) "sys"
    ;; edition 4 (D6, law 24): everyone, as the holder of a give
    (= :everyone p) "all"
    :else
    (let [[_ kind n] (re-matches #"(person|agent|reaction)\.(\d+(?:_\d+)?)" (name p))]
      (str ({"person" "p" "agent" "a" "reaction" "r"} kind) n))))

(defn parse-party [s]
  (cond
    (= "sys" s) :system
    (= "all" s) :everyone
    :else
    (let [[_ k n] (re-matches #"([par])(\d+(?:_\d+)?)" s)]
      (when k (keyword (str ({"p" "person" "a" "agent" "r" "reaction"} k) "." n))))))

(defn party-n [p] (some->> (name p) (re-find #"\d+$") parse-long))

(declare parse-id)
(defn agent-key
  "An agent's id as the base's record `agents=` holds it (law 60): its value
  for an agent made from no person, `\"<person>_<value>\"` for one made from her."
  [p]
  (when (and (keyword? p) (str/starts-with? (name p) "agent."))
    (parse-id (subs (name p) 6))))

(defn person [n] (keyword (str "person." n)))
(defn agent [n] (keyword (str "agent." n)))
(defn reaction [n] (keyword (str "reaction." n)))

(defn person? [p] (and (keyword? p) (str/starts-with? (name p) "person.")))
(defn reaction? [p] (and (keyword? p) (str/starts-with? (name p) "reaction.")))

(defn place-text [pl]
  (cond (= :fixed pl) "fixed"
        (= :policy pl) "policy"
        (= :part (first pl)) (str "part" (second pl))
        (= :rec (first pl)) (str "rec" (second pl))))

(defn parse-place [s]
  (cond (= "fixed" s) :fixed
        (= "policy" s) :policy
        (str/starts-with? s "part") [:part (parse-long (subs s 4))]
        (str/starts-with? s "rec") [:rec (parse-long (subs s 3))]))

(defn stamp-text [{:keys [base edition time]}] (str base "." edition "." time))

(defn parse-stamp [s]
  (let [[b e t] (map parse-long (str/split s #"\."))] {:base b :edition e :time t}))

(def stamp0 {:base 0 :edition 0 :time 0})

(defn act-id-text [[k p x lane]]
  (case k
    :picked (str "P." (party-text p) "." (when (and lane (not= 0 lane)) (str lane ".")) x)
    :caused (str "C." (party-text p) "." (act-id-text x))))

(defn- parse-act-id-parts [[k p & more]]
  (case k
    ;; `P.party.n` is lane 0; edition 2's `P.party.lane.n` (law 54, K249) is
    ;; read as `[:picked party n lane]`, so two lanes never share an id
    "P" (if (next more)
          [:picked (parse-party p) (parse-long (second more)) (parse-long (first more))]
          [:picked (parse-party p) (parse-long (first more))])
    "C" [:caused (parse-party p) (parse-act-id-parts more)]))

(defn parse-act-id [s] (parse-act-id-parts (str/split s #"\.")))

(defn nats-text [xs] (if (empty? xs) "-" (str/join "," xs)))
;; Law 54 (fifth pass): an id the gate made from an act's id and an index is
;; written `<act id>#<index>`; it is kept as that string (an opaque key), and an
;; id written as a number is a number, as before. Law 60: an agent made from her
;; person is `a<person>_<value>`, the keyword `:agent.<person>_<value>`.
(defn parse-id [s] (if (re-matches #"\d+" s) (parse-long s) s))
(defn parse-nats [s] (if (= "-" s) [] (mapv parse-id (str/split s #","))))
(defn opt-text [x] (if (nil? x) "-" (str x)))
(defn parse-opt [s] (when-not (= "-" s) (parse-id s)))
(defn bit [b] (if b "1" "0"))

(defn right-text
  "A right; with `:exact`, one exact act (law 29): `<part>@<n>` names the
  case's act n (the machine puts in the digest of what it says), `<part>x<hex>`
  a digest the machine wrote."
  [{:keys [part see write give exact digest]}]
  (str "right/" part (cond exact (str "@" exact) digest (str "x" digest) :else "")
       "/" (if see "s" "-") (if write "w" "-") (if give "g" "-")))

(defn row-val-text [v]
  (cond (= :hide v) "hide" (= :inherit v) "inherit" :else (str "v" (second v))))

(defn parse-row-val [s]
  (cond (= "hide" s) :hide (= "inherit" s) :inherit :else [:value (parse-long (subs s 1))]))

(defn rule-text [[k a b]]
  (case k
    :vmax (str "vmax." a)
    :rmax (str "rmax." a)
    :big (str "big." a "." b)
    :stale (str "stale." (name a))))

(defn parse-rule [s]
  (let [[k a b] (str/split s #"\.")]
    (case k
      "vmax" [:vmax (parse-long a)]
      "rmax" [:rmax (parse-long a)]
      "big" [:big (parse-long a) (parse-long b)]
      "stale" [:stale (keyword a)])))

(defn rules-text [rs] (if (empty? rs) "-" (str/join ";" (map rule-text rs))))
(defn parse-rules [s] (if (= "-" s) [] (mapv parse-rule (str/split s #";"))))

(def all-stops
  "The acts on the fixed path that stop a challenged owner's clock when an
  owner state does not say which: all of them, by the machine's letters."
  "hvcoxty")

(def voice-settings
  "Law 53's three settings of an owner state, in the order of the machine's
  three bits."
  [:dies-with-state :taken-back :lent])

(def ^:dynamic *owner-settings?*
  "Whether an owner state that is read keeps the settings the machine wrote
  after its seats (`:voice`, `:stops`). Off, they are dropped, so that the
  machine is then asked of the case with each at its default: so the harness
  of the builds B to F has them. The store's harness turns it on."
  false)

(defn owners-text
  "An owner state; its settings only where it says some (`:voice`, `:stops`)."
  [{:keys [seats T timer signatures voice stops]}]
  (str "owners/" T "/" (opt-text timer) "/" (bit signatures) "/"
       (if (empty? seats) "-" (str/join "," (map #(str (:id %) ":" (:person %) ":" (:weight %)) seats)))
       (when (or voice stops)
         (let [voice (merge {:dies-with-state true :taken-back true :lent false} voice)]
           (str "/" (str/join (map #(bit (get voice %)) voice-settings)) ":" (or stops all-stops))))))

(defn parse-owners [[t timer sig seats settings]]
  (cond-> {:T (parse-long t) :timer (parse-opt timer) :signatures (= "1" sig)
           :seats (if (= "-" seats) []
                      (mapv (fn [x] (let [[i p w] (str/split x #":")]
                                      {:id (parse-id i) :person (parse-long p) :weight (parse-long w)}))
                            (str/split seats #",")))}
    (and settings *owner-settings?*)
    (merge (let [[bits stops] (str/split settings #":" 2)]
             {:voice (zipmap voice-settings (map #(= \1 %) bits)) :stops stops}))))

(defn body-text [[k a b c]]
  (case k
    :none "none"
    :right (right-text a)
    :row (str "row/" (row-val-text a) "/" (opt-text b) "/" (opt-text c))
    :owners (owners-text a)
    :rule (str "rule/" (rule-text a))
    :num (str "num/" a)
    :person (str "person/" a)
    :piece (str "piece/" (name a))))

(defn parse-body [s]
  (let [[k & xs] (str/split s #"/" -1)]
    (case k
      "none" [:none]
      "right" (let [[p f] xs
                    [pt ex] (str/split p #"@")
                    [pt dg] (str/split pt #"x")]
                [:right (cond-> {:part (parse-long pt) :see (= \s (nth f 0)) :write (= \w (nth f 1))
                                 :give (= \g (nth f 2))}
                          ex (assoc :exact (parse-long ex))
                          dg (assoc :digest dg))])
      ;; edition 4 (D5, law 39): the machine writes `row/<v>/<digest>`, the
      ;; based-on is the act's (`based=`); a third word, if any, is still read
      "row" (let [[v d b] xs] [:row (parse-row-val v) (parse-opt d) (when b (parse-opt b))])
      "owners" [:owners (parse-owners xs)]
      "rule" [:rule (parse-rule (first xs))]
      "num" [:num (parse-long (first xs))]
      "person" [:person (parse-long (first xs))]
      "piece" [:piece (keyword (first xs))])))

(defn slot-text [sl] (if sl (str (first sl) "." (second sl)) "-"))
(defn parse-slot [s] (when-not (= "-" s) (mapv parse-long (str/split s #"\."))))

(defn- start-fields [pay st]
  (str "id=" (:id st) " kind=" (name (:kind st)) " holder=" (party-text (:holder st))
       " pay=" (pay (:payload st)) " slot=" (slot-text (:slot st)) " src=" (opt-text (:src st))
       " hangs=" (bit (:hangs st)) " replaces=" (opt-text (:replaces st))))

(defn verdict-text [v] (if (= :taken v) "taken" (str "refused." (name (second v)))))

(defn parse-verdict [s]
  (if (= "taken" s) :taken [:refused (keyword (second (str/split s #"\.")))]))

;; ----------------------------------------------------------- writing a case

(defn- contents-of
  "The contents that the voices of a case name, each with a name, in the order
  they are met."
  [c]
  (let [pays (concat (map :payload (:items c)) (mapcat #(map :payload (:starts %)) (:acts c)))]
    (reduce (fn [m p]
              (if (and (= :names (first p)) (not (contains? m (second p))))
                (assoc m (second p) (str "c" (inc (count m))))
                m))
            (array-map) pays)))

(defn- payload-text [names p]
  (if (= :names (first p))
    (str "names/" (get names (second p)) "/" (opt-text (nth p 2)))
    (body-text (second p))))

(defn- cause-text [cause]
  (if (nil? cause)
    "-"
    (str (:depth cause) "@" (if (:place cause) (place-text (:place cause)) "-") "@"
         (act-id-text (:act cause)))))

(defn policy-text [p]
  (str "policy ways=" (nats-text (:ways p))
       " keys=" (if (empty? (:keys p)) "-" (str/join "," (map (fn [[a b]] (str a ":" b)) (:keys p))))
       " maxlends=" (opt-text (:maxlends p)) " signedin=" (nats-text (:signedin p))
       " cap=" (opt-text (:cap p)) " global=" (rules-text (:global p))
       " lanesbyright=" (bit (:lanesbyright p))
       " makers=" (if (empty? (:makers p)) "-"
                      (str/join "," (map (fn [[w n id]] (str (when id (str id ":")) (party-text w) ":" n))
                                         (:makers p))))
       " agents=" (if (empty? (:agents p)) "-"
                      (str/join "," (map (fn [[a q]] (str a ":" q)) (:agents p))))))

(defn case-lines
  "The lines of a case, `case` to `end`."
  [c]
  (let [names (contents-of c)
        pay (partial payload-text names)]
    (concat
     [(str "case " (:name c))]
     (mapcat (fn [[content n]]
               (cons (str "content " n " place=" (place-text (:place content))
                          " ends=" (nats-text (:ends content)))
                     (map #(str "cstart " n " " (start-fields body-text %)) (:starts content))))
             names)
     (map #(str "item " (start-fields pay %) " place=" (place-text (:place %))
                " stamp=" (stamp-text (or (:stamp %) stamp0)))
          (:items c))
     (map #(str "ended " %) (:ended c))
     (map (fn [[pl st]] (str "reached " (place-text pl) " " (stamp-text st))) (:reached c))
     (when (:line c) [(str "line " (:line c))])
     (map policy-text (:policies c))
     (mapcat (fn [a]
               (cons (str "act " (:n a) " id=" (act-id-text (:id a)) " who=" (party-text (:who a))
                          " way=" (or (:way a) 0) " at=" (or (:at a) 0) " key=" (opt-text (:key a))
                          " place=" (place-text (:place a)) " stamp=" (stamp-text (or (:stamp a) stamp0))
                          " stands=" (nats-text (:stands a)) " ends=" (nats-text (:ends a))
                          " cause=" (cause-text (:cause a))
                          ;; edition 4: the deploy's outcome (D1), the base's own
                          ;; acts (road (b)), `:based-on` once per act (D5, K348)
                          (when (:deploy a) " deploy=1")
                          (when (= :base (:line a)) " line=base")
                          (when (seq (:based-on a))
                            (str " based=" (str/join "," (map (fn [[i k]] (str i ":" k)) (:based-on a))))))
                     (map #(str "astart " (:n a) " " (start-fields pay %)) (:starts a))))
             (:acts c))
     (map (fn [{:keys [act verdict point root]}]
            (str "judged " act " " (verdict-text verdict) " " (stamp-text point) " " (party-text root)))
          (:record c))
     (map (fn [[tag & ws]] (str "q " tag " " (str/join " " ws))) (:questions c))
     ["end"])))

(defn cases-text [cases]
  (let [sb (StringBuilder.)]
    (doseq [c cases l (case-lines c)] (.append sb ^String l) (.append sb "\n"))
    (str sb)))

;; ------------------------------------------------------------ reading a case

(defn- fields [ws]
  (into {} (keep (fn [w] (let [i (str/index-of w "=")] (when i [(subs w 0 i) (subs w (inc i))])))) ws))

(defn- parse-start [pay fs]
  {:id (parse-id (fs "id")) :kind (keyword (fs "kind")) :holder (parse-party (fs "holder"))
   :payload (pay (fs "pay")) :slot (parse-slot (get fs "slot" "-")) :src (parse-opt (get fs "src" "-"))
   :hangs (= "1" (get fs "hangs" "0")) :replaces (parse-opt (get fs "replaces" "-"))})

(defn- parse-cause [s]
  (when-not (= "-" s)
    (let [[d pl a] (str/split s #"@")]
      {:depth (parse-long d) :place (when-not (= "-" pl) (parse-place pl)) :act (parse-act-id a)})))

(defn parse-policy [fs]
  {:ways (parse-nats (get fs "ways" "-"))
   :keys (if (= "-" (get fs "keys" "-")) []
             (mapv #(mapv parse-long (str/split % #":")) (str/split (fs "keys") #",")))
   :maxlends (parse-opt (get fs "maxlends" "-")) :signedin (parse-nats (get fs "signedin" "-"))
   :cap (parse-opt (get fs "cap" "-")) :global (parse-rules (get fs "global" "-"))
   :lanesbyright (= "1" (get fs "lanesbyright" "0"))
   :makers (if (= "-" (get fs "makers" "-")) []
               ;; edition 2 writes `id:party:n` (the id of the right in the base, law 55);
               ;; kept third, so a build that reads `[w n]` is not changed
               (mapv (fn [m] (let [ws (str/split m #":")
                                   [w n] (take-last 2 ws)]
                               (cond-> [(parse-party w) (parse-long n)]
                                 (= 3 (count ws)) (conj (parse-id (first ws))))))
                     (str/split (fs "makers") #",")))
   ;; law 60, edition 2: "agent a is person p", in the order the base holds them
   :agents (if (= "-" (get fs "agents" "-")) []
               ;; an agent made from her person (fifth pass) is kept as `"<person>_<value>"`
               (mapv #(let [[a q] (str/split % #":")] [(parse-id a) (parse-long q)])
                     (str/split (fs "agents") #",")))})

(defn parse-case
  "A case from its lines between `case` and `end`."
  [nm lines]
  (let [ws (map #(str/split % #" +") lines)
        contents (reduce (fn [m [k n & rest]]
                           (case k
                             "content" (let [fs (fields rest)]
                                         (assoc m n {:place (parse-place (fs "place"))
                                                     :starts [] :ends (parse-nats (get fs "ends" "-"))}))
                             "cstart" (update-in m [n :starts] conj
                                                 (update (parse-start parse-body (fields rest)) :payload identity))
                             m))
                         {} ws)
        pay (fn [s] (if (str/starts-with? s "names/")
                      (let [[_ c u] (str/split s #"/")] [:names (contents c) (parse-opt u)])
                      [:body (parse-body s)]))]
    (reduce
     (fn [c [k & rest :as w]]
       (case k
         "item" (let [fs (fields rest)]
                  (update c :items conj (assoc (parse-start pay fs)
                                               :place (parse-place (fs "place"))
                                               :stamp (parse-stamp (get fs "stamp" "0.0.0")))))
         "ended" (update c :ended conj (parse-id (first rest)))
         "reached" (update c :reached conj [(parse-place (first rest)) (parse-stamp (second rest))])
         "policy" (update c :policies conj (parse-policy (fields rest)))
         "act" (let [fs (fields (next rest))]
                 (update c :acts conj
                         {:n (parse-long (first rest)) :id (parse-act-id (fs "id")) :who (parse-party (fs "who"))
                          :way (parse-long (get fs "way" "0")) :at (parse-long (get fs "at" "0"))
                          :key (parse-opt (get fs "key" "-")) :place (parse-place (fs "place"))
                          :stamp (parse-stamp (get fs "stamp" "0.0.0")) :stands (parse-nats (get fs "stands" "-"))
                          :ends (parse-nats (get fs "ends" "-")) :cause (parse-cause (get fs "cause" "-"))
                          :deploy (= "1" (get fs "deploy" "0"))
                          :line (when (= "base" (get fs "line")) :base)
                          :based-on (if (= "-" (get fs "based" "-")) []
                                        (mapv #(let [[i k] (str/split % #":")] [(parse-id i) (parse-long k)])
                                              (str/split (fs "based") #",")))
                          :starts []}))
         ;; edition 4 (D2, law 54): which line the case's state is
         "line" (assoc c :line (first rest))
         "astart" (let [n (parse-long (first rest))]
                    (update c :acts (fn [as] (mapv #(if (= n (:n %)) (update % :starts conj (parse-start pay (fields (next rest)))) %) as))))
         "judged" (let [[n v p r] rest]
                    (update c :record conj {:act (parse-long n) :verdict (parse-verdict v)
                                            :point (parse-stamp p) :root (parse-party r)}))
         "q" (update c :questions conj (vec (next w)))
         c))
     {:name nm :items [] :ended [] :reached [] :policies [] :acts [] :record [] :questions []}
     ws)))

(defn parse-cases
  "Every case of a text, in order."
  [text]
  (loop [[l & more] (str/split-lines text) cur nil out (transient [])]
    (if (nil? l)
      (persistent! out)
      (let [l (str/trim l)]
        (cond
          (str/starts-with? l "case ") (recur more [(subs l 5) []] out)
          (and (= "end" l) cur) (recur more nil (conj! out (parse-case (first cur) (second cur))))
          (and cur (seq l) (not (str/starts-with? l "#"))) (recur more [(first cur) (conj (second cur) l)] out)
          :else (recur more cur out))))))

;; ---------------------------------------------------------------- answers

(defn parse-answers
  "The machine's answers: a map from a case's name to a map from a question's
  tag to its answer text. A case the machine could not read has `:error`."
  [text]
  (loop [[l & more] (str/split-lines text) cur nil out (transient {})]
    (if (nil? l)
      (persistent! out)
      (cond
        (str/starts-with? l "case ") (recur more [(subs l 5) {}] out)
        (and (= "end" l) cur) (recur more nil (assoc! out (first cur) (second cur)))
        (and cur (str/starts-with? l "a "))
        (let [[_ tag ans] (re-matches #"a (\S+) ?(.*)" l)]
          (recur more [(first cur) (assoc (second cur) tag ans)] out))
        (and cur (str/starts-with? l "error "))
        (recur more [(first cur) (assoc (second cur) :error (subs l 6))] out)
        :else (recur more cur out)))))
