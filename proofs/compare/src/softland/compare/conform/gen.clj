(ns softland.compare.conform.gen
  "Small generated lanes, in the case's own data (`softland.compare.conform.text`):
  at most four parties, three parts and twelve items. A state is built as a
  line could have reached it: each item names only items started before it, a
  lent item hangs on its source, a row stands on a right with write, a voice on
  its owner's ownership, and an id is ended only once. Every draw comes from
  one `java.util.Random`, so a seed gives the same cases every time."
  (:refer-clojure :exclude [rand])
  (:require [softland.compare.conform.text :as t]))

(defn rng ^java.util.Random [seed] (java.util.Random. (long seed)))

(defn pick [^java.util.Random r xs] (when (seq xs) (nth (vec xs) (.nextInt r (count xs)))))

(defn chance [^java.util.Random r p] (< (.nextDouble r) p))

(defn between [^java.util.Random r lo hi] (+ lo (.nextInt r (inc (- hi lo)))))

(defn some-of
  "Each of `xs` kept with chance `p`, in order."
  [r p xs]
  (filterv (fn [_] (chance r p)) xs))

(defn weighted
  "A key of `m`, drawn by its weight."
  [^java.util.Random r m]
  (let [total (reduce + (vals m))
        x (.nextInt r (max 1 total))]
    (loop [[[k w] & more] (seq m) acc 0]
      (if (or (nil? more) (< x (+ acc w))) k (recur more (+ acc w))))))

;; ------------------------------------------------------------------ owners

(defn shuffle-with [^java.util.Random r xs]
  (let [a (java.util.ArrayList. ^java.util.Collection (vec xs))]
    (java.util.Collections/shuffle a r)
    (vec a)))


(defn lawful-T
  "A T that makes the seats lawful under laws 17 and 18, or nil when none
  does."
  [r seats]
  (let [total (reduce + (map :weight seats))
        lo (if (< 1 (count seats)) (inc (reduce max (map :weight seats))) 1)]
    (when (<= lo total) (between r lo total))))

(defn owners
  "An owner state of `k` seats over the persons `ps`, ownership ids from
  `first-id`, lawful when it can be."
  [r ps k first-id]
  (let [seats (mapv (fn [i p] {:id (+ first-id i) :person p :weight (between r 1 3)})
                    (range k) (take k (shuffle-with r ps)))]
    {:seats seats :T (or (lawful-T r seats) (reduce + (map :weight seats)))
     :timer (when (chance r 0.5) (between r 1 12)) :signatures false}))

;; ------------------------------------------------------------------- state

(defn item [m] (merge {:payload [:body [:none]] :slot nil :src nil :hangs false :replaces nil
                       :stamp t/stamp0} m))

