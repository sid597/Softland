(ns softland.runtime.command-review-proof
  "The proof of what the review of 26 November 2026 found in the command
  line: a command with an argument left out, a file that is edited and sent
  again, the exit status, and the command line's own word for a program
  that is not signed in. One command, from the repository root:

    clojure -M:runtime -m softland.runtime.command-review-proof

  The command line runs as `command_proof.clj` runs it, through that file's
  own helpers: a process of its own for each command, against one copy of
  the runtime on Rama's in-process cluster. The parts that need no runtime
  are `command_pure_proof.clj`.

  State. A cluster that is thrown away at the end; folders for the command
  line's files, under the JVM's temporary folder."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.command.client :as client]
            [softland.command.main]
            [softland.runtime.attacks.harness :as h]
            [softland.runtime.command-proof]
            [softland.runtime.drive :as drive]
            [softland.runtime.permissions :as perm]
            [softland.wire.proof :refer [check finish]])
  (:import [java.io File]
           [java.nio.file Files]
           [java.nio.file.attribute FileAttribute]))

(def ^:private started @#'softland.runtime.command-proof/started)
(def ^:private ended @#'softland.runtime.command-proof/ended)
(def ^:private soft @#'softland.runtime.command-proof/soft)
(def ^:private wait-for @#'softland.runtime.command-proof/wait-for)
(def ^:private sign-in! @#'softland.runtime.command-proof/sign-in!)

(defn- value-at
  "Reads one place with the command line. Gives the value there."
  [home e k]
  (get-in (soft home "read" e k) [:out :place :value]))

(defn- seen
  "Takes what a command ended with. Gives its status and what it printed."
  [run]
  (select-keys run [:exit :out]))

(defn- an-argument-left-out
  [{:keys [home]}]
  (let [wrote (soft home "write" ":chair-7" ":colour" ":green")
        before (value-at home ":chair-7" ":colour")
        slip (soft home "write" ":chair-7" ":colour")
        after (value-at home ":chair-7" ":colour")
        nowhere (soft (io/file home "no-sign-in") "write" ":chair-7" ":colour")
        bad-give (soft (io/file home "no-sign-in") "give" ":agent.x" ":some-lane" "bogus")]
    (check "`write e k` with the value left out ends with 2 and says that the command could not be read; the place still reads as it did before."
           (and (= 0 (:exit wrote)) (= :green before)
                (= 2 (:exit slip)) (= :read-the-command (:could-not (:out slip)))
                (= :green after))
           {:before before :slip (seen slip) :after after})
    (let [no-lane (soft home "write" ":chair-7" ":colour" ":red" "--lane")
          no-such-flag (soft home "write" ":chair-7" ":colour" ":red" "--lain" ":another-lane")
          not-its-flag (soft home "read" ":chair-7" ":colour" "--stands-on" (str (java.util.UUID/randomUUID)))
          still (value-at home ":chair-7" ":colour")]
      (check "`write e k v --lane` with the lane left out, and `write e k v --lain l` with a flag that no command takes, each end with 2 and say that the command could not be read, with the flag: neither is written into her own lane, and the place still reads as it did. `read e k --stands-on p`, a flag that `read` does not take, ends with 2 too."
             (and (= [2 2 2] (mapv :exit [no-lane no-such-flag not-its-flag]))
                  (= [[:read-the-command :flag-with-no-value "--lane"] [:read-the-command :flag-not-known "--lain"]
                      [:read-the-command :flag-not-known "--stands-on"]]
                     (mapv (fn [run] ((juxt :could-not :why :at) (:out run))) [no-lane no-such-flag not-its-flag]))
                  (= :green still))
             {:no-lane (seen no-lane) :no-such-flag (seen no-such-flag) :not-its-flag (seen not-its-flag) :still still}))
    (let [open-brace (soft home "write" ":review-note" ":body" "{:a 1")
          nothing-there (:out (soft home "read" ":review-note" ":body"))
          a-word (soft home "write" ":review-note" ":body" "oak")
          word-there (value-at home ":review-note" ":body")
          words (soft home "write" ":review-note" ":body" "hello world")
          words-there (value-at home ":review-note" ":body")
          a-map (soft home "write" ":review-note" ":body" "{:a 1}")
          map-there (value-at home ":review-note" ":body")]
      (check "`write e k {:a 1`, a map with its brace left open, ends with 2 and says that the value does not read: nothing is stored at the place. A bare word and words that are no EDN are stored as the text that was typed, and the map with its brace closed as the map."
             (and (= 2 (:exit open-brace))
                  (= [:read-the-command :value-does-not-read "v"] ((juxt :could-not :why :at) (:out open-brace)))
                  (= :no-fact-given (get-in nothing-there [:place :holds]))
                  (= [0 "oak"] [(:exit a-word) word-there])
                  (= [0 "hello world"] [(:exit words) words-there])
                  (= [0 {:a 1}] [(:exit a-map) map-there]))
             {:open-brace (seen open-brace) :nothing-there nothing-there :a-word word-there :words words-there :a-map map-there}))
    (check "A command with an argument left out, and `give` with an unknown third argument, are turned away before the sign-in is looked for: in a home that holds no sign-in each ends with 2."
           (and (= [2 2] [(:exit nowhere) (:exit bad-give)])
                (= :read-the-command (:could-not (:out nowhere)))
                (= [:read-the-command :argument-not-known "bogus"] ((juxt :could-not :why :at) (:out bad-give))))
           {:nowhere (seen nowhere) :bad-give (seen bad-give)})))

(defn- a-file-edited-and-sent-again
  [{:keys [home hello lane]}]
  (let [file (io/file home "review-acts.edn")
        perm-id (perm/lent-at-yes hello lane)
        act (fn [n v] (pr-str {:version 1 :lane lane :place [:part lane] :stands-on [perm-id]
                               :facts [{:e :review-shelf :k (keyword (str "slot-" n)) :v v}]}))
        _ (spit file (str/join "\n" [(act 0 0) (act 1 1) (act 2 2)]))
        first-run (soft home "send" (.getPath file))
        _ (spit file (str/join "\n" [(act 0 0) (act 1 :edited) (act 2 2)]))
        second-run (soft home "send" (.getPath file))
        results (fn [run] (:results (:out run)))
        answers (fn [run] (mapv :answer (results run)))
        triples (fn [run] (mapv (juxt :act-id :digest :answer) (results run)))
        slot-1 (value-at home ":review-shelf" ":slot-1")]
    (check "A file of three acts is sent, one act of it is edited so that the count stays, and it is sent again: the edited act is written, and reads back."
           (and (= 0 (:exit first-run)) (= 0 (:exit second-run))
                (every? (fn [answer] (= :accepted (:answer answer))) (answers second-run))
                (= :edited slot-1))
           {:first (:out first-run) :second (:out second-run) :slot-1 slot-1})
    (check "The two acts that were not edited are sent under the picks that they had: each gets in the second run the act-id, digest and answer that it got in the first, so the store took neither twice, while the edited act gets a new pick and act-id."
           (and (= 3 (count (triples first-run)) (count (triples second-run)))
                (= (get (triples first-run) 0) (get (triples second-run) 0))
                (= (get (triples first-run) 2) (get (triples second-run) 2))
                (not= (get (triples first-run) 1) (get (triples second-run) 1)))
           {:first (triples first-run) :second (triples second-run)})
    (let [journal (io/file (str (.getPath file) ".sent.edn"))
          _ (spit journal "{:sent [broken")
          broken-run (soft home "send" (.getPath file))]
      (check "A journal on disk that cannot be read ends `send` with 1, leaves the journal untouched, and sends no act under fresh picks."
             (and (= 1 (:exit broken-run))
                  (= :run-the-command (:could-not (:out broken-run)))
                  (= "{:sent [broken" (slurp journal)))
             {:broken-run (seen broken-run) :journal (slurp journal)}))))

(defn- a-file-sent-again-in-another-session
  [{:keys [home hello lane]}]
  (let [file (io/file home "review-acts-two.edn")
        perm-id (perm/lent-at-yes hello lane)
        _ (spit file (str/join "\n" (for [n (range 2)]
                                      (pr-str {:version 1 :lane lane :place [:part lane] :stands-on [perm-id]
                                               :facts [{:e :review-crate :k (keyword (str "slot-" n)) :v n}]}))))
        first-run (soft home "send" (.getPath file))
        fresh (soft home "new-session")
        second-run (soft home "send" (.getPath file))
        results (fn [run] (:results (:out run)))]
    (check "A file that is sent, and sent again after `new-session`, goes under the same picks and gets its first answers: an act names no session, so the acts of the second run are the acts that the store took in the first, each result carries the act-id and the digest of the first run and the answer that it had, and the run ends with 0."
           (and (= 0 (:exit first-run)) (= 0 (:exit fresh)) (= 0 (:exit second-run))
                (not= (:session (:out fresh)) (:session hello))
                (= 2 (count (results first-run)) (count (results second-run)))
                (every? (fn [result] (= :accepted (get-in result [:answer :answer]))) (results first-run))
                (= (map (juxt :act-id :digest :answer) (results first-run))
                   (map (juxt :act-id :digest :answer) (results second-run))))
           {:first (seen first-run) :new-session (seen fresh) :second (seen second-run)})))

(defn- the-exit-status
  [{:keys [home url cookie ^File file]}]
  (let [no-home (io/file home "she-says-no")
        process (started no-home ["sign-in" "--url" url])
        err (.getErrorStream process)
        shown (StringBuilder.)
        code (wait-for (fn []
                         (while (pos? (.available err)) (.append shown (char (.read err))))
                         (second (re-find #"code: ([A-Z0-9]{4}-[A-Z0-9]{4})" (str shown))))
                       60000)
        _ (when code (drive/yes url cookie code {:say "no"}))
        said-no (ended process)]
    (check "`sign-in` ends with 3 when she says no at the page, and prints the runtime's own form, `{:state :no}`."
           (and code (= 3 (:exit said-no)) (= {:state :no} (:out said-no)))
           (seen said-no)))
  (let [word {:could-not :reach-the-runtime :said "the proof's own word, for a watch that could not be sent"}
        got (with-redefs [client/watch (fn [& _] word)]
              (let [running (future (#'softland.command.main/run "watch" [":lamp-2" ":lit" "--as" (.getPath file)]))
                    got (deref running 20000 :still-waiting)]
                (future-cancel running)
                got))]
    (check "When the library gives a word that holds `:could-not` for a watch, `watch` gives that word as its result and does not wait for the watch's end. The command runs here inside the proof, signed in against the runtime, with the library's `watch` replaced by one that gives the word."
           (= word got)
           got)))

(defn- not-signed-in
  [{:keys [home]}]
  (let [empty-home (io/file home "no-sign-in")
        who (soft empty-home "who")
        fresh (soft empty-home "new-session")]
    (check "A command in a home that holds no sign-in ends with 1 and says the command line's own word, `:find-a-credential`; `new-session` there does the same."
           (and (= [1 1] [(:exit who) (:exit fresh)])
                (= [:find-a-credential :find-a-credential] [(:could-not (:out who)) (:could-not (:out fresh))]))
           [(seen who) (seen fresh)])))

(defn -main
  "Runs the proof, prints the counts, and ends the process with a status."
  [& _]
  (h/with-cluster
    (fn [{:keys [cluster stand-in]}]
      (let [copy (h/start-copy! {:cluster cluster :stand-in stand-in})
            url (:url copy)
            home (.toFile (Files/createTempDirectory "softland-command-review-proof" (make-array FileAttribute 0)))]
        (try
          (h/setup-first-person! copy)
          (let [cookie (:cookie (drive/sign-in url h/first-person))
                signed (sign-in! home url cookie nil)
                with {:home home :url url :cookie cookie :file (io/file home "sign-in.edn")
                      :hello (:out signed) :lane (:own-lane (:out signed))}]
            (an-argument-left-out with)
            (a-file-edited-and-sent-again with)
            (a-file-sent-again-in-another-session with)
            (the-exit-status with)
            (not-signed-in with))
          (check "The proof ran to its end without a throw." true)
          (catch Throwable t
            (check "The proof ran to its end without a throw." false (str t))
            (.printStackTrace t))
          (finally
            (h/stop-copy! copy))))))
  (finish))
