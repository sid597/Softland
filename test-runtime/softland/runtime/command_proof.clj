(ns softland.runtime.command-proof
  "The proof of the command line as a program: its commands, each run as a
  process of its own with the command line's own classpath, against one
  copy of the runtime on Rama's in-process cluster. One command, from the
  repository root:

    clojure -M:runtime -m softland.runtime.command-proof

  It is with the runtime's checks because it needs a runtime to speak to.
  The command line itself is started as `clojure -M:command -m
  softland.command.main`, so what runs is what a person runs: a JVM with no
  Rama on its path, which keeps its file in a folder that the proof makes
  and names with `SOFTLAND_HOME`.

  What a pass shows. The commands do what the command line's page says,
  for the cases written, between a real program and a real runtime. A
  person's yes is said by the proof's driver, at the page, with her cookie.

  State. A cluster that is thrown away at the end; the folder of the
  command line's file, under the JVM's temporary folder."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.command.client :as client]
            [softland.runtime.drive :as drive]
            [softland.runtime.first-acts :as first-acts]
            [softland.runtime.google-stand-in :as stand-in]
            [softland.runtime.jetty :as jetty]
            [softland.runtime.main :as main]
            [softland.runtime.permissions :as perm]
            [softland.runtime.sign-in :as sign-in]
            [softland.wire.frame :as frame]
            [softland.wire.proof :refer [check finish]])
  (:import [java.io Closeable File]
           [java.net ServerSocket]
           [java.nio.file Files]
           [java.nio.file.attribute PosixFilePermissions]
           [java.util UUID]
           [java.util.concurrent TimeUnit]))

(defn- command-sdeps
  "When the JVM property `softland.store.path` is set (to isolate from a
  concurrent edit of `src-store/`), gives the `-Sdeps` arguments that swap
  only the store's path in the `:command` alias while preserving its
  `:replace-deps` and `:jvm-opts`; otherwise empty."
  []
  (if-let [store-path (not-empty (System/getProperty "softland.store.path"))]
    ["-Sdeps" (pr-str {:aliases {:command {:replace-paths [store-path "src-wire" "src-command"]
                                           :replace-deps  {'org.clojure/clojure {:mvn/version "1.12.4"}}
                                           :jvm-opts      ["-XX:TieredStopAtLevel=1"]}}})]
    []))

(defn- started
  "Starts the command line as a process. Takes its home folder and its
  arguments. Gives the process."
  ^Process [^File home args]
  (let [builder (ProcessBuilder. ^java.util.List (into (into ["clojure"] (command-sdeps))
                                                       (into ["-M:command" "-m" "softland.command.main"] args)))]
    (.put (.environment builder) "SOFTLAND_HOME" (.getPath home))
    (.start builder)))

(defn- ended
  "Waits for a process of the command line. Gives {:exit its status, :out
  the last EDN form that it printed, :err what it wrote beside it}."
  [^Process process]
  (let [out (future (slurp (.getInputStream process)))
        err (future (slurp (.getErrorStream process)))]
    (.waitFor process 120 TimeUnit/SECONDS)
    (let [lines (remove str/blank? (str/split-lines @out))
          [outcome form] (frame/read-one (or (last lines) ""))]
      {:exit (.exitValue process) :out (when (= :ok outcome) form) :lines lines :err @err})))

(defn- soft
  "Runs one command to its end. Takes the home folder and the arguments."
  [home & args]
  (ended (started home args)))

(defn- wait-for
  "Calls a function of no argument until it gives a thing that is truthy
  or the span passes."
  [f ms]
  (let [ends (+ (System/currentTimeMillis) ms)]
    (loop []
      (or (f) (when (< (System/currentTimeMillis) ends) (Thread/sleep 100) (recur))))))

(defn- bytes-of
  "The bytes of a file, as a vector, so that two reads compare by value."
  [^File file]
  (vec (Files/readAllBytes (.toPath file))))

(defn- kept-session
  "The session that the command line's file keeps."
  [^File file]
  (:session (second (frame/read-one (slurp file)))))

