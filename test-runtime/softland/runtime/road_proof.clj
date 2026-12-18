(ns softland.runtime.road-proof
  "The road to act 1 on Rama's in-process cluster, against the store's real
  door and its real read (`door-read`, `:ways`, `answer-by-act-id`), with no
  stand-in for the store:

    - Sentence 7: on a base with no owner, or with no sign-in way, `serve`
      takes no act and no sign-in from anyone else; after `setup` it does.
    - Sentence 5: `setup` and the base's five first acts, a first sign-in,
      her making act, and one write are each taken, and each answer is read
      back by lane and act id.
    - `run end` on a cluster (B8): a lend to a run, a write as that run,
      its end taken by the store, and a subsequent write refused `:live`.
    - `give` to a run selects a permission that holds `:give` (laws 24, 60)
      and drops a definitively refused lend from `:lent-to-runs`.

  One command behind the cluster lock:

    clojure -M:runtime -m softland.runtime.road-proof

  Optional red-verification modes (expected to fail their sentence):

    clojure -M:runtime -m softland.runtime.road-proof red-sentence-5
    clojure -M:runtime -m softland.runtime.road-proof red-sentence-7

  State. A cluster that is thrown away at the end; a temporary folder for
  the command line's sign-in file."
  (:require [clojure.java.io :as io]
            [com.rpl.rama :as rama]
            [softland.auth.client :as auth]
            [softland.auth.module :as auth-module]
            [softland.command.client :as client]
            [softland.command.main :as cmd-main]
            [softland.runtime.attacks.harness :as h]
            [softland.runtime.drive :as drive]
            [softland.runtime.first-acts :as first-acts]
            [softland.runtime.main :as main]
            [softland.runtime.permissions :as perm]
            [softland.runtime.seam :as seam]
            [softland.runtime.sign-in :as sign-in]
            [softland.store.door :as door]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.wire.acts :as acts]
            [softland.wire.credential :as credential]
            [softland.wire.frame :as frame]
            [softland.wire.proof :refer [check finish]])
  (:import [java.nio.file Files]
           [java.nio.file.attribute FileAttribute]
           [java.util UUID]))

(defn- depot-record-count
  "Total records across all partitions of a depot in `module-name`."
  [cluster module-name depot-name]
  (let [d (rama/foreign-depot cluster module-name depot-name)
        n (:num-partitions (rama/foreign-object-info d))]
    (reduce + (for [i (range n)
                    :let [{:keys [start-offset end-offset]} (rama/foreign-depot-partition-info d i)]]
                (- (long end-offset) (long start-offset))))))

(defn- seed-auth-credential!
  "Seeds one agent sign-in directly in Auth so the proof can test that
  `serve` refuses `:send` on a live credential when the base has no owner
  or no sign-in way."
  [the-seam]
  (let [client (seam/auth-of the-seam)
        p (UUID/randomUUID)
        agent-id (seam/agent-of p (UUID/randomUUID))
        si (UUID/randomUUID)
        secret (credential/make-secret)
        now (seam/now-ms)
        claim {:by :email :hash (seam/hash-of-email the-seam "seeded@example.com")}]
    (auth/invite client {:person p :claim claim :invited-by :system :at now :ends (+ now 60000) :op-id (UUID/randomUUID)})
    (auth/enter client {:account [:google "seeded-sub"] :says {} :email-hash (:hash claim)
                        :code-hash nil :own-lane-pick (UUID/randomUUID) :at now})
    (auth/make-actor client {:root p :actor agent-id :made-by p :label "seeded" :at now})
    (auth/begin-sign-in client {:root p :actor agent-id :sign-in si :kind :program
                                :hash (credential/hash-of secret) :until (+ now 60000) :label "seeded" :at now})
    {:person p :agent agent-id :credential (credential/text p si secret)}))

(defn- answer-by-door
  "Reads an act's answer directly through the opened door by lane, act id
  and digest."
  [the-seam act]
  (let [lane (:lane act)
        act-id (ids/act-id (:who act) lane (:pick act))
        hex (digest/hex-of act)]
    (door/answer-of (.-door ^softland.runtime.seam.Seam the-seam) lane act-id hex 5000)))

