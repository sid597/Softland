(ns softland.runtime.pure-proof
  "The proof of the runtime's pure part, and of what the source of the
  runtime, of the wire and of the command line may hold. It needs no
  cluster. One command, from the repository root:

    clojure -M:runtime -m softland.runtime.pure-proof

  On the branch `path2/callers` that command does not load: the store's
  `gate/first_act.clj` there still names what brief A took out. Until part
  C2 stands on brief H's read path, the proof runs with stand-ins for
  `softland.store.read-path` and `softland.store.module` in front, or with
  the `src-store` of `path2/module` in place of this one
  (`run-5/callers-report.md`).

  It checks the check of an ID token (`softland.runtime.google`) against
  tokens that a stand-in signs: the checks of the server's pure proof of 20
  November 2026, carried as they were.

  Then it reads the source and holds what the trees' pages say of their
  boundaries: which files may reach the store's door, its read path and
  Auth's client; that one place calls the door's `send-act`, and one its
  `send-acts`; that no act of the system's goes out, and that the one act
  sent for somebody who has no caller yet, her own lane's making act, is
  sent from sign-in's file alone; that the seam writes no who into an act
  that a caller sent and builds no act; that the wire and the command line
  can open no cluster; and
  that nothing requires Electric, the rig, the server of 20 November, the
  old server or Inland. Some of it reads the source as forms, with the
  reader, and some as text.

  Then it holds who may say each word: what the seam answers a visitor, an
  agent and a person, in a session and in none, for each word of the wire's
  table, against a list that is written out here a second time, and that a
  program's sign-in of her root, kept from before, makes no caller. Then the
  hash by which Auth is handed an email, that it needs the runtime's key,
  which key the program starts with, and that no address is handed to Auth
  under `:email`. Then the pick of what one yes writes. And who
  may end an agent, against a list of actors in which whose ending ends an
  agent is not who made it.

  Then where a series of acts that the seam sends stops, what each act of
  it was told and whose sign-in was asked for, and which making act the
  seam sends for a person who has no caller yet, while the proof stands in
  for Rama's two client calls that the door makes after its opening
  (`on-a-seam`): no cluster is started.

  State. It changes nothing outside its own process."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [com.rpl.rama :as rama]
            [missionary.core :as m]
            [softland.auth.client :as auth]
            [softland.runtime.drive :as drive]
            [softland.runtime.first-acts :as first-acts]
            [softland.runtime.google :as google]
            [softland.runtime.google-stand-in :as stand-in]
            [softland.runtime.http :as http]
            [softland.runtime.jetty :as jetty]
            [softland.runtime.main :as main]
            [softland.runtime.seam :as seam]
            [softland.runtime.sign-in :as sign-in]
            [softland.store.door :as door]
            [softland.store.door.digest :as digest]
            [softland.store.door.additions :as additions]
            [softland.store.door.ids :as ids]
            [softland.store.gate.rules :as rules]
            [softland.store.gate.seam :as gate-seam]
            [softland.store.read-path :as read-path]
            [softland.store.record.in-memory :as mem]
            [softland.wire.acts :as acts]
            [softland.wire.credential :as credential]
            [softland.wire.frame :as frame]
            [softland.wire.proof :refer [check finish]]
            [softland.wire.words :as words])
  (:import [java.io BufferedInputStream ByteArrayInputStream ByteArrayOutputStream]
           [java.net InetSocketAddress Socket]
           [java.nio.charset StandardCharsets]
           [java.nio.file Files LinkOption]
           [java.nio.file.attribute FileAttribute PosixFilePermissions]
           [java.security MessageDigest]
           [java.util Base64 HexFormat UUID]
           [org.eclipse.jetty.server ConnectionLimit Server ServerConnector]))

;; -------------------------------------------------------- the check of an ID token

