(ns softland.compare.conform.c
  "Build C (`path2/voices`) against the machine: is this owner state lawful,
  does this set of owners reach T, the two ways of writing the silence rule,
  has her time run out, is this act that takes T backed.

  The machine's side (`proofs/Conform/Ask.lean`): `lawfulState`,
  `Family.weighted`, `Family.silence` and `Family.pageRule` on the owner
  state's weights, `timedOut` for the person of a seat of the current owner
  state, and for an act that takes T `tBacked` at its judging point with every
  voice it cites standing.

  C's inputs, set to `Table.v3`: `:wins?` the weights against T (the table's
  families are weighted); `:answers :here-or-voice` (`anyFixedActAnswers` off,
  `anyVoiceAnswers` on); `:voice-dies-with-its-state?` on
  (`voiceDiesWithState`); `:voice-can-be-taken-back?` on (a voice's row is
  ended by its holder); `:voice-can-be-lent?` off (a voice is started by
  herself); `:first-key-means :first-ever` (`firstKeyEver`); `:close-takes` at
  its default, which is what `closedTakesSilence` and the levels of a challenge
  and an \"I am here\" let through; `:signed-in?` and `:holds-a-key?` read
  from the case's policy. No field of the machine stands behind `:margin`
  (kept at 0, the law as written), `:may-send?` (anyone), `:borrows-from?`
  (never) or `:base?` (a lane).

  C keeps an ownership as a seat of the owner state, not as an item, so the
  ownership items of a case are left out of C's forms, and so are the
  ownerships that an owner act starts; a challenge names the ownership of the
  person it is against, in the owner state that was current when it was
  taken."
  (:require [softland.compare.conform.engine :as engine]
            [softland.compare.conform.gen :as g]
            [softland.compare.conform.text :as t]
            [softland.store.gate.silence :as silence]
            [softland.store.gate.voices :as voices]))

;; ------------------------------------------------------------- C's forms

(defn c-place [pl] (if (= :fixed pl) :fixed-path pl))

(defn c-holds [os]
  {:seats (mapv (fn [s] {:ownership (:id s) :person (t/person (:person s)) :weight (:weight s)}) (:seats os))
   :T (:T os) :timer (when (:timer os) {:set-time (:timer os)}) :signatures (boolean (:signatures os))})

(def c-kind {:ownerstate :owner-state :lane :open :key :signing-key :vault :vault-entry})

(defn c-body [[k a :as b]]
  (case k
    :owners (c-holds a)
    b))

(declare c-content)

(defn c-start [st]
  (let [[pk a b] (:payload st)]
    (cond-> {:id (:id st) :kind (get c-kind (:kind st) (:kind st)) :holder (:holder st)
             :slot (:slot st) :src (:src st) :hangs (:hangs st)}
      (:replaces st) (assoc :replaces (:replaces st))
      true (assoc :holds (case pk
                           :names {:given-under b :agrees-to (c-content a) :signed? true}
                           :body (c-body a)
                           (c-body (:payload st)))))))

