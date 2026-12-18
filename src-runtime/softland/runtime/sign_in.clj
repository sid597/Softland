(ns softland.runtime.sign-in
  "What sign-in does: how an account that its provider has proven becomes a
  person with a lane of her own, how a browser and a program come to stand
  for somebody, and how a deployment is born. Each call blocks, and a face
  calls it on a thread that is cheap to hold.

  What sign-in keeps lives in Auth, and the store holds none of it: her
  account's number is in Auth, with the link, and in no act. Auth is handed
  nothing else that names her. To match her email it is given a hash under
  the runtime's key (`softland.runtime.seam/email-hash`), and what the
  provider said of her, her address, her name and her picture, is not handed
  on (Sid, 15 December 2026): Auth's log is never trimmed by an ordinary
  write, and nothing read it back. `enter` takes a map `:says`, and gets an
  empty one. An invitation is a person id that waits for an account
  until its end.

  Auth first, the store second. A first sign-in writes in two modules: the
  link in Auth, and the act that makes her own lane in the store. Auth
  fixes the pick of that act at the first `enter` of her account, and
  gives it back at every later one; the store makes the lane's id from her
  and the pick, and the act's id from her, the lane and the pick. The act
  is built from her and the pick and from nothing else
  (`softland.wire.acts/making`), so every copy of the runtime sends the
  same act with the same digest, and a gate takes it once. When the answer says accepted,
  Auth is told that the lane is made. A break anywhere between leaves a
  person whose lane is not marked as made, and the next `enter` of her
  account sends the act again. The other order would leave lanes that no
  account leads to.

  The system writes no act (law 22). The act that makes her own lane is
  hers, sent for her at her first sign-in
  (`softland.runtime.seam/send-her-making`): she is its maker and its one
  owner (law 55). The base's first acts are its first owner's, sent at
  deploy (law 23, road (b)) by `setup!`, with her keys
  (`softland.runtime.first-acts`). Until the base has its owner and a live
  sign-in way of this runtime's, no sign-in is taken from anyone
  (`way-in`). She herself writes her name, as a row on her own id in her own
  lane, under `name-key`, standing on her ownership."
  (:require [clojure.string :as str]
            [missionary.core :as m]
            [softland.auth.client :as auth]
            [softland.runtime.first-acts :as first-acts]
            [softland.runtime.seam :as seam]
            [softland.store.door.ids :as ids]
            [softland.wire.acts :as acts]
            [softland.wire.credential :as credential]
            [softland.wire.words :as words])
  (:import [java.nio ByteBuffer]
           [java.nio.charset StandardCharsets]
           [java.security MessageDigest]
           [java.util UUID]))

(def name-key
  "The key under which a person's own id holds the name that she
  confirmed, in her own lane."
  :person/name)

(def ^:private answer-wait-ms
  "How long a step waits for the answer of an act that it sent."
  20000)

(def ask-ms
  "How long a program's sign-in that is under way waits for her answer."
  600000)

(defn- could-not
  [step got]
  {:could-not :write-her-sign-in :at step :got got})

(defn- id-from-text
  [^String text]
  (let [hash (.digest (MessageDigest/getInstance "SHA-256") (.getBytes text StandardCharsets/UTF_8))
        buffer (ByteBuffer/wrap hash 0 16)
        high (.getLong buffer)
        low (.getLong buffer)]
    (UUID. (bit-or (bit-and high (bit-not 0xF000)) 0x8000)
           (bit-or (bit-and low 0x3FFFFFFFFFFFFFFF) Long/MIN_VALUE))))

(defn- person-party
  "The store's party ID for a person UUID (`CONTRACT.md` §2.1: `:person.<id>`)."
  [id]
  (keyword (str "person." id)))

(defn- agent-party
  "The store's party ID for an agent UUID (`CONTRACT.md` §2.1: `:agent.<id>`)."
  [id]
  (keyword (str "agent." id)))

(defn her-making
  "The act that makes her own lane: hers, with the pick that Auth keeps for
  it, standing on nothing, with no setting but the store's defaults. Its
  lane is the one made from her and the pick."
  [person pick]
  (let [her (person-party person)]
    (acts/making {:maker her :person her :pick pick :stands-on []})))

(defn- accepted?
  [sent]
  (= :accepted (get-in sent [:answer :answer])))

