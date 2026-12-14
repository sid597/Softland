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
    :max-causes        the longest chain of causes (law 44). Default nil: no
                       length is refused.
    :released?         fn of the line, the act and the place of its cause:
                       it stands on a release from there (law 45); the place
                       is nil for a cause in another lane. Default: never.
    :refuse-an-act-that-does-nothing?   default true (PASS-3 L20).
    :a-refused-act-uses-its-id?         default true (law 54; PASS-3 L25).
    :kinds             kind -> {:sits … :naming …}. `:sits` is `:part` for
                       any part, or a place; `:naming` is `:must`, `:may` or
                       `:never`. A kind with no entry sits nowhere.
    :stands?           fn of the line and an id. Default: started and not
                       ended (`softland.store.gate.live`).
    :stale-in-live?    default false (law 39).
    :base?             the line is the base. Default false.
    :editions          edition -> function, as above."
  (:refer-clojure :exclude [take])
  (:require [softland.store.gate.live :as live]
            [softland.store.record.judged :as judged]))

(def defaults
  {:made-from-cause?                 (constantly false)
   :reaction?                        (constantly false)
   :max-causes                       nil
   :released?                        (constantly false)
   :refuse-an-act-that-does-nothing? true
   :a-refused-act-uses-its-id?       true
   :kinds                            {}
   :stands?                          live/started-and-not-ended?
   :stale-in-live?                   false
   :base?                            false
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

(defn judging-point
  "A part's point is a base point and a rules edition; the fixed path's also
  the door's time. In the base, the base point is the act's own position in
  the base's line, which the gate gives it."
  [line act {:keys [base?]}]
  (let [place  (:place act)
        coords (if (= :fixed-path place) [:base :edition :time] [:base :edition])
        point  (later-of (select-keys (:stamp act) coords) (get (:reached line) place))]
    (if base?
      (if-let [position (:position act)]
        (assoc point :base position)
        (throw (ex-info "an act in the base carries no position" {:act (:id act)})))
      point)))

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
    (and (integer? chain) (<= 1 chain) (or (nil? max-causes) (<= chain max-causes)))))

(defn cause-true-to-the-line?
  "Where the line holds the act that fired the reaction, that act was taken
  and sat where the stamp says. Where it does not, the cause is in another
  lane (law 3), and the stamp names no place.

  Not checked: that the chain of the act the line holds was one shorter. The
  row of the record keeps no chain (a missing shape)."
  [line act]
  (let [{cause-act :act cause-place :place} (:cause act)
        held (judged/held line cause-act)]
    (if held
      (and (= :taken (:verdict held))
           (some? cause-place)
           (= cause-place (:place (judged/held-row line cause-act))))
      (nil? cause-place))))

(defn cause-in-its-place?
  "The act sits in the place of its cause unless it stands on a release from
  there (law 45). A cause in another lane always needs a release."
  [line act released?]
  (let [cause-place (get-in act [:cause :place])]
    (or (and (some? cause-place) (= cause-place (:place act)))
        (boolean (released? line act cause-place)))))

(defn cause-fault?
  [line act {:keys [reaction? made-from-cause? max-causes released?]}]
  (not (and (cause-sent-by-a-reaction? act reaction?)
            (or (nil? (:cause act))
                (and (made-from-cause? act)
                     (cause-chain-short-enough? act max-causes)
                     (cause-true-to-the-line? line act)
                     (cause-in-its-place? line act released?))))))

(defn sits-at? [sits place]
  (if (= :part sits)
    (and (vector? place) (= :part (first place)))
    (and (some? sits) (= sits place))))

(defn placed?
  "One act, one place (law 57): what it starts sits where its kind sits, and
  what it ends sits where the act sits. The place is not the sender's to
  choose."
  [line act kinds]
  (and (every? #(sits-at? (get-in kinds [(:kind %) :sits]) (:place act)) (:starts act))
       (every? #(= (:place act) (:place (live/item-of line %))) (:ends act))))

(defn once-per-slot?
  "An act starts at most one item into a slot."
  [act]
  (let [slots (keep #(when (some? (:slot %)) [(:kind %) (:slot %)]) (:starts act))]
    (= (count slots) (count (set slots)))))

(defn naming-kept?
  "An owner state names the state it replaces; a rule, a limit or a setting
  names none (`MACHINE.md` §7)."
  [act kinds]
  (every? (fn [{:keys [kind replaces]}]
            (case (get-in kinds [kind :naming])
              :must  (some? replaces)
              :never (nil? replaces)
              true))
          (:starts act)))

(defn code-fault [line act kinds]
  (cond
    (not (placed? line act kinds)) :place
    (not (once-per-slot? act))     :slot
    (not (naming-kept? act kinds)) :slot))

;; ---------------------------------------------------------------- the verdict and the step

(defn edition-of [editions point]
  (get editions (:edition point)))

(defn verdict
  "The act's own form and cause are asked first; then Live; then where it
  sits and what it puts in a slot; then the function of its edition."
  [line act point {:keys [refuse-an-act-that-does-nothing? kinds editions] :as in}]
  (let [lived (live/live line act in)]
    (cond
      (and refuse-an-act-that-does-nothing? (does-nothing? act)) [:refused :does-nothing]
      (cause-fault? line act in)                                [:refused :cause]
      (not (taken? lived))                                      lived
      (code-fault line act kinds)                               [:refused (code-fault line act kinds)]
      :else (if-let [judge (edition-of editions point)]
              (judge line act point)
              ;; A door stamps an edition this gate does not hold: it was
              ;; deployed after the door. Refused, so that the gate stays
              ;; total; a gate that holds the edition would judge it.
              [:refused :no-edition]))))

(defn arrive
  "What the line says to an act and what it becomes. The answer is
  `[:judged verdict]`; `[:again verdict]` for the same act under an id the
  line holds, which is not judged; or `[:used]` for another thing under it.
  An act whose id is not made from its sender is refused and uses no id."
  [line act opts]
  (let [in    (inputs opts)
        point (judging-point line act in)]
    (cond
      (not ((:made-by? in) act))
      {:line (judged/add-row line act [:refused :not-her-id] point)
       :answer [:judged [:refused :not-her-id]]}

      (judged/held line (:id act))
      (let [{:keys [digest verdict]} (judged/held line (:id act))]
        {:line line
         :answer (if (= digest (:digest act)) [:again verdict] [:used])})

      :else
      (let [v (verdict line act point in)]
        {:line (if (or (taken? v) (:a-refused-act-uses-its-id? in))
                 (judged/keep-judged (if (taken? v) (take line act point) line) act v point)
                 (judged/add-row line act v point))
         :answer [:judged v]}))))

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
