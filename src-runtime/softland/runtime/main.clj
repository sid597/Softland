(ns softland.runtime.main
  "The program: the runtime as one command. It opens a Rama cluster, the
  store's two clients and Auth's, the seam, and the faces, and serves them.

  Two commands:

    serve   start the runtime and stay. Until the base has its owner and a
            live sign-in way of this runtime's, it takes no sign-in and no
            act from anyone (`softland.runtime.seam/way-in`)
    setup   a deployment's birth: the base's first acts, which its first
            owner sends at deploy with keys of hers, then her invitation
            (`softland.runtime.sign-in/setup!`), and end

  The arguments, each with its value after it but the flags:

    --conductor host       the cluster whose conductor is at that host.
                           Left out: Rama's in-process cluster, whose store
                           is thrown away when the program ends
    --conductor-port n     the conductor's port, when it is not Rama's own
    --port n               the port to listen on; 8500 when left out
    --host address         the address to listen on; 127.0.0.1 when left out
    --origin text          this runtime's origin as a browser names it;
                           http://localhost:<port> when left out
    --google-client-id id  Google's client id, for the sign-in button; or
                           the environment's SOFTLAND_GOOGLE_CLIENT_ID
    --stand-in-google      a flag: sign-in through a stand-in for Google,
                           with which anybody signs in as any account
    --thrown-away          a flag: says that the cluster at --conductor
                           holds nothing that is kept. The stand-in starts
                           on a conductor's cluster only with it
    --first-person-email a the email of the first person's account, for
                           `setup`, and for `serve` on the in-process
                           cluster, which is born at each start
    --person uuid          for `setup`: her person id, made before any
                           sign-in; left out, a new one. Her invitation ends
                           after the seam's `:invitation-ms`, seven days;
                           when she comes later, setup run again invites
                           her anew
    --key-out path         for `setup`: the file to which her active
                           private key is written, with her person id and
                           her spare's public half. Made new, readable by
                           its owner alone; a path that nobody else reads,
                           such as a root-owned one or a USB stick, never
                           in git and never in Softland. It is no default:
                           on a conductor's cluster setup ends without it.
                           A run again with the same file sends the same
                           acts. The spare's private half is printed once,
                           to be put away apart; it is kept nowhere
    --sign-in-way word     the word of the base's sign-in way that this
                           runtime is: `setup` adds the way under it, and
                           `serve` stamps each act with the id of the live
                           way of that word. `google` when left out; one
                           leading `:` (e.g. `:google`) is stripped, and
                           any value that is not a valid store id keyword
                           is refused before opening `--key-out` or sending
                           any act
    --trusted-proxy a,b    the addresses of the proxies in front of the
                           runtime whose `X-Forwarded-For` is believed for
                           the pace of sign-ins
    --allow-visitors       a flag: accept unauthenticated `/line` upgrades
                           as visitors. Off by default (returns HTTP 401)
                           until a part is given to everyone
    --max-connections n    Jetty concurrent connection limit (default 2000)
    --http-idle-ms n       plain HTTP connector idle timeout in ms (default
                           30000; WebSocket idle stays 60000)
    --max-pongs-waiting n  in-flight WebSocket pong cap per socket (default 16)
    --<number> n           any of the seam's numbers by its name, such as
                           --secret-ms or --max-watches-per-connection
                           (`softland.runtime.seam/default-numbers`), for a
                           proof that cannot wait a week

  The key for addresses. `SOFTLAND_EMAIL_KEY`, in the environment and no
  argument, since a program's arguments can be read by others on its
  machine: 43 characters of base64url, 32 random bytes, under which an
  address is hashed before Auth is handed it
  (`softland.runtime.seam/email-hash`). `setup` and every copy that serves
  one cluster need the same one; each prints eight characters by which they
  can be told to be the same. It is kept apart from the backups of Rama's
  data, which it is there to protect, and nothing in Rama can give it back.
  On a conductor's cluster the program ends without one. On the in-process
  cluster, which is thrown away, it makes one for itself. To make one:

    openssl rand -base64 32 | tr '+/' '-_' | tr -d '='

  Her keys on the in-process cluster. Its store is thrown away, so `serve`
  there makes her keys in memory and writes none, unless `--key-out` is
  given.

  A runtime does not serve a store that is not born. On a conductor's
  cluster `serve` ends with a line that says to run `setup`: making the
  base by itself would turn a store that lost its data into a new, empty
  one without a word. On the in-process cluster, which is new at each
  start, `serve` runs the setup itself.

  The stand-in and a kept store. With the stand-in anybody who reaches the
  runtime signs in as any account that is invited. So it does not start on
  a conductor's cluster unless the opener says, with `--thrown-away`, that
  nothing there is kept: the proofs of the runtime run on such a cluster."
  (:require [clojure.string :as str]
            [com.rpl.rama :as rama]
            [com.rpl.rama.test :as rtest]
            [softland.auth.client :as auth]
            [softland.auth.module :as auth-module]
            [softland.runtime.google :as google]
            [softland.runtime.first-acts :as first-acts]
            [softland.runtime.google-stand-in :as stand-in]
            [softland.runtime.http :as http]
            [softland.runtime.jetty :as jetty]
            [softland.runtime.seam :as seam]
            [softland.runtime.sign-in :as sign-in]
            [softland.runtime.standing :as standing]
            [softland.store.door :as door]
            [softland.store.module :as store]
            [softland.store.read-path :as read-path]
            [softland.wire.credential :as credential])
  (:import [java.io Closeable]
           [java.util UUID]
           [org.eclipse.jetty.server Server]))

