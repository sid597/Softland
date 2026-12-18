(ns softland.runtime.proof
  "The proof of the runtime on Rama's in-process cluster: three copies of
  the runtime in one JVM, over one store and one Auth, each served on a
  port of the loopback address, and met over real requests. One command,
  from the repository root:

    clojure -M:runtime -m softland.runtime.proof

  It starts the cluster, launches the store's module and Auth, opens three
  copies of what a runtime holds (`softland.runtime.main/start`), two with
  the seam's default numbers and one with short times, and serves each. It
  holds what a store that is not born is told, runs the setup, and a setup
  whose invitation is over before she comes, run again for her and once
  more after she has entered, and then runs the checks that both proofs of the runtime share
  (`softland.runtime.checks`).

  What a pass shows, and what it does not. The copies share nothing but
  Rama, so a sentence that holds across them holds across copies. They are
  three clients in one JVM all the same: two processes, a cluster that
  keeps its data, and a process that is killed are the cluster proof's
  (`softland.runtime.cluster-proof`). Google is stood in for by a key pair
  of the proof's own.

  State. It changes nothing outside its process: the cluster is thrown
  away at the end."
  (:require [clojure.string :as str]
            [com.rpl.rama :as rama]
            [com.rpl.rama.path :as path]
            [softland.auth.client :as auth]
            [softland.auth.module :as auth-module]
            [softland.auth.schema :as schema]
            [softland.runtime.checks :as checks]
            [softland.runtime.drive :as drive]
            [softland.runtime.first-acts :as first-acts]
            [softland.runtime.google-stand-in :as stand-in]
            [softland.runtime.jetty :as jetty]
            [softland.runtime.main :as main]
            [softland.runtime.seam :as seam]
            [softland.runtime.sign-in :as sign-in]
            [softland.runtime.standing :as standing]
            [softland.store.read-path :as read-path]
            [softland.wire.credential :as credential]
            [softland.wire.proof :refer [check finish]])
  (:import [java.io Closeable]
           [java.net ServerSocket]
           [java.nio.charset StandardCharsets]
           [java.security MessageDigest]
           [java.util HexFormat UUID]
           [softland.auth.schema EnterEvent OpenSessionEvent]))

(defn- free-port
  "Gives a port of the loopback address that nothing listens on now."
  []
  (with-open [socket (ServerSocket. 0)]
    (.getLocalPort socket)))

(def ^:private first-person
  "The account of the first person, whom the setup makes."
  {:sub "1000001" :email "first@example.com" :name "First Person"})

(defn- records-of-auth
  "Every record of every depot of Auth's, as `[depot record]`, from the
  first one that was ever appended: what a copy of Auth's log would show."
  [cluster]
  (let [module (rama/get-module-name auth-module/Auth)]
    (vec (for [depot ["*invites" "*enters" "*asks" "*root-events"]
               :let [d (rama/foreign-depot cluster module depot)]
               i (range (:num-partitions (rama/foreign-object-info d)))
               :let [{:keys [start-offset end-offset]} (rama/foreign-depot-partition-info d i)]
               from (range start-offset end-offset 100)
               r (rama/foreign-depot-read d i from (min end-offset (+ from 100)))]
           [depot r]))))

(defn- page-session-checks
  "Her name and her yes to a new agent, each posted at a page, and then what
  Auth's log holds of them. `person` has signed in at `url` with `cookie`
  and confirmed her name there; no line was opened for her yet."
  [cluster url {:keys [person cookie name-status]}]
  (let [yes-status (atom nil)
        program (drive/program url "a program of hers"
                               (fn [code] (reset! yes-status (drive/yes url cookie code {:agent "page agent"}))))
        hers (filter (fn [[_ r]] (= person (:root-id r))) (records-of-auth cluster))
        opened (filter (fn [[_ r]] (instance? OpenSessionEvent r)) hers)]
    (check "A page that sends an act opens no session: after she posted her name, and a yes that lends to a new agent, both of which were taken, Auth's log holds her sign-ins and no session of hers."
           (and (= 303 name-status) (= 200 @yes-status) (uuid? (:sign-in program))
                (seq hers) (empty? opened))
           {:name name-status :yes @yes-status :records (frequencies (map (comp str class second) hers))})))

(defn- plain-hash
  "SHA-256 of `text` in hex, with no key: what anybody can make of an
  address that they guess."
  [^String text]
  (.formatHex (HexFormat/of)
              (.digest (MessageDigest/getInstance "SHA-256") (.getBytes text StandardCharsets/UTF_8))))