(defn- road-checks!
  []
  (h/with-cluster
    (fn [{:keys [cluster stand-in]}]
      (let [copy (h/start-copy! {:cluster cluster :stand-in stand-in})
            url (:url copy)
            the-seam (:the-seam copy)
            auth-mod (rama/get-module-name auth-module/Auth)
            store-mod (rama/get-module-name softland.store.module/Store)
            owner-person (UUID/randomUUID)
            owner-keys (first-acts/new-keys)
            owner-account {:sub "road-owner-1" :email "road-owner@example.com" :name "Road Owner"}
            other-account {:sub "road-other-2" :email "road-other@example.com" :name "Other Person"}
            five-acts (first-acts/acts owner-person owner-keys :google)]
        (try
          ;; ----------------------------------------------- Sentence 7 (before)
          (let [born-0 (sign-in/born? the-seam)
                way-0 (sign-in/way-in the-seam)
                enters-0 (depot-record-count cluster auth-mod "*enters")
                asks-0 (depot-record-count cluster auth-mod "*asks")
                sign-in-0 (drive/sign-in url owner-account)
                ask-0 (drive/program url "early-prog" (fn [_]))
                enters-after-0 (depot-record-count cluster auth-mod "*enters")
                asks-after-0 (depot-record-count cluster auth-mod "*asks")
                ;; Seed one credential directly in Auth to prove `serve` takes no act before setup.
                seeded (seed-auth-credential! the-seam)
                seeded-line (h/line url (:credential seeded) nil)
                seeded-hello (:hello seeded-line)
                streaming-0 (depot-record-count cluster store-mod "*streaming-depot")
                send-0 (h/say seeded-line {:word :send
                                           :act (perm/rows-act {:who (:who seeded-hello)
                                                                :lane (:own-lane seeded-hello)
                                                                :stands-on (UUID/randomUUID)
                                                                :facts [{:e :early :k :k :v 1}]})})
                streaming-after-0 (depot-record-count cluster store-mod "*streaming-depot")
                ;; Now send ONLY the first 4 acts of road (b): owner seated, NO sign-in way yet.
                four-sent (seam/send-at-deploy the-seam (subvec five-acts 0 4) 20000)
                born-4 (sign-in/born? the-seam)
                way-4 (sign-in/way-in the-seam)
                enters-4 (depot-record-count cluster auth-mod "*enters")
                asks-4 (depot-record-count cluster auth-mod "*asks")
                sign-in-4 (drive/sign-in url owner-account)
                ask-4 (drive/program url "no-way-prog" (fn [_]))
                enters-after-4 (depot-record-count cluster auth-mod "*enters")
                asks-after-4 (depot-record-count cluster auth-mod "*asks")
                send-4 (h/say seeded-line {:word :send
                                           :act (perm/rows-act {:who (:who seeded-hello)
                                                                :lane (:own-lane seeded-hello)
                                                                :stands-on (UUID/randomUUID)
                                                                :facts [{:e :no-way :k :k :v 2}]})})
                streaming-after-4 (depot-record-count cluster store-mod "*streaming-depot")
                _ (h/close-line! seeded-line)

                ;; --------------------------------------- Full setup (all 5 acts)
                done (sign-in/setup! the-seam {:email (:email owner-account)
                                               :person owner-person
                                               :keys owner-keys
                                               :way :google})
                again (sign-in/setup! the-seam {:email (:email owner-account)
                                                :person owner-person
                                                :keys owner-keys
                                                :way :google})
                way-after (sign-in/way-in the-seam)
                door-read-base ((.-door-read ^softland.runtime.seam.Seam the-seam) ids/base-lane)
                expected-way-id (first-acts/way-id owner-person owner-keys :google)
                five-readback (mapv #(answer-by-door the-seam %) five-acts)

                ;; --------------------------------------- First sign-in & making act & write
                owner-in (drive/sign-in url (assoc owner-account :call-her "Sid"))
                her (when (seq (:cookie owner-in)) (drive/browser-line url (:cookie owner-in)))
                her-hello (:hello her)
                her-who (:who her-hello)
                her-lane (:own-lane her-hello)
                ;; Look up her own-lane-pick in Auth to verify her making act's answer by lane & act id.
                who-is (when her-hello (auth/who-is (seam/auth-of the-seam) {:root owner-person :sign-in (:sign-in her-hello) :session nil}))
                making-act (when (:own-lane-pick who-is) (sign-in/her-making owner-person (:own-lane-pick who-is)))
                making-id (when making-act (ids/act-id her-who her-lane (:own-lane-pick who-is)))
                making-ans (when making-id (h/say her {:word :answer :lane her-lane :act-id making-id
                                                       :digest (digest/hex-of making-act)}))
                her-held (when her (h/say her {:word :read :query {:asks [:held her-who] :asker her-who :lane her-lane}}))
                her-own (when her-held (perm/ownership-of-held her-held))
                write-act (when her-own (perm/rows-act {:who her-who :lane her-lane :stands-on her-own
                                                        :facts [{:e :chair-1 :k :colour :v :oak}]}))
                wrote (when write-act (h/say her {:word :send :act write-act}))
                wrote-ans (when (:act-id wrote) (h/say her {:word :answer :lane (:lane wrote) :act-id (:act-id wrote)
                                                            :digest (:digest wrote)}))
                chair-read (when her (h/say her {:word :read :query {:asks [:place :chair-1 :colour]
                                                                     :asker her-who
                                                                     :through [[her-lane her-lane]]}}))
                ;; Also read all five base first acts back via `:answer` over the line.
                five-line-readback (when her
                                     (mapv (fn [a]
                                             (h/say her {:word :answer
                                                         :lane (:lane a)
                                                         :act-id (ids/act-id (:who a) (:lane a) (:pick a))
                                                         :digest (digest/hex-of a)}))
                                           five-acts))

                ;; Invite another person after setup to finish Sentence 7 ("after setup it does").
                invited-other (when her (h/say her {:word :invite :uuid (UUID/randomUUID)
                                                    :claim {:by :email :email (:email other-account)}}))
                other-in (when (:invited invited-other) (drive/sign-in url (assoc other-account :call-her "Asha")))
                other-line (when (seq (:cookie other-in)) (drive/browser-line url (:cookie other-in)))
                other-hello (:hello other-line)
                other-who (:who other-hello)
                other-lane (:own-lane other-hello)
                other-own (when other-line
                            (perm/ownership-of-held (h/say other-line {:word :read
                                                                       :query {:asks [:held other-who]
                                                                               :asker other-who
                                                                               :lane other-lane}})))
                other-wrote (when other-own
                              (h/say other-line {:word :send
                                                 :act (perm/rows-act {:who other-who :lane other-lane
                                                                      :stands-on other-own
                                                                      :facts [{:e :table-1 :k :wood :v :ash}]})}))
                other-read (when other-line
                             (h/say other-line {:word :read :query {:asks [:place :table-1 :wood]
                                                                    :asker other-who
                                                                    :through [[other-lane other-lane]]}}))]
            (check "On a base with no owner, or with no sign-in way, `serve` takes no act and no sign-in from anyone else; after `setup` it does."
                   (and (false? born-0)
                        (= {:could-not :find-a-way-in :why :no-owner} way-0)
                        (= 503 (:status sign-in-0)) (nil? (:cookie sign-in-0))
                        (= {:could-not :find-a-way-in :why :no-owner} ask-0)
                        (= [enters-0 asks-0] [enters-after-0 asks-after-0])
                        (= {:could-not :find-a-way-in :why :no-way} send-0)
                        (= streaming-0 streaming-after-0)
                        ;; After first 4 acts (owner seated, no way yet):
                        (= 4 (count four-sent))
                        (every? #(= :accepted (get-in % [:answer :answer])) four-sent)
                        (true? born-4)
                        (= {:could-not :find-a-way-in :why :no-way} way-4)
                        (= 503 (:status sign-in-4)) (nil? (:cookie sign-in-4))
                        (= {:could-not :find-a-way-in :why :no-way} ask-4)
                        (= [enters-4 asks-4] [enters-after-4 asks-after-4])
                        (= {:could-not :find-a-way-in :why :no-way} send-4)
                        (= streaming-after-0 streaming-after-4)
                        ;; After full setup:
                        (nil? way-after)
                        (= [{:id expected-way-id :word :google}] (:ways door-read-base))
                        (= (:invited invited-other) (:person other-in))
                        (= :accepted (get-in other-wrote [:answer :answer]))
                        (= :ash (get-in other-read [:place :value])))
                   {:before-setup {:born born-0 :way way-0 :sign-in (dissoc sign-in-0 :body) :ask ask-0 :send send-0}
                    :no-way {:born born-4 :way way-4 :sign-in (dissoc sign-in-4 :body) :ask ask-4 :send send-4}
                    :after-setup {:way way-after :door-read door-read-base :invited invited-other
                                  :other-in (dissoc other-in :cookie :body)
                                  :other-wrote (:answer other-wrote) :other-read (:place other-read)}})

            (check "On the in-process cluster: `setup`, a first sign-in, her making act and one write are each taken, and each answer is read back by lane and act id."
                   (and (= owner-person (:person done) (:person again))
                        (= :born (:base done) (:base again))
                        (= (repeat 5 :accepted) (:acts done) (:acts again))
                        (= 5 (count five-readback))
                        (every? #(= :accepted (:answer %)) five-readback)
                        (= five-readback five-line-readback)
                        (= owner-person (:person owner-in)) (true? (:named? owner-in)) (= 303 (:name-status owner-in))
                        (true? (:own-lane-made? who-is))
                        (= :accepted (:answer making-ans))
                        (uuid? her-own)
                        (= :accepted (get-in wrote [:answer :answer]))
                        (= (:lane wrote) her-lane)
                        (= (:act-id wrote) (ids/act-id her-who her-lane (:pick write-act)))
                        (= (:answer wrote) wrote-ans)
                        (= :oak (get-in chair-read [:place :value]))
                        (= her-who (get-in chair-read [:place :writer])))
                   {:setup done :setup-again again :five-readback five-readback
                    :owner-in (dissoc owner-in :cookie :body) :making-ans making-ans
                    :wrote wrote :wrote-ans wrote-ans :chair-read (:place chair-read)})

            ;; --------------------------------------- Item 4 & Item 2: run end & give on a cluster
            (when her
              (let [prog (drive/program url "road-cli"
                                        (fn [code] (drive/yes url (:cookie owner-in) code {:agent "road-cli"})))
                    prog-who (perm/agent (:actor prog))
                    ;; Her browser lends `:give` first, then plain (no `:give`) so plain is latest in `:held`.
                    give-lend (h/say her {:word :send
                                          :act (perm/permission-act {:who her-who :lane her-lane
                                                                     :holder prog-who :from her-own
                                                                     :rights :see-write-give :lent? true})})
                    plain-lend (h/say her {:word :send
                                           :act (perm/permission-act {:who her-who :lane her-lane
                                                                      :holder prog-who :from her-own
                                                                      :rights :see-and-act :lent? true})})
                    plain-id (ids/item-id (:act-id plain-lend) 0)
                    home (.toFile (Files/createTempDirectory "softland-road-cli" (make-array FileAttribute 0)))
                    sfile (io/file home "sign-in.edn")
                    _ (spit sfile (str (frame/write {:url url :credential (:credential prog)}) "\n"))
                    cmd (fn [c & args] (#'cmd-main/run c (into (vec args) ["--as" (.getPath sfile)])))
                    who-res (cmd "who")
                    own-run (str ":run." (:session who-res))
                    ;; 1. `give` to this program's own session run MUST choose the `:give` permission (not newer plain).
                    give-own-run (cmd "give" own-run (str her-lane) "act")
                    ;; 2. Full B8 `run new` -> `give` -> `write --run` -> `run end` -> refused after end.
                    run-opened (cmd "run" "new")
                    run-who (:run run-opened)
                    run-session (subs (name run-who) 4)
                    give-run (cmd "give" (str run-who) (str her-lane) "act")
                    run-perm (:permission give-run)
                    kept-before-end (second (frame/read-one (slurp sfile)))
                    wrote-as-run (cmd "write" ":run-item" ":status" ":live" "--run" (str run-who))
                    read-run-item (cmd "read" ":run-item" ":status")
                    run-ended (cmd "run" "end" (str run-who))
                    kept-after-end (second (frame/read-one (slurp sfile)))
                    run-held-after (h/say her {:word :read :query {:asks [:held run-who] :asker her-who :lane her-lane}})
                    write-after-end (cmd "write" ":run-item" ":status" ":dead" "--run" (str run-who))
                    ;; 3. A definitively refused `give` to a run (explicit `--stands-on` without `:give`)
                    ;;    must not stay stuck in `:lent-to-runs`.
                    run2-opened (cmd "run" "new")
                    run2-who (:run run2-opened)
                    run2-session (subs (name run2-who) 4)
                    refused-give (cmd "give" (str run2-who) (str her-lane) "act" "--stands-on" (str plain-id))
                    kept-after-refused (second (frame/read-one (slurp sfile)))
                    _ (cmd "run" "end" (str run2-who))
                    ;; Clean up the own-run lend we made in step 1:
                    _ (cmd "run" "end" own-run)
                    kept-final (second (frame/read-one (slurp sfile)))]
                (check "On the in-process cluster: `give` to this program's own session run picks a permission that holds `:give` even when a newer permission lacks `:give`, and the real store gate accepts it (laws 24, 60)."
                       (and (= :accepted (get-in give-lend [:answer :answer]))
                            (= :accepted (get-in plain-lend [:answer :answer]))
                            (= :accepted (get-in give-own-run [:answer :answer]))
                            (uuid? (:permission give-own-run)))
                       {:give-own-run give-own-run})
                (check "On the in-process cluster: `run end` (B8) sends an end-permission act taken by the store for what was lent to the run, closes the run's session, removes the ended lend from `sign-in.edn`, and leaves the run holding nothing in the lane."
                       (and (= :accepted (get-in give-run [:answer :answer]))
                            (uuid? run-perm)
                            (= [run-perm] (mapv :permission (get-in kept-before-end [:lent-to-runs run-session])))
                            (= :accepted (get-in wrote-as-run [:answer :answer]))
                            (= :live (get-in read-run-item [:place :value]))
                            (= [{:permission run-perm :answer :accepted}] (:ended run-ended))
                            (= {:closed (UUID/fromString run-session)} (:closed run-ended))
                            (nil? (get-in kept-after-end [:lent-to-runs run-session]))
                            (empty? (:held run-held-after))
                            (= :find-her-session (:could-not write-after-end))
                            (not (contains? kept-final :lent-to-runs)))
                       {:give-run give-run :wrote-as-run wrote-as-run :run-ended run-ended
                        :run-held-after run-held-after :write-after-end write-after-end
                        :kept-after-end kept-after-end :kept-final kept-final})
                (check "On the in-process cluster: a `give` to a run that the gate definitively refuses is not left stuck in `:lent-to-runs`."
                       (and (= :refused (get-in refused-give [:answer :answer]))
                            (nil? (get-in kept-after-refused [:lent-to-runs run2-session])))
                       {:refused-give refused-give :kept-after-refused kept-after-refused})))

            (check "On the in-process cluster: by default (`:allow-visitors?` false), an unauthenticated `/line` upgrade is refused with HTTP 401 `:find-her-sign-in` `:no-credential`."
                   (= {:could-not :find-her-sign-in :why :no-credential :status 401} (h/line url nil nil))
                   (h/line url nil nil))

            (h/close-line! other-line)
            (h/close-line! her))
          (catch Throwable t
            (check "The road proof ran to its end without a throw." false (str t))
            (.printStackTrace t))
          (finally
            (h/stop-copy! copy)))))))

(defn -main
  [& [mode]]
  (case mode
    "red-sentence-7"
    (do (println "Red check for Sentence 7: bypassing sign-in/way-in (as before C2a); Sentence 7 must fail.")
        (with-redefs [sign-in/way-in (constantly nil)]
          (road-checks!)))

    "red-sentence-5"
    (do (println "Red check for Sentence 5: door-read returning no :ways (as on 1546126a before H4m); Sentence 5 must fail.")
        (let [orig-start main/start]
          (with-redefs [main/start (fn [opts]
                                     (let [started (orig-start opts)
                                           the-seam (:the-seam started)
                                           orig-dr (.-door-read ^softland.runtime.seam.Seam the-seam)
                                           wrapped (seam/open {:door (.-door ^softland.runtime.seam.Seam the-seam)
                                                               :read-path (.-read-path ^softland.runtime.seam.Seam the-seam)
                                                               :auth (.-client ^softland.runtime.seam.Seam the-seam)
                                                               :standing (.-standing ^softland.runtime.seam.Seam the-seam)
                                                               :email-key (.-email-key ^softland.runtime.seam.Seam the-seam)
                                                               :numbers (.-numbers ^softland.runtime.seam.Seam the-seam)
                                                               :door-read (fn [lane] (dissoc (orig-dr lane) :ways))
                                                               :way-word (.-way-word ^softland.runtime.seam.Seam the-seam)})]
                                       (seam/close! the-seam)
                                       (let [options (assoc (:options started) :the-seam wrapped)]
                                         (assoc started
                                                :the-seam wrapped
                                                :options options
                                                :handler (softland.runtime.http/handler options)
                                                :accept (fn [req] (softland.runtime.http/accept options req))
                                                :stop (fn []
                                                        (seam/close! wrapped)
                                                        ((:stop started)))))))]
            (road-checks!))))

    (road-checks!))
  (finish))