(defn- refused-for-good?
  "The store's gate judged the act and refused it: its answer says so. A
  word, a wait that passed and an answer that waits are not."
  [sent]
  (= :refused (get-in sent [:answer :answer])))

;; ------------------------------------------------------------------ a sign-in

(declare enter-now! way-in)

(defn enter!
  "An account that its provider has proven comes in. `:account` is
  [provider subject]; `:email`, the address that the provider vouches for,
  or nil, of which Auth is given the hash alone; `:code-hash`, the hash of
  an invitation's code that came with the sign-in, or nil. An account that has no person and proves no claim gets
  `:take-that` with `:why :not-invited`. A person whose lane is marked as
  made costs one write of Auth and nothing else.

  Nothing is written while the base has no owner or no live way of this
  runtime's (`way-in`): the word says so. When the
  gate refuses her making act, Auth is told (`own-lane-refused`), so that
  her next sign-in draws a new pick and sends a new act; a crash, a wait
  that passed or an answer that waits sends the same act again (Sid, 17
  December 2026)."
  [the-seam {:keys [account email code-hash]}]
  (if-let [shut (way-in the-seam)]
    shut
    (enter-now! the-seam account email code-hash)))

(defn- enter-now!
  [the-seam account email code-hash]
  (let [client (seam/auth-of the-seam)
        entered (auth/enter client {:account account
                                    :says {}
                                    :email-hash (when email (seam/hash-of-email the-seam email))
                                    :code-hash code-hash
                                    :own-lane-pick (UUID/randomUUID)
                                    :at (seam/now-ms)})]
    (cond
      (:could-not entered) (words/could-not :reach-auth {:got entered})
      (:refused entered) (words/could-not :take-that {:why (:refused entered)})
      (:own-lane-made? entered) {:person (:person entered)
                                 :own-lane (seam/own-lane-for (:person entered) (:own-lane-pick entered))}
      :else
      (let [{:keys [person own-lane-pick]} entered
            act (her-making person own-lane-pick)
            sent (seam/send-her-making the-seam act answer-wait-ms)]
        (if-not (accepted? sent)
          (let [turned (when (refused-for-good? sent)
                         (auth/own-lane-refused client {:person person :refused own-lane-pick
                                                        :pick (UUID/randomUUID) :at (seam/now-ms)}))]
            (cond-> (could-not :make-her-own-lane sent)
              turned (assoc :pick-turned (boolean (:turned turned)))))
          (let [marked (auth/own-lane-made client {:person person :at (seam/now-ms)})]
            (if (or (:could-not marked) (:refused marked))
              (words/could-not :reach-auth {:got marked})
              {:person person :own-lane (:lane act)})))))))

(defn begin-browser!
  "`:credential` is the text for the cookie. The runtime makes the secret
  here and keeps none of it: Auth holds its hash."
  [the-seam person]
  (let [secret (credential/make-secret)
        sign-in (UUID/randomUUID)
        now (seam/now-ms)
        until (+ now (long (:secret-ms (seam/numbers-of the-seam))))
        begun (auth/begin-sign-in (seam/auth-of the-seam)
                                  {:root person :actor person :sign-in sign-in :kind :browser
                                   :hash (credential/hash-of secret) :until until
                                   :label "a browser" :at now})]
    (cond
      (:could-not begun) (words/could-not :reach-auth {:got begun})
      (:refused begun) (words/could-not :take-that {:why (:refused begun)})
      :else {:credential (credential/text person sign-in secret) :until until})))

;; -------------------------------------------------------------------- her name

(defn name-of
  "Nil when she has confirmed none, and when the read failed. One read of
  her own lane, as herself."
  [the-seam caller]
  (when-let [lane (seam/own-lane-of caller)]
    (when-let [root (seam/root-of caller)]
      (let [who (person-party root)
            answer (m/? (seam/call the-seam caller
                                   {:word :read
                                    :query {:asks [:place who name-key] :asker (seam/who-of caller)
                                            :through [[lane (acts/default-part lane)]]}}))
            value (get-in answer [:place :value])]
        (when (string? value) value)))))

