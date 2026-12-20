(ns softland.runtime.seam
  "The seam: the one place that every face of the runtime stands on. It
  turns a credential into a caller, holds each thing that a caller sends
  against who that caller is, and puts the store's door, the store's read
  path and Auth behind the words of the wire. Clojure and Missionary; it
  requires no Electric.

  A face is whatever speaks to one kind of system: the line
  (`softland.runtime.line`), and the pages by which a person signs in
  (`softland.runtime.http`). A face proves nothing: it hands the seam a
  credential and gets a caller. A caller is an object that only this
  namespace makes. It prints as the word and nothing else, and it is no
  data: a who that crosses the wire back cannot become a caller.

  The seam's contract is data: a word goes in as the wire has it
  (`softland.wire.words`) and plain data comes out. So where a face runs is
  no wall: a face in another process speaks the same words over the line.

  The whole act arrives, with its `:who`. The seam writes no part of it and
  holds the who against the caller: the caller's own who, or the run of the
  caller's session, `:run.<session>` (`run-of`), which acts as itself under
  what is given to it. A query's `:asker` the same. What is sent as another
  is refused `:send-as-another` and written to no log: an act under a who
  that did not send it would be a false line in a log that is never
  trimmed.

  No act of the system's goes out from the seam: the system writes nothing
  into a lane (law 22). A lane is made by its maker's own act, sent as any
  act is (law 55; `softland.wire.acts`). One act is sent for somebody who
  has no caller yet: her own lane's making act at her first sign-in
  (`send-her-making`).

  Each send carries the outcome of the sign-in under which it goes out,
  `{:who :verifier :at}` (`R4/shapes.md`, section 3; laws 30, 31): the act's
  who, which the seam has held against the caller; the id of the base's live
  sign-in way whose word is this runtime's (`:way-word`), the way by which
  every caller of this runtime signed in; and the base point at which the
  door's read on the act's lane found that way live. The seam makes it at
  each send from the door's read (`outcome-of`), and from nothing a caller
  gives: no who alone makes an outcome. A base with no live way of this
  runtime's word sends nothing, `:find-a-way-in`. A seam opened with no
  door's read sends no outcome, and the door says `:stamp-the-sign-in`
  with nothing appended. The base's first acts are sent at deploy with
  `:deploy` in place of a way (`send-at-deploy`), by `setup` alone.

  A browser's sign-in is taken from a cookie alone, and a program's from a
  header alone: a program that holds its own secret cannot say a person's
  yes (the review of 20 November 2026 ran that it could).

  The session outlives the secret: `:replace-secret` changes no session, so
  an act that is sent again after a break, under the same UUID, has the
  same digest and is taken once.

  No system chooses an id. A session's id is random. The id of an agent is
  made as law 60 says, as a lane's is: the store's hash of its person and a
  pick, the UUID that the system sent (`softland.store.door.ids/agent-id`),
  so the gate can hold the agent to her. The pick is written in the base,
  in her record of whose agent it is (`softland.wire.acts/whose-agent`),
  which she sends when she makes the agent herself. The id of an agent's
  sign-in and of an invited person is a hash of the caller's root and the
  UUID (`derived`), and of the claim too for an invited person: the same
  UUID gives the same id, so a word said twice is one making, and no UUID
  that a system can pick gives the id of a thing that is not its own. The
  op of an invite is fresh at each word, and Auth judges the invite again
  by what stands. A person's id says nothing (archive-2026-12-20:src-store/README.md,
  9 October 2026, entry 1), and neither does an id made from it. Auth
  trusts the runtime for that (its spec, \"The client's contract\"): an
  actor's id is the who of its acts, so a system that could choose one
  could become somebody else.

  The act's id. A maker sends the act with its `:pick`, and the door makes
  the act's id from who, lane and pick (`softland.store.door/send-act`), so
  the same pick sent again is the same act and no caller makes an act id.
  An answer is asked by the lane and the act id that the receipt gave.

  The thread rule. A function that the read path calls for a change runs on
  a thread of Rama's client, and one that stays there holds back the reads
  of others. Such a thread only puts the change with what waits and hands
  it to a thread of the seam's own.

  The seam owns nothing that lasts, and keeps no row, no answer and no
  caller between two calls. Pacing is in this copy's memory. `call` and
  `watch` write nothing of a read: the keeping of reads is the trail's (the
  runtime's page, piece 5)."
  (:refer-clojure :exclude [read send])
  (:require [clojure.string :as str]
            [missionary.core :as m]
            [softland.auth.client :as auth]
            [softland.runtime.standing :as standing]
            [softland.store.act :as act]
            [softland.store.door :as door]
            [softland.store.door.ids :as ids]
            [softland.store.read-path :as read-path]
            [softland.wire.acts :as acts]
            [softland.wire.credential :as credential]
            [softland.wire.watching :as watching]
            [softland.wire.words :as words])
  (:import [java.io Writer]
           [java.util Locale UUID]
           [java.util.concurrent ExecutorService Executors ScheduledExecutorService
            ScheduledFuture ScheduledThreadPoolExecutor ThreadFactory TimeUnit]
           [java.util.concurrent.locks ReentrantLock]
           [javax.crypto Mac]
           [javax.crypto.spec SecretKeySpec]))

;; ------------------------------------------------------------- the numbers

(def default-numbers
  "The seam's numbers, each with its default. An opener can give another at
  `open`.

    :secret-ms    how long a secret stands from its making or its
                  replacing. A system that is in use replaces its secret
                  before then; a sign-in whose secret's time passes is over
    :previous-ms  how long the secret before stands after a replacing, for
                  the requests that were on their way
    :session-ms   how long a session stands from its opening, and from each
                  time that the runtime moves its time on
    :invitation-ms
                  how long an invitation lets an account in from its
                  making, the setup's too; then it is over, and whoever
                  invited invites again
    :sign-in-window-ms
                  the sliding window over which posts to `/sign-in/*` from
                  one remote address, and the polls of one ask, are counted
    :max-sign-in-posts-per-address
                  beyond it a post is refused with 429 before it reaches
                  Google or Auth
    :program-ask-window-ms, :max-program-asks
                  global (cross-address) sliding window cap on
                  unauthenticated `POST /sign-in/program` asks, checked
                  before `way-in` and Auth so requests spread across many
                  addresses (e.g. an IPv6 /48) cannot grow Auth's `*asks`
                  depot without bound. Tradeoff: exhausting this cap blocks
                  new program sign-in asks until the window moves on, while
                  browser sign-in is unaffected
    :max-watches-per-root
                  live watches of one root, a person and every agent
                  beneath her, across all connections, in one copy
    :max-visitor-watches
                  live watches of all visitors together, in one copy
    :max-watches-per-connection, :max-visitor-watches-per-connection
                  so that one connection cannot take all of its root's, or
                  one visitor all of the visitors'
    :max-polls-per-ask
                  polls of one ask that are let in after they proved the ask
    :session-window-ms, :max-sessions-opened-per-sign-in
                  sessions opened under one sign-in in one copy: by a
                  connection that names none, or by `:open-session`"
  {:secret-ms (* 7 24 60 60 1000)
   :previous-ms 60000
   :session-ms (* 24 60 60 1000)
   :invitation-ms (* 7 24 60 60 1000)
   :sign-in-window-ms 10000
   :max-sign-in-posts-per-address 30
   :program-ask-window-ms 600000
   :max-program-asks 30
   :max-watches-per-root 256
   :max-visitor-watches 64
   :max-watches-per-connection 128
   :max-visitor-watches-per-connection 8
   :max-polls-per-ask 20
   :session-window-ms 60000
   :max-sessions-opened-per-sign-in 30})