(defn- what-auth-holds-checks
  "`owner` was invited by her address, turned away, invited anew, and has
  entered; a stranger of her address was turned away. Reads what Auth's log
  and her account's row then hold of the two."
  [cluster owner stranger]
  (let [records (records-of-auth cluster)
        row (rama/foreign-select-one [(path/keypath (schema/account-key :google (:sub owner)))]
                                     (rama/foreign-pstate cluster (rama/get-module-name auth-module/Auth) "$$accounts"))
        enters (filter (fn [r] (and (instance? EnterEvent r) (contains? #{(:sub owner) (:sub stranger)} (:subject r))))
                       (map second records))
        text (pr-str records row)
        held (filterv (fn [x] (str/includes? text x))
                      [(:email owner) (:name owner) (:name stranger)
                       (plain-hash (str "softland/email/" (:email owner))) (plain-hash (:email owner))])]
    (check "Auth is handed nothing that names her but her account's number: after a sign-in that was turned away, one that was taken and one of another account of her address, no record of Auth's log and no row of her account holds her address, the names that the provider gave, or a hash of the address that can be made without the runtime's key; and each record of an enter holds nothing of what the provider said."
           (and (<= 3 (count enters)) (every? (fn [r] (= {} (:says r))) enters) (= {} (:says row))
                (empty? held))
           {:held held :says (mapv :says enters) :row (:says row)})))

(defn- lost-key-checks
  "A copy of the runtime that was opened with another key, as after the key
  was lost, over the Auth that holds what was written under the first."
  [cluster the-stand-in owner person]
  (let [port (free-port)
        url (str "http://localhost:" port)
        waiting {:sub "1000011" :email "waiting@example.com" :name "Waiting Person"}
        waiting-id (UUID/randomUUID)
        second-id (UUID/randomUUID)
        invite-email (fn [the-seam p email]
                       (let [now (seam/now-ms)]
                         (auth/invite (seam/auth-of the-seam)
                                      {:person p
                                       :claim {:by :email :hash (seam/hash-of-email the-seam email)}
                                       :invited-by :system
                                       :at now
                                       :ends (+ now (long (:invitation-ms (seam/numbers-of the-seam))))
                                       :op-id (UUID/randomUUID)})))
        _ (check "A runtime that is given no key for addresses, or a text that is none, opens nothing and says so."
                 (= (repeat 3 {:could-not :open-the-seam :why :no-email-key})
                    (mapv (fn [k] (main/start {:cluster cluster :origin url :stand-in the-stand-in :email-key k}))
                          [nil "" "a short one"])))
        before (main/start {:cluster cluster :origin url :stand-in the-stand-in :email-key drive/email-key})
        invited (invite-email (:the-seam before) waiting-id (:email waiting))
        _ ((:stop before))
        started (main/start {:cluster cluster :origin url :stand-in the-stand-in :email-key (credential/make-secret)})
        served (main/serve! started "127.0.0.1" port)]
    (try
      (let [entered (drive/sign-in url owner)
            turned-away (drive/sign-in url waiting)
            anew (invite-email (:the-seam started) waiting-id (:email waiting))
            in (drive/sign-in url waiting)
            second-person (invite-email (:the-seam started) second-id (:email owner))]
        (check "What a lost key costs: through a copy with another key, a person who has entered signs in as herself, since her account is matched by its number; an invitation that waited under the first key lets nobody in until it is made again, for the same person; and an address that stands under the first key can be invited as another person."
               (and (= person (:person entered))
                    (= {:invited waiting-id} invited) (= 403 (:status turned-away))
                    (= {:invited waiting-id} anew) (= waiting-id (:person in))
                    (= {:invited second-id} second-person) (not= person second-id))
               [(dissoc entered :cookie) (:status turned-away) invited anew (dissoc in :cookie) second-person]))
      (finally
        (jetty/stop! served)
        ((:stop started))))))

(defn- owner-lifecycle-checks
  "Runs the setup expiry, renewal, post-entry no-op, page-session privacy,
  Auth depot privacy, and lost-key checks on a cluster of their own so the
  first owner's road (b) deploy lock and no-session page checks stay isolated
  from `checks/run!`."
  []
  (let [cluster (main/in-process-cluster)
        the-stand-in (stand-in/make)
        copy (fn [numbers]
               (let [port (free-port)
                     url (str "http://localhost:" port)
                     started (main/start {:cluster cluster :email-key drive/email-key :origin url :stand-in the-stand-in :numbers numbers})]
                 (assoc started :url url :served (main/serve! started "127.0.0.1" port))))
        a (copy nil)
        b (copy nil)
        c (copy checks/short-numbers)
        owner {:sub "1000009" :email "owner@example.com" :name "Late Owner"}
        owner-id (UUID/randomUUID)
        owner-keys (first-acts/new-keys)]
    (try
      (let [done (sign-in/setup! (:the-seam c) {:email (:email owner) :person owner-id :keys owner-keys :way :google})
            _ (Thread/sleep (+ 500 (max 0 (- (long (or (:ends done) 0)) (System/currentTimeMillis)))))
            late (drive/sign-in (:url a) owner)
            again (sign-in/setup! (:the-seam c) {:email (:email owner) :person owner-id :keys owner-keys :way :google})
            in-time (drive/sign-in (:url b) owner)
            after-in (sign-in/setup! (:the-seam c) {:email (:email owner) :person owner-id :keys owner-keys :way :google})
            other {:sub "1000010" :email (:email owner) :name "Not the Owner"}
            stranger (drive/sign-in (:url a) other)]
        (check "The first person who comes after the setup's invitation is over is turned away as not invited, and the setup run again with her id and keys invites her anew: she then enters as that id."
               (and (= owner-id (:person done)) (= 403 (:status late))
                    (= (:person done) (:person again)) (< (long (:ends done)) (long (:ends again)))
                    (= (:person done) (:person in-time)))
               [done (dissoc late :body) again (dissoc in-time :cookie)])
        (check "The setup run again with her id and keys after she has entered writes no invitation: it says that she has entered, none waits under her email, and another account of her address is turned away as not invited."
               (and (= (:person done) (:person after-in)) (true? (:entered? after-in)) (nil? (:ends after-in))
                    (= 403 (:status stranger)))
               [after-in (dissoc stranger :body)])
        (page-session-checks cluster (:url b) in-time)
        (what-auth-holds-checks cluster owner other)
        (lost-key-checks cluster the-stand-in owner (:person done)))
      (finally
        (doseq [copy [a b c]]
          (try (jetty/stop! (:served copy)) (catch Throwable _ nil))
          (try ((:stop copy)) (catch Throwable _ nil)))
        (try (.close ^Closeable cluster) (catch Throwable _ nil))))))

(defn -main
  "Runs the proof, prints the counts, and ends the process with a status."
  [& _]
  (let [cluster (main/in-process-cluster)
        the-stand-in (stand-in/make)
        copy (fn [numbers]
               (let [port (free-port)
                     url (str "http://localhost:" port)
                     started (main/start {:cluster cluster :email-key drive/email-key :origin url
                                          :stand-in the-stand-in :numbers numbers :allow-visitors? true})]
                 (assoc started :url url :served (main/serve! started "127.0.0.1" port))))
        a (copy nil)
        b (copy nil)
        c (copy checks/short-numbers)]
    (try
      (check "Three copies of the runtime open over one store and one Auth."
             (not-any? :could-not [a b c]) (keep :could-not [a b c]))
      (check "A store that is not born is told so: it has no base, and `way-in` refuses entry."
             (and (false? (sign-in/born? (:the-seam a)))
                  (= {:could-not :find-a-way-in :why :no-owner} (sign-in/way-in (:the-seam a)))))
      (let [first-id (UUID/randomUUID)
            first-keys (first-acts/new-keys)
            done (sign-in/setup! (:the-seam a) {:email (:email first-person) :person first-id :keys first-keys :way :google})
            again (sign-in/setup! (:the-seam b) {:email (:email first-person) :person first-id :keys first-keys :way :google})
            other (sign-in/setup! (:the-seam b) {:email (:email first-person) :person (UUID/randomUUID)
                                                 :keys (first-acts/new-keys) :way :google})]
        (check "The setup sends the base's five first acts (road (b)) and invites the first person; the store is then born and the way in is open for every copy."
               (and (= first-id (:person done))
                    (= :born (:base done))
                    (= (repeat 5 :accepted) (:acts done))
                    (true? (sign-in/born? (:the-seam b)))
                    (nil? (sign-in/way-in (:the-seam b))))
               done)
        (check "The setup run again with the same person and keys, through another copy, gets the same five accepted answers and keeps the invitation's first end; run with another person and keys, the base's deploy lock refuses it before Auth is touched."
               (and (= (:person done) (:person again))
                    (= :born (:base again))
                    (= (repeat 5 :accepted) (:acts again))
                    (= (:ends done) (:ends again)) (< (System/currentTimeMillis) (long (:ends done)))
                    (= :write-her-sign-in (:could-not other)) (= :make-the-base (:at other)))
               [done again other]))
      (checks/run! {:a (:url a) :b (:url b) :c (:url c)
                    :tag "one"
                    :first first-person
                    :left (fn []
                            {:live-reads (reduce + (map (fn [copy] (:live-reads (read-path/open-count (:read-path copy)))) [a b c]))
                             :watched (reduce + (map (fn [copy] (standing/watched (:standing copy))) [a b c]))})})
      (owner-lifecycle-checks)
      (check "The proof ran to its end without a throw." true)
      (catch Throwable t
        (check "The proof ran to its end without a throw." false (str t))
        (.printStackTrace t))
      (finally
        (doseq [copy [a b c]]
          (try (jetty/stop! (:served copy)) (catch Throwable _ nil))
          (try ((:stop copy)) (catch Throwable _ nil)))
        (try (.close ^Closeable cluster) (catch Throwable _ nil))))
    (finish)))