(defn by-id [items id] (some #(when (= id (:id %)) %) items))

(defn standing?
  "For drawing cases only: an item of a slot is the latest of its slot; any
  other is started and not ended, and so is every item it hangs on."
  [items ended id]
  (let [it (by-id items id)]
    (if (and it (:slot it))
      (= id (:id (last (filter #(and (= (:kind it) (:kind %)) (= (:place it) (:place %)) (= (:slot it) (:slot %)))
                               items))))
      (loop [id id n 0]
        (let [it (by-id items id)]
          (cond (or (nil? it) (< 20 n) (some #{id} ended)) false
                (not (:hangs it)) true
                :else (recur (:src it) (inc n))))))))

(defn current-state
  "The latest owner state of `items`: [id owners], or nil."
  [items]
  (some->> (filter #(= :ownerstate (:kind %)) items) last
           ((fn [it] [(:id it) (second (second (:payload it)))]))))

(defn live-ownership
  "The ownership item of person `p` that is a seat of the current state."
  [items p]
  (when-let [[_ os] (current-state items)]
    (some (fn [s] (when (= p (t/person (:person s))) (by-id items (:id s)))) (:seats os))))

(defn right-of
  "What an item gives on part `p` (an ownership gives everything)."
  [it p]
  (case (:kind it)
    :ownership {:part p :see true :write true :give true}
    (:given :lent) (let [[k r] (second (:payload it))] (when (and (= :right k) (= p (:part r))) r))
    nil))

(defn narrower [r rt]
  {:part (:part rt) :see (and (:see rt) (chance r 0.7)) :write (and (:write rt) (chance r 0.6))
   :give (and (:give rt) (chance r 0.5))})

(defn wider [r rt]
  {:part (:part rt) :see (or (:see rt) (chance r 0.5)) :write (or (:write rt) (chance r 0.5))
   :give (or (:give rt) (chance r 0.5))})

(defn act-of-content
  "An act's place, starts and ends, from what a voice agrees to."
  [content]
  {:place (:place content) :starts (mapv #(update % :payload (fn [b] [:body b])) (:starts content))
   :ends (vec (:ends content))})

(defn content-of
  "What a voice agrees to: an act's place, its starts as bodies, its ends."
  [act]
  {:place (:place act)
   :starts (mapv (fn [st] (update st :payload second)) (filter #(= :body (first (:payload %))) (:starts act)))
   :ends (vec (:ends act))})

(defn fresh-id [items] (inc (reduce max 300 (map :id items))))

(defn- add [st it] (update st :items conj (item it)))

(defn- t-act-target
  "An act that takes T, for a voice to agree to: an owner act from the
  current state, or the close."
  [r items]
  (let [[sid os] (current-state items)]
    (if (or (nil? os) (chance r 0.3))
      {:place :fixed :starts [] :ends [99] :stands (if sid [sid] [])}
      (let [seats (:seats os)
            drop (when (and (< 1 (count seats)) (chance r 0.5)) (pick r seats))
            rest (vec (remove #(= drop %) seats))
            silent (and drop (chance r 0.6))
            os' (if silent
                  (assoc os :seats rest :T (min (:T os) (reduce + (map :weight rest))))
                  (assoc os :seats rest :T (or (lawful-T r rest) (:T os))
                         :timer (if (chance r 0.2) (between r 1 9) (:timer os))))]
        {:place :fixed
         :starts [(item {:id 900 :kind :ownerstate :holder :person.1 :payload [:body [:owners os']]
                         :slot [0 0] :replaces sid})]
         :ends (if drop [(:id drop)] [])
         :stands [sid]}))))

(defn lane-state
  "A lane in a state a line could have reached. `w` weighs the kinds of item
  added after the owners; `n` is the number of items in all, at most 12."
  [r {:keys [w n parts persons others time?] :or {time? true}}]
  (let [k (between r 1 (min 3 (count persons)))
        os (owners r persons k 101)
        base (concat (map (fn [s] (item {:id (:id s) :kind :ownership :holder (t/person (:person s))
                                          :place :fixed}))
                          (:seats os))
                     [(item {:id 100 :kind :ownerstate :holder :system :payload [:body [:owners os]]
                             :slot [0 0] :place :fixed})
                      (item {:id 99 :kind :lane :holder :system :place :fixed})])
        parties (concat (map t/person persons) others)
        clock (atom 0)
        tick (fn [] (if time? (swap! clock + (between r 0 3)) 0))]
    (loop [st {:items (vec base) :ended []} guard 0]
      (if (or (<= n (count (:items st))) (< 60 guard))
        st
        (let [items (:items st)
              id (fresh-id items)
              kind (weighted r w)
              owners-now (keep (fn [s] (live-ownership items (t/person (:person s))))
                               (:seats (second (current-state items))))
              part (pick r parts)
              rights (filter #(and (#{:ownership :given :lent} (:kind %)) (right-of % part)) items)
              st' (case kind
                    :given (when-let [src (pick r (filter #(and (t/person? (:holder %)) (not (:hangs %))) rights))]
                             (let [rt (right-of src part)]
                               (add st {:id id :kind :given :holder (t/person (pick r persons))
                                        :payload [:body [:right (narrower r rt)]] :src (:id src)
                                        :place [:part part] :stamp {:base 0 :edition 0 :time (tick)}})))
                    :lent (when-let [src (pick r rights)]
                            (let [rt (right-of src part)]
                              (add st {:id id :kind :lent :holder (pick r parties)
                                       :payload [:body [:right (narrower r rt)]] :src (:id src) :hangs true
                                       :place [:part part] :stamp {:base 0 :edition 0 :time (tick)}})))
                    :release (when-let [src (pick r (filter #(and (t/person? (:holder %)) (:see (right-of % part))) rights))]
                               (add st {:id id :kind :release :holder (or (pick r (filter t/reaction? others)) :reaction.7)
                                        :payload [:body [:right {:part part :see true :write false :give false}]]
                                        :src (:id src) :hangs true :place [:part part]
                                        :stamp {:base 0 :edition 0 :time (tick)}}))
                    :row (when-let [src (pick r (filter #(:write (right-of % part)) rights))]
                           (let [cell [1 (between r 1 2)]
                                 earlier (filter #(and (= :row (:kind %)) (= [:part part] (:place %)) (= cell (:slot %))) items)]
                             (add st {:id id :kind :row :holder (:holder src)
                                      :payload [:body [:row (if (chance r 0.85) [:value (between r 0 9)]
                                                                (pick r [:hide :inherit])) nil nil]]
                                      :slot cell :src (:id src)
                                      :replaces (when (and (seq earlier) (chance r 0.4)) (:id (pick r earlier)))
                                      :place [:part part] :stamp {:base 0 :edition 0 :time (tick)}})))
                    (:rule :limit :setting)
                    (when-let [o (pick r owners-now)]
                      (add st {:id id :kind kind :holder (:holder o)
                               :payload [:body (case kind
                                                 :rule [:rule (pick r [[:vmax (between r 0 9)] [:rmax (between r 0 4)]
                                                                       [:big (between r 0 6) (between r 0 3)]
                                                                       [:stale (pick r [:latest :notreplaced :alllive :never])]])]
                                                 [:num (between r 0 5)])]
                               :slot [0 (if (= :rule kind) (between r 0 1) 0)] :place [:part part]
                               :stamp {:base 0 :edition 0 :time (tick)}}))
                    :voice (when-let [o (pick r owners-now)]
                             (let [[sid _] (current-state items)
                                   others (filter #(= :voice (:kind %)) items)
                                   content (if (and (seq others) (chance r 0.5))
                                             (second (:payload (pick r others)))
                                             (content-of (t-act-target r items)))]
                               (add st {:id id :kind :voice :holder (:holder o)
                                        :payload [:names content
                                                  (if (chance r 0.85) sid (pick r [nil 98]))]
                                        :src (:id o) :hangs true :place :fixed
                                        :stamp {:base 0 :edition 0 :time (tick)}})))
                    :challenge (let [[_ os] (current-state items)
                                     seats (:seats os)]
                                 (when (< 1 (count seats))
                                   (let [by (pick r seats) at (pick r (remove #(= by %) seats))]
                                     (add st {:id id :kind :challenge :holder (t/person (:person by))
                                              :payload [:body [:person (:person at)]] :place :fixed
                                              :stamp {:base 0 :edition 0 :time (tick)}}))))
                    :here (when-let [o (pick r owners-now)]
                            (add st {:id id :kind :here :holder (:holder o) :place :fixed
                                     :stamp {:base 0 :edition 0 :time (tick)}}))
                    :hold (when-let [row (pick r (filter #(= :row (:kind %)) items))]
                            (add st {:id id :kind :hold :holder (:holder row) :src (:id row)
                                     :place (:place row) :stamp (:stamp row)}))
                    :owners (let [[sid os] (current-state items)
                                  seats (:seats os)
                                  newp (first (remove (set (map :person seats)) persons))
                                  add? (and newp (< (count seats) 3) (chance r 0.5))
                                  drop (when (and (not add?) (< 1 (count seats))) (pick r seats))
                                  seats' (cond add? (conj seats {:id id :person newp :weight (between r 1 3)})
                                               drop (vec (remove #(= drop %) seats))
                                               :else seats)
                                  os' (assoc os :seats seats' :T (or (lawful-T r seats') (:T os)))
                                  sp {:base 0 :edition 0 :time (tick)}]
                              (cond-> st
                                add? (add {:id id :kind :ownership :holder (t/person newp) :place :fixed :stamp sp})
                                drop (update :ended conj (:id drop))
                                true (add {:id (+ id (if add? 1 0)) :kind :ownerstate :holder :person.1
                                           :payload [:body [:owners os']] :slot [0 0] :replaces sid
                                           :place :fixed :stamp sp})))
                    nil)]
          (recur (or st' st) (inc guard)))))))

(defn end-some
  "Ends a few of the items that an act can end by name: rights, voices,
  holds, and the lane's \"open\"."
  [r st p]
  (let [endable (filter #(#{:given :lent :release :voice :hold :lane} (:kind %)) (:items st))
        chosen (some-of r p endable)]
    (update st :ended (fn [e] (vec (distinct (concat e (map :id chosen))))))))

(defn clocks
  "Each place's clock: at least the newest stamp of what sits there."
  [r items]
  (let [places (distinct (map :place items))]
    (vec (for [pl places
               :let [ts (map #(get-in % [:stamp :time]) (filter #(= pl (:place %)) items))
                     tm (+ (reduce max 0 ts) (if (chance r 0.3) (between r 0 4) 0))]]
           [pl {:base (between r 0 1) :edition (between r 0 1) :time tm}]))))

(def pol0
  "The policy that most cases are judged under: ways 7 and 8, persons 1 to 4
  signed in, persons 1 to 3 with a key."
  {:ways [7 8] :keys [[1 11] [2 12] [3 13]] :maxlends nil :signedin [1 2 3 4] :cap nil
   :global [] :lanesbyright false :makers []})

(defn policy [r]
  (cond-> pol0
    (chance r 0.2) (assoc :maxlends (between r 0 3))
    (chance r 0.25) (assoc :cap (between r 0 3))
    (chance r 0.15) (assoc :global [(pick r [[:vmax (between r 0 9)] [:rmax (between r 1 4)]])])
    (chance r 0.1) (assoc :signedin [1 2 3])))

;; ------------------------------------------------------------------- acts

(defn- her-rights
  "The items of `who` that stand: ownerships, gives and lends."
  [items ended who]
  (filter #(and (#{:ownership :given :lent} (:kind %)) (= who (:holder %)) (standing? items ended (:id %)))
          items))

(defn- owner-of [items ended who]
  (first (filter #(= :ownership (:kind %)) (her-rights items ended who))))

(defn- signed-key [who] (when (t/person? who) (+ 10 (t/party-n who))))

(defn random-act
  "An act a party might send to the line `{:items :ended :record}`: mostly
  one that could be taken, sometimes one with a flaw. `n` is its number and
  `v` the value of its id; ids it starts are from `fresh` up."
  [r {:keys [items ended record] :as line} {:keys [n v fresh parties parts w]}]
  (let [kind (weighted r (or w {:row 4 :give 2 :lend 2 :release 1 :end 3 :voice 3 :here 1 :challenge 1
                               :control 2 :owner-act 2 :close 1 :upload 1 :empty 1 :react 1 :again 1}))
        [sid os] (current-state items)
        owners (keep #(when-let [o (owner-of items ended (t/person (:person %)))] o) (:seats os))
        part (pick r parts)
        stamp {:base (if (chance r 0.2) 1 0) :edition (if (chance r 0.2) 1 0) :time (between r 0 12)}
        base (fn [who place] {:n n :id [:picked who v] :who who :way (if (chance r 0.95) 7 9) :at 0
                               :key (when (chance r 0.5) (signed-key who)) :place place :stamp stamp
                               :stands [] :ends [] :cause nil :starts []})
        rights-on (fn [p pred] (filter #(and (standing? items ended (:id %)) (pred (right-of % p)))
                                       (filter #(#{:ownership :given :lent} (:kind %)) items)))
        a (case kind
            :row (let [src (or (pick r (rights-on part :write)) (pick r items))
                       who (if (and src (chance r 0.9)) (:holder src) (pick r parties))
                       cell [1 (between r 1 2)]
                       earlier (filter #(and (= :row (:kind %)) (= [:part part] (:place %)) (= cell (:slot %))) items)]
                   (assoc (base who [:part part])
                          :stands (if src [(:id src)] [])
                          :starts [(item {:id fresh :kind :row :holder who :slot cell :src (:id src)
                                          :payload [:body [:row [:value (between r 0 9)] nil nil]]
                                          :replaces (when (and (seq earlier) (chance r 0.4)) (:id (pick r earlier)))})]))
            (:give :lend :release)
            (let [src (or (pick r (rights-on part (if (= :release kind) :see :give))) (pick r (rights-on part some?)))
                  who (if src (:holder src) (pick r parties))
                  rt (or (and src (right-of src part)) {:part part :see true :write false :give false})]
              (assoc (base who [:part part])
                     :stands (if src [(:id src)] [])
                     :starts [(item {:id fresh :kind (case kind :give :given :lend :lent :release :release)
                                     :holder (case kind
                                               :give (pick r (filter t/person? parties))
                                               :lend (pick r parties)
                                               :release (or (pick r (filter t/reaction? parties)) :reaction.7))
                                     :payload [:body [:right (if (= :release kind) (assoc rt :see true :write false :give false)
                                                                 (narrower r rt))]]
                                     :src (:id src) :hangs (not= :give kind)})]))
            :end (let [x (pick r (filter #(and (#{:given :lent :release :voice :hold :lane} (:kind %))
                                               (not (some #{(:id %)} ended)))
                                         items))
                       who (if (and x (chance r 0.6)) (:holder x) (:holder (or (pick r owners) {:holder (pick r parties)})))
                       who (if (= :system who) (pick r parties) who)
                       own (owner-of items ended who)]
                   (when x
                     (assoc (base who (:place x)) :ends [(:id x)]
                            :stands (vec (keep identity [(when (and own (chance r 0.8)) (:id own))])))))
            :voice (when-let [o (pick r owners)]
                     (let [others (filter #(= :voice (:kind %)) items)
                           content (if (and (seq others) (chance r 0.6)) (second (:payload (pick r others)))
                                       (content-of (t-act-target r items)))]
                       (assoc (base (:holder o) :fixed) :stands [(:id o)] :key (signed-key (:holder o))
                              :starts [(item {:id fresh :kind :voice :holder (:holder o) :payload [:names content sid]
                                              :src (:id o) :hangs true})])))
            :here (when-let [o (pick r owners)]
                    (assoc (base (:holder o) :fixed) :stands [(:id o)] :key (signed-key (:holder o))
                           :starts [(item {:id fresh :kind :here :holder (:holder o)})]))
            :challenge (when (< 1 (count owners))
                         (let [o (pick r owners) at (pick r (remove #{o} owners))]
                           (assoc (base (:holder o) :fixed) :stands [(:id o)] :key (signed-key (:holder o))
                                  :starts [(item {:id fresh :kind :challenge :holder (:holder o)
                                                  :payload [:body [:person (t/party-n (:holder at))]]})])))
            :control (when-let [o (if (chance r 0.85) (pick r owners) (first (her-rights items ended (pick r parties))))]
                       (let [k (pick r [:rule :limit :setting])]
                         (assoc (base (:holder o) [:part part]) :stands [(:id o)]
                                :starts [(item {:id fresh :kind k :holder (:holder o) :slot [0 (if (= :rule k) (between r 0 1) 0)]
                                                :payload [:body (if (= :rule k)
                                                                  [:rule (pick r [[:vmax (between r 0 9)] [:rmax (between r 0 4)]
                                                                                  [:big (between r 0 6) (between r 0 3)]
                                                                                  [:stale (pick r [:latest :notreplaced :alllive :never])]])]
                                                                  [:num (between r 0 4)])]})])))
            (:owner-act :close)
            (when-let [o (pick r owners)]
              (let [voices (filter #(= :voice (:kind %)) items)
                    target (if (and (seq voices) (chance r 0.6))
                             (act-of-content (second (:payload (pick r voices))))
                             (t-act-target r items))]
                (merge (base (:holder o) :fixed) (select-keys target [:place :starts :ends])
                       {:key (signed-key (:holder o))
                        :stands (vec (distinct (concat (when (and sid (chance r 0.85)) [sid])
                                                       (map :id (some-of r 0.8 voices)))))})))
            :upload (let [src (pick r (rights-on part :write))
                          who (if src (:holder src) (pick r parties))]
                      (assoc (base who [:part part]) :stands (if src [(:id src)] [])
                             :starts [(item {:id fresh :kind :row :holder who :slot [1 1] :src (:id src)
                                             :payload [:body [:row [:value 1] 77 nil]]})
                                      (item {:id (inc fresh) :kind :hold :holder who :src fresh})]))
            :empty (assoc (base (pick r parties) [:part part]) :stamp (assoc stamp :edition 7))
            :react (let [cause (pick r (filter #(= :taken (:verdict %)) record))
                         rx (or (pick r (filter t/reaction? parties)) :reaction.7)
                         src (pick r (filter #(= rx (:holder %)) items))]
                     (when cause
                       {:n n :id (if (chance r 0.9) [:caused rx (:id (:act cause))] [:picked rx v]) :who rx :way 0 :at 0
                        :key nil :place (if (chance r 0.7) (:place (:act cause)) [:part (pick r parts)])
                        :stamp stamp :stands (if src [(:id src)] []) :ends []
                        :cause (when (chance r 0.95)
                                 {:act (:id (:act cause))
                                  :place (if (chance r 0.9) (:place (:act cause)) nil)
                                  :depth (if (chance r 0.9) (inc (or (some-> (:act cause) :cause :depth) 0)) (between r 0 3))})
                        :starts [(item {:id fresh :kind :row :holder rx :slot [2 fresh] :src (:id src)
                                        :payload [:body [:row [:value 1] nil nil]]})]}))
            :again (when-let [j (pick r record)]
                     (let [a (:act j)]
                       (if (chance r 0.6)
                         (assoc a :n n :stamp stamp :at (between r 0 3))
                         (assoc a :n n :starts (mapv #(assoc % :id fresh) (:starts a)))))))]
    (or a (assoc (base (pick r parties) [:part part]) :starts [(item {:id fresh :kind :here :holder (pick r parties)})]))))

(defn flaw
  "Sometimes a flaw an act should be refused for: an id that is not the
  sender's, a start that is not new, an end of a missing id, an id it stands
  on that does not stand, two items into one slot, or the wrong place."
  [r a items]
  (if-not (chance r 0.15)
    a
    (case (between r 0 5)
      0 (assoc a :id [:picked (pick r [:person.1 :person.2 :agent.9])
                      (let [x (nth (:id a) 2 0)] (if (number? x) x 0))])
      1 (if (seq (:starts a)) (assoc-in a [:starts 0 :id] (:id (pick r items))) a)
      2 (update a :ends conj 999)
      3 (update a :stands conj (pick r (concat [998] (map :id items))))
      4 (if (seq (:starts a)) (update a :starts conj (assoc (first (:starts a)) :id (+ 50 (:id (first (:starts a)))))) a)
      5 (assoc a :place (pick r [:fixed [:part 5] [:part 6] [:part 77]])))))