;; ------------------------------------------------------------------ the caller

(deftype Caller [who actor root sign-in session kind hash until own-lane-pick driven-by from]
  Object
  (toString [_] (if (some? who) "#<caller>" "#<visitor>")))

(defmethod print-method Caller [^Caller caller ^Writer w]
  (.write w (.toString caller)))

(defmethod print-dup Caller [^Caller caller ^Writer w]
  (.write w (.toString caller)))

(alter-meta! #'->Caller assoc
             :private true
             :doc "`who` is the store party keyword (`:person.<uuid>` or `:agent.<uuid>`, nil
  for a visitor), `actor` is Auth's internal actor UUID (nil for a visitor),
  and `session` is nil when the face named and asked for none. `hash` is an
  atom: the latest hash of the secret for this connection, reset on
  `:replace-secret`. `until` is the time until which that secret stands.
  `own-lane-pick` is the pick of her own lane's making act, as Auth keeps it.
  `from` is what the face said of the request.")

(defn caller?
  [x]
  (instance? Caller x))

(defn who-of
  "The store party id (`:person.<uuid>` or `:agent.<uuid>`), or nil for a visitor."
  [^Caller caller]
  (.-who caller))

(defn root-of
  "The person UUID at the root. Nil for a visitor."
  [^Caller caller]
  (.-root caller))

(defn session-of
  "Nil when the caller is in no session."
  [^Caller caller]
  (.-session caller))

(defn run-of
  "The run of the caller's session: the party `:run.<session>`, which a
  program sends and asks as when it acts as that run. Nil when the caller is
  in no session."
  [^Caller caller]
  (when-let [session (.-session caller)]
    (keyword (str "run." session))))

(declare own-lane-for)

(defn own-lane-of
  "Her own lane's id: the lane of the caller's person, made from her and the
  pick of its making act that Auth keeps. Nil before she has entered."
  [^Caller caller]
  (own-lane-for (.-root caller) (.-own-lane-pick caller)))

(defn ownership-of
  "The id of her ownership of her own lane: the item at index 1 of its
  making act (`softland.wire.acts/making`), which an act of hers there
  stands on. Nil before she has entered."
  [^Caller caller]
  (when-let [lane (own-lane-of caller)]
    (acts/ownership-of {:who (keyword (str "person." (.-root caller)))
                        :lane lane
                        :pick (.-own-lane-pick caller)})))

(defn person?
  "True for the person herself, signed in at a browser: a caller whose actor
  is its root, on a sign-in of kind `:browser`. No program is a person:
  Auth begins no sign-in of kind `:program` for her, `caller` makes no
  caller of one that a store kept from before, and this holds it too."
  [^Caller caller]
  (and (some? (.-actor caller))
       (= (.-actor caller) (.-root caller))
       (= :browser (.-kind caller))))

(defn about
  "What a face may tell the system that holds the credential. It is data,
  and it is no caller."
  [^Caller caller]
  (if (some? (.-who caller))
    (cond-> {:who (.-who caller) :root (.-root caller) :sign-in (.-sign-in caller)
             :session (.-session caller) :kind (.-kind caller)
             :own-lane (own-lane-of caller) :until (.-until caller)}
      (some? (.-session caller)) (assoc :driven-by (.-driven-by caller)))
    {:visitor true}))

;; ------------------------------------------------------------------- the seam

(deftype Seam [door read-path client standing email-key numbers ration-state executor timer door-read way-word]
  Object
  (toString [_] "#<seam>"))

(defmethod print-method Seam [^Seam seam ^Writer w]
  (.write w (.toString seam)))