(defn- sign-in!
  "Runs `sign-in` in a home folder and answers its ask at the page with a
  cookie. Takes the home, the runtime's address, her cookie, and the name
  of an agent or nil. Gives what the command ended with."
  [home url cookie agent]
  (let [process (started home (cond-> ["sign-in" "--url" url] agent (into ["--agent" agent])))
        err (.getErrorStream process)
        shown (StringBuilder.)
        code (wait-for (fn []
                         (while (pos? (.available err)) (.append shown (char (.read err))))
                         (second (re-find #"code: ([A-Z0-9]{4}-[A-Z0-9]{4})" (str shown))))
                       60000)]
    (when code (drive/yes url cookie code {:agent agent}))
    (assoc (ended process) :code code :shown (str shown))))

(defn -main
  "Runs the proof, prints the counts, and ends the process with a status."
  [& _]
  (let [cluster (main/in-process-cluster)
        port (with-open [socket (ServerSocket. 0)] (.getLocalPort socket))
        url (str "http://localhost:" port)
        copy (main/start {:cluster cluster :email-key drive/email-key :origin url :stand-in (stand-in/make)})
        served (main/serve! copy "127.0.0.1" port)
        first-person {:sub "1000001" :email "first@example.com" :name "First Person"}
        home (.toFile (Files/createTempDirectory "softland-command-proof" (make-array java.nio.file.attribute.FileAttribute 0)))
        agent-home (io/file home "agent")]
    (try
      (sign-in/setup! (:the-seam copy) {:email (:email first-person)
                                        :person (UUID/randomUUID)
                                        :keys (first-acts/new-keys)
                                        :way :google})
      (let [cookie (:cookie (drive/sign-in url first-person))
            signed (sign-in! home url cookie nil)
            who (:who (:out signed))
            lane (:own-lane (:out signed))
            own (perm/lent-at-yes (:out signed) lane)
            file (io/file home "sign-in.edn")]
        (check "The command line's own classpath holds no Rama: the program that a person runs can open no cluster."
               (let [cmd (into (into ["clojure"] (command-sdeps)) ["-Spath" "-A:command"])
                     path (:lines (ended (.start (ProcessBuilder. ^java.util.List cmd))))]
                 (and (seq path) (not (str/includes? (str/join path) "rama")))))
        (check "`sign-in` shows a link and a code and waits; after her yes at the page it prints who it is, an agent of hers and not she, with its session and her own lane, and ends with 0."
               (and (:code signed) (str/includes? (:shown signed) (str url "/yes?code="))
                    (= 0 (:exit signed)) (str/starts-with? (str who) ":agent.") (not= (perm/person (:root (:out signed))) who)
                    (uuid? lane) (uuid? (:session (:out signed))))
               (dissoc signed :shown))
        (check "It keeps one file, which its owner alone can read, and the file holds the runtime's address, the credential and the session, and nothing of who she is."
               (and (= "rw-------" (PosixFilePermissions/toString (Files/getPosixFilePermissions (.toPath file) (make-array java.nio.file.LinkOption 0))))
                    (= #{:url :credential :session} (set (keys (second (frame/read-one (slurp file)))))))
               (keys (second (frame/read-one (slurp file)))))
        (let [wrote (soft home "write" ":chair-7" ":colour" ":green")
              read (soft home "read" ":chair-7" ":colour")
              big "123456789012345678901234567890"
              wrote-big (soft home "write" ":ledger" ":total" big)
              read-big (soft home "read" ":ledger" ":total")
              word (soft home "write" ":chair-7" ":label" "oak")]
          (check "`write` sends one fact into her own lane, under what her yes lent it, and ends with 0 when a gate accepted it; `read` gives it back."
                 (and (= 0 (:exit wrote)) (= :accepted (get-in wrote [:out :answer :answer]))
                      (= :green (get-in read [:out :place :value])))
                 [wrote read])
          (check "An integer of thirty digits is written and read back digit for digit: the command line holds a number as itself."
                 (and (= 0 (:exit wrote-big)) (= (bigint big) (get-in read-big [:out :place :value])))
                 [(:out wrote-big) (:out read-big)])
          (check "A bare word on the command line is a text."
                 (= "oak" (get-in (soft home "read" ":chair-7" ":label") [:out :place :value])) word))
        (let [refused (soft home "write" ":chair-7" ":colour" ":red" "--stands-on" (str (UUID/randomUUID)))]
          (check "An act that a gate refuses ends the command with 3, and the answer says refused: a script can tell it from a command that could not be done."
                 (and (= 3 (:exit refused)) (= :refused (get-in refused [:out :answer :answer])))
                 refused))
        (let [one (:out (soft home "who"))
              two (:out (soft home "who"))
              fresh (:out (soft home "new-session"))]
          (check "The commands of one sign-in share one session, and `new-session` leaves it and starts another."
                 (and (= (:session (:out signed)) (:session one) (:session two))
                      (uuid? (:session fresh)) (not= (:session one) (:session fresh)))
                 [one two fresh]))
        (let [watching (started home ["watch" ":lamp-2" ":lit"])
              out (.getInputStream watching)
              seen (StringBuilder.)
              has (fn [text] (wait-for (fn []
                                         (while (pos? (.available out)) (.append seen (char (.read out))))
                                         (str/includes? (str seen) text))
                                       30000))]
          (check "`watch` prints the whole answer and stays; when another run of the command line writes the place, it prints the change."
                 (and (has ":anew")
                      (do (soft home "write" ":lamp-2" ":lit" "true") true)
                      (has ":changed") (has "true"))
                 (str seen))
          (.destroyForcibly watching))
        ;; ------------------------------------------------ reads through lanes
        ;; What only she may do is done at her browser, `her`: she makes three
        ;; lanes by her own making acts, lets the command line see two of them,
        ;; writes rows, and also lends the command line `:give` in her own lane
        ;; so it can later lend to a sub-agent and to a run (laws 24, 60).
        (let [her (drive/browser-line url cookie)
              her-who (:who (:hello her))
              her-own (perm/ownership-of-held
                       (client/say (:line her) {:word :read :query {:asks [:held her-who] :asker her-who :lane lane}}))
              _ (client/say (:line her) {:word :send
                                         :act (perm/permission-act {:who her-who :lane lane :holder who :from her-own
                                                                    :rights :see-write-give :lent? true})})
              make! (fn []
                      (let [act (perm/making-act {:maker her-who :person her-who})
                            res (client/say (:line her) {:word :send :act act})]
                        {:lane (:lane act) :own (perm/item-id-of act 1) :res res}))
              write! (fn [{:keys [lane own]} facts]
                       (client/say (:line her) {:word :send
                                                :act (perm/rows-act {:who her-who :lane lane :stands-on own :facts facts})}))
              give-see! (fn [{:keys [lane own]}]
                          (client/say (:line her) {:word :send
                                                   :act (perm/permission-act {:who her-who :lane lane :holder who
                                                                              :from own :rights :see :lent? true})}))
              [s d1 d3] (repeatedly 3 make!)
              given (mapv give-see! [s d1])
              opened (write! s [{:e :motion-4 :k :stance :v :open}])
              supported (write! d1 [{:e :motion-4 :k :stance :v :supported}])
              withdrawn (write! d3 [{:e :motion-4 :k :stance :v :withdrawn}])
              all-accepted? (every? (fn [r] (= :accepted (get-in r [:answer :answer])))
                                    (concat (map :res [s d1 d3]) given [opened supported withdrawn]))
              raised (soft home "raised" ":motion-4" ":stance" "--lanes" (str/join "," [(:lane s) (:lane d1)]))]
          (check "`raised` is after act 1 (reading an act back comes after act 1): it ends with 1, says `:not-built-yet`, and does not throw."
                 (and (= 1 (:exit raised))
                      (= :run-the-command (get-in raised [:out :could-not]))
                      (= :not-built-yet (get-in raised [:out :why])))
                 raised)
          (let [near-d1 (soft home "read" ":motion-4" ":stance" "--lanes" (str (:lane d1) "," (:lane s)))
                near-s (soft home "read" ":motion-4" ":stance" "--lanes" (str (:lane s) "," (:lane d1)))
                s-over-d3 (soft home "read" ":motion-4" ":stance" "--lanes" (str (:lane s) "," (:lane d3)))
                d3-over-s (soft home "read" ":motion-4" ":stance" "--lanes" (str (:lane d3) "," (:lane s)))]
            (check "`read e k --lanes a,b` reads through the lanes in the order typed, nearest first: through D1 then S it gives D1's :supported; through S then D1, S's :open; through S then D3 (which it may not see), S's :open with D3 left out as `:not-shown`; and through D3 then S it stops at D3 (`:no-fact-given`, D3 `:not-shown`, S `:beneath-one-not-shown`)."
                   (and all-accepted?
                        (= [0 0 0 0] (mapv :exit [near-d1 near-s s-over-d3 d3-over-s]))
                        (= [[:supported (:lane d1)] [:open (:lane s)] [:open (:lane s)]]
                           (mapv (fn [run] ((juxt :value :lane) (:place (:out run)))) [near-d1 near-s s-over-d3]))
                        (= [[(:lane d1) (:lane d1)] [(:lane s) (:lane s)]] (:through (:out near-d1)))
                        (= [{:lane (:lane d3) :part (:lane d3) :why :not-shown}] (:left-out (:out s-over-d3)))
                        (= :no-fact-given (get-in d3-over-s [:out :place :holds]))
                        (= [{:lane (:lane d3) :part (:lane d3) :why :not-shown}
                            {:lane (:lane s) :part (:lane s) :why :beneath-one-not-shown}]
                           (:left-out (:out d3-over-s))))
                   (mapv :out [near-d1 near-s s-over-d3 d3-over-s])))
          (let [entity (soft home "entity" ":chair-7")]
            (check "`entity e` gives every place of the entity in her own lane: of :chair-7, :colour :green and :label \"oak\", which the command line wrote above."
                   (and (= 0 (:exit entity))
                        (= {[:chair-7 :colour] :green [:chair-7 :label] "oak"} (update-vals (:places (:out entity)) :value)))
                   (:out entity)))
          (client/close! (:line her)))
        (let [made (soft home "agent" "new" "importer" "--out" (.getPath (io/file agent-home "sign-in.edn")))
              agent (:made (:out made))
              agent-who (perm/agent agent)
              as-agent (:out (soft agent-home "who"))
              nothing (soft agent-home "write" ":crate-1" ":packed" "true" "--lane" (str lane))
              before (soft agent-home "write" ":crate-1" ":packed" "true" "--lane" (str lane)
                           "--stands-on" (str (UUID/randomUUID)))
              gave (soft home "give" (str agent-who) (str lane) "act")
              given (str (:permission (:out gave)))
              after (soft agent-home "write" ":crate-1" ":packed" "true" "--lane" (str lane)
                          "--stands-on" given)]
          (check "`agent new` makes an agent with a who of its own and writes the file that it signs in with; with that file the command line is the agent, beneath her."
                 (and (= 0 (:exit made)) (uuid? agent) (not= who agent-who)
                      (= agent-who (:who as-agent)) (= (:root (:out signed)) (:root as-agent)))
                 [(:out made) as-agent])
          (check "An agent made with agent new and given nothing: write is not sent and ends with 1. It holds nothing in her lane, so no permission allows the act: the result is the command line's own word, `:find-a-permission`, with the lane, the part and what it holds there, and no answer of a gate."
                 (and (= 1 (:exit nothing))
                      (= {:could-not :find-a-permission :lane lane :part lane :held []} (:out nothing)))
                 (:out nothing))
          (check "An agent's write is refused by a gate before it is given a permission, and accepted after the command line's `give`, which lends it from what she lent the command line with `:give`."
                 (and (= 3 (:exit before)) (= 0 (:exit gave)) (= 0 (:exit after))
                      (= :accepted (get-in after [:out :answer :answer])))
                 [(:out before) (:out gave) (:out after)])
          (check "`agent end` ends the agent: its file then signs in as nobody, and the command ends with 1."
                 (and (= 0 (:exit (soft home "agent" "end" (str agent))))
                      (= 1 (:exit (soft agent-home "who"))))))
        (let [acts (io/file home "acts.edn")
              _ (spit acts (str/join "\n" (for [n (range 3)]
                                            (pr-str {:version 1 :lane lane :place [:part lane] :stands-on [own]
                                                     :facts [{:e :shelf :k (keyword (str "slot-" n)) :v n}]}))))
              first-run (soft home "send" (.getPath acts))
              second-run (soft home "send" (.getPath acts))]
          (check "`send` sends the acts of a file in order, and a second run of it sends the same acts under the same picks: the act-ids, digests and answers of the two runs are the same, so each act was taken once."
                 (and (= 0 (:exit first-run)) (= 3 (count (:results (:out first-run))))
                      (every? (fn [r] (= :accepted (get-in r [:answer :answer]))) (:results (:out first-run)))
                      (= (map (juxt :act-id :digest :answer) (:results (:out first-run)))
                         (map (juxt :act-id :digest :answer) (:results (:out second-run)))))
                 [(:out first-run) (:out second-run)]))
        ;; --------------------------------------------------------- a run (B8)
        (let [kept-before (bytes-of file)
              opened (soft home "run" "new")
              run (get-in opened [:out :run])
              kept-after-new (bytes-of file)
              gave (soft home "give" (str run) (str lane) "act")
              given (get-in gave [:out :permission])
              wrote (soft home "write" ":run-shelf" ":colour" ":teal" "--run" (str run))
              read-run (:place (:out (soft home "read" ":run-shelf" ":colour")))
              held (soft home "held" "--run" (str run))]
          (check "`run new` opens a run beside the program's own sitting and prints its who, `{:run :run.<session>}`, and `sign-in.edn` is byte for byte as it was. The program lends the run a permission in her lane, `give :run.<id> <lane> act`; `write … --run <id>` with no `--stands-on` is then taken, and the place names the run as its writer; `held --run <id>` lists the lend by its `:id`."
                 (and (= 0 (:exit opened)) (= #{:run} (set (keys (:out opened))))
                      (keyword? run) (str/starts-with? (str run) ":run.")
                      (= kept-before kept-after-new)
                      (= 0 (:exit gave)) (= :accepted (get-in gave [:out :answer :answer])) (uuid? given)
                      (= 0 (:exit wrote)) (= :accepted (get-in wrote [:out :answer :answer]))
                      (= [:teal run] ((juxt :value :writer) read-run))
                      (= 0 (:exit held)) (some #{given} (map :id (get-in held [:out :held]))))
                 {:opened (:out opened) :gave (:out gave) :wrote (:out wrote) :read read-run :held (:out held)})
          (let [session-before (kept-session file)
                ended (soft home "run" "end" (str run))
                after (soft home "write" ":run-shelf" ":colour" ":plum" "--run" (str run))
                own-cmd (soft home "who")
                kept-after (bytes-of file)
                her (drive/browser-line url cookie)
                her-who (:who (:hello her))
                run-held-after (client/say (:line her) {:word :read :query {:asks [:held run] :asker her-who :lane lane}})
                _ (client/close! (:line her))]
            (check "`run end <id>` (B8) ends what was lent to the run in the store, closes the run, and ends with 0; the run then holds nothing in the lane; a `write … --run <id>` after it gives `:find-her-session`, says that the run is not open, and ends with 1; `sign-in.edn` is back to what it held before the run; and the program's own commands go on in its own sitting."
                   (and (= 0 (:exit ended))
                        (= {:ended [{:permission given :answer :accepted}]
                            :closed {:closed (some-> run name (subs 4) UUID/fromString)}}
                           (:out ended))
                        (empty? (:held run-held-after))
                        (= 1 (:exit after)) (= :find-her-session (:could-not (:out after)))
                        (str/includes? (str (:said (:out after))) "The run is not open")
                        (= kept-before kept-after)
                        (= 0 (:exit own-cmd)) (= session-before (:session (:out own-cmd))))
                   {:ended (:out ended) :run-held-after run-held-after :after (:out after) :own (:out own-cmd)})))
        (let [said {:invite (soft home "invite")
                    :invite-by-email (soft home "invite" "--email" "guest@example.com")
                    :under (soft home "under")
                    :end-sign-in (soft home "end-sign-in" (str (:sign-in (:out signed))))}
              guest (drive/sign-in url {:sub "3000001" :email "guest@example.com" :name "A Guest"})]
          (check "No program is a person: `invite`, `under` and `end-sign-in`, which only she may say at a browser, are in the command line's list and get the runtime's refusal, as said by an agent; each ends with 1, prints no link, and invites nobody, so the address that it named does not enter; and the command line's sign-in stands."
                 (and (every? (fn [run] (and (= 1 (:exit run)) (= :do-that-as-an-agent (:could-not (:out run)))
                                             (nil? (:link (:out run)))))
                              (vals said))
                      (= 403 (:status guest))
                      (= 0 (:exit (soft home "who"))))
                 [(update-vals said :out) (dissoc guest :body)]))
        (check "A command that it does not know ends with 2, and `sign-out` ends the sign-in: the next command ends with 1 and says to sign in."
               (and (= 2 (:exit (soft home "fly")))
                    (= 0 (:exit (soft home "sign-out")))
                    (let [after (soft home "who")]
                      (and (= 1 (:exit after)) (str/includes? (str (:said (:out after))) "sign-in"))))))
      (check "The proof ran to its end without a throw." true)
      (catch Throwable t
        (check "The proof ran to its end without a throw." false (str t))
        (.printStackTrace t))
      (finally
        (try (jetty/stop! served) (catch Throwable _ nil))
        (try ((:stop copy)) (catch Throwable _ nil))
        (try (.close ^Closeable cluster) (catch Throwable _ nil))))
    (finish)))