(defn- google-checks []
  (let [google (stand-in/make)
        other (stand-in/make)
        now 1795000000000
        options {:client-id (:client-id google) :issuers #{(:issuer google)} :keys (:keys google) :now-ms now}
        good (stand-in/token google {"sub" "1082" "email" "sid@example.com"} now)
        refuse (fn [token] (:refuse (google/check token options)))
        b64 (fn [^String text] (.encodeToString (.withoutPadding (java.util.Base64/getUrlEncoder)) (.getBytes text "UTF-8")))
        [header payload signature] (str/split good #"\.")]
    (check "A token that the issuer signed, for this server, in its time, with a subject, passes, and its claims come back under the issuer's own names."
           (= ["1082" "sid@example.com"] (mapv #(get (:ok (google/check good options)) %) ["sub" "email"])))
    (check "A token that names no algorithm, or a shared secret's, is turned away before any key is looked at."
           (= [:wrong-algorithm :wrong-algorithm]
              [(refuse (str (b64 "{\"alg\":\"none\",\"kid\":\"softland-stand-in-1\"}") "." payload "."))
               (refuse (str (b64 "{\"alg\":\"HS256\",\"kid\":\"softland-stand-in-1\"}") "." payload "." signature))]))
    (check "A token whose claims were changed after it was signed is turned away."
           (= :signature-wrong
              (refuse (str header "." (b64 "{\"sub\":\"9999\",\"iss\":\"https://google-stand-in.softland.invalid\",\"aud\":\"softland-stand-in\",\"exp\":99999999999}") "." signature))))
    (check "A token that another key pair signed under the same key name is turned away."
           (= :signature-wrong (refuse (stand-in/token other {"sub" "1082"} now))))
    (check "A token whose key name the issuer does not publish is turned away."
           (= :key-not-known (:refuse (google/check good (assoc options :keys {"another" (val (first (:keys google)))})))))
    (check "A token of another issuer, for another audience, past its time, or with no subject is turned away, each with its word."
           (= [:wrong-issuer :wrong-audience :wrong-audience :expired :expired :no-subject :no-subject]
              [(refuse (stand-in/token google {"sub" "1" "iss" "https://accounts.example"} now))
               (refuse (stand-in/token google {"sub" "1" "aud" "another-client"} now))
               (refuse (stand-in/token google {"sub" "1" "aud" [(:client-id google) "another-client"]} now))
               (refuse (stand-in/token google {"sub" "1" "exp" (quot now 1000)} now))
               (refuse (stand-in/token google {"sub" "1" "exp" "tomorrow"} now))
               (refuse (stand-in/token google {} now))
               (refuse (stand-in/token google {"sub" ""} now))]))
    (check "A text that is no token is turned away and does not throw."
           (every? #(= :not-a-token %) (map refuse [nil "" "a.b" "a.b.c" "a.b.c.d" 7 (str header "." payload)])))
    (check "The name of the key that a token asks for is given only for a text of three parts whose header names RS256 and a key: a face fetches the issuer's keys for no other text."
           (= ["softland-stand-in-1" nil nil nil nil]
              [(google/key-name good)
               (google/key-name (str (b64 "{\"alg\":\"none\",\"kid\":\"softland-stand-in-1\"}") "." payload "."))
               (google/key-name (str (b64 "{\"alg\":\"RS256\"}") "." payload "." signature))
               (google/key-name "x")
               (google/key-name nil)]))
    (check "The keys of a JWKS document are read by key name, and a text that is none gives no key."
           (and (= {} (google/keys-of "not json")) (= {} (google/keys-of "{\"keys\":[{\"kty\":\"EC\",\"kid\":\"x\"}]}"))))))


;; --------------------------------------------------------- what the source holds

(defn- source-files
  "Takes a folder. Gives each Clojure file under it, as [its path, its
  text]."
  [folder]
  (for [^java.io.File file (file-seq (io/file folder))
        :when (and (.isFile file) (re-find #"\.clj[cs]?$" (.getName file)))]
    [(.getPath file) (slurp file)]))

(defn- code-of
  "Takes the text of a Clojure file. Gives it without its docstrings and
  comments, roughly: each string and each comment is taken out, so that a
  name which a docstring only speaks of is not counted as a call."
  [text]
  (-> text
      (str/replace #"(?s)\"(?:\\.|[^\"\\])*\"" "\"\"")
      (str/replace #";[^\n]*" "")))

(defn- forms-of
  "Takes the path of a Clojure file and the symbol of its namespace, which
  is loaded. Gives the file's top-level forms as the reader reads them,
  with nothing evaluated."
  [path ns-symbol]
  (binding [*read-eval* false
            *ns* (or (find-ns ns-symbol) *ns*)]
    (with-open [reader (java.io.PushbackReader. (io/reader path))]
      (doall (take-while (fn [form] (not= ::end form))
                         (repeatedly (fn [] (read {:eof ::end} reader))))))))

(defn- defined
  "Takes top-level forms. Gives each function that they define by `defn`
  or `defn-`, by its name, with its whole form."
  [forms]
  (into {} (keep (fn [form] (when (and (seq? form) ('#{defn defn-} (first form))) [(second form) form])))
        forms))

(defn- within
  "Each form inside a form, the form itself among them."
  [form]
  (tree-seq coll? seq form))

(defn- names?
  "Whether a form holds a symbol or a keyword anywhere inside it."
  [form thing]
  (boolean (some #{thing} (within form))))

(defn- source-checks []
  (let [runtime (source-files "src-runtime")
        wire (source-files "src-wire")
        command (source-files "src-command")
        holding (fn [files pattern] (sort (for [[path text] files :when (re-find pattern (code-of text))] path)))
        in (fn [& names] (mapv (fn [n] (str "src-runtime/softland/runtime/" n ".clj")) names))
        seam-code (code-of (slurp "src-runtime/softland/runtime/seam.clj"))
        main-code (code-of (slurp "src-runtime/softland/runtime/main.clj"))]
    (check "The source is read from src-runtime, src-wire and src-command, so this proof ran at the repository root."
           (and (< 5 (count runtime)) (< 3 (count wire)) (< 1 (count command)))
           (mapv count [runtime wire command]))
    (check "Two files of the runtime require the store's door and its read path: the seam, and the program that opens them. No other file can call either, under any name."
           (= [(in "main" "seam") (in "main" "seam")]
              [(holding runtime #"softland\.store\.door(?![.\w-])") (holding runtime #"softland\.store\.read-path(?![.\w-])")])
           [(holding runtime #"softland\.store\.door(?![.\w-])") (holding runtime #"softland\.store\.read-path(?![.\w-])")])
    (check "The program that opens the door and the read path calls nothing of them but their opening."
           (= #{"door/open" "read-path/open"}
              (set (re-seq #"(?<![\w.-])(?:door|read-path)/[\w!?*-]+" main-code)))
           (set (re-seq #"(?<![\w.-])(?:door|read-path)/[\w!?*-]+" main-code)))
    (check "The seam calls the door's send-act in one place and its send-acts in one place: no act reaches a depot but through the two functions behind which each sender's act has been held against its sender, one act or a series."
           (= {"door/send-act" 1 "door/send-acts" 1} (frequencies (re-seq #"door/send-acts?\b" seam-code)))
           (frequencies (re-seq #"door/send-acts?\b" seam-code)))
    (check "Four files of the runtime require Auth's client: the program that opens it, the seam, the standing, and the file that writes what sign-in writes. No face requires it."
           (= (in "main" "seam" "sign_in" "standing") (holding runtime #"softland\.auth\.client"))
           (holding runtime #"softland\.auth\.client"))
    (check "The runtime opens no table and no depot of Rama's itself: what it reads of the store, it reads through the read path, and what it keeps, it keeps through Auth's client. One query of the store's is opened, by the program alone: the door's read, `door-read`, from which each send's base point and the outcome of its sign-in are made (brief C2a)."
           (and (empty? (holding runtime #"foreign-pstate|foreign-select|foreign-proxy|foreign-depot|foreign-append"))
                (= (in "main") (holding runtime #"foreign-query|foreign-invoke"))
                (= ["rama/foreign-query" "rama/foreign-invoke-query"] (re-seq #"rama/foreign-[\w-]+" main-code))
                (str/includes? (slurp "src-runtime/softland/runtime/main.clj") "(rama/foreign-query cluster module \"door-read\")"))
           [(holding runtime #"foreign-pstate|foreign-select|foreign-proxy|foreign-depot|foreign-append|foreign-query|foreign-invoke")
            (re-seq #"rama/foreign-[\w-]+" main-code)])
    (let [seam-forms (forms-of "src-runtime/softland/runtime/seam.clj" 'softland.runtime.seam)
          seam-defs (defined seam-forms)
          callers (sort (keep (fn [[named form]] (when (and (not= 'send-her-making named) (names? form 'send-her-making)) named))
                              seam-defs))
          seen {:as-the-system (holding (concat runtime wire command) #"send-as-system|first-act/system")
                :for-her (holding runtime #"send-her-making") :system-reads (holding runtime #"read-as-system")
                :seam-callers callers}]
      (check "No act of the system's goes out (law 22): no file of the runtime, the wire or the command line sends as the system. One act is sent for somebody who has no caller yet, her own lane's making act (`send-her-making`): the seam calls it nowhere, and the file that writes what sign-in writes is its one caller, as it is of the system's read. No face names either: a face reaches them only by calling that file's functions."
             (and (empty? (:as-the-system seen))
                  (= (in "seam" "sign_in") (:for-her seen) (:system-reads seen))
                  (empty? callers))
             seen)
      (let [parts #{:who :asker}
            writes-a-part? (fn [form]
                             (and (seq? form)
                                  (contains? '#{assoc assoc-in update update-in merge into conj} (first form))
                                  (some (fn [arg] (or (contains? parts arg)
                                                      (and (vector? arg) (some parts arg))
                                                      (and (map? arg) (some parts (keys arg)))))
                                        (rest form))))
            writing (filter writes-a-part? (within seam-forms))
            acts-built (keep (fn [[named form]]
                               (let [built (filter (fn [x] (and (map? x) (contains? x :facts))) (within form))]
                                 (when (seq built) [named (mapv :who built)])))
                             seam-defs)
            queries-built (filter (fn [x] (and (map? x) (or (contains? x :asks) (contains? x :asker)))) (within seam-forms))]
        (check "The seam writes no who into an act and no asker into a query that a caller sent: no call of it puts either part into a map, it builds no query, and it builds no act."
               (and (empty? writing)
                    (empty? queries-built)
                    (empty? acts-built))
               {:writing writing :acts-built acts-built :queries-built queries-built})))
    (check "The wire and the command line require no Rama, nothing of the runtime and nothing of Auth: neither can open a cluster, and a program that holds them speaks to the runtime alone."
           (empty? (holding (concat wire command) #"com\.rpl|softland\.runtime|softland\.auth"))
           (holding (concat wire command) #"com\.rpl|softland\.runtime|softland\.auth"))
    (check "The wire requires nothing of the command line."
           (empty? (holding wire #"softland\.command")) (holding wire #"softland\.command"))
    (check "No file of the three trees requires Electric: the seam and the words are called by every face."
           (empty? (holding (concat runtime wire command) #"hyperfiddle"))
           (holding (concat runtime wire command) #"hyperfiddle"))
    (check "No file of the three trees requires the rig, the server of 20 November 2026, the old server or Inland."
           (empty? (holding (concat runtime wire command) #"\[rig\.|\[app\.|softland\.inland|softland\.server"))
           (holding (concat runtime wire command) #"\[rig\.|\[app\.|softland\.inland|softland\.server"))
    (check "No file of the three trees reads an environment file."
           (empty? (holding (concat runtime wire command) #"env\.clj|\.env\b"))
           (holding (concat runtime wire command) #"env\.clj|\.env\b"))))

;; ------------------------------------------------------ who may say each word

(def ^:private who-says
  "For each word of the wire, what the seam answers before it does anything
  of the word: nil when the caller may say it, or the runtime's word. In
  order: a visitor; an agent in a session; a person at a browser in no
  session; a person at a browser in a session; an agent in no session. Written out here as literals, a second time beside the
  wire's table, so that a change of who may say a word is made in two
  places on purpose."
  {:who-am-i       [nil               nil                  nil               nil nil]
   :send           [:find-her-sign-in nil                  nil               nil nil]
   :send-all       [:find-her-sign-in nil                  nil               nil nil]
   :answer         [:find-her-sign-in nil                  nil               nil nil]
   :read           [nil               nil                  nil               nil nil]
   :watch          [nil               nil                  nil               nil nil]
   :leave          [nil               nil                  nil               nil nil]
   :replace-secret [:find-her-sign-in nil                  nil               nil nil]
   :sign-out       [:find-her-sign-in nil                  nil               nil nil]
   :open-session   [:find-her-sign-in nil                  nil               nil nil]
   :close-session  [:find-her-sign-in nil                  :find-her-session nil :find-her-session]
   :invite         [:find-her-sign-in :do-that-as-an-agent nil               nil :do-that-as-an-agent]
   :take-back-invite [:find-her-sign-in :do-that-as-an-agent :find-her-session nil :find-her-session]
   :accounts       [:find-her-sign-in :do-that-as-an-agent :find-her-session nil :find-her-session]
   :unlink-account [:find-her-sign-in :do-that-as-an-agent :find-her-session nil :find-her-session]
   :make-agent     [:find-her-sign-in nil                  nil               nil nil]
   :end-agent      [:find-her-sign-in nil                  nil               nil nil]
   :under          [:find-her-sign-in :do-that-as-an-agent nil               nil :do-that-as-an-agent]
   :end-sign-in    [:find-her-sign-in :do-that-as-an-agent nil               nil :do-that-as-an-agent]})

(defn- who-says-checks []
  (let [root (UUID/randomUUID)
        agent (UUID/randomUUID)
        made (fn [actor session kind]
               (#'seam/->Caller (keyword (str (if (= actor root) "person." "agent.") actor))
                                actor root (UUID/randomUUID) session kind (atom "") 0 root nil nil))
        callers [(seam/visitor) (made agent (UUID/randomUUID) :program) (made root nil :browser) (made root (UUID/randomUUID) :browser)
                 (made agent nil :program)]
        ;; Auth begins no sign-in of kind `:program` for her, and the seam
        ;; makes no caller of one (`kept-program-sign-in-checks`).
        her-root-as-a-program (made root (UUID/randomUUID) :program)
        answered (into {}
                       (map (fn [word] [word (mapv (fn [caller] (:could-not (seam/word-fault caller word))) callers)]))
                       (keys words/words))
        seam-code (code-of (slurp "src-runtime/softland/runtime/seam.clj"))
        named (fn [f] (count (re-seq (re-pattern (str "(?<![\\w-])" f "(?![\\w-])")) seam-code)))]
    (check "For each word of the wire's table, the seam answers a visitor, an agent in a session, a person in no session, a person in a session and an agent in no session as the list of this proof says: `:find-her-sign-in` for a visitor at each word but `:who-am-i`, `:read`, `:watch` and `:leave`; `:do-that-as-an-agent` for an agent at `:invite`, `:take-back-invite`, `:accounts`, `:unlink-account`, `:under` and `:end-sign-in`; `:find-her-session` for a caller in no session at `:close-session`, `:take-back-invite`, `:accounts` and `:unlink-account`. `:send` and `:send-all` ask for none: only a run needs a session, since its id is the session's (Sid, 15 December 2026)."
           (= who-says answered)
           (into {} (remove (fn [[word got]] (= got (get who-says word)))) answered))
    (check "`person?` says no of a caller made by hand whose actor is her root on a sign-in of a program's, which the seam itself never makes, and yes of her at a browser."
           (and (not (seam/person? her-root-as-a-program))
                (seam/person? (nth callers 3))))
    (check "A word that the table does not hold is held back by nothing here: the seam's `call` then says that it does not know the word."
           (nil? (seam/word-fault (seam/visitor) :no-such-word)))
    (check "The seam holds a word against its caller in one place: each of its three tests of a caller is named twice in its code, where it is defined and in the one function that reads the table, and no word of `call` names one."
           (= [2 2 2] (mapv named ["needs-a-who" "needs-a-session" "needs-the-person"]))
           (mapv named ["needs-a-who" "needs-a-session" "needs-the-person"]))))

;; ------------------------------------------- a series, with Rama's client stood in for

(def ^:private asha
  "The person who sends the series."
  :person.00000000-0000-4000-8000-0000000000a1)

(def ^:private lane-1
  "A lane of hers that is not the base."
  (UUID/fromString "00000000-0000-4000-8000-000000000001"))

(def ^:private sitting
  "The session that she sends in."
  (UUID/fromString "00000000-0000-4000-8000-0000000000c3"))

(def ^:private a-way
  "The id of the stand-in's live sign-in way."
  (UUID/fromString "00000000-0000-4000-8000-0000000000e1"))

(defn- on-a-seam
  "Calls `f` with a seam and a caller, her in her session, on a
  thread of its own, while the proof stands in for Rama's two client calls
  that the door makes after its opening, and for nothing else: no cluster
  is started. The read of a lane's depot gives nothing, so each lane is on
  the depot that it starts with. An append notes the thing's digest, and
  the read of an answer gives an accept under that digest, so a receipt's
  answer is `:accepted`. As Rama's client does, each call throws when the
  thread's interrupt mark is set, and clears it. `plan` may hold
  `:throw-at`, the count of appends before the one that throws, and
  `:interrupt-after`, the count of appends before the one after which the
  mark is set. `interrupt-first?` sets the mark before the call. The door's
  read, which the seam makes each send's sign-in outcome from, is stood in
  for too: it gives base point 0 and one live way, `a-way`, of the word
  `:google`, the seam's, in the form that the store's mend gives it
  (`R5/H4m-store-mend-act-1.md`, item 4). Gives {:sent :calls :asked
  :stamps :mark}: what `f` gave; the calls in their order, each [:depot-read
  lane], [:append lane] or [:answer-read]; each lane on whose task the door's
  read was asked for; the sign-in outcome of each append; and whether the
  mark was set when the call returned."
  [plan interrupt-first? f]
  (let [calls (atom [])
        asked (atom [])
        stamps (atom [])
        base-points (atom [])
        digests (atom {})
        query (fn [_query & args]
                (when (Thread/interrupted) (throw (InterruptedException. "the proof's query")))
                (if (= 1 (count args))
                  (do (swap! calls conj [:depot-read (first args)]) nil)
                  (do (swap! calls conj [:answer-read])
                      (when-let [hex (get @digests (second args))]
                        {:verdict :accepted :reason nil :stamp 0 :time 1 :digest hex}))))
        append (fn [_depot thing _ack]
                 (let [n (count (filter #(= :append (first %)) @calls))]
                   (swap! calls conj [:append (:lane thing)])
                   (swap! stamps conj (:signed-in thing))
                   (swap! base-points conj (:base-point thing))
                   (when (Thread/interrupted) (throw (InterruptedException. "the proof's append")))
                   (when (= n (:throw-at plan)) (throw (RuntimeException. "the proof's append throws")))
                   (swap! digests assoc (:act-id thing) (digest/readable-hex-of thing))
                   (when (= n (:interrupt-after plan)) (.interrupt (Thread/currentThread)))
                   nil))
        door-read-fn (fn [lane]
                       (swap! asked conj lane)
                       ((or (:door-read plan) (fn [_] {:base-point 0 :ways [{:id a-way :word :google}]})) lane))
        a-door (#'door/->Door "the proof's module" :streaming-depot :microbatch-depot :answer-query :depot-query
                              {:read-every-ms 1} (seam/base-point-reader door-read-fn))
        a-seam (#'seam/->Seam a-door nil nil nil nil {} nil nil nil door-read-fn :google)
        caller (#'seam/->Caller asha nil nil nil sitting nil nil nil nil nil nil)
        out (promise)
        thread (Thread. (fn []
                          (when interrupt-first? (.interrupt (Thread/currentThread)))
                          (deliver out (try (with-redefs [rama/foreign-invoke-query query
                                                          rama/foreign-append! append]
                                              [(f a-seam caller) (.isInterrupted (Thread/currentThread))])
                                            (catch Throwable t [{:threw (str t)} nil])))))]
    (.start thread)
    (.join thread 60000)
    (let [[sent mark] (deref out 0 [{:no-return true} nil])]
      {:sent sent :calls @calls :asked @asked :stamps @stamps :base-points @base-points :mark mark})))

(defn- series-run
  "Sends `acts`, each an act with its pick, through the seam's
  `send-all-now` (`on-a-seam`), with the series' `:results` beside."
  [plan acts interrupt-first?]
  (let [run (on-a-seam plan interrupt-first?
                       (fn [a-seam caller] (#'seam/send-all-now a-seam caller {:acts acts :wait-ms 0})))]
    (assoc run :results (:results (:sent run)))))

(defn- told
  "Each result of a series as the sentences compare it: a receipt and its
  answer, or the word with what it carries that a sentence names."
  [results]
  (mapv (fn [r]
          (if (:could-not r)
            (cond-> [(:could-not r)]
              (:why r) (conj (:why r))
              (:appended r) (conj (:appended r)))
            [:receipt (or (:could-not (:answer r)) (:answer (:answer r)))]))
        results))

(defn- appends [run] (count (filter #(= :append (first %)) (:calls run))))

(defn- series-checks []
  (let [ben :person.00000000-0000-4000-8000-0000000000b2
        base ids/base-lane
        act (fn [lane & {:as more}]
              (merge (acts/rows {:who asha :lane lane :pick (UUID/randomUUID) :stands-on [(UUID/randomUUID)]
                                 :facts [{:e :note :k :text :v 1}]})
                     more))
        fault-at-two (series-run {} [(act lane-1) (act lane-1 :who ben) (act lane-1)] false)
        her-run (keyword (str "run." sitting))
        ;; Both are hers to send as, so only the series' one who holds them
        ;; apart.
        mixed (mapv (fn [whos] (series-run {} (mapv (fn [who] (act lane-1 :who who)) whos) false))
                    [[asha her-run] [her-run asha] [asha asha asha her-run]])
        of-another (mapv (fn [whos] (series-run {} (mapv (fn [who] (act lane-1 :who who)) whos) false))
                         [[ben] [ben asha] [ben ben]])
        as-her-run (series-run {} [(act lane-1 :who her-run) (act lane-1 :who her-run)] false)
        thrown-at-two (series-run {:throw-at 1} [(act lane-1) (act lane-1) (act lane-1)] false)
        interrupted-first (series-run {} [(act lane-1) (act lane-1)] true)
        interrupted-after-one (series-run {:interrupt-after 0} [(act lane-1) (act lane-1) (act lane-1)] false)
        no-uuid-at-two (series-run {} [(act lane-1) (act lane-1 :pick 7) (act lane-1)] false)
        two-lanes (series-run {} [(act lane-1) (act base) (act lane-1) (act base)] false)
        none (series-run {} [] false)
        kinds (fn [run] (mapv first (:calls run)))
        last-append (fn [run] (.lastIndexOf ^java.util.List (kinds run) :append))
        first-answer (fn [run] (.indexOf ^java.util.List (kinds run) :answer-read))]
    (check "A series through the seam whose second act of three names another who than its sender: every act is held against its sender, and against the series' one who, before anything is done, so nothing of it is sent, the first act neither: `:send-as-another` is the one result, no call of Rama's client is made and no sign-in is asked for."
           (= [[[:send-as-another]] [] []] [(told (:results fault-at-two)) (:calls fault-at-two) (:asked fault-at-two)])
           [(:sent fault-at-two) (:calls fault-at-two) (:asked fault-at-two)])
    (check "A series that mixes her two whos, her own and the run of her session, each of which she may send as alone: nothing of it is sent, in either order and with the other who last of four, `:send-as-another` is the one result, and no sign-in is asked for. A series whose every act is her run's is sent whole, under one asking for that run's sign-in."
           (and (every? (fn [run] (= [[[:send-as-another]] [] []] [(told (:results run)) (:calls run) (:asked run)])) mixed)
                (= [[[:receipt :accepted] [:receipt :accepted]] 2 [lane-1]
                    (repeat 2 {:who her-run :verifier a-way :at 0})]
                   [(told (:results as-her-run)) (appends as-her-run) (:asked as-her-run) (:stamps as-her-run)]))
           (mapv (juxt :sent :calls :asked) (conj mixed as-her-run)))
    (check "A series whose first act names somebody else gets `:send-as-another` with nothing sent, and the sign-in of the one it names is never asked for: alone, before an act of her own, and in a series that is all another's."
           (every? (fn [run] (= [[[:send-as-another]] [] []] [(told (:results run)) (:calls run) (:asked run)])) of-another)
           (mapv (juxt :sent :calls :asked) of-another))
    (check "A series of three whose append throws at the second act: a receipt, then the door's `:append-cleanly`, which does not know whether the depot holds the act, as the last result; the third act is not tried. Two appends."
           (= [[[:receipt :accepted] [:append-cleanly :not-known]] 2] [(told (:results thrown-at-two)) (appends thrown-at-two)])
           (:sent thrown-at-two))
    (check "A series sent on a thread whose interrupt mark is set before the call: one result, `:find-her-sign-in` with `:ended`, no call of Rama's client, and the mark still set."
           (= [[[:find-her-sign-in :ended]] [] true] [(told (:results interrupted-first)) (:calls interrupted-first) (:mark interrupted-first)])
           (:sent interrupted-first))
    (check "A series of three whose thread is interrupted during the first append: the second act is handed to Rama's client, whose append throws, so its send ends `:append-cleanly`, not knowing whether the depot holds it, and the third is not tried; the first act's receipt comes back with `:read-the-answer` as its answer, since the read after the last send throws; the mark is set when the call returns."
           (= [[[:receipt :read-the-answer] [:append-cleanly :not-known]] 2 true]
              [(told (:results interrupted-after-one)) (appends interrupted-after-one) (:mark interrupted-after-one)])
           (:sent interrupted-after-one))
    (check "A series whose second act's pick is no UUID: the first act is sent with its receipt, the second ends `:make-an-act-id`, which the door says when it cannot make the act's id, with nothing appended for it, and the third is not tried. One append."
           (= [[[:receipt :accepted] [:make-an-act-id :nothing]] 1] [(told (:results no-uuid-at-two)) (appends no-uuid-at-two)])
           (:sent no-uuid-at-two))
    (check "A series of four acts in two lanes, a streaming lane and the base, taken in turn: four receipts with their answers, one read of each lane's depot for the whole series, four appends, and the four reads of the answers after the last append."
           (= [(vec (repeat 4 [:receipt :accepted])) [[:depot-read lane-1] [:depot-read base]] 4 4 true]
              [(told (:results two-lanes)) (filterv #(= :depot-read (first %)) (:calls two-lanes)) (appends two-lanes)
               (count (filter #(= :answer-read (first %)) (:calls two-lanes))) (< (last-append two-lanes) (first-answer two-lanes))])
           (:calls two-lanes))
    (check "A series of no acts gives no result, calls nothing of Rama's client and asks for no sign-in."
           (= [[] [] []] [(:results none) (:calls none) (:asked none)])
           [(:sent none) (:asked none)])))

(defn- her-making-checks []
  (let [ben :person.00000000-0000-4000-8000-0000000000b2
        pick (UUID/randomUUID)
        a-uuid (UUID/randomUUID)
        sent (fn [act] (on-a-seam {} false (fn [a-seam _caller] (seam/send-her-making a-seam act 0))))
        making (fn [who & {:as more}]
                 (acts/making (merge {:maker who :person who :pick pick :stands-on []} more)))
        hers (making asha)
        good (mapv sent [hers (sign-in/her-making (UUID/fromString "00000000-0000-4000-8000-0000000000a1") pick)])
        ;; Each has her who, a pick, the lane made from the two, and a first
        ;; fact that opens it.
        hijacked {"another as its owner" (making asha :person ben)
                  "another's seat beside her ownership" (assoc-in hers [:facts 2 :softland.store/owner-state :seats 0 :person] ben)
                  "a second owner" (update hers :facts conj {:softland.store/ownership {:person ben}})
                  "a thing that it ends" (assoc hers :ends [a-uuid])
                  "a setting" (making asha :settings {:who-may-read-acts :everyone})
                  "a lend" (update hers :facts conj {:softland.store/lent {:holder ben :covers [:part (:lane hers)] :from a-uuid :see true}})
                  "a row" (update hers :facts conj {:e :note :k :text :v 1})
                  "a thing that it stands on" (making asha :stands-on [a-uuid])
                  "signatures on" (making asha :signatures? true)
                  "no owner" (update hers :facts subvec 0 1)
                  "another version" (assoc hers :version 2)
                  "a part that the form has not" (assoc hers :signed-in {:who asha})}
        not-a-person {"an agent" (making :agent.00000000-0000-4000-8000-0000000000a1)
                      "a run" (making :run.00000000-0000-4000-8000-0000000000a1)
                      "the system" (making :system)
                      "a person whose id is no UUID" (making :person.asha)
                      "a person whose UUID is short" (making :person.1-1-1-1-1)
                      "a person whose UUID is in capitals" (making :person.00000000-0000-4000-8000-0000000000A1)
                      "a person in a namespace" (making :x/person.00000000-0000-4000-8000-0000000000a1)
                      "no pick" (dissoc hers :pick)
                      "a pick that is no UUID" (assoc hers :pick 7)
                      "another pick" (assoc hers :pick a-uuid)
                      "another lane" (assoc hers :lane a-uuid)
                      "no act" nil}
        refused? (fn [run] (= [{:could-not :send-as-another :at :who} [] []] [(:sent run) (:calls run) (:asked run)]))
        got (update-vals (merge hijacked not-a-person) sent)
        let-through (into {} (remove (fn [[_ run]] (refused? run))) got)]
    (check "The seam sends a person's making act for her only when it is the one that `softland.wire.acts/making` builds of her and its pick, as sign-in builds it: that act is sent, under her sign-in through the live way, read on her new lane's own task, and gets its receipt and its answer."
           (every? (fn [run] (= [:accepted [[:depot-read (:lane hers)] [:append (:lane hers)] [:answer-read]] [(:lane hers)]
                                 [{:who asha :verifier a-way :at 0}]]
                                [(get-in run [:sent :answer :answer]) (:calls run) (:asked run) (:stamps run)]))
                   good)
           good)
    (check (str "Every other is `:send-as-another`, with nothing appended and no sign-in asked for. Those with her who, a lane made from her and the pick, and a first fact that opens it, but with "
                (str/join ", " (keys hijacked)) "; and those from or with " (str/join ", " (keys not-a-person)) ".")
           (empty? let-through)
           (update-vals let-through (juxt :sent :calls :asked)))))

(defn- kept-program-sign-in-checks
  "Against a stand-in for the two calls of Auth that making a caller can
  make."
  []
  (let [root (UUID/randomUUID)
        agent (UUID/randomUUID)
        sign-in (UUID/randomUUID)
        secret (credential/make-secret)
        text (credential/text root sign-in secret)
        opened (atom 0)
        the-seam (seam/open {:door nil :read-path nil :auth :a-stand-in :standing nil :email-key drive/email-key})
        made (fn [actor request]
               (with-redefs [auth/who-is (fn [_ _]
                                           {:sign-in {:actor actor :kind :program :hash (credential/hash-of secret)
                                                      :until (+ (System/currentTimeMillis) 60000)
                                                      :ended? false :actor-ended? false}
                                            :own-lane-pick (UUID/randomUUID)})
                             auth/open-session (fn [_ _] (swap! opened inc) {:could-not :a-stand-in})]
                 (m/? (seam/caller the-seam (merge {:credential text :carrier :header} request)))))
        as-her (mapv (partial made root) [{} {:session (UUID/randomUUID)} {:new-session? true}])
        as-an-agent (made agent {})]
    (seam/close! the-seam)
    (check "No program is a person: a sign-in of a program's whose actor is her root, which Auth begins no more and a store may have kept from before, makes no caller. It is answered as a sign-in that is ended, in no session, in a named one and for a new one, so at every word, and no session is opened for it. A program's sign-in of an agent of hers makes a caller that is no person."
           (and (= (repeat 3 {:could-not :find-her-sign-in :why :ended}) as-her)
                (zero? @opened)
                (seam/caller? as-an-agent) (not (seam/person? as-an-agent)))
           [as-her @opened as-an-agent])))

(defn- email-checks []
  (let [k drive/email-key
        other (credential/make-secret)
        plain (fn [^String text]
                (.formatHex (HexFormat/of)
                            (.digest (MessageDigest/getInstance "SHA-256") (.getBytes text StandardCharsets/UTF_8))))]
    (check "Auth is handed an email as a hash under the runtime's key, made in one place: HMAC-SHA-256, in 64 lower-case hex characters, of `softland/email/` and the address lower-cased in the root locale, so one address in other letters gives one hash, and one under another key gives another. It is no hash that can be made of the address without the key. The value here was made outside the JVM, with `openssl dgst -sha256 -mac HMAC`."
           (and (= "f7694d0f7195fd39fddd76bd38b69452206516134986f0d2abde98660007393b"
                   (seam/email-hash k "asha@example.com") (seam/email-hash k "Asha@EXAMPLE.com"))
                (not= (seam/email-hash k "asha@example.com") (seam/email-hash k "asha@example.org"))
                (not= (seam/email-hash k "asha@example.com") (seam/email-hash other "asha@example.com"))
                (not (contains? #{(plain "asha@example.com") (plain "softland/email/asha@example.com")}
                                (seam/email-hash k "asha@example.com"))))
           (seam/email-hash k "Asha@EXAMPLE.com"))
    (check "A seam is not opened without a key for addresses; one that is open prints as the word, and the mark by which two runs are told to hold one key is eight characters, the same for one key and another for another, and no part of the key."
           (let [the-seam (seam/open {:door nil :read-path nil :auth :a-stand-in :standing nil :email-key k})
                 printed (pr-str the-seam)]
             (seam/close! the-seam)
             (and (= seam/no-email-key (seam/open {:door nil :read-path nil :auth :a-stand-in :standing nil}))
                  (= "#<seam>" printed)
                  (= "903bbf09" (seam/email-key-mark k)) (not= (seam/email-key-mark k) (seam/email-key-mark other))
                  (not (str/includes? k (seam/email-key-mark k))))))
    (check "The program takes the key of its environment as it is. With none, it ends on a conductor's cluster with a line that says how to make one, and makes one of its own for the in-process cluster, a new one at each start. A text that is no key ends it on either, with a line that does not show the text."
           (and (= {:email-key k} (main/email-key-for k "a-host") (main/email-key-for k nil))
                (every? (fn [given] (str/includes? (str (:end (main/email-key-for given "a-host"))) "SOFTLAND_EMAIL_KEY")) [nil ""])
                (seam/email-key? (:email-key (main/email-key-for nil nil)))
                (not= (main/email-key-for nil nil) (main/email-key-for nil nil))
                (every? (fn [conductor]
                          (let [got (main/email-key-for "my secret, cut sho" conductor)]
                            (and (nil? (:email-key got)) (string? (:end got)) (not (str/includes? (:end got) "cut sho")))))
                        ["a-host" nil]))))
  (let [keyed (fn [file] (re-seq #"(?<!:by |\(= ):email(?![\w-])" (code-of (slurp file))))]
    (check "No address reaches Auth: in the two files that call Auth's invite, take-back and enter, `:email` is only ever the kind of a claim, never a key that carries an address."
           (= [nil nil] (mapv keyed ["src-runtime/softland/runtime/sign_in.clj" "src-runtime/softland/runtime/seam.clj"]))
           (mapv keyed ["src-runtime/softland/runtime/sign_in.clj" "src-runtime/softland/runtime/seam.clj"]))))

(defn- yes-ids-checks []
  (let [root (UUID/randomUUID)
        sign-in (UUID/randomUUID)
        pick (sign-in/pick-of-a-yes root sign-in)]
    (check "The pick of the act that one yes writes is made from her root and the sign-in that the yes begins, and from nothing else: the same two give the same pick, another sign-in or another root another one. For one root and sign-in it is the UUID that the act of a yes had before picks, written as the value that it gave, so a page posted before and again after names one pick."
           (and (= pick (sign-in/pick-of-a-yes root sign-in))
                (uuid? pick)
                (not= pick (sign-in/pick-of-a-yes root (UUID/randomUUID)))
                (not= pick (sign-in/pick-of-a-yes (UUID/randomUUID) sign-in))
                (= #uuid "027edcbf-d530-8cb6-ba1c-aec2ec5b262a"
                   (sign-in/pick-of-a-yes #uuid "00000000-0000-4000-8000-000000000001"
                                          #uuid "00000000-0000-4000-8000-000000000002"))))))

(defn- who-ends-an-agent-checks []
  (let [[person a1 a2 a3] (repeatedly 4 #(UUID/randomUUID))
        ;; No write of Auth points an agent at another actor than its maker,
        ;; so the list in which the two differ is made by hand, in the form
        ;; that `under` gives.
        actors [{:actor a1 :made-by person :ends-with person}
                {:actor a2 :made-by a1 :ends-with person}
                {:actor a3 :made-by person :ends-with a1}]
        beneath? #'seam/beneath?]
    (check "Who may end an agent is read from whose ending ends it, at any depth, and not from who made it: an agent that agent 1 made and that ends with the person is not agent 1's to end, an agent that the person made and that ends with agent 1 is, and both are the person's."
           (= [false true true true]
              [(beneath? actors a2 a1) (beneath? actors a3 a1) (beneath? actors a2 person) (beneath? actors a3 person)]))))

;; ------------------------------------------ the outcome of a sign-in, and the way in

(defn- a-caller
  "A caller of the seam's own making: `who`, at a browser when `actor` is
  its root."
  [who actor root]
  (#'seam/->Caller who actor root (UUID/randomUUID) nil :browser (atom "h") Long/MAX_VALUE nil nil nil))

(defn- sign-in-outcome-checks []
  (let [act (acts/rows {:who asha :lane lane-1 :pick (UUID/randomUUID) :stands-on [(UUID/randomUUID)]
                        :facts [{:e :note :k :text :v 1}]})
        other-way (UUID/randomUUID)
        send-under (fn [door-read] (on-a-seam {:door-read door-read} false
                                              (fn [a-seam caller] (#'seam/send-now a-seam caller {:act act :wait-ms 0}))))
        two-ways (send-under (fn [_] {:base-point 7 :ways [{:id other-way :word :email} {:id a-way :word :google}]}))
        none-of-its (send-under (fn [_] {:base-point 7 :ways [{:id other-way :word :email}]}))
        no-ways (send-under (fn [_] {:base-point 7}))
        threw (send-under (fn [_] (throw (RuntimeException. "the proof's door-read"))))]
    (check "Each send carries the outcome of its sign-in, made by the seam from the door's read on the act's own lane: the act's who, the id of the base's live way whose word is the runtime's, among others, and the base point of that read. No who alone makes it."
           (= [[:receipt :accepted] [lane-1] [{:who asha :verifier a-way :at 7}]]
              [(first (told [(:sent two-ways)])) (:asked two-ways) (:stamps two-ways)])
           (select-keys two-ways [:sent :asked :stamps]))
    (check "A base whose door's read holds no live way of the runtime's word, or no ways at all, as on a store before its mend: the send is `:find-a-way-in` with `:no-way`, and nothing is appended."
           (every? (fn [run] (= [{:could-not :find-a-way-in :why :no-way} []] [(:sent run) (filterv #(= :append (first %)) (:calls run))]))
                   [none-of-its no-ways])
           (mapv :sent [none-of-its no-ways]))
    (check "A door's read that throws is not swallowed: the send is `:reach-the-store`, naming what threw, and nothing is appended."
           (= [{:could-not :reach-the-store :threw "java.lang.RuntimeException"} []]
              [(:sent threw) (filterv #(= :append (first %)) (:calls threw))])
           (:sent threw))
    (let [her (first-acts/person-party (UUID/fromString "00000000-0000-4000-8000-0000000000a1"))
          five (on-a-seam {} false (fn [a-seam _] (seam/send-at-deploy a-seam (first-acts/acts (UUID/fromString "00000000-0000-4000-8000-0000000000a1") (first-acts/new-keys) :google) 0)))]
      (check "setup's five first acts go out one after another, each after its answer, each stamped with `:deploy` as its verifier, her as its who, and the base point of the door's read on the base's task."
             (and (= her asha)
                  (= 5 (count (:sent five)) (appends five))
                  (every? #(= :accepted (get-in % [:answer :answer])) (:sent five))
                  (= (repeat 5 ids/base-lane) (:asked five))
                  (= (repeat 5 {:who asha :verifier :deploy :at 0}) (:stamps five)))
             (select-keys five [:asked :stamps])))
    ;; RC2a Finding 3: per-lane door-read in send-all-now, non-UUID :lane guard,
    ;; and single atomic door-read per send (1 call, not 2).
    (let [lane-2 (UUID/fromString "00000000-0000-4000-8000-000000000002")
          w1 (UUID/randomUUID)
          w2 (UUID/randomUUID)
          per-lane-dr (fn [lane]
                        (if (= lane lane-1)
                          {:base-point 5 :ways [{:id w2 :word :google}]}
                          {:base-point 3 :ways [{:id w1 :word :google}]}))
          mk (fn [l] (acts/rows {:who asha :lane l :pick (UUID/randomUUID) :stands-on [(UUID/randomUUID)]
                                 :facts [{:e :note :k :text :v 1}]}))
          fwd (series-run {:door-read per-lane-dr} [(mk lane-1) (mk lane-2)] false)
          rev (series-run {:door-read per-lane-dr} [(mk lane-2) (mk lane-1)] false)]
      (check "A multi-lane `:send-all` computes `outcome-of` and `:base-point` per distinct lane from one atomic `door-read` per lane, in either order: each act carries its own lane's `:verifier`, `:at` and `:base-point`."
             (and (= [[:receipt :accepted] [:receipt :accepted]] (told (:results fwd)) (told (:results rev)))
                  (= [lane-1 lane-2] (:asked fwd))
                  (= [lane-2 lane-1] (:asked rev))
                  (= [5 3] (:base-points fwd))
                  (= [3 5] (:base-points rev))
                  (= [{:who asha :verifier w2 :at 5} {:who asha :verifier w1 :at 3}] (:stamps fwd))
                  (= [{:who asha :verifier w1 :at 3} {:who asha :verifier w2 :at 5}] (:stamps rev)))
             {:fwd (select-keys fwd [:results :asked :stamps :base-points])
              :rev (select-keys rev [:results :asked :stamps :base-points])}))
    (let [bad-dr (fn [lane]
                   (when-not (uuid? lane) (throw (IllegalArgumentException. "non-uuid lane")))
                   {:base-point 0 :ways [{:id a-way :word :google}]})
          nil-one (on-a-seam {:door-read bad-dr} false
                             (fn [a-seam caller] (#'seam/send-now a-seam caller {:act {:who asha :lane nil :pick (UUID/randomUUID)} :wait-ms 0})))
          kw-one (on-a-seam {:door-read bad-dr} false
                            (fn [a-seam caller] (#'seam/send-now a-seam caller {:act {:who asha :lane :not-a-uuid :pick (UUID/randomUUID)} :wait-ms 0})))
          in-series (series-run {:door-read bad-dr}
                                [(acts/rows {:who asha :lane lane-1 :pick (UUID/randomUUID) :stands-on [(UUID/randomUUID)]
                                             :facts [{:e :note :k :text :v 1}]})
                                 {:who asha :lane :not-a-uuid :pick (UUID/randomUUID)}
                                 (acts/rows {:who asha :lane ids/base-lane :pick (UUID/randomUUID) :stands-on [(UUID/randomUUID)]
                                             :facts [{:e :note :k :text :v 2}]})]
                                false)]
      (check "Non-UUID `:lane` acts skip `door-read` and fail cleanly at the door (`:make-an-act-id` at `:lane`) without querying task 0, both in `:send` and in `:send-all`."
             (and (= [] (:asked nil-one) (:asked kw-one))
                  (= {:could-not :make-an-act-id :at :lane :appended :nothing} (:sent nil-one) (:sent kw-one))
                  (= [lane-1] (:asked in-series))
                  (= [[:receipt :accepted] [:make-an-act-id :nothing]] (told (:results in-series))))
             {:nil-one (select-keys nil-one [:sent :asked])
              :kw-one (select-keys kw-one [:sent :asked])
              :in-series (select-keys in-series [:results :asked])}))
    (let [n (atom 0)
          w1 (UUID/randomUUID)
          w2 (UUID/randomUUID)
          racing-dr (fn [_lane]
                      (if (= 1 (swap! n inc))
                        {:base-point 4 :ways [{:id w1 :word :google}]}
                        {:base-point 5 :ways [{:id w2 :word :google}]}))
          raced (on-a-seam {:door-read racing-dr} false
                           (fn [a-seam caller] (#'seam/send-now a-seam caller {:act act :wait-ms 0})))]
      (check "One send executes one atomic `door-read` (not two): `:signed-in` and the door's `:base-point` stamp always come from the same `door-read` turn."
             (and (= 1 @n)
                  (= [lane-1] (:asked raced))
                  (= [4] (:base-points raced))
                  (= [{:who asha :verifier w1 :at 4}] (:stamps raced)))
             {:calls @n :asked (:asked raced) :base-points (:base-points raced) :stamps (:stamps raced)}))))

(defn- way-in-checks
  "Against stand-ins for the read path's one read and for Auth's writes."
  []
  (let [owned {:made true :closed false :owners {:seats [{:ownership (UUID/randomUUID) :person asha :weight 1}]}}
        shut-by (fn [lane ways]
                  (let [the-seam (seam/open {:door nil :read-path :a-stand-in :auth :a-stand-in :standing nil
                                             :email-key drive/email-key :way-word :google
                                             :door-read (fn [_] {:base-point 1 :ways ways})})]
                    (try (with-redefs [read-path/read-once (fn [_ q] (if (= [:lane] (:asks q)) lane {:could-not :read-the-query}))]
                           (sign-in/way-in the-seam))
                         (finally (seam/close! the-seam)))))
        writes (atom [])]
    (check "Nobody is let in while the base has no owner, or no live sign-in way of the runtime's word: `:find-a-way-in`, with `:no-owner` or `:no-way`; a read that fails gives its own word. With her seat and a way of its word, the way is open."
           (= [{:could-not :find-a-way-in :why :no-owner}
               {:could-not :find-a-way-in :why :no-way}
               {:could-not :find-a-way-in :why :no-way}
               {:could-not :reach-the-store}
               nil]
              [(shut-by {:made false} [{:id a-way :word :google}])
               (shut-by owned [])
               (shut-by owned [{:id a-way :word :email}])
               (shut-by {:could-not :reach-the-store} [{:id a-way :word :google}])
               (shut-by owned [{:id a-way :word :email} {:id a-way :word :google}])]))
    (let [the-seam (seam/open {:door nil :read-path :a-stand-in :auth :a-stand-in :standing nil
                               :email-key drive/email-key :door-read (fn [_] {:base-point 1 :ways []})})
          got (with-redefs [read-path/read-once (fn [_ _] {:made false})
                            auth/enter (fn [& _] (swap! writes conj :enter) {:could-not :a-stand-in})
                            auth/ask (fn [& _] (swap! writes conj :ask) {:could-not :a-stand-in})]
                [(sign-in/enter! the-seam {:account [:google "1"] :email "a@b.c" :code-hash nil})
                 (sign-in/ask! the-seam {:hash "h" :asking-hash "a" :asks "a program"})])]
      (seam/close! the-seam)
      (check "On a base that has no owner, a sign-in at a browser and a program's ask write nothing to Auth: each is `:find-a-way-in`."
             (= [[{:could-not :find-a-way-in :why :no-owner} {:could-not :find-a-way-in :why :no-owner}] []] [got @writes])
             [got @writes]))))

(defn- pick-turns-checks
  "Her making act's answer, and whether Auth is told to turn her pick:
  against stand-ins for Auth and for the seam's send of her making act."
  []
  (let [person (UUID/randomUUID)
        pick (UUID/randomUUID)
        run (fn [answer]
              (let [told-auth (atom [])
                    the-seam (seam/open {:door nil :read-path nil :auth :a-stand-in :standing nil :email-key drive/email-key})]
                (try
                  (with-redefs [sign-in/way-in (fn [_] nil)
                                auth/enter (fn [_ _] {:person person :own-lane-pick pick :own-lane-made? false})
                                seam/send-her-making (fn [_ _ _] answer)
                                auth/own-lane-refused (fn [_ input] (swap! told-auth conj [:refused input]) {:turned person})
                                auth/own-lane-made (fn [_ input] (swap! told-auth conj [:made input]) {:made person})]
                    [(sign-in/enter! the-seam {:account [:google "1"] :email nil :code-hash nil}) @told-auth])
                  (finally (seam/close! the-seam)))))
        [refused-got [[kind input]]] (run {:answer {:answer :refused :reason :code}})
        others (mapv run [{:answer {:answer :waits}} {:answer {:could-not :read-the-answer}} {:could-not :append-cleanly}])
        [accepted-got accepted-told] (run {:lane (UUID/randomUUID) :answer {:answer :accepted}})]
    (check "Her making act refused for good by the gate: Auth is told, with the pick that was sent and a new one, so her next sign-in sends a new act; the sign-in says that her lane could not be made, and that the pick turned (Sid, 17 December)."
           (and (= :refused kind) (= person (:person input)) (= pick (:refused input))
                (uuid? (:pick input)) (not= pick (:pick input))
                (true? (:pick-turned refused-got)) (= :make-her-own-lane (:at refused-got)))
           [refused-got kind input])
    (check "An answer that waits, an answer that could not be read and a send that could not be appended turn nothing: Auth is told nothing, and her next sign-in sends the same act again."
           (every? (fn [[got told]] (and (empty? told) (= :make-her-own-lane (:at got)))) others)
           others)
    (check "An accepted making act marks her lane as made, and turns nothing."
           (= [[:made]] (mapv (comp vector first) accepted-told))
           [accepted-got accepted-told])))

(defn- agent-id-checks
  "Law 60, against stand-ins for Auth's answer and for the seam's send."
  []
  (let [root (UUID/fromString "00000000-0000-4000-8000-0000000000a1")
        uuid (UUID/randomUUID)
        her (keyword (str "person." root))
        sent (atom [])
        yes (fn [label]
              (let [the-seam (seam/open {:door nil :read-path nil :auth :a-stand-in :standing nil :email-key drive/email-key})]
                (try
                  (with-redefs [auth/answer-ask (fn [_ input] {:yes {:root root :actor (:actor input) :sign-in (:sign-in input)}})
                                seam/call (fn [_ _ word] (swap! sent conj word) (m/sp {:answer {:answer :accepted}}))]
                    (sign-in/answer! the-seam (a-caller her root root) "a-code" {:yes? true :label label}))
                  (finally (seam/close! the-seam)))))
        got (yes "the importer")
        again (yes "the importer")
        whose (:act (first @sent))
        [{record :softland.store/whose-agent}] (:facts whose)]
    (check "An agent's id is made as law 60 says, as a lane's is: the store's hash of its person and a pick, and of nothing else."
           (and (= (seam/agent-of root uuid) (ids/agent-id her uuid))
                (ids/made-from? :agent (seam/agent-of root uuid) her uuid)
                (not= (seam/agent-of root uuid) (seam/agent-of (UUID/randomUUID) uuid))))
    (check "Her yes that makes a new agent names the agent made from her and a pick, the pick made from her root, the code and its name, so the page posted twice names one agent; and she sends her record that it is hers, in her record in the base, naming its party and the pick, which the gate holds to the agent's id; the same yes sends the same act."
           (and (= (:actor-named got) (:actor-named again))
                (ids/made-from? :agent (:actor-named got) her (:pick record))
                (= (keyword (str "agent." (:actor-named got))) (:agent record))
                (= [:send [:person her] ids/base-lane her] [(:word (first @sent)) (:place whose) (:lane whose) (:who whose)])
                (= (first @sent) (second @sent)))
           [got @sent])))

(defn- first-acts-checks
  "Her first acts, her making act and a write, each judged by the store's
  own gate in memory (`softland.store.gate.seam/step`), each stamped by the
  store's own door (`softland.store.door.additions/prepared`): no cluster
  and no stand-in for the store."
  []
  (let [person (UUID/randomUUID)
        her (first-acts/person-party person)
        keys (first-acts/new-keys)
        five (first-acts/acts person keys :google)
        way (first-acts/way-id person keys :google)
        stamped (fn [record act signed-in t]
                  (:thing (additions/prepared act {:signed-in signed-in :door-time t
                                                   :base-point (fn [_] (mem/copy-whole-to record))})))
        judged (fn [record gate sends]
                 (reduce (fn [[rec out] [act signed-in]]
                           (let [r (gate-seam/step rec gate (stamped rec act signed-in (count out)))]
                             [(:record r) (conj out (:answer r))]))
                         [record []] sends))
        base-gate (rules/gate rules/editions-name true)
        lanes-gate (rules/gate rules/editions-name false)
        at-deploy (fn [acts] (mapv (fn [a] [a {:who her :verifier :deploy :at 0}]) acts))
        [base out] (judged mem/empty-record base-gate (at-deploy five))
        [_ again] (judged base base-gate (at-deploy five))
        [_ late] (judged base base-gate (at-deploy [(first-acts/signed (assoc (first five) :pick (UUID/randomUUID))
                                                                       (first-acts/item (first five) 0)
                                                                       (:private (:active keys)))]))
        lane-pick (UUID/randomUUID)
        making (sign-in/her-making person lane-pick)
        through-way {:who her :verifier way :at (mem/copy-whole-to base)}
        write (acts/rows {:who her :lane (:lane making) :pick (UUID/randomUUID)
                          :stands-on [(acts/ownership-of {:who her :lane (:lane making) :pick lane-pick})]
                          :facts [{:e her :k :person/name :v "Asha"}]})
        [_ hers] (judged (assoc mem/empty-record :copy (:copy base)) lanes-gate [[making through-way] [write through-way]])
        [_ wrong-way] (judged (assoc mem/empty-record :copy (:copy base)) lanes-gate [[making (assoc through-way :verifier (UUID/randomUUID))]])
        run (keyword (str "run." (UUID/randomUUID)))
        part (acts/default-part (:lane making))
        own (acts/ownership-of {:who her :lane (:lane making) :pick lane-pick})
        lend (acts/permission {:who her :lane (:lane making) :pick (UUID/randomUUID) :part part :holder run
                               :from own :rights #{:see :write} :lent? true})
        permission (ids/item-id (ids/act-id her (:lane making) (:pick lend)) 0)
        end (fn [stands-on] (acts/ending {:who her :lane (:lane making) :part part :pick (UUID/randomUUID)
                                          :stands-on stands-on :ends [permission]}))
        ending (end [own])
        [_ lent] (judged (assoc mem/empty-record :copy (:copy base)) lanes-gate
                         [[making through-way] [lend through-way] [ending through-way] [ending through-way]])
        [_ bare] (judged (assoc mem/empty-record :copy (:copy base)) lanes-gate
                         [[making through-way] [lend through-way] [(end []) through-way]])]
    (check "The same person and keys make the same five first acts, of one digest each, so a run of setup that was cut off sends them again; another person makes others."
           (and (= five (first-acts/acts person keys :google))
                (= (map digest/hex-of five) (map digest/hex-of (first-acts/acts person keys :google)))
                (not= (map :pick five) (map :pick (first-acts/acts (UUID/randomUUID) keys :google))))
           (map :pick five))
    (check "Her first key goes unsigned; her spare key, her seat, her voice and the act that adds the way are signed with it."
           (and (nil? (:signature (first five)))
                (every? #(= (first-acts/item (first five) 0) (get-in % [:signature :key])) (rest five)))
           (map :signature five))
    (check "The store's own gate, in memory, takes setup's five acts at deploy, each stamped by the store's own door with `:deploy`: her first key, her spare, her seat, her voice and the first sign-in way."
           (= (repeat 5 [:judged :taken]) out)
           out)
    (check "Sent again after a crash, each of the five gets its first answer again."
           (every? (fn [a] (= :taken (last a))) again)
           again)
    (check "Once the base holds a way, a further act stamped `:deploy` is refused: the deploy is over."
           (not= [[:judged :taken]] late)
           late)
    (check "Her making act and a write in her new lane, each through the way that setup added, whose id is the one the door's read gives for its word, are taken by the store's own gate; a making act through a way the base does not hold is refused."
           (and (= [[:judged :taken] [:judged :taken]] hers)
                (not= [[:judged :taken]] wrong-way))
           [hers wrong-way])
    (check "What she lends to a run in her lane is a permission at item 0 of the lending act, and the act that `run end` sends to end it, placed on the part and standing on what she lent it from, is taken by the store's own gate; sent again, it gets its first answer again. Standing on nothing, she may not name it (law 59), and it is refused."
           (and (= [:judged :taken] (nth lent 1))
                (= [:judged :taken] (nth lent 2))
                (= :taken (last (nth lent 3)))
                (= [:judged [:refused :live]] (nth bare 2)))
           [lent bare])
    ;; RC2a Finding 4: --sign-in-way validation, durable 0600 write-keys!, and
    ;; fail-closed read-keys permission check.
    (let [ok-ways [nil "google" ":google" "auth/google" ":auth/google"]
          bad-ways ["::google" "" ":" "bad way" "a/b/c" "/b" "a/" "\uD83D\uDE00" (apply str (repeat 1100 "a"))]
          dir (.toFile (Files/createTempDirectory "softland-keys-proof" (make-array FileAttribute 0)))
          bad-file (io/file dir "bad-way.edn")
          good-file (io/file dir "good.edn")
          sym-file (io/file dir "sym.edn")
          open-file (io/file dir "open-0644.edn")
          order (atom [])
          w-bad (first-acts/write-keys! (.getPath bad-file) person keys (keyword ":google"))
          w-good (let [orig-w @#'first-acts/write-new-durable!
                       orig-p @#'first-acts/publish-without-overwrite!
                       orig-h @#'first-acts/hold-names!]
                   (with-redefs-fn {#'first-acts/write-new-durable! (fn [& a] (swap! order conj :write-force) (apply orig-w a))
                                    #'first-acts/publish-without-overwrite! (fn [& a] (swap! order conj :publish) (apply orig-p a))
                                    #'first-acts/hold-names! (fn [& a] (swap! order conj :fsync-dir) (apply orig-h a))}
                     #(first-acts/write-keys! (.getPath good-file) person keys :google)))
          w-again (first-acts/write-keys! (.getPath good-file) (UUID/randomUUID) (first-acts/new-keys) :google)
          _ (Files/createSymbolicLink (.toPath sym-file) (.toPath (io/file dir "nowhere.edn")) (make-array FileAttribute 0))
          w-sym (first-acts/write-keys! (.getPath sym-file) person keys :google)
          r-good (first-acts/read-keys (.getPath good-file))
          mode-good (PosixFilePermissions/toString (Files/getPosixFilePermissions (.toPath good-file) (make-array LinkOption 0)))
          _ (spit open-file (slurp good-file))
          _ (Files/setPosixFilePermissions (.toPath open-file) (PosixFilePermissions/fromString "rw-r--r--"))
          r-open (first-acts/read-keys (.getPath open-file))
          setup-bad (let [sent-any? (atom false)
                          the-seam (seam/open {:door nil :read-path nil :auth :a-stand-in :standing nil :email-key drive/email-key
                                               :door-read (fn [_] (reset! sent-any? true) {:base-point 0 :ways []})})]
                      (try [(sign-in/setup! the-seam {:email "a@b.c" :person person :keys keys :way (keyword ":google")}) @sent-any?]
                           (finally (seam/close! the-seam))))]
      (doseq [f [bad-file good-file sym-file open-file dir]] (.deleteOnExit ^java.io.File f))
      (check "`main/way-word-of` strips at most one leading `:` and accepts only valid `act/id-keyword?` values within the keyword ceiling; `write-keys!` and `sign-in/setup!` refuse invalid `:way` values before touching `--key-out` or sending any act."
             (and (= [:google :google :google :auth/google :auth/google] (mapv (comp :way main/way-word-of) ok-ways))
                  (every? #(and (nil? (:way %)) (string? (:end %))) (map main/way-word-of bad-ways))
                  (= [:no :bad-way] w-bad)
                  (not (.exists bad-file))
                  (= :make-the-base (:at (first setup-bad)))
                  (= [] (:acts (first setup-bad)))
                  (false? (second setup-bad)))
             {:ok (mapv main/way-word-of ok-ways) :bad (mapv main/way-word-of bad-ways) :w-bad w-bad :setup-bad setup-bad})
      (check "`first-acts/write-keys!` writes durably (single 0600 handle + force, atomic non-overwriting publish, directory force), never overwrites an existing file or dangling symlink (`:file-is-there`), leaves no temp file behind, and `read-keys` refuses group/other-readable files (`:unsafe-file-permissions`)."
             (and (= [:ok] w-good)
                  (= [:write-force :publish :fsync-dir] @order)
                  (= "rw-------" mode-good)
                  (= [:no :file-is-there] w-again w-sym)
                  (= :ok (first r-good))
                  (= person (:person (second r-good)))
                  (= :google (:way (second r-good)))
                  (= [:no :unsafe-file-permissions] r-open)
                  (not-any? #(str/starts-with? (.getName ^java.io.File %) ".softland-keys-") (.listFiles dir)))
             {:w-good w-good :order @order :mode mode-good :w-again w-again :w-sym w-sym :r-open r-open}))))

(defn- start-checks
  "RC2a Finding 6 (first half): `main/start` must fail fast when opening
  `door-read` throws instead of swallowing `Throwable`."
  []
  (let [opened (atom [])
        res (with-redefs [rama/foreign-query (fn [_ _ q]
                                               (if (= "door-read" q)
                                                 (throw (RuntimeException. "door-read missing"))
                                                 :q))
                          door/open (fn [& _] (swap! opened conj :door) :d)
                          read-path/open (fn [& _] (swap! opened conj :rp) :r)
                          auth/open (fn [& _] (swap! opened conj :auth) :a)]
              (main/start {:cluster :fake :origin "http://localhost:0" :email-key drive/email-key}))]
    (check "`main/start` fails fast with `:find-the-module` when opening `door-read` throws, leaving nothing opened."
           (and (= :find-the-module (:could-not res))
                (= "door-read" (:query res))
                (= "java.lang.RuntimeException" (:threw res))
                (empty? @opened))
           {:res res :opened @opened})))

(defn- raw-ws-handshake
  [port extra-headers]
  (let [sock (doto (Socket.) (.connect (InetSocketAddress. "127.0.0.1" (int port)) 5000) (.setSoTimeout 5000))
        out (.getOutputStream sock)
        in (BufferedInputStream. (.getInputStream sock))
        key (.encodeToString (Base64/getEncoder) (.getBytes "pure-proof-wskey" StandardCharsets/US_ASCII))
        req (str "GET /line HTTP/1.1\r\nHost: localhost\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
                 "Sec-WebSocket-Key: " key "\r\nSec-WebSocket-Version: 13\r\n"
                 (apply str (map (fn [[k v]] (str k ": " v "\r\n")) extra-headers))
                 "\r\n")]
    (.write out (.getBytes req StandardCharsets/ISO_8859_1))
    (.flush out)
    (let [buf (ByteArrayOutputStream.)
          head (loop [state 0]
                 (let [b (.read in)]
                   (if (neg? b)
                     (String. (.toByteArray buf) StandardCharsets/ISO_8859_1)
                     (do (.write buf b)
                         (let [state (cond (and (= b 13) (or (= state 0) (= state 2))) (inc state)
                                           (and (= b 10) (or (= state 1) (= state 3))) (inc state)
                                           :else 0)]
                           (if (= state 4)
                             (String. (.toByteArray buf) StandardCharsets/ISO_8859_1)
                             (recur state)))))))]
      {:sock sock :in in :out out :head head})))

(defn- outer-boundary-checks
  "ROB Findings 1, 2, 4, 5, 6, 7: unauthenticated /line rejection by default,
  global window cap on POST /sign-in/program asks, --trusted-proxy warning,
  ConnectionLimit & shorter HTTP idle timeout, disabled permessage-deflate,
  and pending WebSocket pong bound."
  []
  ;; 1. Default http/accept rejects unauthenticated /line upgrades with 401.
  (let [the-seam (seam/open {:door nil :read-path nil :auth nil :standing nil :email-key drive/email-key})
        default-opts (http/options-of {:the-seam the-seam :origin "https://softland.test"})
        visitor-opts (http/options-of {:the-seam the-seam :origin "https://softland.test" :allow-visitors? true})
        req {:remote-addr "127.0.0.1" :headers {}}
        rej (http/accept default-opts req)
        [_ rej-body] (frame/read-one (:body rej))
        ok (http/accept visitor-opts req)]
    (seam/close! the-seam)
    (check "By default (`:allow-visitors?` false), `http/accept` rejects unauthenticated `/line` upgrades with HTTP 401 `{:could-not :find-her-sign-in :why :no-credential}`; with `:allow-visitors? true`, it upgrades as `seam/visitor`."
           (and (= 401 (:status rej))
                (= {:could-not :find-her-sign-in :why :no-credential} rej-body)
                (nil? (:caller rej))
                (seam/caller? (:caller ok))
                (= {:visitor true} (seam/about (:caller ok)))
                (= words/max-visitor-frame-bytes (:max-frame-bytes ok)))
           {:rej rej :rej-body rej-body :ok ok}))

  ;; 2. Global window cap on POST /sign-in/program asks across distinct addresses,
  ;;    checked before way-in / Auth, leaving browser sign-in unaffected.
  (let [the-seam (seam/open {:door nil :read-path :rp :auth :au :standing nil :email-key drive/email-key
                             :door-read (fn [_] {:base-point 1 :ways [{:id a-way :word :google}]})
                             :numbers {:max-program-asks 3 :program-ask-window-ms 600000}})
        si (stand-in/make)
        opts (http/options-of {:the-seam the-seam :origin "https://softland.test"
                               :stand-in si :trusted-proxies #{"127.0.0.1"}})
        h (http/handler opts)
        way-in-calls (atom 0)
        auth-ask-calls (atom 0)
        browser-enter-calls (atom 0)
        ask-body (fn [] (ByteArrayInputStream.
                         (.getBytes (frame/write {:hash (credential/hash-of (credential/make-secret))
                                                  :asking-hash (credential/hash-of (credential/make-secret))
                                                  :asks "bot"})
                                    StandardCharsets/UTF_8)))]
    (try
      (with-redefs [read-path/read-once (fn [_ _] (swap! way-in-calls inc) {:made true :owners {:seats [{:seat 1}]}})
                    auth/ask (fn [_ {:keys [code]}] (swap! auth-ask-calls inc) {:asked code})
                    auth/enter (fn [_ _] (swap! browser-enter-calls inc) {:refused :not-invited})]
        (let [resps (mapv (fn [i]
                            (h {:request-method :post :uri "/sign-in/program" :remote-addr "127.0.0.1"
                                :headers {"x-forwarded-for" (format "2001:db8:1:%x::1" i)}
                                :body (ask-body)}))
                          (range 5))
              way-in-before-browser @way-in-calls
              statuses (mapv :status resps)
              [_ fourth] (frame/read-one (:body (nth resps 3)))
              browser (h {:request-method :post :uri "/sign-in/stand-in" :remote-addr "127.0.0.1"
                          :headers {"origin" "https://softland.test" "x-forwarded-for" "203.0.113.55"}
                          :body (ByteArrayInputStream. (.getBytes "sub=1&email=a%40b.c&name=A" StandardCharsets/UTF_8))})]
          (check "Global cross-address window cap on unauthenticated `POST /sign-in/program` asks stops requests across distinct IPv6 /64s at `:max-program-asks` with HTTP 429 `:take-more` (`:program-asks-paced`) before calling `way-in` or Auth, while browser sign-in stays unaffected."
                 (and (= 30 (:max-program-asks seam/default-numbers))
                      (= 600000 (:program-ask-window-ms seam/default-numbers))
                      (= [200 200 200 429 429] statuses)
                      (= {:could-not :take-more :why :program-asks-paced :most 3} fourth)
                      (= 3 way-in-before-browser @auth-ask-calls)
                      (= 4 @way-in-calls)
                      (= 403 (:status browser))
                      (= 1 @browser-enter-calls))
                 {:statuses statuses :fourth fourth :way-in-before way-in-before-browser
                  :way-in-after @way-in-calls :auth-ask @auth-ask-calls
                  :browser (:status browser) :browser-enter @browser-enter-calls})))
      (finally (seam/close! the-seam))))

  ;; 3. --trusted-proxy startup warning on https:// origin.
  (check "`main/proxy-warning` warns loudly when `--origin` starts with `https://` and `--trusted-proxy` is empty, and returns nil when a trusted proxy is given or the origin is HTTP."
         (and (string? (main/proxy-warning "https://softland.example" nil))
              (string? (main/proxy-warning "https://softland.example" #{}))
              (str/includes? (main/proxy-warning "https://softland.example" nil) "--trusted-proxy")
              (nil? (main/proxy-warning "https://softland.example" #{"127.0.0.1"}))
              (nil? (main/proxy-warning "http://localhost:8500" nil))))

  ;; 4. Jetty ConnectionLimit, HTTP idle timeout, no permessage-deflate, and pong cap.
  (let [the-seam (seam/open {:door nil :read-path nil :auth nil :standing nil :email-key drive/email-key})
        opts-default (http/options-of {:the-seam the-seam :origin "https://softland.test"})
        srv-default (jetty/serve {:the-seam the-seam :handler (http/handler opts-default)
                                  :line-path "/line" :accept #(http/accept opts-default %)
                                  :host "127.0.0.1" :port 0})
        opts-vis (http/options-of {:the-seam the-seam :origin "https://softland.test" :allow-visitors? true})
        srv-tight (jetty/serve {:the-seam the-seam :handler (http/handler opts-vis)
                                :line-path "/line" :accept #(http/accept opts-vis %)
                                :host "127.0.0.1" :port 0
                                :max-connections 8 :http-idle-ms 600 :max-pongs-waiting 4})]
    (try
      (let [^Server s-def (:server srv-default)
            ^ServerConnector c-def (first (.getConnectors s-def))
            ^ConnectionLimit lim-def (.getBean s-def ConnectionLimit)
            ^Server s-t (:server srv-tight)
            ^ServerConnector c-t (first (.getConnectors s-t))
            ^ConnectionLimit lim-t (.getBean s-t ConnectionLimit)
            ;; permessage-deflate offered on srv-tight: must NOT be negotiated!
            ws-def (raw-ws-handshake (:port srv-tight) [["Sec-WebSocket-Extensions" "permessage-deflate; client_no_context_takeover"]])
            _ (try (.close ^Socket (:sock ws-def)) (catch Throwable _ nil))
            ;; Stalled HTTP body on srv-tight (http-idle-ms = 600): must finish quickly!
            t0 (System/currentTimeMillis)
            stalled-ms (with-open [sock (doto (Socket.) (.connect (InetSocketAddress. "127.0.0.1" (int (:port srv-tight))) 5000)
                                          (.setSoTimeout 5000))]
                         (let [out (.getOutputStream sock)]
                           (.write out (.getBytes "POST /sign-in/program HTTP/1.1\r\nHost: x\r\nContent-Length: 60000\r\n\r\n{" StandardCharsets/ISO_8859_1))
                           (.flush out)
                           (.read (.getInputStream sock))
                           (- (System/currentTimeMillis) t0)))
            ;; Unread ping flood on srv-tight (max-pongs-waiting = 4): server must disconnect!
            ;; Use 125-byte ping payloads so loopback TCP send buffer fills fast and pongs queue up.
            ws-ping (raw-ws-handshake (:port srv-tight) [])
            ping-closed? (try
                           (let [out (:out ws-ping)
                                 payload (byte-array 125 (byte 65))
                                 ping (let [b (byte-array (+ 6 125))]
                                        (aset b 0 (unchecked-byte 0x89))
                                        (aset b 1 (unchecked-byte (bit-or 0x80 125)))
                                        (System/arraycopy payload 0 b 6 125)
                                        b)
                                 chunk (let [b (byte-array (* 200 (alength ping)))]
                                         (dotimes [i 200] (System/arraycopy ping 0 b (* i (alength ping)) (alength ping)))
                                         b)]
                             (loop [i 0]
                               (if (< i 800)
                                 (do (.write out chunk) (.flush out) (recur (inc i)))
                                 false)))
                           (catch Throwable _ true)
                           (finally (try (.close ^Socket (:sock ws-ping)) (catch Throwable _ nil))))]
        (check "Jetty attaches `ConnectionLimit` (default 2000, configurable), lowers plain HTTP idle timeout to 30 s (configurable, while WebSocket idle stays 60 s), disables `permessage-deflate`, and disconnects WebSockets whose unread pings exceed `:max-pongs-waiting` (default 16, configurable)."
               (and (= 2000 (.getMaxConnections lim-def))
                    (= 30000 (.getIdleTimeout c-def))
                    (= 60000 jetty/idle-ms)
                    (= 16 jetty/default-max-pongs-waiting)
                    (= 8 (.getMaxConnections lim-t))
                    (= 600 (.getIdleTimeout c-t))
                    (str/includes? (:head ws-def) "101 Switching Protocols")
                    (not (str/includes? (str/lower-case (:head ws-def)) "permessage-deflate"))
                    (< stalled-ms 4000)
                    (true? ping-closed?))
               {:lim-def (.getMaxConnections lim-def) :idle-def (.getIdleTimeout c-def)
                :head (:head ws-def) :stalled-ms stalled-ms :ping-closed? ping-closed?}))
      (finally
        (jetty/stop! srv-tight)
        (jetty/stop! srv-default)
        (seam/close! the-seam)))))

(defn -main
  "Runs every check, prints the counts, and ends the process with a status."
  [& _]
  (google-checks)
  (source-checks)
  (who-says-checks)
  (series-checks)
  (her-making-checks)
  (kept-program-sign-in-checks)
  (email-checks)
  (yes-ids-checks)
  (who-ends-an-agent-checks)
  (sign-in-outcome-checks)
  (way-in-checks)
  (pick-turns-checks)
  (agent-id-checks)
  (first-acts-checks)
  (start-checks)
  (outer-boundary-checks)
  (finish))
