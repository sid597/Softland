(ns softland.command.main
  "The command line: Softland from a terminal. It is signed in as an agent
  of hers, with a who of its own, and what it may do is what it was given:
  at her yes, what she ticked in her own lane, and what was given it since.
  No program is a person: the commands that only she may say, at a browser
  (`invite`, `under`, `end-sign-in`), are in the list and get the runtime's
  refusal, since whether one of them can be lent to a program is open.
  `give` to a person is refused by a gate today: passing to a person needs
  `:give`, what her yes lends holds none, and no page lends it. To an agent
  or a run it lends beneath what this program holds.

  The commands are the entries of `commands`, the one list of them: for
  each, how it is typed, the flags that it takes, what it does, and the
  function that does it. A command that is typed with another number of
  plain arguments, with a flag that it does not take, with a flag whose
  value is left out, or with a flag twice, is not run and nothing is
  connected for it: a slip must not become another command. `write e k`
  with the value left out would be sent as a retract, and `write e k v
  --lane` with the lane left out would be written into her own lane.
  The same holds for a value that begins as data and does not read: it is
  not stored as a text.

  Every command takes `--as file`, the file that holds the sign-in, when
  it is not the default. A command that writes or reads takes `--lane id`,
  the lane, when it is not the person's own; one that writes takes
  `--stands-on id`, what the act stands on (law 59), and `--part id`, the
  part that it writes into when it is not the tools' default, the part
  whose id is the lane's own (`softland.wire.acts/default-part`). `read` and
  `entity` take `--lanes a,b,c` in its place: a list of lanes, nearest
  first, each read in the part of `--part` or the tools' default part
  (the query's `:through`). With both, the command is not run. `raised`
  is not run without `--lanes`, and is not built: reading an act back
  comes after act 1.

  What an act stands on. No client makes an id of the store's: with no
  `--stands-on`, `write` and `give` first ask the runtime what this
  program holds in the act's lane, the store's read of `:held` asked as
  itself (as its run, with `--run`), and stand on the first entry there,
  in the store's order (ownerships, then permissions, the latest first),
  that allows the act: writing for `write`, seeing and giving for
  `give … see`, and seeing, writing and giving for `give … act` (laws 24,
  60: a borrower passing a right on always needs `:give`). When none
  allows it, the act is not sent. `send` asks nothing: an act in a file
  names what it stands on.

  Every act is built in the store's list of fields by the wire's
  `softland.wire.acts`, with a `:pick` and no act id: the door makes the
  act's id from who, lane and pick. A command makes a new pick each time it
  is run, so a command run twice is two acts; a file that is sent keeps its
  picks in its journal, so a file sent twice is its acts once.

  Values. `e`, `k`, `v`, a who, a lane, a permission and an id are read as
  EDN; a UUID is typed bare, or as EDN writes one. Plain words stay text:
  a bare word (`oak`), and words that are no EDN (`hello world`), are
  taken as a string. A value that begins as data is held to being data:
  when what is typed begins as a map, a vector, a list, a set or a tagged
  form, a string, a keyword, a character or a number, and does not read as
  one EDN form, the command is not run. `{:a 1` with its brace left open
  was stored as the text `{:a 1`. A text that begins so is typed as EDN
  writes a string, in quotes: `\"3 chairs\"`.

  What it keeps. One file, `sign-in.edn` under `$SOFTLAND_HOME` or
  `~/.config/softland`: the runtime's address, the credential, and the id
  of the session that it is in. Who it is and where the person's own lane
  is come from the runtime's hello each time. For `send`, a journal beside
  the file that is sent, `<file>.sent.edn`: who sent each act, the act, and
  its pick.

  Two commands at once. Each change of the file is made while the command
  holds the file (`with-file-lock`), and is made to what the file holds
  then, never to what the command read when it started.

  One sitting is one session: the commands of one sign-in share it until
  `new-session`. A run is a sitting of its own beside that one, and a party
  of its own, `:run.<id>`, whose id is its session's: `run new` opens one
  and prints its who, and writes nothing into the file; a command given
  `--run id` (`write`, `give`, `send`, `held`, `read`, `entity`, `raised`
  and `watch`) connects in that session and writes and asks as the run,
  under what is given to the run; `run end id` ends in the store what this
  program lent to the run, which `give` keeps in the file, and closes it. An act names no session, so what one sitting sent is the same
  act in another.

  It prints one EDN form, the result. The exit status is the first of
  these that holds. 2: the command could not be read. 1: a \"could not\":
  the result or its `:answer` holds `:could-not`, or a result of `send` or
  its `:answer`, or the word that a `watch` ended with
  holds it, or the ask of `sign-in` ran out; or the store answered an act
  `:not-mine`, one of `send` too: it took that act from no sending of this
  one. A file that is sent again after `new-session` gets its first
  answers: its acts go under the picks that they had, and are the acts
  that the store holds under them, since an act names no session. 3:
  a refusal: a gate refused an act, one of `send` too, or she said no to
  the sign-in. 0: otherwise.

  Four of the words that hold `:could-not` are the command line's own:
  `:read-the-command`, `:run-the-command`, `:find-a-credential` and
  `:find-a-permission`. `:read-the-command` says how the command is typed
  under `:said`, and why it was not read under `:why`: `:command-not-known`,
  `:wrong-number-of-arguments`, `:argument-not-known`, `:flag-not-known`,
  `:flag-with-no-value`, `:flag-given-twice`, `:flags-not-together`,
  `:flag-not-given` or `:value-does-not-read`, with the argument or the
  flag under `:at`. `:run-the-command` says why under `:said`, and of a
  file that `send` did not send also under `:why`, with the place of the act
  in the file, from 0, under `:at` where one act is at fault.
  `:find-a-permission` names
  the lane in which no permission that this program holds allows the act,
  under `:lane`, and what it holds there, under `:held`."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.command.client :as client]
            [softland.store.act :as act]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.text :as text]
            [softland.wire.acts :as acts]
            [softland.wire.credential :as credential]
            [softland.wire.frame :as frame])
  (:import [java.io File IOException PushbackReader StringReader]
           [java.nio ByteBuffer]
           [java.nio.channels FileChannel]
           [java.nio.charset StandardCharsets]
           [java.nio.file CopyOption Files OpenOption Path StandardCopyOption StandardOpenOption]
           [java.nio.file.attribute FileAttribute PosixFilePermissions]
           [java.util UUID]))

(def default-url
  "http://localhost:8500")

(def ^:private replace-under-ms
  (* 2 24 60 60 1000))

(def ^:private paced-wait-ms
  3000)

;; ------------------------------------------------------------------- the file

(defn- home
  ^File []
  (io/file (or (System/getenv "SOFTLAND_HOME")
               (io/file (System/getProperty "user.home") ".config" "softland"))))

(defn- file-of
  ^File [{:keys [as]}]
  (if as (io/file as) (io/file (home) "sign-in.edn")))

(defn- kept
  [^File file]
  (when (.isFile file)
    (let [[outcome form] (frame/read-one (slurp file))]
      (when (and (= :ok outcome) (map? form)) form))))

(defn- owner-only
  "None where the file system has no such attributes."
  []
  (try (into-array FileAttribute [(PosixFilePermissions/asFileAttribute
                                   (PosixFilePermissions/fromString "rw-------"))])
       (catch Throwable _ (make-array FileAttribute 0))))

