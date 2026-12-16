(ns softland.store.gate.editions
  "The frame of the gate: what happens to every act that arrives, before and
  after it is judged (laws 1 to 9, 39, 42, 44, 45, 54, 57). Pure code. It
  reads no clock, takes no random number and reads no other lane: nothing
  but the acts in their order and their stamps goes into a verdict.

  Each place keeps a clock: the newest point it has judged by. An act is
  judged at the later of its own stamp and its place's clock, coordinate by
  coordinate, and in the base at its own position (law 7). It is judged by
  the function of the rules edition of that point (law 6): `:editions` maps
  an edition to a function of the line, the act and the point that returns
  `:taken` or `[:refused <word>]`. An entry is never edited; a new edition
  is a new entry. That function holds the other two verdict functions
  (standing; a limit, a rule or a close), which are not this namespace's.

  The inputs. Each is a matter that is not decided, with its default:

    :made-by?          fn of an act: its id is made from its sender (law 54).
                       No default: the bytes of an act id are not chosen.
    :made-from-cause?  fn of an act: its id is made from its cause (law 42).
                       Default: none is.
    :reaction?         fn of a party: it is a stored reaction. Default: none is.
    :max-causes        the longest chain of causes (law 44), a number.
                       Default 8, the machine's `code.maxCauses` in
                       `Table.v3` (a session's number: no law gives one).
    :released?         fn of the line, the act and the place of its cause:
                       it stands on a release from there (law 45). A cause
                       in another lane is refused, release or not (law 45,
                       fourth pass: a write into another lane goes as an
                       intent). Default: never.
    :refuse-an-act-that-does-nothing?   default true (PASS-3 L20).

  Not an input: a refused act uses up its id (laws 2 and 54, PASS-3 L25),
  and a gate that meets a rules edition it does not hold stops its line
  (laws 4 and 6, PASS-3 L31), see `arrive`.
    :kinds             kind -> {:sits … :naming …}. `:sits` is `:part` for
                       any part, or a place; `:naming` is `:must`, `:may` or
                       `:never`. A kind with no entry sits nowhere.
    :stands?           fn of the line and an id. Default: started and not
                       ended (`softland.store.gate.live`).
    :outside           fn of the line, the act and its judging point: the
                       ids of the base the sender stands on in a draft lane
                       (law 55), read from the base's record at the point's
                       base. Live lets such an id through while the line
                       has not started it. Default: none.
    :names-hers?       fn of the line, the act and those outside ids: each id
                       the act names as a source, as the item it replaces or
                       as an item it ends is one she may see (law 59: refused
                       in the same words as one that is not there, so as
                       Live). What she may see is standing's, not the line's.
                       Default: every act.
    :voice-counts?     fn of the line, the act and an id it stands on: false
                       only for a voice of another that does not name this
                       act's content (law 59, \"the voices it counts\"); asked
                       with Live. Default: every voice.
    :record-of         fn of a place: whose record it is, or nil. A kind
                       that `:sits :a-persons-record` sits in its holder's
                       record (or, with `:whose :sender` in its entry, the
                       sender's). Default: `[:record who]` is who's.
    :anyones-kinds    the kinds an act stands on whoever holds them (law
                       59). Default: an owner state and a voice.
    :stale-in-live?    default false (law 39).
    :base?             the line is the base. Default false.
    :lane              the lane's number, for a lane's line (law 54, edition
                       4's D2). Default nil: the line does not say which it
                       is, and holds the lane of the first act it took under
                       a picked id.
    :base-lane         the lane a picked id of the base holds: one constant
                       of the code. Default 0.
    :id-lane           fn of an act id: the lane its picked id holds, nil for
                       a caused id. Default: none holds one, so the frame asks
                       no lane.
    :kind-words        the table's words for the kinds the deploy's lock
                       reads (laws 16, 23, 56): `:key`, `:sign-in-way`,
                       `:ownership`, `:owner-state`, each a set.
    :points-on-change? a base point counts only the base's taken acts that
                       changed its policy or a person's record (law 7).
                       Default true; false gives a point to every arrival.
    :changes-the-policy?  fn of the line before and after and the act: a
                       taken base act that sits elsewhere changed what the
                       policy holds (the machine's B2a). Default: never.
    :editions          edition -> function, as above.

  The base's point is the line's: a base act is judged at the newest base
  point that exists (law 5, edition 4's D10), counted by the line as
  `:points`."
  (:refer-clojure :exclude [take])
  (:require [softland.store.gate.live :as live]
            [softland.store.record.judged :as judged]))

(def defaults
  {:made-from-cause?                 (constantly false)
   :reaction?                        (constantly false)
   :max-causes                       8
   :released?                        (constantly false)
   :refuse-an-act-that-does-nothing? true
   :kinds                            {}
   :stands?                          live/started-and-not-ended?
   :stale-in-live?                   false
   :outside                          (constantly #{})
   :names-hers?                      (constantly true)
   :voice-counts?                    (constantly true)
   :record-of                        (fn [place] (when (and (vector? place) (= :record (first place)))
                                                   (second place)))
   :base?                           false
   :lane                             nil
   :base-lane                        0
   :id-lane                          (constantly nil)
   :kind-words                       {:key         #{:key}
                                      :sign-in-way #{:sign-in-way :signinway}
                                      :ownership   #{:ownership}
                                      :owner-state #{:owner-state :ownerstate}}
   :points-on-change?                true
   :changes-the-policy?              (constantly false)
   :editions                         {}})

(defn inputs [opts]
  (when-not (:made-by? opts)
    (throw (ex-info "the input :made-by? is missing" {})))
  (merge defaults opts))

;; ---------------------------------------------------------------- clocks

(defn later-of
  "Coordinate by coordinate. A coordinate that one side lacks is the other's."
  [a b]
  (merge-with max a b))

(defn base-point
  "The newest base point that exists (law 5: \"It stamps only a base point
  that exists\"; edition 4's D10): the base's first point, 0, is its empty
  policy, and each later one is added by an act `adds-a-point?` names."
  [line]
  (or (:points line) 0))

(defn judging-point
  "A part's point is a base point and a rules edition; the fixed path's also
  the door's time. In the base, an act is judged at its own position (law
  7): the newest base point that exists, never one past it."
  [line act {:keys [base?]}]
  (let [place  (:place act)
        coords (if (= :fixed-path place) [:base :edition :time] [:base :edition])
        point  (later-of (select-keys (:stamp act) coords) (get (:reached line) place))]
    (if base?
      (assoc point :base (base-point line))
      point)))

(defn adds-a-point?
  "A base act that adds a point (law 7: \"A base point counts the base's
  taken acts that changed its policy or a person's record\"): taken, and it
  sits in the policy or a person's record, or changed what the policy holds
  wherever it sits. With `:points-on-change?` off, every arrival adds one."
  [before after act verdict {:keys [points-on-change? record-of changes-the-policy?]}]
  (or (not points-on-change?)
      (and (= :taken verdict)
           (or (= :policy (:place act))
               (some? (record-of (:place act)))
               (boolean (changes-the-policy? before after act))))))

(defn move-clock
  "No clock goes back."
  [reached place point]
  (update reached place later-of point))

(defn taken? [verdict] (= :taken verdict))

(defn take
  "A taken act starts its items, ends what it names and moves its own place's
  clock to its judging point."
  [line act point]
  (-> line
      (update :started into (map #(assoc % :place (:place act) :judged-at point)) (:starts act))
      (update :ended into (:ends act))
      (update :reached move-clock (:place act) point)))

;; ---------------------------------------------------------------- the code's checks

(defn does-nothing? [act]
  (and (empty? (:starts act)) (empty? (:ends act))))

(defn cause-sent-by-a-reaction?
  "An act with a cause is sent by a stored reaction, and a stored reaction's
  act carries one (law 42)."
  [act reaction?]
  (= (some? (:cause act)) (boolean (reaction? (:sender act)))))

(defn cause-chain-short-enough? [act max-causes]
  (let [chain (get-in act [:cause :chain])]
    (and (integer? chain) (<= 1 chain) (<= chain max-causes))))

(defn cause-true-to-the-line?
  "Where the line holds the act that fired the reaction, that act was taken,
  sat where the stamp says, and its chain was one shorter (law 44). Where it
  does not, the cause is in another lane (law 3), and the stamp names no
  place. An act with no cause is true to any line."
  [line act]
  (let [{cause-act :act cause-place :place chain :chain} (:cause act)
        held (when (:cause act) (judged/held line cause-act))]
    (cond
      (nil? (:cause act)) true
      held (let [row (judged/held-row line cause-act)]
             (and (= :taken (:verdict held))
                  (some? cause-place)
                  (= cause-place (:place row))
                  (= chain (inc (judged/chain-of row)))))
      :else (nil? cause-place))))

(defn cause-in-its-place?
  "The act sits in the place of its cause unless it stands on a release from
  there (law 45). A cause in another lane is refused, release or not (law 45,
  fourth pass): a write into another lane goes as an intent."
  [line act released?]
  (let [cause-place (get-in act [:cause :place])]
    (and (some? cause-place)
         (or (= cause-place (:place act))
             (boolean (released? line act cause-place))))))

(defn cause-untrue-to-the-record?
  "A stored reaction's act whose cause is not true to the line's record. The
  step asks it before any verdict function, as it asks the record of ids;
  only a stored reaction's cause is held against the record."
  [line act reaction?]
  (and (some? (:cause act))
       (boolean (reaction? (:sender act)))
       (not (cause-true-to-the-line? line act))))

(defn cause-fault?
  "The cause as standing asks it: sent by a stored reaction, its id made from
  its cause, its chain within the maximum, in the place of its cause."
  [line act {:keys [reaction? made-from-cause? max-causes released?]}]
  (not (and (cause-sent-by-a-reaction? act reaction?)
            (or (nil? (:cause act))
                (and (made-from-cause? act)
                     (cause-chain-short-enough? act max-causes)
                     (cause-in-its-place? line act released?))))))

(defn sits-at?
  "`:part` admits any part and `:a-persons-record` any person's record, as
  the machine's `Sits.admits`; whose record is `placed?`'s question. Another
  word admits the place it names."
  [sits place record-of]
  (case sits
    :part             (and (vector? place) (= :part (first place)))
    :a-persons-record (some? (record-of place))
    :anywhere         true
    (and (some? sits) (= sits place))))

(defn lends-only-from-its-source?
  "A lend of a hand or of the right to make lanes, which are not rights on a
  part, sits only where what it lends sits: the base's policy, or her record
  (laws 56, 57; the machine's C2). A lend of a right on a part sits where its
  kind sits, or, hung, where it is lent from."
  [st]
  (and (= :lent (:kind st))
       (let [[pk body] (:holds st)]
         (not (and (= :body pk) (vector? body) (= :right (first body)))))))

(defn end-placed?
  "What an act ends sits where the act sits, or anywhere when its kind sits
  `:anywhere` (the machine's `placed`)."
  [line act kinds id]
  (let [it (live/item-of line id)]
    (or (= :anywhere (:sits (get kinds (:kind it))))
        (= (:place act) (:place it)))))

(defn placed?
  "One act, one place (law 57): what it starts sits where its kind sits, or,
  for a lend that hangs, where what it is lent from sits; a lend of a hand
  or of the right to make lanes only there; and what it ends sits where the
  act sits, or anywhere when its kind sits `:anywhere`. A kind of a person's record sits in its holder's record (the
  core's C6, no fallback to the sender), or the sender's where its entry
  says `:whose :sender` (\"agent n is hers\"). A narrowing sits where the
  permission it narrows sits (law 57). The place is not the sender's to
  choose."
  [line act kinds record-of]
  (let [src-here? (fn [st] (and (some? (:src st))
                                (= (:place act) (:place (live/item-of line (:src st))))))]
    (and (every? (fn [st]
                   (let [{:keys [sits whose]} (get kinds (:kind st))]
                     (and (if (lends-only-from-its-source? st)
                            (src-here? st)
                            (or (sits-at? sits (:place act) record-of)
                                (and (:hangs st) (src-here? st))))
                          (or (not= :narrowing (:kind st)) (src-here? st))
                          (or (not= :a-persons-record sits)
                              (= (record-of (:place act))
                                 (if (= :sender whose) (:sender act) (:holder st)))))))
                 (:starts act))
         (every? #(end-placed? line act kinds %) (:ends act)))))

(defn once-per-slot?
  "An act starts at most one item into a slot."
  [act]
  (let [slots (keep #(when (some? (:slot %)) [(:kind %) (:slot %)]) (:starts act))]
    (= (count slots) (count (set slots)))))

(defn makes-a-lane?
  "The act makes a lane: it starts the lane (an item of kind `:lane`)."
  [act]
  (boolean (some #(= :lane (:kind %)) (:starts act))))

(defn slot-empty?
  "The line holds no item of this kind in this slot of the act's place."
  [line act {:keys [kind slot]}]
  (not (some #(and (= kind (:kind %)) (= slot (:slot %)) (= (:place act) (:place %)))
             (:started line))))

(defn- kind-is? [in word item]
  (contains? (get-in in [:kind-words word]) (:kind item)))

(defn deploy-open?
  "The deploy's lock (law 23), read from the line, never from the base's
  record: open while this line is the base and has never started a sign-in
  way (`:started` keeps an ended way). The machine's `State.deployOpen`."
  [line {:keys [base?] :as in}]
  (and (boolean base?) (not-any? #(kind-is? in :sign-in-way %) (:started line))))

(defn first-owner
  "The base's first owner: the holder of the first item the base's line
  started, if that item is a key (`State.firstOwner`)."
  [line {:keys [base?] :as in}]
  (when base?
    (when-let [it (first (:started line))]
      (when (kind-is? in :key it) (:holder it)))))

(defn first-seat?
  "The base's first owner act (laws 16, 23, 56; edition 4's D1): with the
  deploy's lock open, at a line with nothing on its fixed path, the base's
  first owner sends one act that ends nothing and starts one ownership held
  by her and one owner state. Whom the owner state seats is the edition's
  to ask (the machine's `firstSeat`); the frame only lets its owner state
  name none."
  [line act in]
  (let [starts (:starts act)
        owns   (filter #(kind-is? in :ownership %) starts)
        states (filter #(kind-is? in :owner-state %) starts)]
    (and (deploy-open? line in)
         (some? (first-owner line in))
         (= (first-owner line in) (:sender act))
         (not-any? #(= :fixed-path (:place %)) (:started line))
         (empty? (:ends act))
         (= 2 (count starts))
         (= 1 (count owns) (count states))
         (= (:sender act) (:holder (first owns))))))

(defn naming-kept?
  "An owner state names the state it replaces; a rule, a limit or a setting
  names none (`MACHINE.md` §7). A lane is born with its first owner state
  (law 55), and the base with its own in its first owner's act at deploy
  (laws 16, 23, 56): in such an act, an owner state into an empty slot names
  none, since there is none to replace."
  [line act {:keys [kinds] :as in}]
  (every? (fn [{:keys [kind replaces] :as st}]
            (case (get-in kinds [kind :naming])
              :must  (or (some? replaces)
                         (and (or (makes-a-lane? act) (first-seat? line act in))
                              (slot-empty? line act st)))
              :never (nil? replaces)
              true))
          (:starts act)))

(defn code-fault
  "The code's own checks of the act's form, asked of every act whatever its
  edition (`MACHINE.md` §6: the code is the first refuser at every level)."
  [line act {:keys [refuse-an-act-that-does-nothing?] :as in}]
  (cond
    (and refuse-an-act-that-does-nothing? (does-nothing? act)) :does-nothing
    (not (once-per-slot? act))          :slot
    (not (naming-kept? line act in))    :slot))

(defn line-lane
  "The lane this line's picked ids hold (law 54, edition 4's D2): the base's
  constant, a lane's own number, or, for a line that does not say which it
  is, the lane of the first act it took under a picked id."
  [line {:keys [base? lane base-lane id-lane]}]
  (cond
    base?         base-lane
    (some? lane)  lane
    :else         (some (fn [row] (when (= :taken (:verdict row)) (id-lane (:act row))))
                        (:record line))))

(defn lane-fault?
  "A picked id that holds another lane than the line's (law 54: \"one hash
  of the sender, the lane and the value she picks\"). A caused id holds none
  and is not asked."
  [line act {:keys [id-lane] :as in}]
  (let [x (id-lane (:id act))
        y (line-lane line in)]
    (and (some? x) (some? y) (not= x y))))

;; ---------------------------------------------------------------- the verdict and the step

(defn names-only-hers?
  "What the judge's Live asks beside the line's (law 59): every id she names
  is one she may see, and every voice of another she stands on names this
  act's content. Standing answers both (`:names-hers?`, `:voice-counts?`)."
  [line act outside-ids {:keys [names-hers? voice-counts?]}]
  (and (names-hers? line act outside-ids)
       (every? #(voice-counts? line act %) (:stands-on act))))

(defn edition-of [editions point]
  (get editions (:edition point)))

(defn verdict
  "In the order of `MACHINE.md` §5: Live first; then the two parts of
  standing this frame reads, where the act sits (a misplaced act is refused
  in the code's name) and its cause; then the function of its edition, which
  holds the rest of standing and the refusers. The code's own checks of the
  act's form are the first refuser, so an edition's function asks them
  before its other refusers; the frame asks them again of an act the edition
  takes, so that no edition takes what the code refuses."
  [line act point {:keys [kinds editions record-of] :as in}]
  (let [outside-ids (set ((:outside in) line act point))
        lived (live/live line act (assoc in :outside-ids outside-ids))]
    (cond
      (not (taken? lived))         lived
      ;; what the judge's Live reads beside the line's Live (law 59): an id
      ;; she may not see is answered as one that is not there
      (not (names-only-hers? line act outside-ids in)) [:refused :live]
      (not (placed? line act kinds record-of)) [:refused :place]
      (cause-fault? line act in)   [:refused :cause]
      :else
      (if-let [judge (edition-of editions point)]
        (let [v (judge line act point)]
          (if-let [w (and (taken? v) (code-fault line act in))]
            [:refused w]
            v))
        ;; Not a verdict: `arrive` stops the line before it asks this.
        [:stopped (:edition point)]))))

(defn stopped
  "What a line stopped on: `{:id … :edition …}`, or nil."
  [line]
  (:stopped line))

(defn arrive
  "What the line says to an act and what it becomes. The answer is
  `[:judged verdict]`; `[:again verdict]` for the same act under an id the
  line holds, which is not judged; or `[:used]` for another thing under it.
  An act whose id is not made from its sender is refused and uses no id. A
  stored reaction's act whose cause is not true to the record is refused
  before any verdict function, as the record is read first.

  An act whose judging point names a rules edition this gate does not hold
  stops the line (laws 4 and 6, PASS-3 L31): it is not judged, no row is
  kept, no id is used, and the answer is `[:stopped <edition>]`. A gate that
  refused it would answer otherwise once deployed with the edition, and a
  second run must give the same record (law 2). The stopped line answers
  every later act the same and changes nothing, until the act it stopped on
  arrives again to a gate that holds the edition; then it goes on from that
  act.

  The record is read before the lane (law 54; the machine's `Line.answer`):
  an act under an id the line holds is answered whatever its lane; any other
  act whose picked id holds another lane than the line's is judged refused
  in the code's name, `[:refused :lane]`, and uses its id, whatever its
  edition. In the base, an arrival that `adds-a-point?` adds the base's
  next point after it (law 7)."
  [line act opts]
  (let [in    (inputs opts)
        line  (if (and (stopped line) (= (:id act) (:id (stopped line))))
                (dissoc line :stopped)
                line)
        point (judging-point line act in)
        out   (cond
                (stopped line)
                {:line line :answer [:stopped (:edition (stopped line))]}

                (not ((:made-by? in) act))
                {:line (judged/add-row line act [:refused :not-her-id] point)
                 :answer [:judged [:refused :not-her-id]]}

                (judged/held line (:id act))
                (let [{:keys [digest verdict]} (judged/held line (:id act))]
                  {:line line
                   :answer (if (= digest (:digest act)) [:again verdict] [:used])})

                (lane-fault? line act in)
                {:line   (judged/keep-judged line act [:refused :lane] point)
                 :answer [:judged [:refused :lane]]}

                (nil? (edition-of (:editions in) point))
                {:line   (assoc line :stopped {:id (:id act) :edition (:edition point)})
                 :answer [:stopped (:edition point)]}

                :else
                (let [v (if (cause-untrue-to-the-record? line act (:reaction? in))
                          [:refused :cause]
                          (verdict line act point in))]
                  {:line   (judged/keep-judged (if (taken? v) (take line act point) line) act v point)
                   :answer [:judged v]}))
        [k v] (:answer out)]
    (if (and (:base? in) (not= :stopped k)
             (adds-a-point? line (:line out) act (when (= :judged k) v) in))
      (update-in out [:line :points] (fnil inc 0))
      out)))

(defn step [line act opts]
  (:line (arrive line act opts)))

(defn run
  [line acts opts]
  (reduce #(step %1 %2 opts) line acts))

(defn replay
  "Started, ended and reached rebuilt from the acts and a line's kept
  verdicts, judging nothing: each act whose id the line holds as taken, with
  its digest, is taken once, at the point its row keeps."
  [start kept acts]
  (first
   (reduce (fn [[line done] act]
             (let [id  (:id act)
                   row (judged/held-row kept id)]
               (if (and row (not (done id)) (taken? (:verdict row)) (= (:digest act) (:digest row)))
                 [(take line act (:judged-at row)) (conj done id)]
                 [line done])))
           [(select-keys start [:started :ended :reached]) #{}]
           acts)))