(defn name!
  "The caller must be the person herself. `pick` is the act's, which the
  page made, so that a form that is posted twice is one act. The row is
  written into the tools' default part of her own lane, standing on her
  ownership there."
  [the-seam caller name pick]
  (let [who (seam/who-of caller)]
    (m/? (seam/call the-seam caller
                    {:word :send
                     :act (acts/rows {:who who
                                      :lane (seam/own-lane-of caller)
                                      :pick pick
                                      :stands-on [(seam/ownership-of caller)]
                                      :facts [{:e who :k name-key :v name}]})
                     :wait-ms answer-wait-ms}))))

;; -------------------------------------------------- a program's sign-in

(declare ask-now! way-in her-record-of-agent)

(defn ask!
  "`:hash` is the hash of the secret that becomes the program's credential
  at her yes, and `:asking-hash` the hash of the secret with which it asks
  how its ask stands; the program made both and keeps both. `:asks` is what
  the program says of itself. A code is made here at random; one that is in
  use is made again, five times at most. Nothing is written while the base
  has no owner or no live way of this runtime's (`way-in`)."
  [the-seam {:keys [hash asking-hash asks]}]
  (if-let [shut (way-in the-seam)]
    shut
    (ask-now! the-seam {:hash hash :asking-hash asking-hash :asks asks})))

(defn- ask-now!
  [the-seam {:keys [hash asking-hash asks]}]
  (let [client (seam/auth-of the-seam)]
    (loop [tries 5]
      (let [code (credential/make-code)
            now (seam/now-ms)
            ends (+ now ask-ms)
            got (auth/ask client {:code code :hash hash :asking-hash asking-hash :asks asks :ends ends :at now})]
        (cond
          (:could-not got) (words/could-not :reach-auth {:got got})
          (:asked got) {:code code :ends ends}
          (pos? tries) (recur (dec tries))
          :else (words/could-not :take-that {:why (:refused got)}))))))

(defn asked
  "What a program that waits is told, against the secret for asking alone:
  the ask's other hash, of the secret that becomes the credential, is not
  read here, so that secret sent in this one's place is a wrong secret.
  With `:state :yes` come the root, the actor and the sign-in, to which the
  program adds the secret that it kept. A code that names no ask and a
  secret that is not the ask's give the same word, `:find-the-ask`: whoever
  holds a wrong secret learns nothing of an ask."
  [the-seam code asking-secret]
  (let [got (auth/ask-of (seam/auth-of the-seam) code)]
    (cond
      (and (map? got) (:could-not got)) (words/could-not :reach-auth {:got got})
      (nil? got) (words/could-not :find-the-ask nil)
      (not (credential/same-hash? (credential/hash-of asking-secret) (:asking-hash got)))
      (words/could-not :find-the-ask nil)
      (= :yes (:state got)) (assoc (select-keys (:answer got) [:root :actor :sign-in]) :state :yes)
      (= :no (:state got)) {:state :no}
      (<= (long (:ends got)) (seam/now-ms)) {:state :over}
      :else {:state :waiting :ends (:ends got)})))

(defn ask-shown
  "What the page on which she answers shows of an ask."
  [the-seam code]
  (let [got (auth/ask-of (seam/auth-of the-seam) code)]
    (when (and (map? got) (not (:could-not got)))
      (select-keys got [:asks :state :ends]))))

(defn answer!
  "The caller is the person herself, signed in at a browser. For a yes,
  `:label` is the name of a new agent, `:agent` the id of a live agent of
  hers. A yes with neither names her, and Auth refuses it `:is-a-person`:
  no program acts under her own id. A new agent's id is made as law 60
  says, from her and a pick (`softland.runtime.seam/agent-of`), the pick
  being made from her root, the code and its name: her page posted twice
  names one agent, and a new agent of another name is another answer. Gives
  what Auth gave, with `:actor-named`, the actor that this answer named:
  Auth gives the answer that stands, which can be an earlier one. For a new
  agent, `:whose` is what her record that it is hers gave
  (`her-record-of-agent`)."
  [the-seam caller code {:keys [yes? label agent]}]
  (if-not (seam/person? caller)
    (words/could-not :do-that-as-an-agent nil)
    (let [root (seam/root-of caller)
          now (seam/now-ms)
          pick (when (and yes? label) (id-from-text (str "softland/new-agent-at-yes/" root "/" code "/" label)))
          actor (cond pick (seam/agent-of root pick)
                      (and yes? agent) agent
                      :else root)
          got (auth/answer-ask (seam/auth-of the-seam)
                               {:code code
                                :yes? (boolean yes?)
                                :root root
                                :actor actor
                                :new-agent (when (and yes? label) {:label label})
                                :sign-in (UUID/randomUUID)
                                :until (+ now (long (:secret-ms (seam/numbers-of the-seam))))
                                :at now})]
      (cond
        (:could-not got) (words/could-not :reach-auth {:got got})
        (:refused got) (words/could-not :take-that {:why (:refused got)})
        (and pick (= actor (get-in got [:yes :actor])))
        (assoc got :actor-named actor :whose (her-record-of-agent the-seam caller actor pick))
        :else (assoc got :actor-named actor)))))