(defn- write-through!
  "Writes the bytes into a file that exists, and returns when the disk holds
  them."
  [^Path path ^bytes bytes]
  (with-open [channel (FileChannel/open path (into-array OpenOption [StandardOpenOption/WRITE]))]
    (let [buffer (ByteBuffer/wrap bytes)]
      (while (.hasRemaining buffer) (.write channel buffer)))
    (.force channel true)))

(defn- hold-names!
  "Returns when the disk holds the names in a directory, so that a file that
  was moved into it is still there after the machine stops. Nothing on a
  system that opens no directory as a file."
  [^Path directory]
  (try
    (with-open [channel (FileChannel/open directory (into-array OpenOption [StandardOpenOption/READ]))]
      (.force channel true))
    (catch IOException _ nil)))

(defn- keep!
  "The file is `rw-------` from birth: there is no window in which another
  user reads it. When this returns, the disk holds it: a machine that stops
  right after finds the file whole, and one that stops before finds the one
  that was there. It takes no lock: the caller holds the file
  (`with-file-lock`), or goes through `update-kept!`."
  [^File file thing]
  (let [parent (or (.getParentFile (.getAbsoluteFile file)) (io/file "."))
        _ (.mkdirs parent)
        target (.toPath (.getAbsoluteFile file))
        bytes (.getBytes (str (frame/write thing) "\n") StandardCharsets/UTF_8)
        tmp (Files/createTempFile (.toPath parent) ".softland-" ".tmp" (owner-only))]
    (try
      (write-through! tmp bytes)
      (try (Files/move tmp target
                       (into-array CopyOption [StandardCopyOption/REPLACE_EXISTING
                                               StandardCopyOption/ATOMIC_MOVE]))
           (catch Throwable _
             (Files/move tmp target
                         (into-array CopyOption [StandardCopyOption/REPLACE_EXISTING]))))
      (hold-names! (.getParent target))
      (catch Throwable t
        (try (Files/deleteIfExists tmp) (catch Throwable _ nil))
        (throw t))))
  nil)

(def ^:private held-in-this-process
  "One object for each sign-in file, by its absolute path. A lock of a
  file's channel is held by a whole process, and a second lock of it from
  the same process throws, so threads of one process take the file one
  after the other on this object first."
  (atom {}))

(defn- with-file-lock
  "The lock is of the file `<file>.lock` beside it, which holds nothing. The
  system holds it against every other process, and lets go of it when the
  process ends."
  [^File file f]
  (let [target (.getAbsoluteFile file)
        path (.getPath target)
        lock-file (io/file (str path ".lock"))
        monitor (get (swap! held-in-this-process (fn [m] (if (contains? m path) m (assoc m path (Object.)))))
                     path)]
    (.mkdirs (.getParentFile lock-file))
    (locking monitor
      (with-open [channel (FileChannel/open (.toPath lock-file)
                                            #{StandardOpenOption/CREATE StandardOpenOption/WRITE}
                                            (owner-only))]
        (let [lock (.lock channel)]
          (try (f) (finally (.release lock))))))))

(defn- update-kept!
  [^File file f]
  (with-file-lock file
    (fn []
      (let [now (kept file)
            changed (f now)]
        (if (and (map? changed) (not= changed now))
          (do (keep! file changed) changed)
          now)))))

;; ------------------------------------------------------------- the arguments

(defn- parsed
  "What was typed after the command, as {:flags {flag value} :seen [each
  flag in order, with any :fault] :rest [plain arguments]}. Which flags a
  command takes is `read-command`'s."
  [args]
  (loop [args args flags {} seen [] others []]
    (if-let [[arg & more] (seq args)]
      (if (str/starts-with? arg "--")
        (let [flag (keyword (subs arg 2))
              value (first more)
              no-value? (or (nil? value) (str/starts-with? value "--"))
              next-args (if no-value? more (rest more))]
          (cond
            (contains? flags flag)
            (recur next-args flags (conj seen {:flag flag :at arg :fault :flag-given-twice}) others)

            no-value?
            (recur next-args flags (conj seen {:flag flag :at arg :fault :flag-with-no-value}) others)

            :else
            (recur next-args (assoc flags flag value) (conj seen {:flag flag :at arg}) others)))
        (recur more flags seen (conj others arg)))
      {:flags flags :seen seen :rest others})))