(defn c-content [content]
  {:place (c-place (:place content))
   :starts (vec (map c-start (remove #(= :ownership (:kind %)) (:starts content))))
   :ends (set (:ends content))})

(defn- state-before
  "The owner state current just before item `i` of `items`."
  [items i]
  (g/current-state (subvec (vec items) 0 i)))

(defn c-item [items i it]
  (let [base {:id (:id it) :kind (get c-kind (:kind it) (:kind it)) :holder (:holder it)
              :place (c-place (:place it)) :judged-at (:stamp it)}]
    (case (:kind it)
      :ownerstate (assoc base :replaces (:replaces it) :holds (c-holds (second (second (:payload it)))))
      :voice (let [[_ content under] (:payload it)]
               (assoc base :holds {:given-under under :agrees-to (c-content content) :signed? true}))
      :challenge (let [p (second (second (:payload it)))
                       [_ os] (state-before items i)
                       seat (some #(when (= p (:person %)) %) (:seats os))]
                   (assoc base :holds {:against (if seat (:id seat) [:no-seat p])}))
      base)))

(defn judged [c]
  {:started (vec (keep-indexed (fn [i it] (when-not (= :ownership (:kind it)) (c-item (:items c) i it))) (:items c)))
   :ended (set (:ended c))
   :reached (into {} (map (fn [[pl st]] [(c-place pl) st])) (:reached c))})

(defn c-act
  "C's form of an act. With the line's items, a challenge names the ownership
  of the person it is against in the current owner state, as C's challenge
  does."
  ([a] (c-act a nil))
  ([a items]
   (let [[_ os] (when items (g/current-state items))
         against (fn [p] (or (some #(when (= p (:person %)) (:id %)) (:seats os)) [:no-seat p]))]
     {:id (:id a) :sender (:who a) :place (c-place (:place a)) :stamp (:stamp a) :signed? true
      :starts (vec (map (fn [st] (let [x (c-start st)]
                                   (if (and items (= :challenge (:kind st)))
                                     (assoc x :holds {:against (against (second (second (:payload st))))})
                                     x)))
                        (remove #(= :ownership (:kind %)) (:starts a))))
      :ends (set (:ends a))
      ;; law 59: what the act names that it stands on, an input of the act itself
      :stands (set (:stands a))})))

(defn opts [c]
  (let [p (first (:policies c))]
    (merge voices/defaults
           {:signed-in? (fn [x] (boolean (some #{(t/party-n x)} (:signedin p))))
            :holds-a-key? (fn [x] (boolean (some #(= (t/party-n x) (first %)) (:keys p))))})))

(defn act-of [c n] (some #(when (= n (:n %)) %) (:acts c)))

(defn- parse-os [w] (second (t/parse-body w)))
(defn- ids [w] (t/parse-nats w))

(defn answers [c _lean]
  (let [o (opts c) j (judged c)]
    (into {}
          (for [[tag q & args] (:questions c)]
            [tag
             (case q
               "lawful" {:answer (str (voices/lawful-state? o (c-holds (parse-os (first args)))))
                         :why (voices/unlawful o (c-holds (parse-os (first args))))}
               "wins" {:answer (str (voices/weights-reach-T? (c-holds (parse-os (first args))) (set (ids (second args)))))}
               "silence" (let [[os out s] args]
                           {:answer (str (silence/silence-wins? voices/weights-reach-T? (c-holds (parse-os os))
                                                                (set (ids out)) (set (ids s))))})
               "page" (let [[os out s] args]
                        {:answer (str (silence/law-21-wins? (c-holds (parse-os os)) (set (ids out)) (set (ids s))))})
               "timedout" (let [[o' now] args
                                holds (:holds (voices/current-owner-state j))]
                            {:answer (str (boolean (and holds (silence/timed-out? o (:started j) holds (parse-long o')
                                                                                   (t/parse-stamp now)))))})
               "tbacked" (let [a (c-act (act-of c (parse-long (first args))))
                               ctx (voices/context o j a)]
                           {:answer (str (boolean (if (= :owner-act (:kind ctx))
                                                    (voices/owner-act-backed? ctx)
                                                    (voices/backed? o j a))))}))]))))

;; ------------------------------------------------------- what a T-act rests on

(defn- voice-facts
  "For drawing and sorting only: of the voices in the case, which agree to the
  act's content under the current owner state from a seat of it and stand."
  [c a]
  (let [items (:items c)
        [sid os] (g/current-state items)
        content (g/content-of a)
        valid? (fn [it] (and (= :voice (:kind it)) (= content (second (:payload it))) (= sid (nth (:payload it) 2))
                             (some #(= (:src it) (:id %)) (:seats os))
                             (g/standing? items (:ended c) (:id it))))
        cited (keep #(g/by-id items %) (:stands a))
        cited-voices (filter #(= :voice (:kind %)) cited)]
    {:all-cited-valid (every? valid? cited-voices)
     :cites-every-valid (= (set (map :id (filter valid? items))) (set (map :id (filter valid? cited-voices))))}))

(defn kind [d]
  (case (first (:q d))
    "tbacked" (let [c (:case d) a (act-of c (parse-long (second (:q d))))
                    f (voice-facts c a)]
                ["tbacked" (:lean d) (:build d)
                 (if (some #(= :ownerstate (:kind %)) (:starts a)) :owner-act :close)
                 (if (some #{(first (g/current-state (:items c)))} (:stands a)) :on-state :not-on-state)
                 (:all-cited-valid f) (:cites-every-valid f)])
    "lawful" ["lawful" (:lean d) (:build d) (:why d)]
    [(first (:q d)) (:lean d) (:build d)]))

;; -------------------------------------------------------------- the cases

(defn- random-owners [r]
  (let [k (g/between r 1 4)
        ps (vec (repeatedly k #(g/between r 1 4)))]
    {:seats (vec (map-indexed (fn [i p] {:id (+ 101 i) :person p :weight (g/between r 0 4)}) ps))
     :T (g/between r 0 9) :timer (when (g/chance r 0.3) (g/between r 1 9)) :signatures (g/chance r 0.2)}))

(defn- lawful-owners [r]
  (let [persons (g/shuffle-with r [1 2 3 4])
        k (g/between r 1 4)
        seats (mapv (fn [i] {:id (+ 101 i) :person (nth persons i) :weight (g/between r 1 5)}) (range k))]
    {:seats seats :T (or (g/lawful-T r seats) (g/between r 1 9)) :timer nil :signatures false}))

(defn one-case [r i]
  (let [persons (vec (take (g/between r 2 3) (g/shuffle-with r [1 2 3 4])))
        st (g/lane-state r {:w {:voice 5 :challenge 4 :here 2 :owners 2 :given 1 :hold 1 :row 1}
                            :n (g/between r 6 12) :parts [5 6] :persons persons :others [] :time? true})
        st (g/end-some r st 0.15)
        items (:items st)
        [sid os] (g/current-state items)
        reached (g/clocks r items)
        fixed-time (or (some (fn [[pl s]] (when (= :fixed pl) (:time s))) reached) 0)
        voices (filter #(= :voice (:kind %)) items)
        target (if (and (seq voices) (g/chance r 0.75))
                 (g/act-of-content (second (:payload (g/pick r voices))))
                 (#'g/t-act-target r items))
        sender (t/person (:person (g/pick r (:seats os))))
        act (assoc target :n 1 :id [:picked sender 700] :who sender :way 7 :key nil :cause nil
                   :stamp {:base 0 :edition 0 :time (+ fixed-time (g/between r 0 15))}
                   :stands (vec (distinct (concat (when (and sid (g/chance r 0.9)) [sid])
                                                  (map :id (g/some-of r 0.75 voices))))))
        lw (lawful-owners r)
        anyo (if (g/chance r 0.5) (random-owners r) lw)
        seat-ids (map :id (:seats lw))
        sub (fn [] (t/nats-text (g/some-of r 0.5 seat-ids)))]
    {:name (str "c" i) :items items :ended (:ended st) :reached reached :policies [(g/policy r)]
     :acts [act] :record []
     :questions (vec (concat
                      [["l" "lawful" (t/owners-text anyo)]
                       ["w" "wins" (t/owners-text lw) (sub)]
                       ["si" "silence" (t/owners-text lw) (sub) (sub)]
                       ["pg" "page" (t/owners-text lw) (sub) (sub)]]
                      (for [s (:seats os)]
                        [(str "t" (:id s)) "timedout" (str (:id s))
                         (t/stamp-text {:base 0 :edition 0 :time (+ fixed-time (g/between r 0 15))})])
                      [["tb" "tbacked" "1"]]))}))

(defn cases [seed n]
  (let [r (g/rng seed)] (mapv #(one-case r %) (range n))))

(defn smaller [c tag]
  (let [c (engine/keep-question c tag)
        c (if (= "tb" tag) c (assoc c :acts []))]
    (concat
     (engine/sound-smaller c g/pol0)
     ;; an act cites one voice fewer
     (for [a (:acts c) i (range (count (:stands a)))]
       (update c :acts (fn [as] (mapv #(update % :stands (fn [s] (vec (concat (subvec s 0 i) (subvec s (inc i)))))) as)))))))

(def causes
  [[:owner-act-off-state "an owner act that does not stand on the current owner state: the machine refuses it (MACHINE.md section 5: it stands on the state and names it); C asks only that it names the state (law 17)"]
   [:cited-voice-not-for-it "the act cites a voice that does not agree to it under the current owner state (dead, or for another act): the machine refuses the act; C counts the live voices that name it (law 53)"]
   [:uncited-voices "a live voice that agrees to the act is not among what it cites: C counts it (law 53, \"the live voices that name it\"), the machine counts only the voices the act cites"]
   [:reseated "a challenge against a person who was removed and seated again: the machine holds the challenge against the person, C against the ownership she held when it was taken"]
   [:other "fits none of the causes above"]])

(defn cause [d]
  (let [[q _ _ kind' on-state? all-valid? every-valid?] (kind d)]
    (case q
      "tbacked" (cond (and (= :owner-act kind') (= :not-on-state on-state?)) :owner-act-off-state
                      (not all-valid?) :cited-voice-not-for-it
                      (not every-valid?) :uncited-voices
                      :else :other)
      "timedout" (let [c (:case d)
                       seat (parse-long (second (:q d)))
                       [_ os] (g/current-state (:items c))
                       person (some #(when (= seat (:id %)) (:person %)) (:seats os))
                       pos (fn [pred] (first (keep-indexed (fn [i it] (when (pred it) i)) (:items c))))
                       challenged (pos #(and (= :challenge (:kind %)) (= [:body [:person person]] (:payload %))))
                       seated (pos #(= seat (:id %)))]
                   (if (and challenged seated (< challenged seated)) :reseated :other))
      :other)))

(def side {:cases cases :answers answers :kind kind :smaller smaller :cause cause :causes causes})
