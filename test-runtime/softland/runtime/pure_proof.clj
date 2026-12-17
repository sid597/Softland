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
            [softland.runtime.google :as google]
            [softland.runtime.google-stand-in :as stand-in]
            [softland.runtime.main :as main]
            [softland.runtime.seam :as seam]
            [softland.runtime.sign-in :as sign-in]
            [softland.store.door :as door]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.wire.acts :as acts]
            [softland.wire.credential :as credential]
            [softland.wire.proof :refer [check finish]]
            [softland.wire.words :as words])
  (:import [java.nio.charset StandardCharsets]
           [java.security MessageDigest]
           [java.util HexFormat UUID]))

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
    (check "The runtime opens no table and no depot of Rama's itself: what it reads of the store, it reads through the read path, and what it keeps, it keeps through Auth's client."
           (empty? (holding runtime #"foreign-pstate|foreign-select|foreign-proxy|foreign-depot|foreign-append|foreign-query|foreign-invoke"))
           (holding runtime #"foreign-pstate|foreign-select|foreign-proxy|foreign-depot|foreign-append|foreign-query|foreign-invoke"))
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
  mark is set. `interrupt-first?` sets the mark before the call. Gives
  {:sent :calls :asked :mark}: what `f` gave; the calls in their order,
  each [:depot-read lane], [:append lane] or [:answer-read]; each who whose
  sign-in the seam asked the opener's function for; and whether the mark
  was set when the call returned."
  [plan interrupt-first? f]
  (let [calls (atom [])
        asked (atom [])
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
                   (when (Thread/interrupted) (throw (InterruptedException. "the proof's append")))
                   (when (= n (:throw-at plan)) (throw (RuntimeException. "the proof's append throws")))
                   (swap! digests assoc (:act-id thing) (digest/readable-hex-of thing))
                   (when (= n (:interrupt-after plan)) (.interrupt (Thread/currentThread)))
                   nil))
        a-door (#'door/->Door "the proof's module" :streaming-depot :microbatch-depot :answer-query :depot-query
                              {:read-every-ms 1} (fn [_lane] 0))
        a-seam (#'seam/->Seam a-door nil nil nil nil {} nil nil nil
                              (fn [who] (swap! asked conj who) {:who who :verifier :deploy :at 0}))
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
      {:sent sent :calls @calls :asked @asked :mark mark})))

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
                (= [[[:receipt :accepted] [:receipt :accepted]] 2 [her-run]]
                   [(told (:results as-her-run)) (appends as-her-run) (:asked as-her-run)]))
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
    (check "The seam sends a person's making act for her only when it is the one that `softland.wire.acts/making` builds of her and its pick, as sign-in builds it: that act is sent, under her sign-in, and gets its receipt and its answer."
           (every? (fn [run] (= [:accepted [[:depot-read (:lane hers)] [:append (:lane hers)] [:answer-read]] [asha]]
                                [(get-in run [:sent :answer :answer]) (:calls run) (:asked run)]))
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
  (finish))