(def ^:private takes-a-value
  (into #{"--port" "--host" "--origin" "--conductor" "--conductor-port" "--google-client-id"
          "--first-person-email" "--person" "--trusted-proxy" "--key-out" "--sign-in-way"
          "--max-connections" "--http-idle-ms" "--max-pongs-waiting"}
        (map (fn [k] (str "--" (name k))))
        (keys seam/default-numbers)))

(defn- arguments
  [args]
  (loop [args args got {}]
    (if-let [[flag & more] (seq args)]
      (cond
        (contains? #{"--stand-in-google" "--thrown-away" "--allow-visitors"} flag)
        (recur more (assoc got (keyword (subs flag 2)) true))

        (contains? takes-a-value flag)
        (recur (rest more) (assoc got (keyword (subs flag 2)) (first more)))

        :else (recur more got))
      got)))

(defn start
  "`:cluster` is a cluster handle of Rama's on which the modules `Store` and
  `Auth` run. `:read-path` and `:standing` are given for a proof that
  counts what is left open; `:stop` closes what this call opened. When a
  part could not be opened, or `:email-key` is no key for addresses, it
  gives a map that holds `:could-not`, and nothing is left open. It writes
  nothing."
  [{:keys [cluster origin google stand-in trusted-proxies email-key numbers way-word allow-visitors?]}]
  (if-not (seam/email-key? email-key)
    seam/no-email-key
    (let [module (rama/get-module-name store/Store)
          ;; the door's one read on a lane's task: the base point a send is
          ;; stamped with, and the base's live ways, from which the seam
          ;; makes each send's sign-in outcome
          door-query (try (rama/foreign-query cluster module "door-read")
                          (catch Throwable t
                            (when (instance? InterruptedException t)
                              (.interrupt (Thread/currentThread)))
                            {:could-not :find-the-module
                             :module module
                             :query "door-read"
                             :threw (.getName (class t))
                             :said (.getMessage t)}))]
      (if (and (map? door-query) (:could-not door-query))
        door-query
        (let [door-read (fn [lane] (rama/foreign-invoke-query door-query lane))
              the-door (door/open cluster module {:base-point (seam/base-point-reader door-read)})
              the-read-path (read-path/open cluster (rama/get-module-name store/Store))
              the-auth (auth/open cluster (rama/get-module-name auth-module/Auth))
              word (some (fn [x] (when (and (map? x) (:could-not x)) x)) [the-door the-read-path the-auth])]
          (if word
            (do (when-not (and (map? the-auth) (:could-not the-auth)) (auth/close! the-auth))
                word)
            (let [the-standing (standing/open the-auth)
                  the-seam (seam/open {:door the-door :read-path the-read-path :auth the-auth
                                       :standing the-standing :email-key email-key :numbers numbers
                                       :door-read door-read :way-word way-word})
                  options (http/options-of
                           {:the-seam the-seam
                            :origin origin
                            :stand-in stand-in
                            :trusted-proxies trusted-proxies
                            :allow-visitors? allow-visitors?
                            :google (when (and google (not stand-in))
                                      {:client-id (:client-id google)
                                       :issuers google/issuers
                                       :keys-fn (fn [] (google/fetch-keys google/keys-url))})})]
              {:the-seam the-seam
               :read-path the-read-path
               :standing the-standing
               :options options
               :handler (http/handler options)
               :accept (fn [request] (http/accept options request))
               :stop (fn []
                       (seam/close! the-seam)
                       (standing/close! the-standing)
                       (auth/close! the-auth)
                       nil)})))))))

(defn in-process-cluster
  "The store's module and Auth, each with four tasks on two threads. The
  cluster is closed with `.close`, and what it holds is thrown away then."
  []
  (let [cluster (rtest/create-ipc)]
    (rtest/launch-module! cluster store/Store {:tasks 4 :threads 2})
    (rtest/launch-module! cluster auth-module/Auth {:tasks 4 :threads 2})
    cluster))

(defn serve!
  ([started host port] (serve! started host port nil))
  ([{:keys [the-seam handler accept]} host port opts]
   (jetty/serve (merge {:the-seam the-seam :handler handler :line-path "/line" :accept accept
                        :host host :port port}
                       opts))))

(defn proxy-warning
  "When `origin` starts with `https://` and `trusted-proxies` is empty,
  returns a loud warning line; nil otherwise. The runtime speaks plain HTTP
  itself, so an `https://` origin means a reverse proxy sits in front;
  without `--trusted-proxy`, every client shares the proxy's address and 30
  posts in 10 s from any stranger lock everyone out of signing in."
  [origin trusted-proxies]
  (when (and (str/starts-with? (str origin) "https://")
             (empty? trusted-proxies))
    (str "WARNING: --origin is " origin " (HTTPS) with no --trusted-proxy set. "
         "Behind a reverse proxy, every request appears from the proxy's address, so 30 posts in 10 s "
         "from any stranger will lock everyone out of signing in (HTTP 429). "
         "Pass --trusted-proxy <proxy-address> (e.g. 127.0.0.1) and configure the proxy to set X-Forwarded-For.")))

(defn- end!
  [status line]
  (println line)
  (System/exit status))

(defn- uuid-of
  [text]
  (try (some-> text UUID/fromString) (catch Throwable _ nil)))

(defn email-key-for
  "The key for addresses that a start takes: `given`, the environment's, or
  nil. Gives {:email-key k}, or {:end line} with what to tell whoever
  started the program; the line holds nothing of a text that was given."
  [given conductor]
  (cond
    (seam/email-key? given) {:email-key given}
    (seq given) {:end "SOFTLAND_EMAIL_KEY is set and is no key: it must be 43 characters of base64url."}
    conductor {:end (str "Set SOFTLAND_EMAIL_KEY, the key under which addresses are hashed: the one that this "
                         "deployment has, or, for a new deployment, one that you make with "
                         "`openssl rand -base64 32 | tr '+/' '-_' | tr -d '='` and keep apart from the backups of its data.")}
    :else {:email-key (credential/make-secret)}))

(defn way-word-of
  "Parses `--sign-in-way` into a valid store id keyword
  (`first-acts/valid-way?`), stripping at most one leading `:` so both
  `google` and `:google` become `:google`. Gives `{:way kw}` or `{:end line}`."
  [given]
  (if (nil? given)
    {:way :google}
    (let [raw (str given)
          stripped (if (str/starts-with? raw ":") (subs raw 1) raw)
          kw (when (seq stripped)
               (let [slash (.indexOf stripped "/")]
                 (if (neg? slash)
                   (keyword stripped)
                   (let [ns-part (subs stripped 0 slash)
                         nm-part (subs stripped (inc slash))]
                     (when (and (seq ns-part) (seq nm-part))
                       (keyword ns-part nm-part))))))]
      (if (first-acts/valid-way? kw)
        {:way kw}
        {:end (str "Invalid --sign-in-way " (pr-str raw)
                   ": must be a valid Softland id keyword (for example `google` or `:google`).")}))))

(defn -main
  [& args]
  (let [[command & more] args
        {:keys [port host origin conductor conductor-port google-client-id stand-in-google thrown-away
                first-person-email person trusted-proxy key-out sign-in-way allow-visitors
                max-connections http-idle-ms max-pongs-waiting] :as given} (arguments more)
        {way-word :way way-end :end} (way-word-of sign-in-way)
        numbers (into {} (keep (fn [k] (when-let [n (some-> (get given k) parse-long)] [k n])))
                      (keys seam/default-numbers))
        jetty-opts (cond-> {}
                     (some-> max-connections parse-long) (assoc :max-connections (parse-long max-connections))
                     (some-> http-idle-ms parse-long) (assoc :http-idle-ms (parse-long http-idle-ms))
                     (some-> max-pongs-waiting parse-long) (assoc :max-pongs-waiting (parse-long max-pongs-waiting)))
        trusted-proxies (when (seq trusted-proxy)
                          (set (remove str/blank? (map str/trim (str/split trusted-proxy #",")))))
        port (or (some-> port parse-long) 8500)
        origin (or origin (str "http://localhost:" port))
        client-id (or google-client-id (System/getenv "SOFTLAND_GOOGLE_CLIENT_ID"))
        {:keys [email-key end]} (email-key-for (System/getenv "SOFTLAND_EMAIL_KEY") conductor)]
    (when-not (contains? #{"serve" "setup"} command)
      (end! 2 "Say what to do: serve, or setup."))
    (when way-end
      (end! 2 way-end))
    (when (and stand-in-google conductor (not thrown-away))
      (end! 2 (str "The stand-in for Google signs anybody in as any account that is invited. It starts on a "
                   "conductor's cluster only when you say that nothing there is kept: add --thrown-away, "
                   "or leave out --stand-in-google.")))
    (when end
      (end! 2 end))
    (let [cluster (if conductor
                    (rama/open-cluster-manager (cond-> {"conductor.host" conductor}
                                                 conductor-port (assoc "conductor.port" (parse-long conductor-port))))
                    (in-process-cluster))
          started (start {:cluster cluster
                          :origin origin
                          :google (when (seq client-id) {:client-id client-id})
                          :stand-in (when stand-in-google (stand-in/make))
                          :trusted-proxies trusted-proxies
                          :allow-visitors? allow-visitors
                          :email-key email-key
                          :numbers numbers
                          :way-word way-word})
          close! (fn [] (when-not (:could-not started) ((:stop started))) (.close ^Closeable cluster))]
      (when (:could-not started)
        (.close ^Closeable cluster)
        (end! 1 (str "The runtime could not start: " (pr-str started))))
      (when conductor
        (println (str "Addresses are hashed under the key whose mark is " (seam/email-key-mark email-key) ".")))
      (let [the-seam (:the-seam started)
            ;; her person id and keys: from the file of an earlier run, or
            ;; new, written to --key-out before any act is sent
            hers (fn []
                   (cond
                     (and (nil? key-out) conductor)
                     (do (close!)
                         (end! 2 (str "Setup needs --key-out: the file to which her active private key is written. "
                                      "Give a path that nobody else reads, such as a root-owned one or a USB stick.")))

                     (nil? key-out)
                     {:person (or (uuid-of person) (UUID/randomUUID)) :keys (first-acts/new-keys) :way way-word}

                     :else
                     (let [[outcome got] (first-acts/read-keys key-out)]
                       (cond
                         (= :ok outcome)
                         (if (or (and person (not= (uuid-of person) (:person got))) (not= way-word (:way got)))
                           (do (close!) (end! 2 (str "The file at --key-out is of person " (:person got) " and the way "
                                                     (name (:way got)) "; run setup again with those, or with another file.")))
                           got)

                         (= :unsafe-file-permissions got)
                         (do (close!) (end! 2 "The file at --key-out has group or other permission bits set; fix its mode (chmod 600) before running setup."))

                         (= :not-a-file-of-her-keys got)
                         (do (close!) (end! 2 "The file at --key-out is there and holds no keys of a first owner; nothing was written."))

                         (= :no-file got)
                         (let [p (or (uuid-of person) (UUID/randomUUID))
                               ks (first-acts/new-keys)
                               [written why] (first-acts/write-keys! key-out p ks way-word)]
                           (if (= :ok written)
                             (do (println (str "Her active key is in " key-out ". Her spare key, printed this once and kept nowhere: "
                                               "put it away apart, on paper or a USB stick, before anything else."))
                                 (println (str "  spare private key (PKCS#8, hex): " (first-acts/private-text (:private (:spare ks)))))
                                 {:person p :keys ks :way way-word})
                             (do (close!) (end! 1 (str "Her keys could not be written to --key-out: " (name why) "; nothing was sent.")))))

                         :else
                         (do (close!) (end! 2 (str "The file at --key-out could not be read: " (name got) "; nothing was written.")))))))
            setup! (fn []
                     (when-not (and first-person-email (str/includes? first-person-email "@"))
                       (close!)
                       (end! 2 "Setup needs the first person's account: --first-person-email a@b."))
                     (when (and person (nil? (uuid-of person)))
                       (close!)
                       (end! 2 "Setup's --person must be a UUID."))
                     (let [{:keys [person keys way]} (hers)
                           done (sign-in/setup! the-seam {:email first-person-email :person person :keys keys :way way})]
                       (if (:could-not done)
                         (do (close!)
                             (end! 1 (str "The setup did not end: " (pr-str done)
                                          " Run it again with the same --key-out: it sends the same acts.")))
                         (println (str "Setup: the first person is " (:person done)
                                       ". Her first acts: " (str/join ", " (map name (:acts done)))
                                       (when-let [ends (:ends done)]
                                         (str ". She signs in before " (java.time.Instant/ofEpochMilli (long ends))
                                              "; later, her sign-in is turned away as not invited, and this command, run again, invites her anew"))
                                       (when (:entered? done)
                                         ". She has entered: no invitation waits under her email, and this run wrote none")
                                       ". The base: " (name (:base done)) ".")))))]
        (case command
          "setup"
          (do (setup!) (close!) (System/exit 0))

          "serve"
          (let [born (sign-in/born? the-seam)]
            (cond
              (and (map? born) (:could-not born))
              (do (close!) (end! 1 (str "The store could not be read: " (pr-str born))))

              (and (false? born) conductor)
              (do (close!)
                  (end! 1 (str "This store is not born: it has no base. Run `setup` once for a new deployment. "
                               "If this deployment held data before, it has lost it: restore it, and do not set it up anew.")))

              (false? born) (setup!))
            (when-let [shut (sign-in/way-in the-seam)]
              (println (str "Nobody signs in and no act is taken until the base has its owner and a live sign-in way "
                            "of the word " (name way-word) ": " (pr-str shut))))
            (let [{:keys [^Server server]} (serve! started host port jetty-opts)]
              (when-let [warn (proxy-warning origin trusted-proxies)]
                (println warn))
              (println (str "Softland's runtime listens on " origin
                            (if conductor
                              (str ", on the cluster whose conductor is at " conductor ".")
                              ", on an in-process cluster: its store is thrown away when this program ends.")))
              (when stand-in-google
                (println "It runs with a stand-in for Google: anybody who reaches it signs in as any account that is invited."))
              (when-not (or stand-in-google (seq client-id))
                (println "No way to sign in is set: give --google-client-id, or --stand-in-google."))
              (.join server))))))))