(alter-meta! #'->Seam assoc
             :private true
             :doc "The door, the read path, Auth's client and the standing are borrowed.
  `door-read` is the opener's function from a lane to the door's read on
  that lane's task (`softland.store.module.door-reads`, `door-read`), or
  nil; `way-word` is the word of the base's sign-in way that this runtime
  is (`outcome-of`).
  `email-key` is the secret under which addresses are hashed; a seam prints
  as the word and never shows it.
  Every call of the store and of Auth, and every handing on of a flow, runs
  on the executor's virtual threads. The one timer thread is for a secret
  whose time passes.")

;; ------------------------------------------------- an address, to match it

(defn email-key?
  "Whether `x` has the form of the key for addresses: 43 characters of
  base64url, as 32 random bytes are written."
  [x]
  (credential/secret? x))

(def no-email-key
  "What opening a seam or a runtime without a key for addresses gives."
  {:could-not :open-the-seam :why :no-email-key})

(defn- under-key
  [^String email-key ^String text]
  (let [utf-8 java.nio.charset.StandardCharsets/UTF_8
        mac (doto (Mac/getInstance "HmacSHA256")
              (.init (SecretKeySpec. (.getBytes email-key utf-8) "HmacSHA256")))]
    (.formatHex (java.util.HexFormat/of) (.doFinal mac (.getBytes text utf-8)))))

(defn email-hash
  "The hash by which Auth knows an email address: HMAC-SHA-256 under the
  runtime's key, as 64 lower-case hex characters, of the text
  `softland/email/` and the address lower-cased in the root locale. To match
  an email, Auth is given this and never the address. The key is in no
  record of Auth's, so whoever holds Auth's log alone cannot test an address
  that they guess. An address must be found by itself alone, so there is one
  key for a deployment and not a salt for each address.

  The runtime owns the address's form: every copy makes the same hash of one
  address however its letters came, when every copy has the same key. With
  another key no waiting invitation is found, and an address that stands
  under the first key is free; a person who has entered is not touched,
  since her account is matched by its provider's number."
  [email-key ^String address]
  (under-key email-key (str "softland/email/" (.toLowerCase address Locale/ROOT))))

(defn email-key-mark
  "Eight hex characters by which an operator sees that two runs hold the
  same key. It is made from the key and does not give it back."
  [email-key]
  (subs (under-key email-key "softland/email-key") 0 8))

(defn open
  "Makes no call to Rama. The opener owns the door, the read path, Auth's
  client and the standing, and closes them. `:email-key` is the key of
  `email-hash`; without one it gives `no-email-key`. `:numbers` is
  optional. `:door-read`, a function from a lane to the door's read on that
  lane's task, gives each send the outcome of its sign-in (`outcome-of`):
  without it every send ends in the door's `:stamp-the-sign-in`.
  `:way-word` is the word of the base's sign-in way by which this runtime
  signs callers in; `:google` when it is left out."
  [{:keys [door read-path auth standing email-key numbers door-read way-word]}]
  (if-not (email-key? email-key)
    no-email-key
    (->Seam door read-path auth standing email-key
            (merge default-numbers (select-keys numbers (keys default-numbers)))
            {:sign-in (atom {}) :program-asks (atom {}) :polls (atom {}) :sessions (atom {}) :watches (atom {})}
            (Executors/newVirtualThreadPerTaskExecutor)
            ;; A timer that is cancelled leaves the queue at once: a timer of a
            ;; standing can be set hours ahead, and a cancelled one that stayed
            ;; queued until its moment would hold its connection's memory.
            (doto (ScheduledThreadPoolExecutor.
                   1
                   (reify ThreadFactory
                     (newThread [_ runnable]
                       (doto (Thread. runnable "softland-seam-timer") (.setDaemon true)))))
              (.setRemoveOnCancelPolicy true))
            (when (fn? door-read) door-read)
            (if (keyword? way-word) way-word :google))))

(defn close!
  "A flow that is still open is told nothing; its face cancels it."
  [^Seam seam]
  (.shutdown ^ExecutorService (.-executor seam))
  (.shutdownNow ^ScheduledExecutorService (.-timer seam))
  nil)

(defn now-ms
  "Milliseconds since 1970, by the clock of this process: the time that the
  runtime writes on each event of Auth, and the time that a secret's end is
  held against."
  []
  (System/currentTimeMillis))

(defn numbers-of
  [^Seam seam]
  (.-numbers seam))

(defn auth-of
  "For `softland.runtime.sign-in`, the one namespace beside the seam that
  writes what sign-in writes."
  [^Seam seam]
  (.-client seam))

(defn- on-its-own-thread
  "`f` takes no argument and may block. Cancelling the task interrupts its
  thread while `f` runs; the door, the read path and Auth's client turn an
  interrupt into one of their words."
  [^Seam seam f]
  (m/via (.-executor seam) (f)))

;; ---------------------------------------------------------------------- who

(def ^:private the-visitor
  "The caller of everybody who is not signed in."
  (->Caller nil nil nil nil nil nil nil nil nil nil nil))

(defn visitor
  "`from` is what the face says of the request."
  ([] the-visitor)
  ([from] (->Caller nil nil nil nil nil nil nil nil nil nil from)))

(defn- actor-party
  [actor root]
  (when (some? actor)
    (keyword (str (if (= actor root) "person." "agent.") actor))))

(defn own-lane-for
  "Her own lane's id, made from her person and `pick`, the pick of its
  making act that Auth keeps (`softland.store.door.ids/lane-id`). Nil when
  Auth gives no pick."
  [root pick]
  (when (and (some? root) (uuid? pick))
    (ids/lane-id (actor-party root root) pick)))

(defn- no-sign-in
  [why]
  (words/could-not :find-her-sign-in {:why why}))

(defn- proves?
  [{:keys [kind previous] :as sign-in} hash carrier now]
  (and (some? sign-in)
       (= kind (case carrier :cookie :browser :header :program nil))
       (or (credential/same-hash? hash (:hash sign-in))
           (and (some? previous)
                (credential/same-hash? hash (:hash previous))
                (< now (long (:until previous)))))))

(defn- lasting
  "Reads no secret: it says only whether the sign-in stands."
  [{:keys [until ended? actor-ended?] :as sign-in} now]
  (cond
    (nil? sign-in) [:not :not-known]
    (or ended? actor-ended?) [:not :ended]
    (<= (long until) now) [:not :over]
    :else [:live (long until)]))

(defn- judged
  "A secret that is not the sign-in's, and a sign-in that came in the wrong
  carrier, are told as `:not-known`: whoever holds a wrong secret learns
  nothing of the sign-in."
  [{:keys [sign-in]} hash carrier now]
  (if (proves? sign-in hash carrier now)
    (lasting sign-in now)
    [:not :not-known]))

(defn- session-fault
  [{:keys [session]} sign-in now]
  (cond
    (nil? session) (words/could-not :find-her-session {:why :not-known})
    (not= sign-in (:sign-in session)) (words/could-not :find-her-session {:why :not-hers})
    (or (:closed? session) (<= (long (:until session)) now)) (words/could-not :find-her-session {:why :closed})))

(defn- moved-on!
  "One write of Auth when less than half of `:session-ms` is left, and none
  otherwise. Gives the time that it held, written or not: a repeat of
  `open-session` gives `{:open S}` even on a closed session, so the next
  look must read the session's real standing from Auth."
  [^Seam seam root sign-in session until]
  (let [now (now-ms)
        span (long (:session-ms (.-numbers seam)))]
    (when (< (* 2 (- (long until) now)) span)
      (auth/open-session (.-client seam) {:root root :sign-in sign-in :session session
                                          :until (+ now span) :at now}))
    until))

(declare session-paced)

(defn- opened-in
  "`made` takes the session and its `:driven-by` and makes the caller. After
  the write, one `who-is` read, so that `:driven-by` comes from Auth and a
  session that is closed is not taken: a repeat of `open-session` gives
  `{:open S}` for a session that is closed too."
  [^Seam seam root sign-in session driven-by made]
  (or (session-paced seam sign-in)
      (let [client (.-client seam)
            now (now-ms)
            opened (auth/open-session client
                                      (cond-> {:root root :sign-in sign-in :session session
                                               :until (+ now (long (:session-ms (.-numbers seam))))
                                               :at now}
                                        (some? driven-by) (assoc :driven-by driven-by)))]
        (cond
          (:could-not opened) (words/could-not :reach-auth {:got opened})
          (= :in-use (:refused opened)) (words/could-not :find-her-session {:why :not-hers})
          (:refused opened) (no-sign-in :ended)
          :else (let [after (auth/who-is client {:root root :sign-in sign-in :session session})]
                  (if (:could-not after)
                    (words/could-not :reach-auth {:got after})
                    (or (session-fault after sign-in (now-ms))
                        (made session (get-in after [:session :driven-by])))))))))

(defn- caller-now
  [^Seam seam {:keys [credential carrier session new-session? driven-by from]}]
  (if-let [{:keys [root sign-in secret]} (credential/parts credential)]
    (let [client (.-client seam)
          got (auth/who-is client {:root root :sign-in sign-in :session session})]
      (if (:could-not got)
        (words/could-not :reach-auth {:got got})
        (let [hash (credential/hash-of secret)
              [verdict until-or-why] (judged got hash carrier (now-ms))
              {:keys [actor kind]} (:sign-in got)
              party (actor-party actor root)
              made (fn [session session-driven-by]
                     (->Caller party actor root sign-in session kind (atom hash) until-or-why
                               (:own-lane-pick got) session-driven-by from))]
          (cond
            (= :not verdict) (no-sign-in until-or-why)
            ;; No program is a person. Auth begins no such sign-in since 28
            ;; November; one that a store kept from before is ended here, at
            ;; every word, and is not ended in Auth.
            (and (= :program kind) (= actor root)) (no-sign-in :ended)
            (some? session) (or (session-fault got sign-in (now-ms))
                                (do (moved-on! seam root sign-in session (:until (:session got)))
                                    (made session (get-in got [:session :driven-by]))))
            new-session?
            (opened-in seam root sign-in (UUID/randomUUID) driven-by made)

            :else (made nil nil)))))
    (no-sign-in :not-a-credential)))

(defn caller
  "Gives a task of a caller, or of one of the runtime's words. `request`:

    :credential    the credential's text
    :carrier       `:header` or `:cookie`: where the face found it
    :session       the id of the session that the system named, or nil
    :new-session?  whether to open a new session when none was named
    :driven-by     what drives a session that is opened here, or nil
    :from          what the face says of the request, for `ration`

  A credential that stands for nobody is told so and is not made a
  visitor: the system that holds it must learn that it has to sign in
  again. A face that got no credential at all asks for `visitor`."
  [seam request]
  (on-its-own-thread seam (fn [] (caller-now seam request))))

;; ------------------------------------------------- what the seam holds, and adds

(defn- needs-a-who
  "Reads nothing: a caller was live when it was made, and a face that holds
  one for longer than a request holds `standing` beside it and ends what
  rests on the caller when that says so. The time that a caller was made
  with is not held against it here, since a replacing of the secret moves
  it."
  [^Caller caller]
  (when (nil? (.-who caller))
    (no-sign-in :no-credential)))

(defn- needs-a-session
  "A word that the table marks `:in-a-session` is said in a session. No word
  that sends an act is marked: an act names no session, and whether the
  caller may send as a run is held by `act-fault`."
  [^Caller caller]
  (when (nil? (.-session caller))
    (words/could-not :find-her-session {:why :not-known})))

(defn- needs-the-person
  [caller]
  (when-not (person? caller)
    (words/could-not :do-that-as-an-agent nil)))

(defn word-fault
  "The one place where a word is held against who says it. The rule is the
  table's (`softland.wire.words/words`, `:who` and `:in-a-session`), and no
  word names its own here. Nil when the caller may say the word, or the
  runtime's word. `call` and `watch` ask it; a face asks it for a word that
  it does itself (`:leave`)."
  [^Caller caller word-name]
  (let [{:keys [who in-a-session]} (get words/words word-name)]
    (or (when (contains? #{:an-actor :a-person} who) (needs-a-who caller))
        (when in-a-session (needs-a-session caller))
        (when (= :a-person who) (needs-the-person caller)))))

(defn- plain-map?
  [x]
  (and (map? x) (not (record? x))))

(defn- own-who?
  "Whether `who` is the caller's own: its who, or the run of its session."
  [^Caller caller who]
  (boolean (and (some? who)
                (or (= who (.-who caller))
                    (= who (run-of caller))))))

(defn- act-fault
  "The act's `:who` is the caller's who, or the run of the caller's
  session. Nothing else of the act is the seam's to hold: the store judges
  its form."
  [^Caller caller act]
  (cond
    (not (plain-map? act)) (words/could-not :read-the-word {:why :not-a-plain-map :at :act})
    (not (own-who? caller (get act :who))) (words/could-not :send-as-another {:at :who})))

(defn- query-fault
  "The query's `:asker` is the caller's who, or the run of the caller's
  session; a visitor names none. Nothing else of the query is the seam's
  to hold: the read path judges its form."
  [^Caller caller query]
  (cond
    (not (plain-map? query)) (words/could-not :read-the-word {:why :not-a-plain-map :at :query})
    (some? (.-who caller))
    (when-not (and (own-who? caller (get query :asker))
                   (not (contains? query :not-signed-in)))
      (words/could-not :send-as-another {:at :asker}))
    (contains? query :asker) (words/could-not :send-as-another {:at :asker})))

(def ^:private max-paced-keys
  "The most keys (addresses, asks, sign-ins) that one pacer tracks at once,
  so that a flood of new keys cannot grow memory without bound. When the
  table is full, the keys whose moments have all passed are let go, and
  then the one with the oldest last moment."
  10000)

(defn- paced!
  "One sliding window. `pacer` is an atom of a map from a key to the moments
  (by `System/nanoTime`) of what it counted. True counts this one; false
  counts nothing."
  [pacer k limit window-ms]
  (let [limit (long limit)
        now (System/nanoTime)
        cutoff (unchecked-subtract now (* 1000000 (long window-ms)))
        recent? (fn [ts] (pos? (unchecked-subtract (long ts) cutoff)))
        allowed? (volatile! false)]
    (swap! pacer
           (fn [m]
             (let [m (if (>= (count m) max-paced-keys)
                       (let [pruned (into {}
                                          (keep (fn [[k' v]]
                                                  (let [kept (filterv recent? v)]
                                                    (when (seq kept) [k' kept]))))
                                          m)]
                         (if (and (>= (count pruned) max-paced-keys) (not (contains? pruned k)))
                           (dissoc pruned (key (apply min-key (fn [[_ v]] (peek v)) pruned)))
                           pruned))
                       m)
                   kept (filterv recent? (get m k []))]
               (if (< (count kept) limit)
                 (do (vreset! allowed? true)
                     (assoc m k (conj kept now)))
                 (do (vreset! allowed? false)
                     (if (seq kept) (assoc m k kept) (dissoc m k)))))))
    @allowed?))

(defn- given-back!
  [pacer k]
  (swap! pacer (fn [m]
                 (let [v (get m k)]
                   (cond
                     (empty? v) m
                     (= 1 (count v)) (dissoc m k)
                     :else (assoc m k (pop v))))))
  nil)

(defn ration-sign-in!
  "Paces posts to `/sign-in/*` by the address that the face says that they
  came from, before any call to Google or Auth. A post that proved a
  program's own ask is given back (`give-back-sign-in!`): a program's
  waiting does not use up the address."
  [^Seam seam address]
  (let [numbers (.-numbers seam)
        limit (long (:max-sign-in-posts-per-address numbers))
        addr (let [s (str address)] (if (seq s) s "unknown"))]
    (when-not (paced! (:sign-in (.-ration-state seam)) addr limit (:sign-in-window-ms numbers))
      (words/could-not :take-more {:why :sign-in-paced :most limit}))))

(defn give-back-sign-in!
  [^Seam seam address]
  (given-back! (:sign-in (.-ration-state seam)) (let [s (str address)] (if (seq s) s "unknown"))))

(defn ration-program-ask!
  "Global (cross-address) sliding window cap on unauthenticated
  `POST /sign-in/program` asks, checked before `way-in` and Auth.
  Exhausting this cap returns 429 `:take-more` (`:why :program-asks-paced`)
  and blocks new program asks until the window moves on; browser sign-in
  stays unaffected."
  [^Seam seam]
  (let [numbers (.-numbers seam)
        limit (long (:max-program-asks numbers))]
    (when-not (paced! (:program-asks (.-ration-state seam)) :all limit (:program-ask-window-ms numbers))
      (words/could-not :take-more {:why :program-asks-paced :most limit}))))

(defn ration-poll!
  "Paces the polls of one ask that proved it. `code` is the ask's code."
  [^Seam seam code]
  (let [numbers (.-numbers seam)
        limit (long (:max-polls-per-ask numbers))]
    (when-not (paced! (:polls (.-ration-state seam)) code limit (:sign-in-window-ms numbers))
      (words/could-not :take-more {:why :polls-paced :most limit}))))

(defn- session-paced
  [^Seam seam sign-in]
  (let [numbers (.-numbers seam)
        limit (long (:max-sessions-opened-per-sign-in numbers))]
    (when-not (paced! (:sessions (.-ration-state seam)) sign-in limit (:session-window-ms numbers))
      (words/could-not :take-more {:why :sessions-paced :most limit}))))

(defn watches-per-connection
  [^Seam seam ^Caller caller]
  (long (get (.-numbers seam) (if (.-root caller)
                                :max-watches-per-connection
                                :max-visitor-watches-per-connection))))

(defn- watch-bucket
  [^Seam seam ^Caller caller]
  (let [numbers (.-numbers seam)]
    (if-let [root (.-root caller)]
      [root (long (:max-watches-per-root numbers))]
      [:visitor (long (:max-visitor-watches numbers))])))

(defn- acquire-watch!
  [^Seam seam ^Caller caller]
  (let [[k cap] (watch-bucket seam caller)
        watches-atom (:watches (.-ration-state seam))
        acquired? (volatile! false)]
    (swap! watches-atom
           (fn [m]
             (let [n (long (get m k 0))]
               (if (< n cap)
                 (do (vreset! acquired? true)
                     (assoc m k (inc n)))
                 (do (vreset! acquired? false)
                     m)))))
    (when-not @acquired?
      (words/could-not :take-more {:why :too-many-watches :most cap}))))

(defn- release-watch!
  [^Seam seam ^Caller caller]
  (let [[k _] (watch-bucket seam caller)
        watches-atom (:watches (.-ration-state seam))]
    (swap! watches-atom
           (fn [m]
             (let [n (dec (long (get m k 0)))]
               (if (pos? n) (assoc m k n) (dissoc m k))))))
  nil)

(defn- ration
  "The place where pacing of acts and reads by person, and blocks, will sit
  once counts by person live in Auth. Those are not built: it gives nil."
  [_seam _caller _doing]
  nil)

(def ^:private ^:dynamic *base-points*
  "Per-send map of `{lane base-point}` captured from `door-read` when making
  `:signed-in`, so the door's `:base-point` stamp in that send comes from the
  same atomic `door-read` turn."
  nil)

(defn base-point-reader
  "Wraps `door-read` for `softland.store.door/open`'s `:base-point` option.
  Inside a seam send, returns the `:base-point` already read alongside
  `:signed-in` in the same atomic `door-read` turn (1 `door-read` per send,
  not 2); outside a seam send, calls `door-read` directly."
  [door-read]
  (when (fn? door-read)
    (fn [lane]
      (if (contains? *base-points* lane)
        (get *base-points* lane)
        (:base-point (door-read lane))))))

(defn- door-read-of
  "The door's read on `lane`'s task: [:ok read], or [:no word] when it
  threw, `:reach-the-store` with the name of what threw. An interrupt keeps
  its mark."
  [^Seam seam lane]
  (try
    [:ok ((.-door-read seam) lane)]
    (catch Throwable t
      (when (instance? InterruptedException t) (.interrupt (Thread/currentThread)))
      [:no (words/could-not :reach-the-store {:threw (.getName (class t))})])))

(defn- live-way-in
  "The base's live sign-in way, in a door's read, whose word is `word`; nil
  when there is none. The read gives the ways in the order they were added,
  each `{:id :word}`; the first of the word is taken."
  [read word]
  (some (fn [way] (when (and (map? way) (= word (:word way))) way)) (:ways read)))

(defn- outcome-of
  "The outcome of the sign-in under which `who`'s acts in `lane` go out:
  [:ok {:who who :verifier <the id of the live way of this runtime's word>
  :at <the base point of the read>} base-point], from the door's read on the
  lane's own task, where the act is judged; [:ok nil nil] when the seam was
  opened with no door's read; or [:no word]: the read threw, or the base
  holds no live way of this runtime's word, `:find-a-way-in`. Nothing is
  swallowed: what threw is named."
  [^Seam seam who lane]
  (if (nil? (.-door-read seam))
    [:ok nil nil]
    (let [[outcome read] (door-read-of seam lane)]
      (if (= :no outcome)
        [:no read]
        (if-let [way (live-way-in read (.-way-word seam))]
          (let [bp (:base-point read)]
            [:ok {:who who :verifier (:id way) :at bp} bp])
          [:no (words/could-not :find-a-way-in {:why :no-way})])))))

(defn live-way
  "The base's live sign-in way of this runtime's word, as the door's read on
  the base's task gives it: [:ok way], [:ok nil] when there is none or the
  seam was opened with no door's read, or [:no word] when the read threw."
  [^Seam seam]
  (if (nil? (.-door-read seam))
    [:ok nil]
    (let [[outcome read] (door-read-of seam ids/base-lane)]
      (if (= :no outcome) [:no read] [:ok (live-way-in read (.-way-word seam))]))))

(defn- answered
  "`ends` is a moment of `System/nanoTime`."
  [^Seam seam receipt ends]
  (if (:could-not receipt)
    receipt
    (let [left-ms (max 0 (quot (unchecked-subtract (long ends) (System/nanoTime)) 1000000))]
      (assoc receipt :answer (door/answer-of (.-door seam) (:lane receipt) (:act-id receipt)
                                             (:digest receipt) left-ms)))))

(defn- sent-under
  "The one place that hands one act to the door: under the outcome of its
  sign-in, which `sent` and `send-at-deploy` make. `base-points` is a map of
  `{lane base-point}` from the same `door-read` turn, bound for
  `base-point-reader` so `:signed-in` and `:base-point` share one atomic
  read."
  [^Seam seam act signed-in base-points ends]
  (binding [*base-points* base-points]
    (answered seam (door/send-act (.-door seam) act signed-in) ends)))

(defn- sent
  "The act must already be held against its sender. `ends` is a moment of
  `System/nanoTime`. A non-UUID `:lane` skips `door-read` so it fails
  cleanly at the door (`:make-an-act-id`) without querying task 0."
  [^Seam seam act ends]
  (let [lane (get act :lane)]
    (if-not (uuid? lane)
      (sent-under seam act nil nil ends)
      (let [[outcome signed-in bp] (outcome-of seam (get act :who) lane)]
        (if (= :no outcome)
          signed-in
          (sent-under seam act signed-in (when (some? (.-door-read seam)) {lane bp}) ends))))))

(defn- ends-after
  [wait-ms]
  (unchecked-add (System/nanoTime) (* 1000000 (long wait-ms))))

(defn- send-now
  [^Seam seam caller {:keys [act wait-ms]}]
  (or (act-fault caller act)
      (ration seam caller :act)
      (sent seam act (ends-after wait-ms))))

(defn- outcomes-for-series
  "Resolves `outcome-of` once per distinct UUID lane in `held`. Stops
  querying once a non-UUID `:lane` is seen (the door rejects it at
  `:make-an-act-id` and ends the series there, without querying task 0).
  Gives `[:ok [{:act :signed-in :base-points} ...]]` or `[:no word]`."
  [^Seam seam who held]
  (let [has-dr? (some? (.-door-read seam))]
    (loop [left held seen {} out []]
      (if-let [[act & more] (seq left)]
        (let [lane (get act :lane)]
          (cond
            (not (uuid? lane))
            [:ok (into (conj out {:act act :signed-in nil :base-points nil})
                       (map (fn [a] {:act a :signed-in nil :base-points nil}))
                       more)]

            (contains? seen lane)
            (let [{:keys [signed-in base-points]} (get seen lane)]
              (recur more seen (conj out {:act act :signed-in signed-in :base-points base-points})))

            :else
            (let [[outcome signed-in bp] (outcome-of seam who lane)]
              (if (= :no outcome)
                [:no signed-in]
                (let [bps (when has-dr? {lane bp})
                      entry {:signed-in signed-in :base-points bps}]
                  (recur more
                         (assoc seen lane entry)
                         (conj out (assoc entry :act act))))))))
        [:ok out]))))

(defn- send-all-now
  "One result for each act that was tried. The series is sent under one
  sign-in, its first act's who's, with each distinct UUID lane stamped from
  its own task's atomic `door-read` (`outcome-of` and `:base-point` from the
  same turn). Every act is held against the caller, and against that one
  who, before anything is done for the series: when one is another's, or of
  the caller's other who, its word is the one result, nothing of the series
  is sent, and no sign-in is asked for. After that it stops at the first act
  that ends with a word, since a later act of a series can rest on an
  earlier one; the maker sends the rest again under the same picks.
  An interrupt that comes while the series is being sent is met by the
  door, not by the seam's `:find-her-sign-in`: one act more is handed to
  Rama's client, whose append throws, so its send ends `:append-cleanly`;
  no act after it is tried; and each receipt before it comes back with
  `{:could-not :read-the-answer}` as its answer. The wait is one span for
  the whole series."
  [^Seam seam caller {:keys [acts wait-ms]}]
  (let [ends (ends-after wait-ms)
        who (get (first acts) :who)
        not-hers (some (fn [act]
                         (or (act-fault caller act)
                             (when (not= who (get act :who))
                               (words/could-not :send-as-another {:at :who}))))
                       acts)]
    (if not-hers
      {:results [not-hers]}
      (let [[held stop] (reduce (fn [[held _] act]
                                  (if-let [fault (if (.isInterrupted (Thread/currentThread))
                                                   (words/could-not :find-her-sign-in {:why :ended})
                                                   (ration seam caller :act))]
                                    (reduced [held fault])
                                    [(conj held act) nil]))
                                [[] nil]
                                acts)
            [outcome items] (if (seq held) (outcomes-for-series seam who held) [:ok []])]
        (if (= :no outcome)
          {:results [items]}
          (let [receipts (loop [groups (partition-by :signed-in items)
                                out []]
                           (if-let [[grp & more] (seq groups)]
                             (let [signed-in (:signed-in (first grp))
                                   bps (apply merge (keep :base-points grp))
                                   got (binding [*base-points* bps]
                                         (door/send-acts (.-door seam) (mapv :act grp) signed-in))
                                   out' (into out got)]
                               (if (some :could-not got)
                                 out'
                                 (recur more out')))
                             out))
                results (mapv #(answered seam % ends) receipts)]
            {:results (if (and stop (not-any? :could-not receipts)) (conj results stop) results)}))))))

(defn send-at-deploy
  "The base's first acts, which its first owner sends at deploy (road (b);
  `softland.runtime.first-acts`), each with the outcome `{:who who
  :verifier :deploy :at point}`, the point being the base's as the door's
  read on its task gives it. The gate takes such an act only from her and
  only until the base's policy has ever held a way. No face calls it:
  `softland.runtime.sign-in/setup!` is the one caller. Each act is sent
  after the answer of the one before, and it stops at the first that is
  not accepted. Gives the receipt of each act sent, with its answer, or a
  word."
  [^Seam seam acts wait-ms]
  (if (nil? (.-door-read seam))
    (words/could-not :find-a-way-in {:why :no-way})
    (loop [acts acts got []]
      (if-let [[act & more] (seq acts)]
        (let [[outcome read] (door-read-of seam ids/base-lane)]
          (if (= :no outcome)
            (conj got read)
            (let [bp (:base-point read)
                  r (sent-under seam act {:who (get act :who) :verifier :deploy :at bp}
                                {ids/base-lane bp}
                                (ends-after wait-ms))]
              (if (= :accepted (get-in r [:answer :answer]))
                (recur more (conj got r))
                (conj got r)))))
        got))))

(defn- from-auth
  [got]
  (cond
    (:could-not got) (words/could-not :reach-auth {:got got})
    (:refused got) (words/could-not :take-that {:why (:refused got)})
    :else got))

(defn- derived
  "The first 16 bytes of a SHA-256, marked as a UUID of version 8. No choice
  of the UUID gives an id that another root, or another kind of thing, has.
  `more` are texts that the id is made of too, after the UUID."
  [kind root uuid & more]
  (let [digest (.digest (java.security.MessageDigest/getInstance "SHA-256")
                        (.getBytes (str/join "/" (concat ["softland" (name kind) root uuid] more))
                                   java.nio.charset.StandardCharsets/UTF_8))
        buffer (java.nio.ByteBuffer/wrap digest)
        high (-> (.getLong buffer) (bit-and (unchecked-long 0xFFFFFFFFFFFF0FFF)) (bit-or 0x8000))
        low (-> (.getLong buffer) (bit-and 0x3FFFFFFFFFFFFFFF) (bit-or (unchecked-long 0x8000000000000000)))]
    (UUID. high low)))

(defn- beneath?
  "`actors` is `:actors` of `softland.auth.client/under`. True when the
  ending of `above` would end `actor`, at any depth: the walk follows
  `:ends-with`, and reads who made an actor for nothing. It stops after as
  many steps as there are actors."
  [actors actor above]
  (let [ends-with (into {} (map (juxt :actor :ends-with)) actors)]
    (loop [at (get ends-with actor) steps (count actors)]
      (cond
        (nil? at) false
        (= at above) true
        (zero? steps) false
        :else (recur (get ends-with at) (dec steps))))))

(defn agent-of
  "An agent's id, made as law 60 says: the store's hash of its person and
  the pick, `uuid` (`softland.store.door.ids/agent-id`)."
  [root uuid]
  (ids/agent-id (keyword (str "person." root)) uuid))

(defn- her-record-of-agent
  "Her record that the agent is hers (law 60), sent as her own act when the
  caller is the person herself, under the pick of the agent, so that the
  word said again sends the same act. Nil for an agent that another agent
  made: the record is hers alone to send, and it waits for her."
  [^Seam seam ^Caller caller agent uuid]
  (when (person? caller)
    (sent seam (acts/whose-agent {:who (.-who caller) :agent (keyword (str "agent." agent)) :pick uuid})
          (ends-after 20000))))

(defn- make-agent-now
  "Two writes of Auth, the actor and its sign-in, each of which holds when
  it is made twice: a maker that was cut off between them says the word
  again. Then her record of whose agent it is, when she made it herself
  (`her-record-of-agent`), under `:whose`."
  [^Seam seam ^Caller caller {:keys [uuid label hash]}]
  (let [client (.-client seam)
        root (.-root caller)
        agent (agent-of root uuid)
        sign-in (derived :sign-in root uuid)
        now (now-ms)
        made (from-auth (auth/make-actor client {:root root :actor agent :made-by (.-actor caller)
                                                 :label label :at now}))]
    (if (:could-not made)
      made
      (let [until (+ now (long (:secret-ms (.-numbers seam))))
            begun (from-auth (auth/begin-sign-in client {:root root :actor agent :sign-in sign-in
                                                         :kind :program :hash hash :until until
                                                         :label label :at now}))]
        (if (:could-not begun)
          begun
          (cond-> {:made agent :root root :sign-in sign-in :until until}
            (person? caller) (assoc :whose (her-record-of-agent seam caller agent uuid))))))))

(defn- end-agent-now
  "An agent is ended by whoever's own ending would end it, at any depth.
  That is its maker and those above the maker while Auth keeps
  `:ends-with` as the maker."
  [^Seam seam ^Caller caller {:keys [agent]}]
  (let [client (.-client seam)
        root (.-root caller)
        got (auth/under client root)]
    (cond
      (:could-not got) (words/could-not :reach-auth {:got got})
      (not-any? (fn [actor] (= agent (:actor actor))) (:actors got))
      (words/could-not :find-the-agent {:why :not-known})
      (not (beneath? (:actors got) agent (.-actor caller)))
      (words/could-not :find-the-agent {:why :not-beneath})
      :else (from-auth (auth/end-actor client {:root root :actor agent :at (now-ms)})))))

;; ------------------------------------------------- invitations and accounts

(defn hash-of-email
  "`email-hash` under this seam's key."
  [^Seam seam address]
  (email-hash (.-email-key seam) address))

(defn- claim-of
  "Auth's claim for a claim of the wire, whose email is an address."
  [seam {:keys [by email hash]}]
  (if (= :email by)
    {:by :email :hash (hash-of-email seam email)}
    {:by :code :hash hash}))

(defn- invite-now
  "The person is derived from the inviter's root, the UUID and the claim,
  so no caller can form the id of a person whom another invited, or of one
  under another claim. The invite's op is fresh for each word that reaches
  the runtime, so the same word said again is judged by what stands: while
  her invitation waits it changes nothing, after it is over or was taken
  back she is invited anew as the same person, and after she entered by
  the claim Auth writes nothing beside her links, since an invite there
  that is not her own adds no account. `:herself` names the caller's own
  root, to add an account. The table gives the word to a person alone
  (`person?`), so the caller is she, at a browser, and `:invited-by` is her
  own id only for her own invite: no program holds her id. The end is this
  copy's: `:invitation-ms` from now."
  [^Seam seam ^Caller caller {:keys [uuid claim herself]}]
  (let [root (.-root caller)
        claim (claim-of seam claim)
        parts [(name (:by claim)) (:hash claim)]
        person (if herself root (apply derived :person root uuid parts))
        now (now-ms)]
    (from-auth (auth/invite (.-client seam)
                            {:person person :claim claim :invited-by (.-actor caller)
                             :at now :ends (+ now (long (:invitation-ms (.-numbers seam))))
                             :op-id (UUID/randomUUID)}))))

(defn- take-back-now
  "Takes back the invitation that waits under the claim, by the op that
  made it, as it was read, and only when the caller made it: an invitation
  that is not the caller's and one that is not there are told alike, so
  that whoever names a claim learns nothing of whom it names."
  [^Seam seam ^Caller caller {:keys [claim]}]
  (let [client (.-client seam)
        claim (claim-of seam claim)
        got (auth/invitation-of client claim)
        {:keys [invite invited-by]} (:invitation got)]
    (cond
      (:could-not got) (words/could-not :reach-auth {:got got})
      (or (nil? invite) (not= (.-actor caller) invited-by)) (words/could-not :find-the-invitation nil)
      :else (from-auth (auth/take-back client {:person (:person got) :claim claim :invite invite
                                               :at (now-ms)})))))

(defn- call-now
  [^Seam seam ^Caller caller word]
  (let [client (.-client seam)
        root (.-root caller)]
    (or
     (word-fault caller (:word word))
     (case (:word word)
       :who-am-i (about caller)

       :send (send-now seam caller word)

       :send-all (send-all-now seam caller word)

       :answer (door/answer-of (.-door seam) (:lane word) (:act-id word) (:digest word) (:wait-ms word))

       :read (or (query-fault caller (:query word))
                 (ration seam caller :read)
                 (read-path/read-once (.-read-path seam) (:query word)))

       :replace-secret
       (let [now (now-ms)
             until (+ now (long (:secret-ms (.-numbers seam))))
             old-hash @(.-hash caller)
             got (from-auth (auth/replace-secret client {:root root :sign-in (.-sign-in caller)
                                                         :old-hash old-hash :new-hash (:hash word)
                                                         :until until
                                                         :previous-until (+ now (long (:previous-ms (.-numbers seam))))
                                                         :at now}))]
         (if (:could-not got)
           got
           (do (reset! (.-hash caller) (:hash word))
               {:replaced (.-sign-in caller) :until until})))

       :sign-out
       (from-auth (auth/end-sign-in client {:root root :sign-in (.-sign-in caller) :at (now-ms)}))

       :open-session
       (or (session-paced seam (.-sign-in caller))
           (let [session (UUID/randomUUID)
                 now (now-ms)
                 until (+ now (long (:session-ms (.-numbers seam))))
                 driven-by (:driven-by word)
                 got (from-auth (auth/open-session client
                                                   (cond-> {:root root :sign-in (.-sign-in caller)
                                                            :session session :until until :at now}
                                                     (some? driven-by) (assoc :driven-by driven-by))))]
             (if (:could-not got)
               got
               {:open session :until until :driven-by driven-by})))

       :close-session
       (from-auth (auth/close-session client {:root root :session (.-session caller) :at (now-ms)}))

       :invite (invite-now seam caller word)

       :take-back-invite (take-back-now seam caller word)

       :accounts
       (let [got (auth/accounts-of client root)]
         (if (:could-not got) (words/could-not :reach-auth {:got got}) got))

       :unlink-account
       (from-auth (auth/unlink client {:account (:account word) :link (:link word) :person root :at (now-ms)}))

       :make-agent (make-agent-now seam caller word)

       :end-agent (end-agent-now seam caller word)

       :under
       (let [got (auth/under client root)]
         (if (:could-not got)
           (words/could-not :reach-auth {:got got})
           (let [now (now-ms)]
             (update got :sign-ins (fn [sign-ins]
                                     (filterv (fn [s] (< now (long (:until s)))) sign-ins))))))

       :end-sign-in
       (let [got (auth/end-sign-in client {:root root :sign-in (:sign-in word) :at (now-ms)})]
         (if (= :no-such-sign-in (:refused got))
           (words/could-not :find-the-sign-in nil)
           (from-auth got)))

       (words/could-not :read-the-word {:why :word-not-known :at :word})))))

(defn call
  "`word` must be in its one form (`softland.wire.words/check`). `:watch`
  and `:leave` are a face's, since a face holds the watches of its
  connection. Gives a task of the word's result as plain data, or of one of
  the runtime's words. Who may say a word is the table's
  (`softland.wire.words/words`, held by `word-fault`): a visitor reads, and
  every other word but `:who-am-i` gives her `:find-her-sign-in`.

  The seam checks nothing of an act's form, as the door checks nothing: a
  gate refuses a wrong act under its act-id, and the log keeps it."
  [seam caller word]
  (on-its-own-thread seam (fn [] (call-now seam caller word))))

(defn- a-person-party?
  "True for `:person.<uuid>`, the party of a person as the runtime names one
  (`actor-party`), and for nothing else: the store takes a person's id with
  any text after its dot."
  [who]
  (and (= :person (act/party-kind who))
       (= who (try (let [id (UUID/fromString (subs (name who) (count "person.")))]
                     (actor-party id id))
                   (catch IllegalArgumentException _ nil)))))

(defn send-her-making
  "The making act of a person's own lane, sent for her at her first
  sign-in, before any caller of hers exists. No face calls it:
  `softland.runtime.sign-in` is the one caller, and the pure proof reads
  the source to hold that. It takes one act for each person and pick, the
  one that `softland.wire.acts/making` builds with her as its maker and its
  one owner, standing on nothing and naming no setting. Any other is
  `:send-as-another`: one that gives her lane to somebody else, ends a
  thing or says one thing more. Gives the receipt with the answer, or a
  word."
  [^Seam seam act wait-ms]
  (let [who (get act :who)
        pick (get act :pick)]
    (if (and (a-person-party? who) (uuid? pick)
             (= act (acts/making {:maker who :person who :pick pick :stands-on []})))
      (sent seam act (ends-after wait-ms))
      (words/could-not :send-as-another {:at :who}))))

(defn read-as-system
  "`softland.runtime.sign-in` is the one caller."
  [^Seam seam query]
  (if-not (= :system (get query :asker))
    (words/could-not :send-as-another {:at :asker})
    (read-path/read-once (.-read-path seam) query)))

;; ---------------------------------------------------------------- the flows

(defn- live-now
  "The caller must have a who. One read of Auth. The caller proved its
  secret when it was made; what is read here is whether its sign-in and its
  session still stand. So a caller outlives a replacing of its secret, as
  its session does."
  [^Seam seam ^Caller caller]
  (let [got (auth/who-is (.-client seam) {:root (.-root caller) :sign-in (.-sign-in caller)
                                          :session (.-session caller)})]
    (if (:could-not got)
      [:not-reached (words/could-not :reach-auth {:got got})]
      (let [now (now-ms)
            [verdict until-or-why] (lasting (:sign-in got) now)
            fault (when (.-session caller) (session-fault got (.-sign-in caller) now))]
        (cond
          (= :not verdict) [:not (no-sign-in until-or-why)]
          fault [:not fault]
          :else [:live {:until until-or-why :session-until (:until (:session got))}])))))

(defn- seems-gone?
  "`until` is the end that is held for her sign-in, and `value` what Auth
  pushed as watched under her root. True is a reason to read, and no
  judgment: a sign-in or a session that the value does not hold has not
  ended for that, and it stays true at each push for as long as the value
  does not hold her, so each push is then a read."
  [^Caller caller until value]
  (let [sign-in (get-in value [:sign-ins (.-sign-in caller)])]
    (or (nil? sign-in)
        (not= until (:until sign-in))
        (and (.-session caller)
             (not= (.-sign-in caller) (get-in value [:sessions (.-session caller) :sign-in]))))))

(defn standing
  "A flow that gives nothing while the caller is live, then one word,
  `:find-her-sign-in`, `:find-her-session` or `:reach-auth`, and ends. A
  visitor's flow gives nothing and never ends by itself. Cancelling it
  stops the listening.

  It listens for her root first and reads Auth after, so no change falls
  between the two. A push that does not show her as she is held is only a
  reason to read: a push can be behind a write, and what Auth watches under
  her root is thinned by the clock of whichever copy wrote last, so she can
  stand and not be in it. The read decides: a sign-in or a session that
  someone ended is over for good; one that nobody ended is held against
  this copy's clock, and stands until its time passes here. A read also
  comes when the time of her secret or of her session comes near, and it
  moves the session's time on when that is due. A secret that was
  replaced moves the sign-in's end; a session is never ended by that.

  When Auth's watch of her root is lost, the flow ends with `:reach-auth`
  and reads nothing: a caller that nothing watches could outlive its
  sign-in. The system connects again, and is watched anew.

  Each read, and the telling of a lost watch, runs on a thread of the
  seam's own: the standing's thread that hands it on returns at once, and
  one listener that blocks while it ends its connection holds back no
  other."
  [^Seam seam ^Caller caller]
  (let [subject
        (fn [!]
          (if (nil? (.-who caller))
            (fn [] nil)
            (let [state (atom {:until (.-until caller) :timer nil :done? false})
                  ^ReentrantLock lock (ReentrantLock.)
                  with-lock (fn [f]
                              (.lock lock)
                              (try (f) (finally (.unlock lock))))
                  executor ^ExecutorService (.-executor seam)
                  ;; Called under the lock. Gives the word when this is the
                  ;; first end, else nil.
                  ending (fn [word]
                           (when-not (:done? @state)
                             (swap! state assoc :done? true)
                             word))
                  ;; The word is said outside the lock: what rests on the
                  ;; flow (a face's connection) can block while it tells its
                  ;; system, and holds no lock of the standing meanwhile.
                  end! (fn [word]
                         (when-let [word (with-lock (fn [] (ending word)))]
                           (! word)))
                  failed (fn [^Throwable t]
                           (words/could-not :reach-auth {:why :standing-failed
                                                         :threw (.getName (class t))}))
                  check! (fn check! []
                           (when-let [word
                                      (with-lock
                                        (fn []
                                          (when-not (:done? @state)
                                            (try
                                              (let [[verdict got] (live-now seam caller)]
                                                (if (= :live verdict)
                                                  (let [session-until (when-let [held (:session-until got)]
                                                                        (moved-on! seam (.-root caller) (.-sign-in caller)
                                                                                   (.-session caller) held))
                                                        ;; The next look: when the secret's
                                                        ;; time passes, or right after half of
                                                        ;; the session's span is left (always
                                                        ;; strictly before session expiry).
                                                        now (now-ms)
                                                        span (long (:session-ms (.-numbers seam)))
                                                        next (cond-> (- (long (:until got)) now)
                                                               session-until
                                                               (min (let [left (- (long session-until) now)
                                                                          half (quot span 2)
                                                                          pad (min 50 (max 1 (quot half 2)))]
                                                                      (if (< (* 2 left) span)
                                                                        (min left 1000)
                                                                        (min (max 1 (dec left)) (+ pad (- left half)))))))]
                                                    (when-let [timer (:timer @state)]
                                                      (.cancel ^ScheduledFuture timer false))
                                                    (swap! state assoc
                                                           :until (:until got)
                                                           :timer (.schedule ^ScheduledExecutorService (.-timer seam)
                                                                             ^Runnable
                                                                             (fn []
                                                                               (try (.execute executor check!)
                                                                                    (catch Throwable t (end! (failed t)))))
                                                                             (long (max 1 next))
                                                                             TimeUnit/MILLISECONDS))
                                                    nil)
                                                  (ending got)))
                                              (catch Throwable t
                                                (ending (failed t)))))))]
                             (! word)))
                  stop (standing/listen!
                        (.-standing seam) (.-root caller)
                        (fn [value]
                          (cond
                            (= standing/not-reached value)
                            (let [lost (fn [] (end! (words/could-not :reach-auth {:why :watch-lost})))]
                              (try (.execute executor ^Runnable lost)
                                   (catch Throwable _ (lost))))

                            (seems-gone? caller (:until @state) value)
                            (try (.execute executor check!)
                                 (catch Throwable t (end! (failed t)))))))]
              (.execute executor check!)
              (fn []
                (stop)
                (with-lock
                  (fn []
                    (swap! state assoc :done? true)
                    (when-let [timer (:timer @state)]
                      (.cancel ^ScheduledFuture timer false))))))))]
    (m/eduction (take 1) (m/observe subject))))

(defn watch
  "A flow of the read path's own messages
  (`softland.store.read-path/read-live`), with `{:ended word}` once, as the
  last thing. The read is opened when the flow is first listened to, on a
  thread of the seam's own, and left when the flow is cancelled or has
  ended. A query that names another asker than the caller, and a read that
  could not be opened, give `{:ended word}` and nothing else.

  The seam does not end a watch when its caller stops being live: the face
  holds `standing` beside its watches and cancels them, so that one
  listening serves every watch of a connection.

  What waits for a slow reader is merged by place
  (`softland.wire.watching/merged`): she is handed fewer and larger things,
  in order, and never a present that is wrong. Each thing is handed on from
  a thread of the seam's own: the thread of Rama's client that brought a
  change has returned by then."
  [^Seam seam ^Caller caller query]
  (let [subject
        (fn [!]
          (let [^ReentrantLock lock (ReentrantLock.)
                state (atom {:left? false :handle nil :ended? false})
                rp (.-read-path seam)
                released? (atom true)
                release-once! (fn []
                                (when (compare-and-set! released? false true)
                                  (release-watch! seam caller)))
                tell! (fn [message]
                        ;; One call of `!` at a time, and none after an end.
                        (.lock lock)
                        (try
                          (when-not (:ended? @state)
                            (when (contains? message :ended)
                              (swap! state assoc :ended? true)
                              (release-once!))
                            (! message))
                          (finally (.unlock lock))))
                leave! (fn []
                         (let [{:keys [handle]} (swap! state assoc :left? true)]
                           (release-once!)
                           (when handle (read-path/leave rp handle))))
                fault (or (word-fault caller :watch)
                          (query-fault caller query)
                          (ration seam caller :watch)
                          (let [capped (acquire-watch! seam caller)]
                            (when-not capped (reset! released? false))
                            capped))]
            (if fault
              (tell! {:ended fault})
              (try
                (.execute ^ExecutorService (.-executor seam)
                          (fn []
                            (try
                              (let [got (read-path/read-live rp query tell!)]
                                (if (:could-not got)
                                  (do (tell! {:ended got}) (leave!))
                                  (let [handle (:leave-with got)]
                                    ;; The flow can be left while the read opens.
                                    (when (:left? (swap! state assoc :handle handle))
                                      (read-path/leave rp handle)))))
                              (catch Throwable t
                                (tell! {:ended (words/could-not :do-the-word {:threw (.getName (class t))})})
                                (leave!)))))
                (catch Throwable t
                  (tell! {:ended (words/could-not :do-the-word {:threw (.getName (class t))})})
                  (leave!))))
            leave!))]
    (m/eduction
     (watching/through (fn [message] (contains? message :ended)))
     (m/ap (let [waits (m/?> (m/relieve watching/merged (m/observe subject)))
                 waits (m/? (on-its-own-thread seam (fn [] waits)))]
             (m/?> (m/seed (watching/messages waits))))))))
