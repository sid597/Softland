(ns softland.store.door.words
  "Everything that the door says to a maker, declared as data: the door's own
  eleven words, the four answers, and the two acks. Pure code.

  A word says what the door could not do. It is no judgment of the act: a
  gate judges an act, and a gate's refusal is in the record. A word is kept
  in no record.

  No other result of the door holds `:could-not`. A word holds no `:answer`
  and no `:reason`, so it can never be read as a gate's refusal, and it
  carries no word of a gate: a maker learns a gate's reason from the answer
  of her act, and from nothing else. No word of this namespace is a gate's
  reason word or the word of a stray, and the door's proof holds that
  (`softland.store.door-proof`).")

(def words
  "The door's own eleven words. Each reads after \"the door could not\".
  `:appended` is said of the maker's own act: nothing was appended for it,
  or the door does not know whether the depot holds it.

  Why eleven. One word names one thing that the door could not do. With
  fewer words a maker would have to read a second word inside the first to
  learn what to do next. Where in the maker's thing the door stopped is no
  word of its own: it is carried as data, under `:at`, and which ceiling
  under `:ceiling`."
  {:find-the-module
   {:from     #{:open}
    :says     "the cluster gave no depot or no query of the module under that name; no door is opened"
    :appended :nothing}

   :read-the-act
   {:from     #{:send-act :send-acts}
    :says     "the thing is no plain map, it threw while the door read it or took its digest, a string or keyword in it holds half of a surrogate pair alone, which has no UTF-8 and which a depot would keep with `?` in its place, or a keyword in it does not read back as itself, which a depot could give back as another keyword"
    :appended :nothing}

   :add-its-parts
   {:from     #{:send-act :send-acts}
    :says     "the thing already holds a part that the door stamps, :act-id, :door-time, :rules-edition, :base-point or :signed-in; the door writes over nothing"
    :appended :nothing}

   :fit-the-ceilings
   {:from     #{:send-act :send-acts}
    :says     "the thing is over a ceiling of the code, which `:ceiling` names (softland.store.door.ceilings); it is turned away, no digest of it is taken, and it is not an act (law 49)"
    :appended :nothing}

   :take-its-based-on
   {:from     #{:send-act :send-acts}
    :says     "the thing's :based-on is not a map from a 16-byte id to a whole number from 0 to 2^62 - 1 (law 39); a depot keeps what is appended for good, and no gate reads :based-on"
    :appended :nothing}

   :make-an-act-id
   {:from     #{:send-act :send-acts}
    :says     "no act id can be made from the thing: its :who is no id within the ceiling, or its :lane or its :pick is no UUID; `:at` names the part"
    :appended :nothing}

   :stamp-the-sign-in
   {:from     #{:send-act :send-acts}
    :says     "the sign-in outcome that the caller gave is not one: who signed in, the id of the sign-in way or :deploy, and a base point"
    :appended :nothing}

   :stamp-the-base-point
   {:from     #{:send-act :send-acts}
    :says     "the door was opened with no function for the base point, or it threw, or it gave no whole number not below zero, for the act's lane"
    :appended :nothing}

   :read-the-lanes-depot
   {:from     #{:send-act :send-acts}
    :says     "the read of the lane's depot threw; a read that failed has not said that the lane is not made"
    :appended :nothing}

   :append-cleanly
   {:from     #{:send-act :send-acts}
    :says     "the append of the act threw; the door does not know whether the depot holds the thing; the maker reads the record with the lane, the act id and the digest that the word carries"
    :appended :not-known}

   :read-the-answer
   {:from     #{:answer-of}
    :says     "the read by act id threw; none of the four answers is true"
    :appended :nothing}})

(def carried
  "What a word can carry, by name. A word carries no run of bytes, no thing
  that was sent, and nothing that the door read of the record."
  {:at      "the place in the maker's thing where the door stopped, by the thing's own part names"
   :ceiling "the ceiling that the thing is over, by its name in softland.store.door.ceilings"
   :module  "the name of the module that the door was to be opened on"
   :lane    "the lane whose depot the door could not read, or of the act whose append threw"
   :act-id  "the act id of the maker's act, or of the read"
   :digest  "law 54's digest of the thing whose append threw, as hex text"
   :threw   "the name of the class of what Rama's client threw"
   :said    "the message of what Rama's client threw"})

(defn word
  "An `:answer` or a `:reason` among what is carried is left out, and
  `:could-not` and `:appended` cannot be given: a word is never one of the
  four answers. nil for a word that `words` does not hold, so that no word
  is made that is not declared."
  [the-word carries]
  (when-let [entry (get words the-word)]
    (assoc (dissoc (or carries {}) :answer :reason)
           :could-not the-word
           :appended (:appended entry))))

(def answers
  "The four answers of the door's `answer-of`, each with what it says.
  \"Nothing yet\" and \"not mine\" are the contract's phrases as keywords."
  {:accepted    "the record holds an answer under the act-id whose digest is the digest given, and a gate accepted the act; it carries the stamp of the decision and the time on the act"
   :refused     "the record holds an answer under the act-id whose digest is the digest given, and a gate refused the act; it carries the gate's reason word, the stamp, and the time on the thing when it held a usable one"
   :nothing-yet "the read gave nothing; it does not mean refused, and it does not mean that no depot holds a thing"
   :not-mine    "the record holds an answer under the act-id whose digest is not the digest given; it says nothing more"})

(defn answer
  "`read` is what the read by act id gave: nil, or
  {:verdict :reason :stamp :time :digest}. `digest` is the hex text that
  the door gave the maker when it sent.

  `:time` is absent when the answer holds none: a thing that held no usable
  time. It compares two hex texts and takes no digest of anything. A digest
  that is nil, or is no text, is the digest of no thing: \"not mine\" when
  an answer is there, \"nothing yet\" when none is. The stamp is part of
  the record's answer and no fact; a maker writes it in `:based-on` as what
  it saw."
  [read digest]
  (cond
    (nil? read)
    {:answer :nothing-yet}

    (not (and (string? digest) (= digest (:digest read))))
    {:answer :not-mine}

    (= :accepted (:verdict read))
    (cond-> {:answer :accepted :stamp (:stamp read)}
      (some? (:time read)) (assoc :time (:time read)))

    :else
    (cond-> {:answer :refused :reason (:reason read) :stamp (:stamp read)}
      (some? (:time read)) (assoc :time (:time read)))))

(def acks
  "The word of the ack of an append, by the word of the depot that the thing
  went to. Neither is ever the answer: a maker reads the answer by act-id.

  `:gate-ran` is the streaming depot's ack, at the ack level :ack: the
  streaming gate has processed the thing and its rows are visible.
  `:depot-holds` is the microbatch depot's ack, at the ack level
  :append-ack: the depot holds the thing. It says nothing about the
  decision: the answer is there when the batch that decides the thing is
  committed on the lane's task."
  {:streaming  :gate-ran
   :microbatch :depot-holds})
