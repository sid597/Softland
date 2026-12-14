(ns softland.wire.words
  "The words: everything that a system can say to the runtime over the
  line, declared as data, with the check of that form; and everything that
  the runtime says in place of a result. Pure code.

  There is no word for a feature of the product. A new thing that a system
  can do is a new key in a lane, written with `:send` and read with
  `:read`. `:read` and `:watch` name no lane themselves: they carry a
  query, and what a query can ask grows with the read path. A session's
  trail would be read by the same two words; that is not designed (the
  runtime's page, entry 5).

  The whole form goes on the wire. An act is the store's own maker's act
  (`softland.store.act`), with its `:who`; a query is the read path's
  (`softland.store.read-path.query`), with its `:asker` or with
  `:not-signed-in true`. The who and the asker are the caller's own, or the
  run of the caller's session, `:run.<session>`: the runtime holds them
  against the caller and refuses a difference (`softland.runtime.seam`); it
  strips nothing and writes nothing into them. The act-id is the maker's too: a
  random UUID, which the runtime completes with the act's lane. A
  maker that sends the same act under the same UUID a second time, after a
  break, sends the same thing, and a gate takes it once.

  A system chooses no id but an act's UUID. `:invite`, `:make-agent` and
  `:make-lane` carry a `:uuid` that the system made; the runtime derives the
  id of the person, of the agent, or of the lane and its lend, from it and
  from the caller's root, and the person's from the claim too, and gives the
  id back
  (`softland.runtime.seam`). An email of a claim crosses the wire as the
  address; the runtime hashes it before Auth is given it.

  What the check reads, and what it leaves. A word's shape, in the language
  of `softland.store.act/shapes`, holds every part of a word but the one
  that carries a form of the store's: `:act`, `:acts` or `:query`. Of such
  a part the check tests only that it is a plain map. The store judges the
  rest: an act whose form is wrong goes to its depot, and a gate refuses it
  under its act-id, as for a maker who may not act (src-store/README.md,
  12 October 2026, entry 7); a query is checked by the read path.

  `check` never throws."
  (:require [softland.store.act :as act]
            [softland.store.door.declaration :as declaration]
            [softland.wire.credential :as credential]))

;; ------------------------------------------------------------- the numbers

(def max-frame-bytes
  "How many bytes one frame of somebody who is signed in can be. The line
  sets it on the connection, so a longer frame is never taken into memory.

  Every act in its normal form that a gate can take fits in one `:send`, as
  `softland.wire.frame/write` prints it. The arithmetic, at the store's
  ceiling (`softland.store.door.declaration/ceiling`):

  - the values, 18 MiB times 5/4: their one text is the `:act-bytes` at
    most (`softland.store.door.text`), and the frame prints a value as that
    text but for the comma between two entries of a map, which the text
    leaves out. Each such entry has four bytes of the text that no other
    comma has: the space before it, the first byte of its key, the space
    after the key and the first byte of its value. So the commas are a
    quarter of the text at most.
  - the form around them, 6 MiB, of which 5,978,837 bytes at most are used,
    with each id at 256 letters of three bytes and each whole number at 19
    digits: 1,024 facts, each `{:e e, :k k, :v v, :replaces [[lane #uuid
    \"…\"] n]}` and a space, 2,401 bytes and the value; 4,096 entries of
    based-on, each `[[lane #uuid \"…\"] n] n, `, 859 bytes; and the act's
    own parts and the word's, 1,749 bytes.

  An act that is not in its normal form can print longer than its text
  says: a decimal with trailing zeros, a whole number with an `N` that fits
  in a long, `-0.0`, a part of a permission or of limits given as nil. Its
  writer can send the act in its normal form."
  (+ (quot (* 5 (long (:act-bytes declaration/ceiling))) 4) (* 6 1024 1024)))

(def max-visitor-frame-bytes
  "How many bytes one frame can be on a connection that stands for nobody.
  A visitor reads and watches, which are small, and sends no act."
  65536)

(def max-acts-of-one-word
  "How many acts one `:send-all` can carry."
  1024)

(def max-text
  "How many characters a label or what a program says of itself can have.
  Auth's own bound on a text (its spec, \"The client's contract\")."
  256)

(def default-wait-ms
  "How long a `:send` waits for its answer when the word names no wait."
  10000)

(def longest-wait-ms
  "The longest wait that a word can ask for, in milliseconds. A longer one
  is cut to it; a system that waits longer asks again."
  60000)

;; ---------------------------------------------------- the declared words

(def words
  "`:carries` is the part that carries a form of the store's, nil for none.
  `:who` is who may say the word: `:anybody`, a visitor too; `:an-actor`,
  whoever is signed in; `:a-person`, a person herself, signed in at a
  browser, and no agent: no program is a person, so a program says none of
  these. Whether one of them can be lent to a program is not decided.
  `:in-a-session` marks a word that only a caller who is in a session
  says. A word that carries an act is not marked: whoever sends as itself
  needs no session, and whoever sends as a run is in that run's session,
  since a run's id is its session's (`softland.runtime.seam/run-of`). The two are the rule itself and not a second telling of it: the
  runtime reads them to hold a word against its caller
  (`softland.runtime.seam/word-fault`).
  `:can-end-its-connection` marks a word whose work can end the sign-in or
  the session that the connection it was said on stands on. The line reads
  it: the result of such a word is written before the connection is told
  its end (`softland.runtime.line`)."
  {:who-am-i       {:says "who the connection is: her who, her root, her session, her own lane; or that it stands for nobody"
                    :carries nil :who :anybody}
   :send           {:says "one act into its depot, and its answer: the door's receipt with the answer that a gate gave, or `:nothing-yet` when the wait passed"
                    :carries :act :who :an-actor}
   :send-all       {:says "acts of one maker, each under its own UUID, sent in order; a result for each that was tried, ending at the first that could not be sent"
                    :carries :acts :who :an-actor}
   :answer         {:says "the answer of an act that was sent before, by its act-id and the digest of its receipt"
                    :carries nil :who :an-actor}
   :read           {:says "a read, once"
                    :carries :query :who :anybody}
   :watch          {:says "a read, kept live: the whole answer, then each change by place, until it is left or ends"
                    :carries :query :who :anybody}
   :leave          {:says "leaves a watch of this connection, named by the number of the word that opened it"
                    :carries nil :who :anybody}
   :replace-secret {:says "the sign-in's secret becomes the one whose hash is given; the session stays as it is"
                    :carries nil :who :an-actor}
   :sign-out       {:says "ends the sign-in of this connection, on every copy of the runtime"
                    :carries nil :who :an-actor :can-end-its-connection true}
   :open-session   {:says "opens a new session under this sign-in, optionally saying whether a person or a model drives it"
                    :carries nil :who :an-actor}
   :close-session  {:says "closes the session of this connection"
                    :carries nil :who :an-actor :in-a-session true :can-end-its-connection true}
   :invite         {:says "makes a person who waits, until the invitation's end, for an account that proves the claim; with `:herself`, the caller herself waits, to add an account"
                    :carries nil :who :a-person}
   :take-back-invite
                   {:says "takes back the invitation that waits under the claim, when the caller made it"
                    :carries nil :who :a-person :in-a-session true}
   :accounts       {:says "the caller's accounts, each with its link and when it was linked"
                    :carries nil :who :a-person :in-a-session true}
   :unlink-account {:says "removes one of the caller's accounts, named with its link; it ends no sign-in and no session"
                    :carries nil :who :a-person :in-a-session true}
   :make-agent     {:says "makes an agent beneath the caller, and a sign-in for it under the hash of a secret that the caller made"
                    :carries nil :who :an-actor}
   :end-agent      {:says "ends an agent beneath the caller, with every actor that ends with it and every sign-in of each"
                    :carries nil :who :an-actor}
   :under          {:says "the actors of the caller's root, and its sign-ins that are watched and whose time has not passed"
                    :carries nil :who :a-person}
   :make-lane      {:says "makes a lane for the caller's person, in one act of the system's: she owns it, the caller is lent seeing and writing in it, and it builds on, marks and holds its acts to the limits that the word names; the same UUID makes one lane"
                    :carries nil :who :an-actor}
   :end-sign-in    {:says "ends one sign-in of the caller's root"
                    :carries nil :who :a-person :can-end-its-connection true}})

(def ^:private wait-part
  [:wait-ms [:int {:min 0}] {:optional true :reason :wait-is-no-span}])

(def shapes
  "Each entry of `softland.store.act/shapes`, and one shape for each word.
  A word's shape holds each of its parts but the one that carries a form of
  the store's (`words`, `:carries`), which the engine does not read. A part
  that is left out holds nil in the one form."
  (assoc act/shapes
         :who-am-i       [:parts [:word [:enum :who-am-i]]]
         :send           [:parts
                          [:word   [:enum :send]]
                          [:act-id :uuid {:absent :act-id-not-given :reason :act-id-is-no-uuid}]
                          wait-part]
         :send-all       [:parts
                          [:word [:enum :send-all]]
                          wait-part]
         :answer         [:parts
                          [:word    [:enum :answer]]
                          [:act-id  :act-id {:absent :act-id-not-given :reason :act-id-has-no-form}]
                          [:digest  :value  {:absent :digest-not-given :reason :digest-is-no-text}]
                          wait-part]
         :read           [:parts [:word [:enum :read]]]
         :watch          [:parts [:word [:enum :watch]]]
         :leave          [:parts
                          [:word  [:enum :leave]]
                          [:watch [:int {:min 0}] {:absent :watch-not-named :reason :watch-not-named}]]
         :replace-secret [:parts
                          [:word [:enum :replace-secret]]
                          [:hash :value {:absent :hash-not-given :reason :hash-has-no-form}]]
         :sign-out       [:parts [:word [:enum :sign-out]]]
         :open-session   [:parts
                          [:word [:enum :open-session]]
                          [:driven-by :value {:optional true :reason :driven-by-has-no-form}]]
         :close-session  [:parts [:word [:enum :close-session]]]
         :invite         [:parts
                          [:word  [:enum :invite]]
                          [:uuid  :uuid  {:absent :uuid-not-given :reason :uuid-is-no-uuid}]
                          [:claim :value {:absent :claim-not-given :reason :claim-has-no-form}]
                          [:herself [:enum true false] {:optional true :reason :herself-is-no-yes}]]
         :take-back-invite
                         [:parts
                          [:word  [:enum :take-back-invite]]
                          [:claim :value {:absent :claim-not-given :reason :claim-has-no-form}]]
         :accounts       [:parts [:word [:enum :accounts]]]
         :unlink-account [:parts
                          [:word    [:enum :unlink-account]]
                          [:account :value {:absent :account-not-named :reason :account-has-no-form}]
                          [:link    :uuid  {:absent :link-not-named :reason :link-is-no-uuid}]]
         :make-agent     [:parts
                          [:word  [:enum :make-agent]]
                          [:uuid  :uuid  {:absent :uuid-not-given :reason :uuid-is-no-uuid}]
                          [:label :value {:absent :label-not-given :reason :label-is-no-text}]
                          [:hash  :value {:absent :hash-not-given :reason :hash-has-no-form}]]
         :end-agent      [:parts
                          [:word  [:enum :end-agent]]
                          [:agent :uuid {:absent :agent-not-named :reason :agent-is-no-uuid}]]
         :under          [:parts [:word [:enum :under]]]
         :make-lane      [:parts
                          [:word        [:enum :make-lane]]
                          [:uuid        :uuid          {:absent :uuid-not-given :reason :uuid-is-no-uuid}]
                          [:builds-on   [:seq-of :id]  {:optional true :reason :builds-on-has-no-form}]
                          [:marked-keys [:set-of :id]  {:optional true :reason :marked-keys-has-no-form}]
                          ;; a value, in its normal form, as a gate reads the value of a limits fact;
                          ;; whether it is limits is `own-fault`'s
                          [:limits      :value         {:optional true :reason :limits-has-no-form}]]
         :end-sign-in    [:parts
                          [:word    [:enum :end-sign-in]]
                          [:sign-in :uuid {:absent :sign-in-not-named :reason :sign-in-is-no-uuid}]]))

(def reasons
  "The words with which `check` turns a thing away. Each names what is
  wrong.

    :not-a-word          the thing is no plain map, or threw while read
    :word-not-known      its `:word` names none of `words`
    :part-not-known      it holds a part that its word does not have
    :part-has-no-form    a part that names no reason of its own did not fit
    :not-given           the part that carries the store's form is absent
    :not-a-plain-map     that part, or an act of `:acts`, is no plain map
    :acts-not-a-series   `:acts` is no vector of {:act :act-id} maps, or it
                         is empty
    :too-many-acts       `:acts` holds more than `max-acts-of-one-word`
    :digest-is-no-text   the digest is no string that UTF-8 carries
    :hash-has-no-form    the hash is not 64 lower-case hex characters
    :label-is-no-text    the label is no text of 1 to `max-text` characters
                         (`text?`)
    :claim-has-no-form     the claim is neither {:by :email :email text} nor
                           {:by :code :hash hash}
    :account-has-no-form   the account is no [provider subject]: a keyword
                           of at most `max-text` characters and a text
    :driven-by-has-no-form :driven-by is neither {:kind :person} nor
                           {:kind :model :model text}

  and each word that a part of `shapes` names."
  (into #{:not-a-word :word-not-known :part-not-known :part-has-no-form :not-given
          :not-a-plain-map :acts-not-a-series :too-many-acts :digest-is-no-text
          :hash-has-no-form :label-is-no-text :claim-has-no-form :account-has-no-form
          :driven-by-has-no-form :act-id-is-no-uuid}
        (for [word (keys words)
              [_ _ opts] (rest (get shapes word))
              reason (keep #(get opts %) [:reason :absent :empty])]
          reason)))

;; ------------------------------------------------------------------ the check

(defn- plain-map?
  [x]
  (and (map? x) (not (record? x))))

(defn text?
  "A string of 1 to `max-text` characters in which each surrogate is half
  of a pair, so that UTF-8 carries it as it is
  (`softland.store.act/well-formed-string?`)."
  [x]
  (and (string? x) (<= 1 (count x) max-text) (act/well-formed-string? x)))

(defn driven-by?
  [x]
  (and (plain-map? x)
       (case (:kind x)
         :person (= #{:kind} (set (keys x)))
         :model (and (= #{:kind :model} (set (keys x)))
                     (text? (:model x)))
         false)))

(defn claim?
  [x]
  (and (plain-map? x)
       (case (:by x)
         :email (and (= #{:by :email} (set (keys x)))
                     (text? (:email x))
                     (boolean (re-matches #"[^@\s]+@[^@\s]+" (:email x))))
         :code (and (= #{:by :hash} (set (keys x)))
                    (credential/hash? (:hash x)))
         false)))

(defn account?
  [x]
  (and (vector? x) (= 2 (count x))
       (keyword? (first x)) (text? (name (first x)))
       (text? (second x))))

(defn- carried-fault
  [part thing]
  (cond
    (nil? thing) {:refuse :not-given :at part}
    (not (plain-map? thing)) {:refuse :not-a-plain-map :at part}))

(defn- acts-fault
  "The count is taken with a bound, before any entry is read."
  [acts]
  (cond
    (nil? acts) {:refuse :not-given :at :acts}
    (not (vector? acts)) {:refuse :acts-not-a-series :at :acts}
    (empty? acts) {:refuse :acts-not-a-series :at :acts}
    (< max-acts-of-one-word (count acts)) {:refuse :too-many-acts :at :acts}
    :else (some (fn [entry]
                  (cond
                    (not (and (plain-map? entry) (= #{:act :act-id} (set (keys entry)))))
                    {:refuse :acts-not-a-series :at :acts}
                    (not (uuid? (:act-id entry))) {:refuse :act-id-is-no-uuid :at :acts}
                    :else (carried-fault :act (:act entry))))
                acts)))

(defn- part-at-fault
  "`thing` is one that the engine refused under the word's shape. Gives the
  first part that the shape does not hold, or else the first declared part,
  in the declared order, that does not fit by itself."
  [word thing]
  (let [entries (rest (get shapes word))
        declared (into #{} (map first) entries)]
    (or (first (remove declared (keys thing)))
        (some (fn [[part :as entry]]
                (when (= :no (first (act/as-shape shapes [:parts entry] (select-keys thing [part]))))
                  part))
              entries))))

(defn- own-fault
  "For the parts whose form the engine's leaves cannot say."
  [word]
  (cond
    (and (contains? word :digest) (not (and (string? (:digest word)) (act/well-formed-string? (:digest word)))))
    {:refuse :digest-is-no-text :at :digest}
    (and (contains? word :hash) (not (credential/hash? (:hash word)))) {:refuse :hash-has-no-form :at :hash}
    (and (contains? word :label) (not (text? (:label word)))) {:refuse :label-is-no-text :at :label}
    (and (contains? word :claim) (not (claim? (:claim word)))) {:refuse :claim-has-no-form :at :claim}
    (and (contains? word :account) (not (account? (:account word)))) {:refuse :account-has-no-form :at :account}
    (and (contains? word :driven-by) (some? (:driven-by word)) (not (driven-by? (:driven-by word))))
    {:refuse :driven-by-has-no-form :at :driven-by}
    (and (some? (:limits word)) (nil? (declaration/limits-value (:limits word))))
    {:refuse :limits-has-no-form :at :limits}))

(defn- check*
  "The body of `check`, with no guard around it. It can throw; `check`
  turns each throw into `:not-a-word`."
  [thing]
  (if-not (plain-map? thing)
    {:refuse :not-a-word :at nil}
    (let [word (get thing :word)
          entry (get words word)]
      (if-not entry
        {:refuse :word-not-known :at :word}
        (let [carries (:carries entry)
              bare (if carries (dissoc thing carries) thing)
              [verdict got] (act/as-shape shapes word bare)]
          (if (= :no verdict)
            {:refuse (case got
                       :unknown-part :part-not-known
                       (nil :malformed) :part-has-no-form
                       got)
             :at (part-at-fault word bare)}
            (or (own-fault got)
                (case carries
                  nil nil
                  :acts (acts-fault (get thing :acts))
                  (carried-fault carries (get thing carries)))
                {:ok (cond-> got
                       carries (assoc carries (get thing carries))
                       (some? (:limits got)) (update :limits declaration/limits-value)
                       (and (contains? got :wait-ms) (nil? (:wait-ms got)))
                       (assoc :wait-ms (if (= :answer word) 0 default-wait-ms))
                       (some? (:wait-ms got)) (update :wait-ms min longest-wait-ms))})))))))

(defn check
  "Gives {:ok word}, with the word in its one form, or
  {:refuse why :at part}, with one of `reasons` and the part at which the
  check stopped. It never throws.

  In order: the word's name; its shape; the parts whose form a shape cannot
  say; then the part that carries a form of the store's.

  The one form. Each part of the word's shape is there, nil when it was
  left out. A wait that was left out is `default-wait-ms` for a send and 0
  for `:answer`; a wait is cut to `longest-wait-ms`. The part that carries
  a form of the store's is as it arrived: the check reads nothing inside
  it.

  Limits. It does not judge an act or a query: the store does. It does not
  hold a who against a caller: the seam does. A thing that has no end does
  not come back from it; the line bounds a frame before it is read."
  [thing]
  (try (check* thing)
       (catch Throwable _ {:refuse :not-a-word :at nil})))

;; ------------------------------------------- what the runtime could not do

(def could-nots
  "The runtime's own words: what it says in place of a result when it could
  not do a thing. Each reads after \"the runtime could not\". A word of the
  door or of the read path passes through the runtime as it is; none of
  these is one of them, and none is a judgment of an act: a gate's refusal
  is in the act's answer. `:status` is what a face over HTTP gives the
  word."
  {:read-the-frame
   {:says "the text held no one EDN form within the bounds; `:why` is `:too-large`, `:a-token-too-long`, `:not-edn`, `:empty`, `:more-than-one-form` or `:an-unpaired-surrogate`"
    :status 400}
   :read-the-word
   {:says "the thing is no word of the form, or its number is that of a live watch; `:why` is the check's reason and `:at` the part, or, from the line, `:no-number` or `:number-in-use` at `:id`"
    :status 400}
   :find-her-sign-in
   {:says "the word needs a who, or the credential stands for nobody now; `:why` is `:no-credential`, `:not-a-credential`, `:not-known`, `:ended` or `:over`"
    :status 401}
   :find-her-session
   {:says "the session that was named is not open under this sign-in; `:why` is `:not-known`, `:closed` or `:not-hers`"
    :status 401}
   :send-as-another
   {:says "the act or the query names another who or asker than the caller's own, or the run of its session; `:at` is the part. Nobody acts for another"
    :status 403}
   :do-that-as-an-agent
   {:says "the word is a person's own, said at a browser, and the caller is an agent: every program is one"
    :status 403}
   :find-the-agent
   {:says "the agent that was named is not beneath the caller; `:why` is `:not-known` or `:not-beneath`"
    :status 404}
   :make-a-lane
   {:says "only an agent that its person made says `:make-lane`; `:why` is `:not-an-agent`, `:not-known` or `:made-by-an-agent`"
    :status 403}
   :find-the-sign-in
   {:says "the sign-in that was named is not one of the caller's root"
    :status 404}
   :find-the-watch
   {:says "this connection holds no watch under that number"
    :status 404}
   :find-the-invitation
   {:says "no invitation that the caller made waits under that claim; one that another made is told so too"
    :status 404}
   :find-the-ask
   {:says "no sign-in is under way under that code and secret"
    :status 404}
   :take-that
   {:says "Auth refused the thing; `:why` is Auth's word"
    :status 409}
   :take-more
   {:says "a limit was reached, and the same thing can be done later; `:why` is `:sign-in-paced`, `:polls-paced`, `:sessions-paced`, `:lanes-paced`, `:too-many-watches`, `:too-many-watches-on-a-connection` or `:too-many-waiting`, and `:most` is the limit"
    :status 429}
   :reach-auth
   {:says "a call of Auth threw, or Auth's watch was lost; a read that failed has not said that there is no sign-in"
    :status 503}
   :do-the-word
   {:says "the word's work threw in the runtime; nothing is said of what was done, and the system reads the record"
    :status 500}})

(defn could-not
  "`carries` is a map of what the word carries, or nil. Nil for a word that
  `could-nots` does not hold."
  [the-word carries]
  (when (contains? could-nots the-word)
    (assoc (or carries {}) :could-not the-word)))