(defn- begins-as-data?
  "Whether what is typed begins as EDN writes a thing that is no bare word:
  a map, a vector, a list, a set or a tagged form, a string, a keyword, a
  character, or a number, with a sign or without."
  [^String text]
  (boolean (re-find #"^\s*(?:[\[{(#\":\\0-9]|[+-][0-9])" text)))

(defn- value-of
  "What is typed, read as a value: [:ok value], or [:no why] for a text
  that begins as data and does not read as one EDN form, with the wire's
  reader's word for why. A bare UUID is a UUID. A bare word, and a text
  that neither reads nor begins as data, is that text."
  [text]
  (if (re-matches #"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}" (str text))
    [:ok (UUID/fromString text)]
    (let [[outcome form] (frame/read-one text)]
      (cond
        (and (= :ok outcome) (not (symbol? form))) [:ok form]
        (and (= :no outcome) (begins-as-data? text)) [:no form]
        :else [:ok text]))))

;; ------------------------------------------------------------------ the result

(defn- status-of
  "A `send` that holds both a \"could not\" and a refusal gives 1: the run
  did not finish, and the refusal is in what is printed. The `:lanes` of
  `raised` are maps; those of a read's answer are ids, and are passed by.
  For `run end`, any unsettled, refused, or timed-out entry in `:ended`, or
  a failed or missing `:closed`, gives 1."
  [result]
  (let [each (concat [result] (:results result) (filter map? (:lanes result)))
        could-not? (fn [r] (or (:could-not r) (:could-not (:answer r))
                               (= :not-mine (get-in r [:answer :answer]))))
        refused? (fn [r] (= :refused (get-in r [:answer :answer])))
        ended (:ended result)
        closed (:closed result)
        run-end-failed? (or (and (sequential? ended)
                                 (boolean (some (fn [e] (not= :accepted (:answer e))) ended)))
                            (and (map? closed) (boolean (:could-not closed)))
                            (and (contains? result :closed) (nil? closed)))]
    (cond
      (= :read-the-command (:could-not result)) 2
      (or (some could-not? each)
          (and (map? ended) (:could-not ended))
          run-end-failed?
          (= :over (:state result))) 1
      (or (some refused? each) (= :no (:state result))) 3
      :else 0)))

(defn- out!
  [result]
  (println (frame/write result))
  (status-of result))

;; ----------------------------------------------------------------- connecting

(defn- same-sign-in?
  [cred root sign-in]
  (when-let [parts (credential/parts cred)]
    (and (= root (:root parts)) (= sign-in (:sign-in parts)))))

(defn- replace-on-line!
  "Holds the file from the decision to the last write, and decides on what
  the file holds then: when its credential is not the one that this
  connection came in with, and no replacement waits, another command has
  replaced the secret, and nothing is sent.

  The new credential is kept on disk as `:next-credential` before
  `:replace-secret` is sent, so a lost answer never locks the command line
  out; a `:next-credential` of this sign-in that a cut-off run left is sent
  again rather than a new one. It is dropped on a definitive refusal of
  Auth (`:take-that`), and kept on an uncertain failure, so the next run
  recovers it."
  [file connected-with connection hello]
  (with-file-lock file
    (fn []
      (let [{:keys [root sign-in]} hello
            held (kept file)
            waiting (:next-credential held)
            reuse? (same-sign-in? waiting root sign-in)]
        (if (and (not reuse?) (not= connected-with (:credential held)))
          {:replaced sign-in :by :another-command}
          (let [secret (if reuse?
                         (:secret (credential/parts waiting))
                         (credential/make-secret))
                next-cred (if reuse?
                            waiting
                            (credential/text root sign-in secret))
                pending (assoc held :next-credential next-cred)]
            (keep! file pending)
            (let [got (client/say connection {:word :replace-secret :hash (credential/hash-of secret)})]
              (cond
                (:replaced got)
                (keep! file (-> pending (assoc :credential next-cred) (dissoc :next-credential)))

                (= :take-that (:could-not got))
                (keep! file (dissoc pending :next-credential)))
              got)))))))

(defn- connect-held
  "`:next-credential` is tried first, so that a replacement whose answer
  was lost is recovered even after the old secret expires. The kept
  credential is tried after it only when the runtime says that the waiting
  one stands for nobody: the two are of one sign-in, so a session that is
  not open under one is not open under the other."
  [{:keys [url credential next-credential session]}]
  (if next-credential
    (let [trying (client/connect {:url url :credential next-credential :session session})]
      (cond
        (not (:could-not trying))
        {:connection trying :credential next-credential :promoted? true}

        (and (= :find-her-sign-in (:could-not trying)) credential)
        (let [fallback (client/connect {:url url :credential credential :session session})]
          (if (:could-not fallback)
            {:error fallback}
            {:connection fallback :credential credential :promoted? false}))

        :else {:error trying}))
    (let [conn (client/connect {:url url :credential credential :session session})]
      (if (:could-not conn)
        {:error conn}
        {:connection conn :credential credential :promoted? false}))))

(defn- with-line*
  "Connects with the file's credential, in the file's session; with `--run`
  (`:run` of the flags, the run's session), in the run's session, and the
  file's session is not written. With `::leave-file` in the flags it writes
  nothing into the file: `run new` and `run end` leave it alone."
  [flags f auto-replace?]
  (let [file (file-of flags)
        {:keys [credential session] :as held} (kept file)
        run-session (:run flags)
        leave-file? (boolean (::leave-file flags))]
    (if-not (or credential (:next-credential held))
      {:could-not :find-a-credential :said "This program is not signed in. Run: sign-in"}
      (let [{:keys [connection error promoted?] active-cred :credential}
            (connect-held (cond-> held run-session (assoc :session run-session)))]
        (if error
          (cond-> error
            (= :find-her-sign-in (:could-not error)) (assoc :said "The sign-in stands for nobody now. Run: sign-in")
            (and (= :find-her-session (:could-not error)) run-session)
            (assoc :said "The run is not open: it ended, or it is not of this sign-in. Run: run new")
            (and (= :find-her-session (:could-not error)) (nil? run-session))
            (assoc :said "The session is not open. Run: new-session"))
          (let [hello (client/hello connection)]
            (try
              (if (:could-not hello)
                hello
                (do
                  ;; Made to what the file holds now: a credential that
                  ;; connected is kept when it still waits there, and a new
                  ;; session when the file is still in the one read at the
                  ;; start, so another command's change is never written over.
                  (when (and (not leave-file?)
                             (or promoted? (and (nil? run-session) (not= session (:session hello)))))
                    (update-kept! file
                                  (fn [now]
                                    (when now
                                      (cond-> now
                                        (and promoted? (= active-cred (:next-credential now)))
                                        (-> (assoc :credential active-cred) (dissoc :next-credential))

                                        (and (nil? run-session) (not= session (:session hello)) (= session (:session now)))
                                        (assoc :session (:session hello)))))))
                  (when (and auto-replace?
                             (not leave-file?)
                             (:until hello)
                             (< (- (:until hello) (System/currentTimeMillis)) replace-under-ms))
                    (replace-on-line! file active-cred connection hello))
                  (f connection hello promoted? active-cred)))
              (finally (client/close! connection)))))))))

(defn- with-line
  ([flags f] (with-line flags f true))
  ([flags f auto-replace?]
   (with-line* flags (fn [connection hello _ _] (f connection hello)) auto-replace?)))

(defn- lane-of
  [hello flags]
  (if (contains? flags :lane) (:lane flags) (:own-lane hello)))

(defn- run-party
  "The who of the run whose session is `session`."
  [session]
  (keyword (str "run." session)))

(defn- who-of
  "Who the command acts and asks as: this program's who, or with `--run`
  the run of the session that it connected in."
  [hello flags]
  (if (contains? flags :run) (run-party (:session hello)) (:who hello)))

(defn- act-of
  "Rows into the part of `--part`, or the tools' default part, standing on
  `stands-on`, which the command found before it: what `--stands-on`
  gives, or a permission that this program holds (`stands-on-for`). A new
  pick; no act id, and no session."
  [hello flags stands-on facts]
  (acts/rows {:who (who-of hello flags)
              :lane (lane-of hello flags)
              :pick (UUID/randomUUID)
              :part (:part flags)
              :stands-on [stands-on]
              :facts facts}))

(defn- lanes-of
  [hello flags]
  (if (contains? flags :lanes) (:lanes flags) [(lane-of hello flags)]))

(defn- part-of
  "The part a command reads or writes in `lane`: `--part`, or the tools'
  default part (law 34: a read names its part)."
  [flags lane]
  (if (contains? flags :part) (:part flags) (acts/default-part lane)))

(defn- query-of
  "A read of facts, asked as this program or its run, through the layers of
  its lanes, each with its part, nearest first (the read path's form)."
  [hello flags asks]
  {:asks asks
   :asker (who-of hello flags)
   :through (mapv (fn [lane] [lane (part-of flags lane)]) (lanes-of hello flags))})

(defn- held-query
  "What this program holds in a lane, asked as itself, or as its run with
  `--run`: what one lane answers, `:lane`."
  [hello flags lane]
  (let [who (who-of hello flags)]
    {:asks [:held who]
     :asker who
     :lane lane}))

(defn- allowing
  "The first entry of a read of what is held (the read path's form, `{:id
  :kind :holder :part :see :write :give :exact :weight}`: her ownerships
  first, then her permissions that stand, the latest first) that backs an
  act on `part` with each right of `needs`: an ownership, which covers
  every part of the lane with every right; or a permission on that part
  whose each right is true, and that covers no one exact act. Its `:id`,
  or nil."
  [answer needs part]
  (some (fn [{:keys [id kind] :as entry}]
          (when (or (= :ownership kind)
                    (and (= part (:part entry)) (not (contains? entry :exact))
                         (every? (fn [right] (true? (get entry right))) needs)))
            id))
        (:held answer)))

(defn- stands-on-for
  "What an act stands on: what `--stands-on` gives; else what this program
  holds in `lane` that backs an act on `part` with each right of `needs`
  (`allowing`), read from the runtime. Gives [:ok id], or [:no result]
  with what the command gives in place of sending: the read's word, or
  `:find-a-permission`."
  [connection hello flags lane part needs]
  (if (contains? flags :stands-on)
    [:ok (:stands-on flags)]
    (let [answer (client/say connection {:word :read :query (held-query hello flags lane)})]
      (if (:could-not answer)
        [:no answer]
        (if-let [id (allowing answer needs part)]
          [:ok id]
          [:no {:could-not :find-a-permission :lane lane :part part :held (vec (:held answer))}])))))

;; ---------------------------------------------------------------- the commands

(defn- sign-in!
  [{:keys [url agent] :as flags} _]
  (let [url (or url (:url (kept (file-of flags))) default-url)
        asks (str (if agent (str "the agent \"" agent "\"") "the command line")
                  " on " (try (.getHostName (java.net.InetAddress/getLocalHost)) (catch Throwable _ "this machine")))
        asked (client/ask url asks)]
    (if (:could-not asked)
      asked
      (do
        (binding [*out* *err*]
          (println "Open this link where you are signed in, and say yes only if it shows the same code:")
          (println " " (:link asked))
          (println "  code:" (:shown asked))
          (when agent (println (str "  On that page, say yes as a new agent and call it: " agent))))
        (loop []
          (let [got (client/waited url asked)]
            (cond
              (= :waiting (:state got))
              (do (Thread/sleep 1000) (recur))

              ;; A runtime that paces sign-ins says so with `:take-more`; the
              ;; ask still waits for her, so the program waits and asks again
              ;; until the ask's end.
              (and (= :take-more (:could-not got))
                   (number? (:ends asked))
                   (< (System/currentTimeMillis) (long (:ends asked))))
              (do (Thread/sleep paced-wait-ms) (recur))

              (= :yes (:state got))
              (let [file (file-of flags)]
                (with-file-lock file (fn [] (keep! file {:url url :credential (:credential got)})))
                (with-line flags (fn [_ hello] hello)))

              :else got)))))))

(defn- same-thing?
  "Whether two things are one: equal as Clojure says, and of one text as the
  door writes it (`softland.store.door.text`). Clojure's equality alone
  holds `1` and `1N`, and `[1 2]` and `(1 2)`, to be one, which the door
  digests as two; the door's text alone holds a keyword `:a/b` and one whose
  name is `a/b` with no namespace to be one, which Clojure tells apart."
  [a b]
  (and (= a b) (= (text/text a) (text/text b))))

(defn- act-key
  "What tells one act of a file from another, as the store tells them: law
  54's digest of the act without `:who` (which `sent-of` always overwrites),
  beside its `:signature` (when present), so that adding or fixing a
  signature on a previously refused act gets a fresh pick instead of reusing
  the dead refused pick, and adding or removing `:who` sends no duplicate."
  [act]
  (let [bare (dissoc act :who)]
    [(digest/hex-of bare)
     (when (contains? bare :signature)
       (text/text (:signature bare)))]))

(defn- journal-of
  "A pick belongs to its act and not to the act's place in the file: an act
  takes the pick of a kept entry of the same who and the same act that no
  act before it took in this run, so two equal acts of one file are two
  acts. Two acts are the same when the store would take them as one: of one
  digest (`act-key`), so an act edited from `1` to `1N` is another act and
  gets a pick of its own (RC1b, the fourth break). The entry that an act
  takes holds the act as this file holds it. An act of the file that holds
  its own `:pick`, which must be a UUID (`acts-of-file`), keeps it. Entries
  of another who stay as they were. Gives {:picks, in the file's order,
  :sent, the entries to keep}.

  The door makes an act's id from who, lane and pick, so the same pick is
  the same act. No session is part of it, since an act names none: a
  sending that was cut off, by a crash of the command line or of its
  machine, and is made again, after `new-session` too, keeps its picks;
  the store takes no act twice, and the answers are the first."
  [who entries acts make-pick]
  (let [mine (first (reduce (fn [[sent free] act]
                              (let [k [who (act-key act)]
                                    [entry & others] (get free k)]
                                [(conj sent {:who who :act act
                                             :pick (cond entry (:pick entry)
                                                         (contains? act :pick) (:pick act)
                                                         :else (make-pick))})
                                 (assoc free k others)]))
                            [[] (group-by (juxt :who (comp act-key :act)) entries)]
                            acts))
        others (filterv (fn [entry] (not= who (:who entry))) entries)]
    {:picks (mapv :pick mine) :sent (into others mine)}))

(defn- sent-of
  "The acts that a file sends: each as the file holds it, with the who of
  this program, or of its run, and the pick that its journal keeps."
  [who acts picks]
  (mapv (fn [act pick] (assoc act :who who :pick pick)) acts picks))

(defn- not-sent
  "Why a file was not sent, with nothing sent and no journal written. `at`
  is the place of the act in the file, from 0, or nil."
  [why at said]
  (cond-> {:could-not :run-the-command :why why :said said}
    (some? at) (assoc :at at)))

(defn- forms-typed
  "Every form of a text that a person typed: [:ok forms] or [:no :not-edn].
  Read by `clojure.edn` with its own tags, and so more freely than a frame
  (`softland.wire.frame`): a `#_`, a map whose keys share a namespace and a
  comment are hers to type. A file is hers and on her own disk, so what the
  reader costs is hers too. No code is evaluated."
  [^String text]
  (try
    (let [reader (PushbackReader. (StringReader. text))
          end (Object.)]
      (loop [forms []]
        (let [form (edn/read {:eof end} reader)]
          (if (identical? end form) [:ok forms] (recur (conj forms form))))))
    (catch Throwable _ [:no :not-edn])))

(defn- door-readable?
  "True when the door can take a digest of `form` without falling back to
  `#unreadable`, `#other` (symbols, characters, records) or `#too-deep`."
  [form]
  (and (some? (digest/readable-hex-of form))
       (let [bad? (volatile! false)]
         (try
           (text/feed form (fn [_]) (fn [_])
                      (fn [_ ^String part-text]
                        (when (or (str/starts-with? part-text "#other ")
                                  (= "#too-deep" part-text))
                          (vreset! bad? true))))
           (not @bad?)
           (catch Throwable _ false)))))

(defn- as-the-wire-reads
  "The form as the wire carries it: written as the wire writes it, and read
  back under the rules of a frame. [:ok form], the form read back, which is
  the same thing (`same-thing?`) and readable by the store's door
  (`door-readable?`); [:no why], why being one of
  `softland.wire.frame/faults` for a form that no frame could carry,
  `:changes-when-written` for one that is read back as another thing
  (RC1b, the second break: `#:a{_/nil 1}` is read as a map whose key is the
  symbol `nil`, which is written `{nil 1}`, and read back with the key nil),
  or `:not-door-readable` for one the door's digest cannot read
  (`#unreadable`, `#other` symbols/characters, or `#too-deep`)."
  [form]
  (let [[outcome back] (frame/read-one (frame/write form))]
    (cond
      (= :no outcome) [:no back]
      (not (same-thing? form back)) [:no :changes-when-written]
      (not (door-readable? back)) [:no :not-door-readable]
      :else [:ok back])))

(defn- acts-of-file
  "The acts that a file holds: [:ok acts], one or more, each a map, whose
  `:pick` is a UUID when it names one, each as the wire reads it; or [:no
  result]. A file that a person typed is no frame: it is read more freely
  (`forms-typed`), and then each act is written as the wire writes it and
  held to a frame's rules, and is the same thing read back
  (`as-the-wire-reads`), or nothing is sent and the result gives the act's
  place in the file."
  [^File file]
  (let [[outcome got] (forms-typed (slurp file))
        at-fault (fn [bad?] (first (keep-indexed (fn [i act] (when (bad? act) i)) got)))
        said (fn [text] (str text ": " (.getPath file)))]
    (if (= :no outcome)
      [:no (not-sent got nil (said "The file of acts could not be read"))]
      (let [no-map (at-fault (complement map?))
            carried (when-not no-map (mapv as-the-wire-reads got))
            not-carried (first (keep-indexed (fn [i [outcome why]] (when (= :no outcome) [i why])) carried))
            no-pick (at-fault (fn [act] (and (map? act) (contains? act :pick) (not (uuid? (:pick act))))))]
        (cond
          (empty? got) [:no (not-sent :no-acts nil (said "The file holds no act"))]
          no-map [:no (not-sent :not-a-plain-map no-map (said "A thing in the file is no act, which is a map"))]
          not-carried (let [[i why] not-carried]
                        [:no (not-sent why i (said (case why
                                                     :changes-when-written
                                                     "An act of the file is another thing once it is written as the wire writes it"
                                                     :not-door-readable
                                                     "An act of the file holds a value that the store's door cannot read"
                                                     "An act of the file is one that no frame could carry")))])
          no-pick [:no (not-sent :pick-is-no-uuid no-pick (said "An act of the file names a :pick that is no UUID"))]
          :else [:ok (mapv second carried)])))))

(defn- sent-before
  "What a journal holds: [:ok entries], none when there is no such file; or
  [:no result] for a file that is there and is not a journal of this form,
  whole: not readable, empty, of another form, the one before among them,
  whose entries held a UUID in place of a pick, or with an entry that does
  not hold who sent the act, the act and its pick."
  [^File journal]
  (let [held (kept journal)
        entry? (fn [e] (and (map? e) (contains? e :who) (map? (:act e)) (uuid? (:pick e))))]
    (cond
      (not (.exists journal)) [:ok []]
      (and (sequential? (:sent held)) (every? entry? (:sent held))) [:ok (vec (:sent held))]
      :else [:no (not-sent :journal-does-not-read nil (str "The journal could not be read: " (.getPath journal)))])))

(defn- keep-sent!
  "Keeps the entries in the journal, when they are not what it holds. Nil,
  or a result with nothing written when the journal, written and read back,
  is not what it was to keep (`same-thing?`): a whole number that the file
  holds in base 16 can be one whose digits in base 10 are too many to read,
  and a value can be read back as another (RC1b, the second break). Each
  act is held to this before (`acts-of-file`); this holds the journal whole."
  [^File journal held sent]
  (let [[outcome got] (frame/read-one (frame/write {:sent sent}))]
    (cond
      (= :no outcome) (not-sent got nil "An act of the file does not read once it is written")
      (not (same-thing? {:sent sent} got)) (not-sent :changes-when-written nil "The journal is another thing once it is written")
      (not (same-thing? sent held)) (keep! journal {:sent sent}))))

(defn- send-file!
  "The file holds EDN maps, one after another; each is an act without its
  `:who`, which is this program's, or its run's with `--run`. The file is
  hers and no frame: it is read more freely, and each act is sent as the
  wire writes it, the same thing (`acts-of-file`). The pick of
  each act is kept in
  `<file>.sent.edn`, with the act and who sent it, before anything is sent,
  so a run that was cut off sends the same acts again under the same picks,
  and the store takes each once. A file that does not hold acts, and a
  journal that is on disk and does not read as one, end the command with
  nothing sent, and the journal stays as it was."
  [connection hello flags path]
  (let [who (who-of hello flags)
        [read? acts] (acts-of-file (io/file path))]
    (if (= :no read?)
      acts
      (let [journal (io/file (str path ".sent.edn"))
            outcome (with-file-lock journal
                      (fn []
                        (let [[readable? held] (sent-before journal)]
                          (if (= :no readable?)
                            held
                            (let [{:keys [picks sent]} (journal-of who held acts (fn [] (UUID/randomUUID)))]
                              (or (keep-sent! journal held sent) {:picks picks}))))))]
        (if (:could-not outcome)
          outcome
          (client/say connection
                      {:word :send-all
                       :acts (sent-of who acts (:picks outcome))}))))))

(defn- who!
  [flags _]
  (with-line flags (fn [_ hello] hello)))

(defn- write!
  "One row. The value nil is a retract: the row says `:is :hide` and holds
  no value, since a row of the store says its state by a slot of its own and
  never by a missing value (law 38). The third state, `:is :inherit`, has no
  command of its own: an act in a file that `send` takes says it."
  [flags [e k v]]
  (with-line flags
    (fn [connection hello]
      (let [lane (lane-of hello flags)
            [outcome got] (stands-on-for connection hello flags lane (part-of flags lane) #{:write})]
        (if (= :no outcome)
          got
          (client/say connection {:word :send
                                  :act (act-of hello flags got [(if (nil? v) {:e e :k k :is :hide} {:e e :k k :v v})])}))))))

(defn- held!
  [flags _]
  (with-line flags
    (fn [connection hello]
      (client/say connection {:word :read :query (held-query hello flags (lane-of hello flags))}))))

(defn- reads
  "A command that reads once: its query asks the word with the command's
  plain arguments after it, so `entity e` asks [:entity e]."
  [word]
  (fn [flags args]
    (with-line flags
      (fn [connection hello]
        (client/say connection {:word :read :query (query-of hello flags (into [word] args))})))))

(def ^:private read! (reads :place))

(def ^:private entity! (reads :entity))


(defn- raised!
  "What each lane of `--lanes` holds at the place, held against the first
  lane by the `:based-on` of the act that wrote each fact. Reading an act
  back is after act 1 (`R5/ACT-1-CUT.md`), so it is not built: it answers
  so, reads nothing and throws nothing."
  [_flags [e k]]
  {:could-not :run-the-command :why :not-built-yet :place [e k]
   :said "raised needs an act read back, which comes after act 1"})

(defn- watch!
  [flags [e k]]
  (with-line flags
    (fn [connection hello]
      (let [ended (promise)
            sent (client/watch connection (query-of hello flags [:place e k])
                               (fn [message]
                                 (println (frame/write message))
                                 (flush)
                                 (when (contains? message :ended) (deliver ended (:ended message)))))]
        (if (:could-not sent) sent {:ended @ended})))))

(defn- send!
  [flags [path]]
  (with-line flags (fn [connection hello] (send-file! connection hello flags path))))

(declare could-not-read)

(defn- end-pick
  "The pick of the act that ends a permission: made from its id, so that
  the end sent again is the same act."
  [permission]
  (UUID/nameUUIDFromBytes (.getBytes (str "softland/end/" permission) StandardCharsets/UTF_8)))

(defn- lent-to-run!
  "Keeps, in the sign-in file, a permission that this program lends to a
  run, before it is sent, so that `run end` ends it (B8). Nil."
  [flags holder entry]
  (when (= :run (act/party-kind holder))
    (update-kept! (file-of flags)
                  (fn [now]
                    (when now
                      (update-in now [:lent-to-runs (subs (name holder) (count "run."))]
                                 (fn [held] (vec (distinct (conj (vec held) entry))))))))
    nil))

(defn- drop-lent-to-run!
  "Removes permissions in `drop-set` from `[:lent-to-runs session]` in
  `file`, dropping the session key and `:lent-to-runs` when empty."
  [file session drop-set]
  (when (seq drop-set)
    (update-kept! file
                  (fn [now]
                    (when now
                      (let [left (vec (remove #(drop-set (:permission %)) (get-in now [:lent-to-runs session])))]
                        (if (seq left)
                          (assoc-in now [:lent-to-runs session] left)
                          (let [remaining (dissoc (:lent-to-runs now) session)]
                            (if (seq remaining)
                              (assoc now :lent-to-runs remaining)
                              (dissoc now :lent-to-runs))))))))))

(defn- give!
  "Gives `who` seeing, or seeing and writing, on a part of `lane`: the part
  of `--part`, or the tools' default part. A right that this program holds
  is lent, not given, when it or the holder is an agent or a run, so that
  it falls with what it was lent from (law 26); to a person it is given,
  with `:give` too for `act`. What it stands on must hold `:give` too
  (laws 24, 60: this program acts as a borrower, and passing a right on
  from a borrow — or to a run — needs `:give` in the store). Gives what the
  send gave, with `:permission`, the id of the permission it gives: the
  item at its act's index 0. A lend to a run is kept for `run end`, and
  removed again if the gate definitively refuses the lend."
  [flags [who lane what]]
  (with-line flags
    (fn [connection hello]
      (let [rights (case what
                     "see" #{:see}
                     "act" (if (act/borrower? who) #{:see :write} #{:see :write :give})
                     nil)
            needs (case what
                    "see" #{:see :give}
                    "act" #{:see :write :give}
                    nil)
            part (part-of flags lane)]
        (if-not rights
          (could-not-read "give" :argument-not-known what)
          (let [[outcome from] (stands-on-for connection hello flags lane part needs)]
            (if (= :no outcome)
              from
              (let [giver (who-of hello flags)
                    act (acts/permission {:who giver :lane lane :pick (UUID/randomUUID) :part part
                                          :holder who :from from :rights rights
                                          :lent? (or (act/borrower? giver) (act/borrower? who))})
                    permission (ids/item-id (ids/act-id giver lane (:pick act)) 0)
                    _ (lent-to-run! flags who {:who giver :lane lane :part part :from from :permission permission})
                    sent (client/say connection {:word :send :act act})]
                (when (and (= :run (act/party-kind who))
                           (= :refused (get-in sent [:answer :answer])))
                  (drop-lent-to-run! (file-of flags) (subs (name who) (count "run.")) #{permission}))
                (assoc sent :permission permission)))))))))

(defn- invite!
  [flags _]
  (with-line flags
    (fn [connection _hello]
      (let [code (credential/make-secret)
            claim (if-let [email (:email flags)]
                    {:by :email :email email}
                    {:by :code :hash (credential/hash-of code)})
            got (client/say connection {:word :invite :uuid (UUID/randomUUID) :claim claim})]
        (cond-> got
          (and (:invited got) (= :code (:by claim)))
          (assoc :link (str (:url (kept (file-of flags))) "/?invited=" code)))))))

(defn- agent-new!
  [flags [label]]
  (with-line flags
    (fn [connection _hello]
      (let [secret (credential/make-secret)
            got (client/say connection {:word :make-agent :uuid (UUID/randomUUID)
                                        :label label :hash (credential/hash-of secret)})]
        (if-not (:made got)
          got
          (let [out (io/file (or (:out flags) (str "agent-" label ".edn")))]
            (keep! out {:url (:url (kept (file-of flags)))
                        :credential (credential/text (:root got) (:sign-in got) secret)})
            (assoc got :file (.getPath out))))))))

(defn- agent-end!
  [flags [uuid]]
  (with-line flags (fn [connection _hello] (client/say connection {:word :end-agent :agent uuid}))))

(defn- under!
  [flags _]
  (with-line flags (fn [connection _] (client/say connection {:word :under}))))

(defn- end-sign-in!
  [flags [uuid]]
  (with-line flags (fn [connection _] (client/say connection {:word :end-sign-in :sign-in uuid}))))

(defn- replace-secret!
  [flags _]
  (with-line* flags
    (fn [connection hello promoted? connected-with]
      (if promoted?
        {:replaced (:sign-in hello) :until (:until hello)}
        (replace-on-line! (file-of flags) connected-with connection hello)))
    false))

(defn- new-session!
  "The file is moved off the session before that session is closed: a run
  that is cut off between the two leaves the file in the new session, or
  in none, and never in one that is closed."
  [flags _]
  (let [file (file-of flags)
        held (kept file)
        drop-session! (fn [] (update-kept! file (fn [now] (when now (dissoc now :session)))))]
    (if-not (or (:credential held) (:next-credential held))
      {:could-not :find-a-credential :said "This program is not signed in. Run: sign-in"}
      (if (contains? flags :model)
        (let [open-word {:word :open-session :driven-by {:kind :model :model (:model flags)}}
              open-then-close
              (fn []
                (with-line flags
                  (fn [connection hello]
                    (let [opened (client/say connection open-word)]
                      (if (:could-not opened)
                        opened
                        (do (update-kept! file (fn [now]
                                                 (when (and now (= (:session hello) (:session now)))
                                                   (assoc now :session (:open opened)))))
                            (client/say connection {:word :close-session})
                            opened))))))
              opened (let [first-try (open-then-close)]
                       (if (= :find-her-session (:could-not first-try))
                         (do (drop-session!)
                             (open-then-close))
                         first-try))]
          (if (:could-not opened)
            opened
            (with-line flags (fn [_ hello] hello))))
        (let [closed (with-line flags
                       (fn [connection hello]
                         (update-kept! file (fn [now]
                                              (when (and now (= (:session hello) (:session now)))
                                                (dissoc now :session))))
                         (client/say connection {:word :close-session})))]
          (if (and (:could-not closed) (not= :find-her-session (:could-not closed)))
            closed
            (do (when (= :find-her-session (:could-not closed)) (drop-session!))
                (with-line flags (fn [_ hello] hello)))))))))

(defn- lane-new!
  "Sends the making act of a new lane, under a new pick: this program, or
  its run, is its maker, and the lane's id is made from the maker and the
  pick (law 55). Its owner is the person whose program this is. It builds
  on and marks what the flags say; it stands on what `--stands-on` gives,
  the lend of a right to make lanes, which the gate judges. Gives what the
  send gave, with `:lane`, the new lane's id."
  [flags _]
  (with-line flags
    (fn [connection hello]
      (let [act (acts/making {:maker (who-of hello flags)
                              :person (keyword (str "person." (:root hello)))
                              :pick (UUID/randomUUID)
                              :stands-on (when (contains? flags :stands-on) [(:stands-on flags)])
                              :settings (cond-> {}
                                          (contains? flags :builds-on) (assoc :builds-on (vec (:builds-on flags)))
                                          (contains? flags :marked-keys) (assoc :marked-keys (set (:marked-keys flags))))})
            sent (client/say connection {:word :send :act act})]
        (if (:could-not sent) sent (assoc sent :lane (:lane act)))))))

(defn- run-new!
  "Opens a session beside the file's, and prints the run that it is, its
  who. The file is left as it was: the program's own sitting stays its
  sitting."
  [flags _]
  (with-line* (assoc flags ::leave-file true)
    (fn [connection _hello _ _]
      (let [opened (client/say connection (cond-> {:word :open-session}
                                            (contains? flags :model)
                                            (assoc :driven-by {:kind :model :model (:model flags)})))]
        (if (:could-not opened)
          opened
          {:run (run-party (:open opened))})))
    false))

(defn- run-uuid-of
  "The session UUID of a `:run.<uuid>` party, or nil."
  [who]
  (when (= :run (act/party-kind who))
    (try (UUID/fromString (subs (name who) (count "run.")))
         (catch IllegalArgumentException _ nil))))

(defn- end-entry
  "Projects one end-act response into `{:permission :answer ...}`, keeping
  `:could-not` on the send OR on `:answer` (so failed answer reads never
  print `nil`) and `:reason` when the gate refused."
  [permission sent]
  (let [ans (or (:could-not sent)
                (:could-not (:answer sent))
                (get-in sent [:answer :answer]))
        reason (get-in sent [:answer :reason])]
    (cond-> {:permission permission :answer ans}
      (some? reason) (assoc :reason reason))))

(defn- end-accepted?
  [sent]
  (= :accepted (get-in sent [:answer :answer])))

(defn- end-prunable?
  "True when the permission is definitively no longer live in the store and
  should be removed from `:lent-to-runs`: either the ending act was accepted,
  or the gate refused it `:live` (the lend never existed or its source/lend
  already ended)."
  [sent]
  (or (end-accepted? sent)
      (and (= :refused (get-in sent [:answer :answer]))
           (= :live (get-in sent [:answer :reason])))))

(defn- send-end-acts!
  "Sends each ending act of `lent`. Acts whose lender matches `connection`'s
  own `:who` or `(run-party (:session hello))` go on `connection`; cross-run
  lends (`:run.<other>`) connect in that lender's own run session."
  [flags connection hello lent]
  (let [conn-whos (cond-> #{(:who hello)}
                    (some? (:session hello)) (conj (run-party (:session hello))))]
    (mapv (fn [{:keys [who lane part from permission]}]
            (let [act (acts/ending {:who who :lane lane :part part
                                    :pick (end-pick permission)
                                    :stands-on [from]
                                    :ends [permission]})
                  sent (if (or (contains? conn-whos who) (nil? (run-uuid-of who)))
                         (client/say connection {:word :send :act act})
                         (with-line* (assoc flags :run (run-uuid-of who) ::leave-file true)
                           (fn [other-conn _ _ _] (client/say other-conn {:word :send :act act}))
                           false))]
              [permission sent]))
          lent)))

(defn- run-end!
  "Connects in the run's session, ends in the store each permission that
  this program lent to the run and kept (`give`, B8), so that what the run
  lent on from them falls too (law 25), and closes the session only when
  every kept lend's ending act was accepted — so any timeout, failed answer
  read, refusal, or cross-run failure leaves the session open for a retry
  and exits 1. Each end is an act of the lender's that ends the permission,
  standing on what it was lent from so that she may name it (law 59), under
  a pick made from its id, so a run end said again sends the same acts. A
  permission whose end was accepted or definitively refused `:live` (already
  gone) is no longer kept. If the run's session was already closed while
  program-owned lends remain, those ending acts are still sent without
  needing the run's session. A lend that this program did not make, or made
  before it kept them, is not ended here. Gives `{:ended [answer ...]
  :closed result}`."
  [flags [run-session]]
  (let [file (file-of flags)
        session (str run-session)
        lent (vec (get-in (kept file) [:lent-to-runs session]))
        got (with-line* (assoc flags :run run-session ::leave-file true)
              (fn [connection hello _ _]
                (let [ended (send-end-acts! flags connection hello lent)
                      all-ok? (every? (fn [[_ sent]] (end-accepted? sent)) ended)]
                  {:ended ended
                   :closed (when all-ok?
                             (client/say connection {:word :close-session}))}))
              false)
        got (if (and (= :find-her-session (:could-not got)) (seq lent))
              (let [fallback (with-line* (assoc (dissoc flags :run) ::leave-file true)
                               (fn [connection hello _ _]
                                 {:ended (send-end-acts! flags connection hello lent)
                                  :closed got})
                               false)]
                (if (contains? fallback :ended) fallback got))
              got)
        pruned (set (keep (fn [[permission sent]] (when (end-prunable? sent) permission))
                          (:ended got)))]
    (drop-lent-to-run! file session pruned)
    (if (contains? got :ended)
      (update got :ended (fn [ended] (mapv (fn [[p sent]] (end-entry p sent)) ended)))
      got)))

(defn- sign-out!
  [flags _]
  (with-line flags (fn [connection _] (client/say connection {:word :sign-out}))))

;; ------------------------------------------------------- the one list of commands

(defn- value
  "An argument, or a flag's value, that is read as a value (`value-of`)
  before the command is run; the function is handed what was read."
  [named]
  {:named named :value? true})

(defn- text
  "An argument, or a flag's value, that is handed on as it was typed."
  [named]
  {:named named})

(defn- run-id
  "A run, named by its session's id: the UUID typed bare, or the run's who
  as `run new` prints it, `:run.<uuid>`. The function is handed the UUID."
  [named]
  {:named named :run? true})

(defn- values
  "A flag's value that is a list, typed with a comma between two items and
  no space: each item is read as a `value`, and the function is handed the
  vector of them in the order typed. So no item can hold a comma, which no
  lane's id does."
  [named]
  {:named named :value? true :list? true})

(defn- needed
  "A flag that the command is not run without."
  [spec]
  (assoc spec :needed? true))

(def ^:private commands
  "Every command, in the order in which they are named to somebody who
  typed none. A command is one word, or two.

    :args   its plain arguments, each a `value` or a `text` with its name:
            a command is typed with exactly that many
    :flags  the flags that it takes beside `--as`, each with a `value`, a
            `values` or a `text` that names what follows the flag, and
            `needed` when the command is not run without it
    :one-of flags of which one at most is given
    :note   what else is to be known of how it is typed
    :says   what it does
    :does   the function that does it, which is handed the flags and the
            plain arguments, each value read

  How a command is typed is made of the first three (`typed`), and nothing
  else says it."
  [["sign-in"        {:args [] :flags {:url (text "address") :agent (text "name")} :does sign-in!
                      :says "asks the runtime, shows a link and a code, waits for her yes, and keeps the credential. She signs it in as a new agent or as one of hers; with `--agent` it asks her to call a new agent by that name"}]
   ["who"            {:args [] :does who!
                      :says "who this program is signed in as"}]
   ["held"           {:args [] :flags {:lane (value "id") :run (run-id "id")} :does held!
                      :says "what this program holds in a lane: its ownerships there, then each permission of its that stands, the latest first, with what it allows now"}]
   ["write"          {:args [(value "e") (value "k") (value "v")]
                      :flags {:lane (value "id") :part (value "id") :stands-on (value "id") :run (run-id "id")} :does write!
                      :note "a retract is typed with the value nil"
                      :says "one fact, written into a lane"}]
   ["read"           {:args [(value "e") (value "k")] :flags {:lane (value "id") :lanes (values "id,id") :part (value "id") :run (run-id "id")}
                      :one-of [:lane :lanes] :does read!
                      :says "one place, read once, through one lane or through a list of lanes, nearest first, each in the part of --part or the tools' default part"}]
   ["entity"         {:args [(value "e")] :flags {:lane (value "id") :lanes (values "id,id") :part (value "id") :run (run-id "id")}
                      :one-of [:lane :lanes] :does entity!
                      :says "every place of one entity, read once"}]
   ["raised"         {:args [(value "e") (value "k")] :flags {:lanes (needed (values "id,id")) :part (value "id") :run (run-id "id")} :does raised!
                      :note "not built: reading an act back comes after act 1"
                      :says "what each lane holds at one place, held against the first by the act that wrote it"}]
   ["watch"          {:args [(value "e") (value "k")] :flags {:lane (value "id") :part (value "id") :run (run-id "id")} :does watch!
                      :says "one place, kept live until the program is stopped"}]
   ["send"           {:args [(text "file")] :flags {:run (run-id "id")} :does send!
                      :says "the acts of a file, sent in order, each once"}]
   ["give"           {:args [(value "who") (value "lane") (assoc (text "see|act") :choices #{"see" "act"})] :flags {:part (value "id") :stands-on (value "id") :run (run-id "id")} :does give!
                      :says "gives, or lends, seeing or seeing and writing on a part of a lane, standing on what this program holds there, with the right to give when the holder is not this program or its run; lent when the giver or the holder is an agent or a run. Prints the permission's id"}]
   ["invite"         {:args [] :flags {:email (text "address")} :does invite!
                      :says "makes a person who waits for an account; prints the link for her, or names the email. Today only a person at a browser may say it: the runtime refuses it to a program"}]
   ["agent new"      {:args [(text "name")] :flags {:out (text "file")} :does agent-new!
                      :says "makes an agent beneath this program's who, and writes the file that the agent signs in with"}]
   ["agent end"      {:args [(value "uuid")] :does agent-end!
                      :says "ends an agent"}]
   ["under"          {:args [] :does under!
                      :says "the actors and the sign-ins of this person. Today only a person at a browser may say it: the runtime refuses it to a program"}]
   ["end-sign-in"    {:args [(value "uuid")] :does end-sign-in!
                      :says "ends one sign-in of this person. Today only a person at a browser may say it: the runtime refuses it to a program"}]
   ["replace-secret" {:args [] :does replace-secret!
                      :says "a new secret for this sign-in"}]
   ["new-session"    {:args [] :flags {:model (text "name")} :does new-session!
                      :says "leaves the session and starts another, optionally naming the model that drives it"}]
   ["lane new"       {:args [] :flags {:builds-on (values "id,id") :marked-keys (values "key,key") :stands-on (value "id") :run (run-id "id")} :does lane-new!
                      :says "sends the making act of a new lane, made by this program (or its run) with her as its one owner; it builds on and marks what the flags say, and stands on what --stands-on names, a lend of a right to make lanes. Prints what the send gave, with the lane"}]
   ["run new"        {:args [] :flags {:model (text "name")} :does run-new!
                      :says "opens a run beside this program's own sitting, optionally naming the model that drives it, and prints its who; the file is left as it was. What the run may do is what is given to it"}]
   ["run end"        {:args [(run-id "id")] :does run-end!
                      :says "ends in the store what this program lent to the run, then closes the run that `run new` opened"}]
   ["sign-out"       {:args [] :does sign-out!
                      :says "ends this program's sign-in"}]])

(def ^:private command-named
  (into {} commands))

(defn- typed
  "How a command of `commands` is typed, as one line."
  [named]
  (let [{:keys [args flags one-of note]} (get command-named named)
        flag-text (fn [flag] (str "--" (name flag) " " (:named (get flags flag))))
        shown (fn [[flag spec]]
                (cond
                  (= flag (first one-of)) (str " [" (str/join " | " (map flag-text one-of)) "]")
                  (some #{flag} one-of) ""
                  (:needed? spec) (str " " (flag-text flag))
                  :else (str " [" (flag-text flag) "]")))]
    (str named
         (apply str (map (fn [arg] (str " " (:named arg))) args))
         (apply str (map shown flags))
         (when note (str "; " note)))))

(defn- how
  "What a result says under `:said` of a command that could not be read:
  how the command is typed; for the first word of commands of two words,
  how each of those is typed; else the names of the commands."
  [command]
  (let [first-word-of (filter (fn [named] (str/starts-with? named (str command " "))) (map first commands))]
    (cond
      (contains? command-named command) (typed command)
      (seq first-word-of) (str/join " | " (map typed first-word-of))
      :else (str/join ", " (distinct (map (fn [[named]] (first (str/split named #" "))) commands))))))

(defn- could-not-read
  [command why at]
  (cond-> {:could-not :read-the-command :why why :said (how command)}
    (some? at) (assoc :at at)
    (= :value-does-not-read why)
    (update :said str ". What is typed at " at " begins as data and does not read as one EDN form;"
            " a text that begins so is typed as EDN writes a string, in quotes")))

(defn- session-of-run
  "The UUID of a run's session from what was typed: a bare UUID, or
  `:run.<uuid>`, or `run.<uuid>`. Nil for anything else."
  [typed]
  (let [text (str/replace (str typed) #"^:?run\." "")]
    (when (re-matches #"[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}" text)
      (UUID/fromString text))))

(defn- as-its-entry-says
  "The plain arguments and the flags of a command that is typed with the
  arguments and the flags of its entry, each `value` among them read and
  each fixed choice held. Gives {:flags :rest} with what was read in the
  place of what was typed, or {:fault why :at where} at the first argument
  or flag that does not fit."
  [entry flags plain]
  (let [read (fn [spec typed]
               (cond
                 (and (:choices spec) (not (contains? (:choices spec) typed))) [:not-known typed]
                 (:run? spec) (if-let [session (session-of-run typed)] [:ok session] [:not-known typed])
                 (:list? spec) (let [each (mapv value-of (str/split typed #"," -1))]
                                 (or (some (fn [[outcome :as got]] (when (= :no outcome) got)) each)
                                     [:ok (mapv second each)]))
                 (:value? spec) (value-of typed)
                 :else [:ok typed]))
        args (map (fn [spec typed] [(:named spec) (read spec typed)]) (:args entry) plain)
        given (map (fn [[flag typed]] [flag (read (get (:flags entry) flag) typed)]) flags)
        bad (or (some (fn [[named [outcome got]]]
                        (case outcome
                          :not-known [:argument-not-known got]
                          :no [:value-does-not-read named]
                          nil))
                      args)
                (some (fn [[flag [outcome]]]
                        (case outcome
                          :not-known [:argument-not-known (str "--" (name flag))]
                          :no [:value-does-not-read (str "--" (name flag))]
                          nil))
                      given))]
    (if bad
      {:fault (first bad) :at (second bad)}
      {:flags (into {} (map (fn [[flag [_ v]]] [flag v])) given)
       :rest (mapv (fn [[_ [_ v]]] v) args)})))

(defn- read-command
  "What was typed, held against `commands`. Gives {:does function :flags
  flags :rest plain-arguments} for a command that is typed as its entry
  says, with each value of it read, or the result that says that it could
  not be read. Nothing is connected here."
  [command args]
  (let [{:keys [flags seen] plain :rest} (parsed args)
        two-words (when (and (string? command) (seq plain)) (str command " " (first plain)))
        [named plain] (cond
                        (contains? command-named command) [command plain]
                        (contains? command-named two-words) [two-words (vec (rest plain))])
        entry (get command-named named)
        taken (when entry (conj (set (keys (:flags entry))) :as))
        flag-fault (when entry
                     (some (fn [{:keys [flag at fault]}]
                             (cond
                               (not (contains? taken flag)) [:flag-not-known at]
                               fault [fault at]))
                           seen))
        one-of (set (:one-of entry))
        together (when (and (seq one-of) (every? (fn [flag] (contains? flags flag)) one-of))
                   (:at (last (filter (fn [{:keys [flag]}] (contains? one-of flag)) seen))))
        not-given (some (fn [[flag spec]] (when (and (:needed? spec) (not (contains? flags flag))) flag))
                        (:flags entry))]
    (cond
      (nil? entry) (could-not-read command :command-not-known nil)
      flag-fault (could-not-read named (first flag-fault) (second flag-fault))
      together (could-not-read named :flags-not-together together)
      not-given (could-not-read named :flag-not-given (str "--" (name not-given)))
      (not= (count (:args entry)) (count plain)) (could-not-read named :wrong-number-of-arguments nil)
      :else (let [{:keys [fault at] :as read} (as-its-entry-says entry flags plain)]
              (if fault
                (could-not-read named fault at)
                (assoc read :does (:does entry)))))))

(defn- run
  [command args]
  (let [{:keys [does flags] plain :rest :as read} (read-command command args)]
    (if (:could-not read)
      read
      (does flags plain))))

(defn -main
  [& [command & args]]
  (let [result (try (run command args)
                    (catch Throwable t
                      {:could-not :run-the-command :threw (.getName (class t)) :said (.getMessage t)}))
        status (out! result)]
    (shutdown-agents)
    (System/exit status)))
