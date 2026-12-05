(ns x1.line
  "The program's line to a runtime: sign in as an agent of a stand-in person,
  make lanes, open a run, lend to it, send facts as acts within the store's
  limits, and read back. Speaks through the command line's library
  (`softland.command.client`) and the proofs' driver
  (`softland.runtime.drive`), in one JVM.

  A `line` is a map {:url :agent (connection as the agent) :hello
  :credential :home}. A `run` is {:conn :who :session}."
  (:require [clojure.edn :as edn]
            [clojure.java.io :as io]
            [softland.command.client :as client]
            [softland.runtime.drive :as drive]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.text :as text]
            [softland.wire.words :as wire])
  (:import [java.security MessageDigest]
           [java.util UUID]))

;; ------------------------------------------------------------------ helpers

(defn sha256-hex
  [^String s]
  (let [d (.digest (MessageDigest/getInstance "SHA-256") (.getBytes s "UTF-8"))]
    (apply str (map #(format "%02x" (bit-and % 0xff)) d))))

(defn value-bytes
  "The bytes of a value as the store counts them: the UTF-8 of its one text
  (`softland.store.door.text`)."
  [v]
  (text/utf8-count (text/text v)))

(defn now-ms [] (System/currentTimeMillis))

(defn text-of [x] (text/text x))

;; ------------------------------------------------------------------ sign-in

(defn sign-in!
  "Signs the first person in through the stand-in's form, asks for a
  program's sign-in as an agent, says her yes, and keeps the credential in
  `home`/x1-credential.edn. A credential already kept is used as it is."
  [url home agent-name]
  (let [file (io/file home "x1-credential.edn")]
    (if (.isFile file)
      (edn/read-string (slurp file))
      (let [her (drive/sign-in url {:sub "1001" :email "first@example.com" :name "First Person"})
            _ (when-not (:cookie her) (throw (ex-info "her sign-in was not taken" her)))
            got (drive/program url (str "the agent \"" agent-name "\" of experiment x1")
                               (fn [code] (drive/yes url (:cookie her) code {:agent agent-name :see true :write true})))]
        (when-not (:credential got) (throw (ex-info "the program was not signed in" got)))
        (.mkdirs (io/file home))
        (spit file (pr-str {:url url :credential (:credential got)}))
        {:url url :credential (:credential got)}))))

(defn open-line
  [url home agent-name]
  (let [{:keys [credential]} (sign-in! url home agent-name)
        conn (client/connect {:url url :credential credential})
        _ (when (:could-not conn) (throw (ex-info "could not connect" conn)))
        hello (client/hello conn)]
    (when (:could-not hello) (throw (ex-info "no hello" hello)))
    {:url url :home home :credential credential :agent conn :hello hello}))

(defn say!
  ([conn word] (client/say conn word 90000))
  ([conn word wait-ms] (client/say conn word wait-ms)))

(defn make-lane!
  "Gives {:made lane :permission uuid} as the runtime said it."
  [line {:keys [builds-on marked-keys]}]
  (let [got (say! (:agent line) (cond-> {:word :make-lane :uuid (UUID/randomUUID)}
                                  (seq builds-on) (assoc :builds-on (vec builds-on))
                                  (seq marked-keys) (assoc :marked-keys (set marked-keys))))]
    (when-not (:made got) (throw (ex-info "the lane was not made" got)))
    got))

(defn open-run!
  "Opens a session beside the agent's, connects in it: that connection acts
  as the run `:run.<session>`."
  [line model]
  (let [opened (say! (:agent line) {:word :open-session :driven-by {:kind :model :model model}})
        _ (when-not (:open opened) (throw (ex-info "no session" opened)))
        conn (client/connect {:url (:url line) :credential (:credential line) :session (:open opened)})
        _ (when (:could-not conn) (throw (ex-info "could not connect the run" conn)))
        hello (client/hello conn)]
    {:conn conn :hello hello :session (:open opened) :who (keyword (str "run." (:open opened)))}))

(defn lend!
  "The agent lends seeing and writing in `lane` to its run, under the
  permission that the making gave it. Gives the run's permission id."
  [line run {:keys [made permission]}]
  (let [agent-who (:who (:hello line))
        perm-id (UUID/randomUUID)
        act {:version 1 :who agent-who :lane made :permission permission
             :facts [{:e perm-id
                      :k declaration/permission-key
                      :v {:holder (:who run)
                          :allows {:see true :write :all}
                          :covers [:default-group made]
                          :given-by agent-who
                          :under permission
                          :lent-from permission}}]}
        got (say! (:agent line) {:word :send :act act :act-id (UUID/randomUUID) :wait-ms 30000})]
    (when-not (= :accepted (get-in got [:answer :answer]))
      (throw (ex-info "the lend was not taken" got)))
    perm-id))

(defn lane-for-run!
  "Makes a lane and lends it to the run. Gives {:lane :permission (the
  run's) :made (the runtime's answer)}."
  [line run opts]
  (let [made (make-lane! line opts)
        perm (lend! line run made)]
    {:lane (:made made) :permission perm :made made :opts opts}))

;; ------------------------------------------------------------------ acts

(def max-facts declaration/max-facts)
(def max-value-bytes declaration/max-value-bytes)

(defn fact-weight
  "What a fact adds to an act's count of bytes (`max-act-bytes`): its value's
  text, and the who and permission that its row holds."
  [fact who-perm-bytes]
  (+ (if (contains? fact :v) (value-bytes (:v fact)) 0) who-perm-bytes))

(defn over-limit?
  "A fact whose value is over the store's limit on one value under a plain
  key."
  [fact]
  (and (contains? fact :v) (some? (:v fact)) (> (value-bytes (:v fact)) max-value-bytes)))

(defn pack
  "Takes groups of facts (each group the facts of one thing or one file, kept
  together when they fit), gives a vector of fact vectors, each one act: at
  most `max-facts` facts and at most a budget of bytes. A fact over the
  limit on one value goes alone in its act."
  [groups {:keys [budget who-perm-bytes] :or {budget (- declaration/max-act-bytes (* 1024 1024)) who-perm-bytes 160}}]
  (let [acts (transient [])
        cur (volatile! [])
        cur-bytes (volatile! 0)
        flush! (fn [] (when (seq @cur) (conj! acts @cur)) (vreset! cur []) (vreset! cur-bytes 0))]
    (doseq [group groups]
      (let [{big true small false} (group-by over-limit? group)
            ws (map #(fact-weight % who-perm-bytes) small)
            gbytes (reduce + 0 ws)]
        (doseq [f big] (conj! acts [f]))
        (when (seq small)
          (if (and (<= (+ (count @cur) (count small)) max-facts) (<= (+ @cur-bytes gbytes) budget))
            (do (vswap! cur into small) (vswap! cur-bytes + gbytes))
            (do (flush!)
                (doseq [[f w] (map vector small ws)]
                  (when (or (>= (count @cur) max-facts) (> (+ @cur-bytes w) budget)) (flush!))
                  (vswap! cur conj f) (vswap! cur-bytes + w)))))))
    (flush!)
    (persistent! acts)))

(defn act-log-line
  "One line of the log of acts."
  [lane act-id facts answer]
  {:lane lane :act-id act-id :facts (count facts)
   :bytes (reduce + 0 (map #(if (contains? % :v) (value-bytes (:v %)) 0) facts))
   :sha256 (sha256-hex (text/text facts))
   :answer answer})

(defn- word-batches
  "Acts into `:send-all` words: at most `max-acts-of-one-word` acts, and a
  frame under the wire's bound."
  [acts]
  (let [bound (- wire/max-frame-bytes (* 2 1024 1024))]
    (loop [acts acts out [] cur [] cur-bytes 0]
      (if-let [[a & more] (seq acts)]
        (let [b (+ 512 (reduce + 0 (map #(+ 200 (if (contains? % :v) (value-bytes (:v %)) 0)) (:facts (:act a)))))]
          (if (and (seq cur) (or (>= (count cur) wire/max-acts-of-one-word) (> (+ cur-bytes b) bound)))
            (recur more (conj out cur) [a] b)
            (recur more out (conj cur a) (+ cur-bytes b))))
        (cond-> out (seq cur) (conj cur))))))

(defn- answer-again
  "Asks the door for an answer that did not come in the wait."
  [run act-id digest]
  (loop [n 0]
    (let [got (say! (:conn run) {:word :answer :act-id act-id :digest digest :wait-ms 30000})]
      (if (and (< n 10) (or (= :nothing-yet got) (= :nothing-yet (:answer got)) (:could-not got)))
        (recur (inc n))
        got))))

(defn send-facts!
  "Sends `acts` (a vector of fact vectors) as the run into the lane, under
  the run's permission. Gives a vector of log lines, one per act, in order,
  each with the answer whole. `log!` is called with each line as it comes."
  [run {:keys [lane permission]} acts & [{:keys [log!] :or {log! (fn [_])}}]]
  (let [made (mapv (fn [facts]
                     {:act {:version 1 :who (:who run) :lane lane :permission permission :facts facts}
                      :act-id (UUID/randomUUID)})
                   acts)]
    (vec
     (mapcat
      (fn [batch]
        (let [got (say! (:conn run) {:word :send-all :acts batch :wait-ms 60000} 180000)
              results (:results got)]
          (when-not results (throw (ex-info "send-all gave no results" {:got got})))
          (when (< (count results) (count batch))
            (throw (ex-info "send-all stopped before its end" {:got (last results) :tried (count results) :of (count batch)})))
          (mapv (fn [{:keys [act act-id]} result]
                  (let [answer (if (and (map? (:answer result)) (contains? (:answer result) :answer))
                                 result
                                 (assoc result :answer (answer-again run (:act-id result) (:digest result))))
                        line (act-log-line lane act-id (:facts act) answer)]
                    (log! line)
                    line))
                batch results)))
      (word-batches made)))))

(defn verdict [log-line] (get-in log-line [:answer :answer :answer]))
(defn reason [log-line] (get-in log-line [:answer :answer :reason]))

;; ------------------------------------------------------------------ reads

(defn read!
  "One read, once, as the run, through `lanes` (nearest first)."
  [run lanes asks]
  (say! (:conn run) {:word :read :query {:asks asks :asker (:who run) :lanes (vec lanes)}}))

(defn entity [run lanes e] (read! run lanes [:entity e]))
(defn place [run lanes e k] (read! run lanes [:place e k]))
(defn points-at [run lanes k v] (read! run lanes [:points-at k v]))

(defn- uuid-bound
  [^String hex-prefix lo?]
  (let [s (apply str hex-prefix (repeat (- 32 (count hex-prefix)) (if lo? "0" "f")))]
    (UUID/fromString (str (subs s 0 8) "-" (subs s 8 12) "-" (subs s 12 16) "-" (subs s 16 20) "-" (subs s 20 32)))))

(defn- too-large? [got] (and (map? got) (:could-not got)))

(defn whole-lanes
  "Every place of the lanes whose entity is a UUID, by ranges of the UUID's
  text cut by its first hex digits; a range that the read path calls too
  large is cut again. Gives {:places [place-answer ...] :reads n :words
  [what a read said in place of an answer]}. A run of reads: no read gives a
  lane whole."
  [run lanes]
  (let [places (transient []) reads (volatile! 0) words (transient [])]
    (letfn [(walk [prefix]
              (let [got (read! run lanes [:range [(uuid-bound prefix true)] [(uuid-bound prefix false)]])]
                (vswap! reads inc)
                (cond
                  (and (too-large? got) (< (count prefix) 6))
                  (doseq [h "0123456789abcdef"] (walk (str prefix h)))

                  (too-large? got) (conj! words {:prefix prefix :said got})

                  :else (do (doseq [p (:places got)] (conj! places p))
                            (when (seq (:left-out got)) (conj! words {:prefix prefix :left-out (:left-out got)}))))))]
      (doseq [h "0123456789abcdef"] (walk (str h)))
      {:places (persistent! places) :reads @reads :words (persistent! words)})))

(def acts-page
  "How many acts one read of a lane's acts asks for. 1,000 (the read path's
  own bound) was refused for a lane of pass C, arm K:
  `{:could-not :reach-the-store :threw CallbackException}`; 100 is not."
  100)

(defn acts-of
  "A lane's acts from a stamp on, all of them, by pages."
  [run lane from]
  (loop [from from out []]
    (let [got (read! run [lane] [:acts from acts-page])
          acts (:acts got)]
      (if (or (:could-not got) (empty? acts))
        (if (:could-not got) (conj out {:word got}) out)
        (let [nxt (:next got)]
          (if (and nxt (> nxt from))
            (recur nxt (into out acts))
            (into out acts)))))))
