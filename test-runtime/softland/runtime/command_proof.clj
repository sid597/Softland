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
            [softland.runtime.google-stand-in :as stand-in]
            [softland.runtime.jetty :as jetty]
            [softland.runtime.main :as main]
            [softland.runtime.permissions :as perm]
            [softland.runtime.sign-in :as sign-in]
            [softland.store.gate.first-act :as first-act]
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
      (sign-in/setup! (:the-seam copy) {:email (:email first-person)})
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
        (let [refused (soft home "write" ":chair-7" ":colour" ":red" "--permission" (pr-str (perm/permission-id (perm/given-permission who lane own :see))))]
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
        ;; What only she may do is done at her browser, `her`: she makes four
        ;; lanes, lets the command line see three of them, and writes; the
        ;; command line reads.
        (let [her (drive/browser-line url cookie)
              her-who (:who (:hello her))
              send! (fn [act] (client/say (:line her) {:word :send
                                                       :act (merge {:version 1 :who her-who} act)
                                                       :act-id (UUID/randomUUID)}))
              make! (fn [l] (send! {:lane l :facts [{:e l :k :softland.store/depot :v (first-act/depot-at-making l)}
                                                    (perm/permission-fact (perm/first-permission her-who l))]}))
              write! (fn write! ([l facts] (write! l facts nil))
                       ([l facts based-on]
                        (send! (cond-> {:lane l :permission (perm/permission-id (perm/first-permission her-who l)) :facts facts}
                                 based-on (assoc :based-on based-on)))))
              place-of (fn [l e k] (:place (client/say (:line her) {:word :read :query {:asks [:place e k] :asker her-who :lanes [l]}})))
              [s d1 d2 d3] (repeatedly 4 #(UUID/randomUUID))
              made (mapv make! [s d1 d2 d3])
              given (mapv (fn [l] (write! l [(perm/permission-fact (perm/given-permission who l (perm/first-permission her-who l) :see))]))
                          [s d1 d2])
              drafted (write! s [{:e :motion-4 :k :stance :v :draft}])
              s-before (place-of s :motion-4 :stance)
              opposed (write! d2 [{:e :motion-4 :k :stance :v :opposed}] {(:fact s-before) (:stamp s-before)})
              opened (write! s [{:e :motion-4 :k :stance :v :open :replaces (:fact s-before)}])
              s-now (place-of s :motion-4 :stance)
              supported (write! d1 [{:e :motion-4 :k :stance :v :supported}] {(:fact s-now) (:stamp s-now)})
              withdrawn (write! d3 [{:e :motion-4 :k :stance :v :withdrawn}] {(:fact s-now) (:stamp s-now)})
              all-accepted? (every? (fn [r] (= :accepted (get-in r [:answer :answer])))
                                    (concat made given [drafted opposed opened supported withdrawn]))
              raised (soft home "raised" ":motion-4" ":stance" "--lanes" (str/join "," [s d1 d2 d3]))
              [on-s on-d1 on-d2 on-d3] (:lanes (:out raised))]
          (check "`raised e k --lanes S,D1,D2,D3` holds each lane after the first against S. She makes four lanes and lets the command line see three; S says :draft, D2 says :opposed based on that fact, S then says :open, and D1 says :supported based on the fact of :open. It prints S's fact as a read of S alone gives it; D1 with the `:based-on` of the act that wrote its fact and `:stale? false`; D2 with its own and `:stale? true`, since S's fact now is not among it; D3, which the command line may not see, as left out and nothing else; and it ends with 0."
                 (and all-accepted? (= 0 (:exit raised))
                      (= [:motion-4 :stance] (:place (:out raised))) (= s (:against (:out raised)))
                      (= [s d1 d2 d3] (map :lane (:lanes (:out raised))))
                      (= (assoc s-now :lane s) on-s)
                      (= [:supported {(:fact s-now) (:stamp s-now)} false] ((juxt :value :based-on :stale?) on-d1))
                      (= [:opposed {(:fact s-before) (:stamp s-before)} true] ((juxt :value :based-on :stale?) on-d2))
                      (= {:lane d3 :left-out :may-not-see} on-d3))
                 {:accepted? all-accepted? :raised (select-keys raised [:exit :out :err])})
          (let [near-d1 (soft home "read" ":motion-4" ":stance" "--lanes" (str d1 "," s))
                near-s (soft home "read" ":motion-4" ":stance" "--lanes" (str s "," d1))
                near-d3 (soft home "read" ":motion-4" ":stance" "--lanes" (str d3 "," s))]
            (check "`read e k --lanes a,b` reads through the lanes in the order typed, nearest first: through D1 then S it gives D1's :supported, through S then D1 S's :open; and through D3 then S, S's :open, with D3 left out as one that the command line may not see."
                   (and (= [0 0 0] (mapv :exit [near-d1 near-s near-d3]))
                        (= [[:supported d1] [:open s] [:open s]]
                           (mapv (fn [run] ((juxt :value :lane) (:place (:out run)))) [near-d1 near-s near-d3]))
                        (= [d1 s] (:lanes (:out near-d1)))
                        (= [{:lane d3 :why :may-not-see}] (:left-out (:out near-d3))))
                   (mapv :out [near-d1 near-s near-d3])))
          (let [entity (soft home "entity" ":chair-7")
                at-chair (soft home "read" ":chair-7" ":colour")
                {[[_ act-uuid] _ :as fact] :fact stamp :stamp} (:place (:out at-chair))
                acts (soft home "acts" (str stamp) "1")
                [one] (:acts (:out acts))]
            (check "`entity e` gives every place of the entity in her own lane: of :chair-7, :colour :green and :label \"oak\", which the command line wrote above."
                   (and (= 0 (:exit entity))
                        (= {[:chair-7 :colour] :green [:chair-7 :label] "oak"} (update-vals (:places (:out entity)) :value)))
                   (:out entity))
            (check "`acts start count` gives a lane's decisions from a stamp, at most a count: from the stamp of the fact at [:chair-7 :colour], one decision, that of the act that wrote the fact, given whole, its fact first among its facts; and `:next` is the stamp after it."
                   (and (= 0 (:exit acts)) (= 1 (count (:acts (:out acts))))
                        (= [stamp [lane act-uuid] who] [(:stamp one) (:act-id one) (:who (:thing one))])
                        (= {:e :chair-7 :k :colour :v :green} (first (:facts (:thing one))))
                        (= 0 (second fact)) (= (inc stamp) (:next (:out acts))))
                   (:out acts)))
          (let [marked (write! lane [{:e lane :k :softland.store/marked-keys :v #{:shade}}])
                wrote (mapv (fn [[e v]] (soft home "write" e ":shade" v)) [[":lamp-9" ":amber"] [":lamp-10" ":amber"] [":lamp-11" ":blue"]])
                amber (soft home "points-at" ":shade" ":amber")
                green (soft home "points-at" ":colour" ":green")]
            (check "`points-at k thing` on a key that she marked in her own lane gives the places under the key whose value is the thing, and not one whose value is another, and says since which stamp her lane keeps the key by value. On a key that nobody marked it gives no place, though [:chair-7 :colour] holds :green, and says that her lane does not mark the key."
                   (and (= :accepted (get-in marked [:answer :answer])) (= [0 0 0] (mapv :exit wrote))
                        (= [0 0] (mapv :exit [amber green]))
                        (= #{[:lamp-9 :shade] [:lamp-10 :shade]} (set (keys (:places (:out amber)))))
                        (= [lane] (map :lane (:orders (:out amber)))) (int? (:level-since (first (:orders (:out amber)))))
                        (= {} (:places (:out green)))
                        (= [{:lane lane :not-marked true}] (:orders (:out green))))
                   {:marked marked :amber (:out amber) :green (:out green)}))
          (client/close! (:line her)))
        (let [made (soft home "agent" "new" "importer" "--out" (.getPath (io/file agent-home "sign-in.edn")))
              agent (:made (:out made))
              agent-who (perm/agent agent)
              as-agent (:out (soft agent-home "who"))
              nothing (soft agent-home "write" ":crate-1" ":packed" "true" "--lane" (str lane))
              before (soft agent-home "write" ":crate-1" ":packed" "true" "--lane" (str lane)
                           "--permission" (pr-str (perm/permission-id (perm/first-permission agent-who lane))))
              gave (soft home "give" (str agent-who) (str lane) "act")
              given (pr-str (:permission (:out gave)))
              after (soft agent-home "write" ":crate-1" ":packed" "true" "--lane" (str lane)
                          "--permission" given)]
          (check "`agent new` makes an agent with a who of its own and writes the file that it signs in with; with that file the command line is the agent, beneath her."
                 (and (= 0 (:exit made)) (uuid? agent) (not= who agent-who)
                      (= agent-who (:who as-agent)) (= (:root (:out signed)) (:root as-agent)))
                 [(:out made) as-agent])
          (check "An agent made with agent new and given nothing: write is not sent and ends with 1. It holds nothing in her lane, so no permission allows the act: the result is the command line's own word, `:find-a-permission`, with the lane and what it holds there, and no answer of a gate."
                 (and (= 1 (:exit nothing))
                      (= {:could-not :find-a-permission :lane lane :held []} (:out nothing)))
                 (:out nothing))
          (check "An agent's write is refused by a gate before it is given a permission, and accepted after the command line's `give`, which lends it from what her yes lent the command line."
                 (and (= 3 (:exit before)) (= 0 (:exit gave)) (= 0 (:exit after))
                      (= :accepted (get-in after [:out :answer :answer])))
                 [(:out before) (:out gave) (:out after)])
          (check "`agent end` ends the agent: its file then signs in as nobody, and the command ends with 1."
                 (and (= 0 (:exit (soft home "agent" "end" (str agent))))
                      (= 1 (:exit (soft agent-home "who"))))))
        (let [acts (io/file home "acts.edn")
              _ (spit acts (str/join "\n" (for [n (range 3)]
                                            (pr-str {:version 1 :lane lane :permission (perm/permission-id own)
                                                     :facts [{:e :shelf :k (keyword (str "slot-" n)) :v n}]}))))
              first-run (soft home "send" (.getPath acts))
              second-run (soft home "send" (.getPath acts))]
          (check "`send` sends the acts of a file in order, and a second run of it sends the same acts under the same UUIDs: the answers of the two runs are the same, so each act was taken once."
                 (and (= 0 (:exit first-run)) (= 3 (count (:results (:out first-run))))
                      (every? (fn [r] (= :accepted (get-in r [:answer :answer]))) (:results (:out first-run)))
                      (= (map :answer (:results (:out first-run))) (map :answer (:results (:out second-run)))))
                 [(:out first-run) (:out second-run)]))
        ;; ------------------------------------------------- a lane, and a run
        ;; She reads, at her browser, what the making act of the new lane
        ;; wrote of its settings.
        (let [her (drive/browser-line url cookie)
              her-who (:who (:hello her))
              made (soft home "lane" "new" "--builds-on" (str lane) "--marked-keys" ":tag")
              new-lane (get-in made [:out :made])
              setting (fn [k] (:value (:place (client/say (:line her) {:word :read
                                                                         :query {:asks [:place new-lane k] :asker her-who
                                                                                 :lanes [new-lane] :stores-own-facts true}}))))
              settings [(setting :softland.store/builds-on) (setting :softland.store/marked-keys)]
              wrote (soft home "write" ":lamp-1" ":tag" ":amber" "--lane" (str new-lane))
              stamp (get-in (soft home "read" ":lamp-1" ":tag" "--lane" (str new-lane)) [:out :place :stamp])
              [one] (:acts (:out (soft home "acts" (str stamp) "1" "--lane" (str new-lane))))]
          (client/close! (:line her))
          (check "`lane new --builds-on <her own lane> --marked-keys :tag` says `:make-lane` under a new UUID and prints what the runtime gives, `{:made lane :permission id}`, and ends with 0; the lane builds on her own lane and marks `:tag`, as she reads it. A `write` into that lane with no `--permission` is then taken, and its act names the permission that `lane new` printed."
                 (and (= 0 (:exit made))
                      (= #{:made :permission} (set (keys (:out made))))
                      (uuid? new-lane) (uuid? (get-in made [:out :permission]))
                      (= [[lane] #{:tag}] settings)
                      (= 0 (:exit wrote)) (= :accepted (get-in wrote [:out :answer :answer]))
                      (= [who (get-in made [:out :permission])] ((juxt :who :permission) (:thing one))))
                 {:made (:out made) :settings settings :wrote (:out wrote) :act one}))
        ;; A lane whose limits let in more facts than the store's default,
        ;; and an act at that size sent from a file and read back.
        (let [her (drive/browser-line url cookie)
              her-who (:who (:hello her))
              made (soft home "lane" "new" "--limits" "{:facts 512}")
              {limited :made given :permission} (:out made)
              setting (:value (:place (client/say (:line her) {:word :read
                                                               :query {:asks [:place limited :softland.store/limits]
                                                                       :asker her-who :lanes [limited]
                                                                       :stores-own-facts true}})))
              facts (mapv (fn [n] {:e :shelf :k (keyword (str "slot-" n)) :v n}) (range 300))
              acts (io/file home "many-facts.edn")
              _ (spit acts (pr-str {:version 1 :lane limited :permission given :facts facts}))
              sent (soft home "send" (.getPath acts))
              stamp (get-in (first (:results (:out sent))) [:answer :stamp])
              [one] (:acts (:out (soft home "acts" (str stamp) "1" "--lane" (str limited))))
              entity (soft home "entity" ":shelf" "--lane" (str limited))]
          (client/close! (:line her))
          (check "`lane new --limits {:facts 512}` makes a lane whose limits are that map, as she reads it. An act of 300 facts, more than the store's default of 256, sent from a file into that lane is taken; `acts` gives it back with its 300 facts, and `entity` the 300 keys of its entity, each with its value."
                 (and (= 0 (:exit made)) (uuid? limited)
                      (= {:facts 512} setting)
                      (= 0 (:exit sent)) (= :accepted (get-in (first (:results (:out sent))) [:answer :answer]))
                      (= facts (:facts (:thing one)))
                      (= 0 (:exit entity))
                      (= (into {} (map (fn [{:keys [e k v]}] [[e k] v])) facts)
                         (update-vals (get-in entity [:out :places]) :value)))
                 {:made (:out made) :setting setting :sent (:out sent) :act (count (:facts (:thing one)))
                  :entity (select-keys (:out entity) [:could-not :said :holds])
                  :entity-keys (count (get-in entity [:out :places]))}))
        ;; A lane whose limits let in a value of 1 MiB, and such a value sent
        ;; from a file and read back; and a lane made with more marked keys
        ;; than the store's default, under limits that its making act carries.
        (let [her (drive/browser-line url cookie)
              her-who (:who (:hello her))
              made (soft home "lane" "new" "--limits" "{:value-bytes 1048576}")
              {large :made given :permission} (:out made)
              big (str "a" (apply str (repeat 1048572 "x")) "z")
              acts (io/file home "one-large-value.edn")
              _ (spit acts (pr-str {:version 1 :lane large :permission given :facts [{:e :scroll :k :text :v big}]}))
              sent (soft home "send" (.getPath acts))
              read-back (soft home "read" ":scroll" ":text" "--lane" (str large))
              stamp (get-in read-back [:out :place :stamp])
              [one] (:acts (:out (soft home "acts" (str stamp) "1" "--lane" (str large))))
              marks (mapv #(keyword (str "mark-" %)) (range 100))
              marked (soft home "lane" "new" "--limits" "{:marked-keys 100}" "--marked-keys" (str/join "," marks))
              marked-lane (get-in marked [:out :made])
              setting (fn [lane k] (:value (:place (client/say (:line her) {:word :read
                                                                              :query {:asks [:place lane k] :asker her-who
                                                                                      :lanes [lane] :stores-own-facts true}}))))
              settings [(setting marked-lane :softland.store/limits) (setting marked-lane :softland.store/marked-keys)]]
          (client/close! (:line her))
          (check "`lane new --limits {:value-bytes 1048576}` makes a lane that lets in a value of 1 MiB. A string whose text, quoted, is 1,048,576 bytes, sent from a file into that lane, is taken; `read` gives it back whole through the read path, the wire and the command line, and `acts` gives back the act that holds it, whole."
                 (and (= 0 (:exit made)) (uuid? large)
                      (= 1048576 (+ 2 (count big)))
                      (= 0 (:exit sent)) (= :accepted (get-in (first (:results (:out sent))) [:answer :answer]))
                      (= 0 (:exit read-back)) (= big (get-in read-back [:out :place :value]))
                      (= [{:e :scroll :k :text :v big}] (:facts (:thing one))))
                 {:made (:out made) :sent (get-in (first (:results (:out sent))) [:answer :answer])
                  :read (select-keys (:out read-back) [:could-not :said])
                  :read-length (count (str (get-in read-back [:out :place :value])))
                  :act-length (count (str (:v (first (:facts (:thing one))))))})
          (check "`lane new --limits {:marked-keys 100} --marked-keys` with 100 keys makes the lane: its making act carries limits that let it mark 100 keys, more than the store's default of 32, and it is held to them; she reads both settings as written."
                 (and (= 0 (:exit marked)) (uuid? marked-lane)
                      (= [{:marked-keys 100} (set marks)] settings))
                 {:marked (:out marked) :settings settings}))
        (let [kept-before (bytes-of file)
              opened (soft home "run" "new")
              run (get-in opened [:out :run])
              kept-after-new (bytes-of file)
              gave (soft home "give" (str run) (str lane) "act")
              given (get-in gave [:out :permission])
              wrote (soft home "write" ":run-shelf" ":colour" ":teal" "--run" (str run))
              stamp (get-in (soft home "read" ":run-shelf" ":colour") [:out :place :stamp])
              [one] (:acts (:out (soft home "acts" (str stamp) "1")))
              held (soft home "held" "--run" (str run))
              kept-after (bytes-of file)]
          (check "`run new` opens a run beside the program's own sitting and prints its who, `{:run :run.<session>}`, and `sign-in.edn` is byte for byte as it was. The program gives the run a permission in her lane, `give :run.<id> <lane> act`; `write … --run <id>` with no `--permission` is then taken, and the act that the store holds is the run's, its who the run, under that give; `held --run <id>` lists the give; and the file is still as it was."
                 (and (= 0 (:exit opened)) (= #{:run} (set (keys (:out opened))))
                      (keyword? run) (str/starts-with? (str run) ":run.")
                      (= kept-before kept-after-new kept-after)
                      (= 0 (:exit gave)) (= :accepted (get-in gave [:out :answer :answer]))
                      (= 0 (:exit wrote)) (= :accepted (get-in wrote [:out :answer :answer]))
                      (= [run given] ((juxt :who :permission) (:thing one)))
                      (= 0 (:exit held)) (some #{given} (map :permission (get-in held [:out :held]))))
                 {:opened (:out opened) :gave (:out gave) :wrote (:out wrote) :act one :held (:out held)
                  :file-unchanged? (= kept-before kept-after-new kept-after)})
          (let [session-before (kept-session file)
                kept-before (bytes-of file)
                ended (soft home "run" "end" (str run))
                after (soft home "write" ":run-shelf" ":colour" ":plum" "--run" (str run))
                own (soft home "who")
                kept-after (bytes-of file)]
            (check "`run end <id>` closes the run and ends with 0; a `write … --run <id>` after it gives `:find-her-session`, says that the run is not open, and ends with 1; `sign-in.edn` is byte for byte as it was, and the program's own commands go on in its own sitting."
                   (and (= 0 (:exit ended)) (= {:closed (some-> run name (subs 4) UUID/fromString)} (:out ended))
                        (= 1 (:exit after)) (= :find-her-session (:could-not (:out after)))
                        (str/includes? (str (:said (:out after))) "The run is not open")
                        (= kept-before kept-after)
                        (= 0 (:exit own)) (= session-before (:session (:out own))))
                   {:ended (:out ended) :after (:out after) :own (:out own) :file-unchanged? (= kept-before kept-after)})))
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