(defn her-record-of-agent
  "Her record that the agent is hers (law 60), sent as her own act through
  the seam, under the agent's pick: the same yes sends the same act."
  [the-seam caller agent pick]
  (m/? (seam/call the-seam caller
                  {:word :send
                   :act (acts/whose-agent {:who (seam/who-of caller) :agent (agent-party agent) :pick pick})
                   :wait-ms answer-wait-ms})))


(defn pick-of-a-yes
  "The pick of the act that one yes writes, made from her root and the
  sign-in that the yes begins: her page posted twice, and a copy of the
  runtime that was cut off, send the same act. No client makes it: a
  program finds what it holds by asking (the store's read of `:held`). The
  first 16 bytes of a SHA-256, marked as a UUID of version 8."
  [root sign-in]
  (let [id (fn [kind]
             (let [digest (.digest (MessageDigest/getInstance "SHA-256")
                                   (.getBytes (str "softland/lent-at-yes/" kind "/" root "/" sign-in)
                                              StandardCharsets/UTF_8))
                   buffer (ByteBuffer/wrap digest)
                   high (-> (.getLong buffer) (bit-and (unchecked-long 0xFFFFFFFFFFFF0FFF)) (bit-or 0x8000))
                   low (-> (.getLong buffer) (bit-and 0x3FFFFFFFFFFFFFFF) (bit-or (unchecked-long 0x8000000000000000)))]
               (UUID. high low)))]
    (id "act")))

(defn lent-at-yes
  "The pick of the act that her yes writes, and the id of the permission
  that it lends: the item at the act's index 0, in her own lane."
  [caller standing]
  (let [pick (pick-of-a-yes (:root standing) (:sign-in standing))]
    {:pick pick
     :permission (ids/item-id (ids/act-id (seam/who-of caller) (seam/own-lane-of caller) pick) 0)}))

(defn lend!
  "What her yes lends to the agent that it signed in: her own act, sent for
  her as she posts the page, under the pick of the yes (`lent-at-yes`), so
  that a page posted twice is one act. Its one fact lends the agent
  `rights`, a set of `:see`, `:write` and `:give`, on the tools' default
  part of her own lane, from her ownership there, on which the act stands:
  it falls with what it was lent from (law 26). No program writes it.
  `standing` is what Auth's answer gave, `{:root :actor :sign-in}`. Gives
  what the send gave."
  [the-seam caller standing rights]
  (m/? (seam/call the-seam caller
                  {:word :send
                   :act (acts/permission {:who (seam/who-of caller)
                                          :lane (seam/own-lane-of caller)
                                          :pick (:pick (lent-at-yes caller standing))
                                          :holder (agent-party (:actor standing))
                                          :from (seam/ownership-of caller)
                                          :rights rights
                                          :lent? true})
                   :wait-ms answer-wait-ms})))

(defn held-now
  "What the agent that `standing` signed in holds in her own lane as it
  stands now: the store's read of `:held`, asked as her about the agent.
  Gives the read's answer, each permission there that stands with what it
  allows now, or the read path's word when the read failed."
  [the-seam caller standing]
  (m/? (seam/call the-seam caller
                  {:word :read
                   :query {:asks [:held (agent-party (:actor standing))]
                           :asker (seam/who-of caller)
                           :lane (seam/own-lane-of caller)}})))

;; ------------------------------------------------------- a deployment's birth

(defn born?
  "Whether this deployment is born: the base has its owner, as her seat at
  deploy gives it (road (b)). Gives true, false, or a word of the read path
  when the read failed. One read of the base's lane."
  [the-seam]
  (let [answer (seam/read-as-system the-seam {:asks [:lane] :lane ids/base-lane :asker :system})]
    (cond
      (:could-not answer) answer
      :else (boolean (and (:made answer) (seq (get-in answer [:owners :seats])))))))

(defn way-in
  "Nil when this runtime lets callers in: the base has its owner and a live
  sign-in way of this runtime's word (`softland.runtime.seam/live-way`).
  Else a word, `:find-a-way-in` with `:why` `:no-owner` or `:no-way`, or
  the word of a read that failed: no sign-in is then taken from anyone, and
  the seam sends no act (brief C, part C2; Sid, sitting 3). One read of the
  base's lane and one door's read on the base's task."
  [the-seam]
  (let [born (born? the-seam)]
    (cond
      (map? born) born
      (not born) (words/could-not :find-a-way-in {:why :no-owner})
      :else (let [[outcome way] (seam/live-way the-seam)]
              (cond
                (= :no outcome) way
                way nil
                :else (words/could-not :find-a-way-in {:why :no-way}))))))

(defn setup!
  "A deployment's birth: the base's first acts, sent by its first owner at
  deploy, then her invitation in Auth, under her person id.

  `:person` is her id, made before any sign-in: her account links to it at
  her first sign-in. `:keys` are hers (`softland.runtime.first-acts`): the
  active one whole, with which the acts are signed, and the spare's public
  half. `:way` is the word of the first sign-in way, this runtime's. Her
  five first acts are sent in their order, each after the answer of the one
  before, with `:deploy` as the verifier of their sign-in
  (`softland.runtime.seam/send-at-deploy`); the same person and keys make
  the same acts, so a run that was cut off sends them again and the store
  takes each once. The system sends nothing (law 22).

  Then Auth. `:email` is the address of her account, as her provider
  vouches for it. She waits under her email until `:ends`, the seam's
  `:invitation-ms` from now, as every invitation does. While her invitation
  waits, or once she has entered, another id is refused `:claim-in-use`,
  since the claim names the first. Each run is a new invite, with an op of
  its own, so that a run after her invitation is over invites her anew. A
  run after she has entered writes no invitation: the system's invite is
  not her own, and Auth writes only hers beside her links. Her own lane is
  made at her first sign-in, as everybody's is.

  Gives `{:person :acts :ends :entered? :base}`: `:acts`, the answer of
  each act sent; `:ends`, the end of the invitation that waits under her
  email after the run, nil when none does or when the read failed;
  `:entered?`, true when none waits and a link of hers stands under her
  email; `:base`, `:born` once the base has its owner. When an act is not
  accepted, nothing is written to Auth and the word says which."
  [the-seam {:keys [email person keys way]}]
  (if-not (first-acts/valid-way? way)
    (assoc (could-not :make-the-base {:why :bad-way :way way}) :person person :acts [])
    (let [client (seam/auth-of the-seam)
          sent (seam/send-at-deploy the-seam (first-acts/acts person keys way) answer-wait-ms)
          answers (if (map? sent) [sent] (mapv (fn [r] (or (:could-not r) (get-in r [:answer :answer]) (:could-not (:answer r)))) sent))]
      (if-not (and (vector? sent) (= 5 (count sent)) (every? accepted? sent))
        (assoc (could-not :make-the-base (if (map? sent) sent (peek sent))) :person person :acts answers)
        (let [now (seam/now-ms)
              ends (+ now (long (:invitation-ms (seam/numbers-of the-seam))))
              claim {:by :email :hash (seam/hash-of-email the-seam email)}
              invited (auth/invite client {:person person :claim claim
                                           :invited-by :system :at now :ends ends :op-id (UUID/randomUUID)})]
          (cond
            (:could-not invited) (words/could-not :reach-auth {:got invited})
            (:refused invited) (words/could-not :take-that {:why (:refused invited) :person person})
            :else
            ;; Not `ends`: a run while her invitation waits changes nothing, and
            ;; the end that stands is the first run's.
            (let [stands (auth/invitation-of client claim)
                  read? (and (map? stands) (not (:could-not stands)))
                  waits (when read? (:invitation stands))]
              {:person person
               :acts answers
               :ends (:ends waits)
               :entered? (boolean (and read? (nil? waits) (pos? (long (or (:links stands) 0)))))
               :base (if (true? (born? the-seam)) :born :not-born)})))))))
