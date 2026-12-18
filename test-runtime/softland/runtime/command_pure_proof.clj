(ns softland.runtime.command-pure-proof
  "The proof of the command line's parts that need no runtime: how each
  command is typed, which plain arguments and flags it takes, under which
  pick an act of a file is sent, that a file sent again after a crash of
  the command line gets its first answers, which files and which journals
  are not sent and stay as they were, that the disk holds a kept file
  before it takes the old one's name, the row that a retract writes, what
  an act stands on when
  nothing is named, that no caller writes or reads an act id of the form
  before, the exit status of a result, and what the
  library posts while a program waits to be signed in. One command, from
  the repository root:

    clojure -M:runtime -m softland.runtime.command-pure-proof

  It calls private functions of `softland.command.main` through their vars,
  with values that the proof makes. What the command line does with them as
  a program, against a runtime, is `command_review_proof.clj`. The library's
  sign-in is run against a stand-in that this proof starts, which keeps
  every body that is posted to it.

  State. A port of this machine's loopback address, for the stand-in, until
  the check of the sign-in is done; and directories of the system's
  temporary files, each with a file of acts and its journal, which the
  process removes when it ends."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [softland.command.client :as client]
            [softland.command.main]
            [softland.store.act :as act]
            [softland.store.door.additions :as additions]
            [softland.store.door.ids :as ids]
            [softland.wire.acts :as acts]
            [softland.wire.credential :as credential]
            [softland.wire.frame :as frame]
            [softland.wire.proof :refer [check finish]])
  (:import [com.sun.net.httpserver HttpExchange HttpHandler HttpServer]
           [java.net InetAddress InetSocketAddress]
           [java.nio.charset StandardCharsets]
           [java.util UUID]))

(defn- command
  "Calls a private function of the command line by its name. A name that
  the command line does not hold gives `:no-such-function`, so that the
  sentence fails and the run goes on."
  [name & args]
  (if-let [f (ns-resolve 'softland.command.main name)]
    (apply f args)
    :no-such-function))

;; ------------------------------------------------- how a command is typed

(def ^:private as-typed
  "Each command with as many plain arguments as it takes, and the flag that
  it cannot go without, before them."
  [["sign-in"] ["who"] ["held"] ["write" ":chair-7" ":colour" ":green"] ["read" ":chair-7" ":colour"]
   ["entity" ":chair-7"] ["raised" "--lanes" ":s,:d" ":chair-7" ":colour"]
   ["watch" ":chair-7" ":colour"] ["send" "acts.edn"] ["give" "a-who" "a-lane" "see"] ["invite"]
   ["agent" "new" "importer"] ["agent" "end" "a-uuid"] ["under"] ["end-sign-in" "a-uuid"]
   ["replace-secret"] ["new-session"] ["lane" "new"] ["run" "new"] ["run" "end" "0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11"]
   ["sign-out"]])

(def ^:private how-each-is-typed
  "How each command is typed, written out here a second time as literals,
  beside the command line's one list of its commands: a change of a
  command's arguments or flags is made in two places on purpose."
  ["sign-in [--url address] [--agent name]"
   "who"
   "held [--lane id] [--run id]"
   "write e k v [--lane id] [--part id] [--stands-on id] [--run id]; a retract is typed with the value nil"
   "read e k [--lane id | --lanes id,id] [--part id] [--run id]"
   "entity e [--lane id | --lanes id,id] [--part id] [--run id]"
   "raised e k --lanes id,id [--part id] [--run id]; not built: reading an act back comes after act 1"
   "watch e k [--lane id] [--part id] [--run id]"
   "send file [--run id]"
   "give who lane see|act [--part id] [--stands-on id] [--run id]"
   "invite [--email address]"
   "agent new name [--out file]"
   "agent end uuid"
   "under"
   "end-sign-in uuid"
   "replace-secret"
   "new-session [--model name]"
   "lane new [--builds-on id,id] [--marked-keys key,key] [--stands-on id] [--run id]"
   "run new [--model name]"
   "run end id"
   "sign-out"])

(defn- argument-checks []
  (let [read (fn [[name & args]] (command 'read-command name args))
        left-to-run? (fn [typed] (let [got (read typed)] (and (map? got) (fn? (:does got)) (not (contains? got :could-not)))))
        not-read (fn [typed] (let [got (read typed)] (when (and (map? got) (= :read-the-command (:could-not got))) got)))
        not-read? (fn [[name :as typed]] (str/starts-with? (str (:said (not-read typed))) name))
        why (fn [typed] (select-keys (not-read typed) [:why :at]))
        commands @(ns-resolve 'softland.command.main 'commands)]
    (check "The command line's one list of its commands gives, for each, how it is typed, and each line is the one that this proof holds: the plain arguments by name, then the flags that the command takes beside `--as`, each with the name of its value."
           (= how-each-is-typed (mapv (fn [[named]] (command 'typed named)) commands))
           (mapv (fn [[named]] (command 'typed named)) commands))
    (check "Each entry of that list holds a function that does the command and says what the command does."
           (every? (fn [[_ entry]] (and (fn? (:does entry)) (string? (:says entry)) (vector? (:args entry)))) commands))
    (check "Each command that is typed with its own number of plain arguments is left to run: sign-in 0, who 0, held 0, write 3, read 2, entity 1, raised 2 beside its lanes, watch 2, send 1, give 3, invite 0, agent new 1, agent end 1, under 0, end-sign-in 1, replace-secret 0, new-session 0, lane new 0, run new 0, run end 1, sign-out 0."
           (every? left-to-run? as-typed)
           (remove left-to-run? as-typed))
    (check "Each of them typed with one plain argument more, or with one fewer where it takes any, is not run: the result says that the command could not be read, and how the command is typed."
           (every? not-read? (concat (map (fn [typed] (conj typed "one-more")) as-typed)
                                     (map pop (filter next as-typed))))
           (remove not-read? (concat (map (fn [typed] (conj typed "one-more")) as-typed)
                                     (map pop (filter next as-typed)))))
    (check "A `--flag value` pair is no plain argument: `write e k v --lane l --stands-on p` is left to run, and `write e k --lane l` is not."
           (and (left-to-run? ["write" ":e" ":k" ":v" "--lane" "l" "--stands-on" "p"])
                (not-read? ["write" ":e" ":k" "--lane" "l"]))
           [(read ["write" ":e" ":k" ":v" "--lane" "l" "--stands-on" "p"]) (read ["write" ":e" ":k" "--lane" "l"])])
    (check "`write e k` with the value left out is not run, and what it says names how a retract is typed: the value nil."
           (and (not-read? ["write" ":e" ":k"]) (str/includes? (:said (read ["write" ":e" ":k"])) "nil"))
           (read ["write" ":e" ":k"]))
    (check "The value that is typed `nil` is read as nil, so `write e k nil` is the retract."
           (and (= [:ok nil] (command 'value-of "nil")) (left-to-run? ["write" ":e" ":k" "nil"])
                (= [:e :k nil] (:rest (read ["write" ":e" ":k" "nil"]))))
           [(command 'value-of "nil") (read ["write" ":e" ":k" "nil"])])
    (let [texts ["oak" "hello world" "it's" "oak}" "a/b/c" "-" "+x" ""]
          values [[":green" :green] ["12" 12] ["-5" -5] ["1.50" 1.5] ["{:a 1}" {:a 1}] ["#{1 2}" #{1 2}] ["[1 [2]]" [1 [2]]]
                  ["\"3 chairs\"" "3 chairs"] ["true" true]
                  ["0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11" (UUID/fromString "0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11")]
                  ["#uuid \"0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11\"" (UUID/fromString "0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11")]]
          broken ["{:a 1" "[1 2" "(1" "#{1" "\"open" ":a :b" ":" "#no-such-tag 1" "3 chairs" "1.2.3" "12O" "-5x" "\\no-such-character"]
          of (fn [typed] (command 'value-of typed))]
      (check "Plain words stay text: a bare word, words that are no EDN, a word with an apostrophe, with a stray brace at its end or with two slashes, a sign alone, and nothing at all are each the text that was typed."
             (= (mapv (fn [typed] [:ok typed]) texts) (mapv of texts))
             (mapv of texts))
      (check "What is typed as EDN writes a value is that value: a keyword, a number, a negative one, a decimal, a map, a set, a vector, a text in quotes, true, and a UUID typed bare or as EDN writes one."
             (= (mapv (fn [[_ value]] [:ok value]) values) (mapv (comp of first) values))
             (mapv (comp of first) values))
      (check "A value that begins as data and does not read as one EDN form is no text: a map, a vector, a list or a set left open, a string left open, two keywords, a colon alone, a tag that EDN does not know, a number followed by words, a number with two points or a letter in it, and a character that is none. Each begins as a map, a vector, a list, a set or a tagged form, a string, a keyword, a number or a character does."
             (every? (fn [typed] (= :no (first (of typed)))) broken)
             (mapv (juxt identity of) broken)))
    (check "`write e k v` with a value that begins as data and does not read is not run, and the result names the argument and says how a text is typed; the same for a lane that does not read, by its flag. Before, `{:a 1` with its brace left open was stored as the text `{:a 1`."
           (and (= [{:why :value-does-not-read :at "v"} {:why :value-does-not-read :at "--lane"}]
                   (mapv why [["write" ":note" ":body" "{:a 1"] ["write" ":note" ":body" "oak" "--lane" "[:l"]]))
                (not-read? ["write" ":note" ":body" "{:a 1"])
                (str/includes? (:said (read ["write" ":note" ":body" "{:a 1"])) "in quotes"))
           [(read ["write" ":note" ":body" "{:a 1"]) (read ["write" ":note" ":body" "oak" "--lane" "[:l"])])
    (check "A command's function is handed each value read and each text as it was typed: of `write :e :k 12 --lane :l --as {f` the entity, the key, the number and the lane as values, and the file's name as text; of `agent new {x --out [y` and `send {acts`, which take texts, the texts."
           (= [{:flags {:lane :l :as "{f"} :rest [:e :k 12]} {:flags {:out "[y"} :rest ["{x"]} {:flags {} :rest ["{acts"]}]
              (mapv (fn [typed] (dissoc (read typed) :does))
                    [["write" ":e" ":k" "12" "--lane" ":l" "--as" "{f"] ["agent" "new" "{x" "--out" "[y"] ["send" "{acts"]]))
           (mapv (fn [typed] (dissoc (read typed) :does))
                 [["write" ":e" ":k" "12" "--lane" ":l" "--as" "{f"] ["agent" "new" "{x" "--out" "[y"] ["send" "{acts"]]))
    (check "A key is typed as an entity is, as an id: of `write :chair-7 0b0b0b0b-0000-4000-8000-00000000000b oak` the function is handed a UUID as the key, and a fact of that entity, that key and that value is one that the store's form takes; a key typed as a bare word is a text, which the form does not take as a key."
           (let [[e k v] (:rest (read ["write" ":chair-7" "0b0b0b0b-0000-4000-8000-00000000000b" "oak"]))
                 [_ word _] (:rest (read ["write" ":chair-7" "colour" "oak"]))]
             (and (= (UUID/fromString "0b0b0b0b-0000-4000-8000-00000000000b") k)
                  (act/has-shape? :row {:e e :k k :v v})
                  (= "colour" word)
                  (not (act/has-shape? :row {:e e :k word :v v}))))
           (read ["write" ":chair-7" "0b0b0b0b-0000-4000-8000-00000000000b" "oak"]))
    (check "A flag whose value is left out is not run, and the result names the flag: `write e k v --lane`, which would be written into her own lane; `new-session --model`; and `write e k v --lane --as file`, where the next thing typed is another flag."
           (= [{:why :flag-with-no-value :at "--lane"} {:why :flag-with-no-value :at "--model"} {:why :flag-with-no-value :at "--lane"}]
              (mapv why [["write" ":e" ":k" ":v" "--lane"] ["new-session" "--model"] ["write" ":e" ":k" ":v" "--lane" "--as" "file"]]))
           (mapv why [["write" ":e" ":k" ":v" "--lane"] ["new-session" "--model"] ["write" ":e" ":k" ":v" "--lane" "--as" "file"]]))
    (check "A flag that the command does not take is not run, and the result names the flag: one that no command takes, `write e k v --lain l`; one that another command takes, `who --lane l` and `read e k --stands-on p`; one that the other command of two words takes, `agent end uuid --out file`; and one that stands last with no value after it, `who --help`."
           (= [{:why :flag-not-known :at "--lain"} {:why :flag-not-known :at "--lane"} {:why :flag-not-known :at "--stands-on"}
               {:why :flag-not-known :at "--out"} {:why :flag-not-known :at "--help"}]
              (mapv why [["write" ":e" ":k" ":v" "--lain" "l"] ["who" "--lane" "l"] ["read" ":e" ":k" "--stands-on" "p"]
                         ["agent" "end" "a-uuid" "--out" "file"] ["who" "--help"]]))
           (mapv why [["write" ":e" ":k" ":v" "--lain" "l"] ["who" "--lane" "l"] ["read" ":e" ":k" "--stands-on" "p"]
                      ["agent" "end" "a-uuid" "--out" "file"] ["who" "--help"]]))
    (check "`give who lane what` with a third argument that is neither `see` nor `act` could not be read, before anything is connected."
           (= {:why :argument-not-known :at "bogus"} (why ["give" "a-who" "a-lane" "bogus"]))
           (read ["give" "a-who" "a-lane" "bogus"]))
    (check "A flag that is given twice is not run: of `write e k v --lane a --lane b` the command line cannot say which lane is meant."
           (= {:why :flag-given-twice :at "--lane"} (why ["write" ":e" ":k" ":v" "--lane" "a" "--lane" "b"]))
           (why ["write" ":e" ":k" ":v" "--lane" "a" "--lane" "b"]))
    (check "Every command takes `--as file`, before or after its plain arguments."
           (every? left-to-run? (concat (map (fn [typed] (into typed ["--as" "a-file"])) as-typed)
                                        (map (fn [[name & args]] (into [name "--as" "a-file"] args)) as-typed)))
           (remove left-to-run? (concat (map (fn [typed] (into typed ["--as" "a-file"])) as-typed)
                                        (map (fn [[name & args]] (into [name "--as" "a-file"] args)) as-typed))))
    (check "A command that the command line does not know, also with a flag after it, and no command at all, could not be read, and the result names the commands, each once; `agent` with a word that is neither `new` nor `end`, or with none, says how the two commands of `agent` are typed, `run` with none how its two are, and `lane` with none how `lane new` is."
           (let [names "sign-in, who, held, write, read, entity, raised, watch, send, give, invite, agent, under, end-sign-in, replace-secret, new-session, lane, run, sign-out"
                 agents "agent new name [--out file] | agent end uuid"
                 runs "run new [--model name] | run end id"
                 lanes "lane new [--builds-on id,id] [--marked-keys key,key] [--stands-on id] [--run id]"]
             (= [{:could-not :read-the-command :why :command-not-known :said names}
                 {:could-not :read-the-command :why :command-not-known :said names}
                 {:could-not :read-the-command :why :command-not-known :said names}
                 {:could-not :read-the-command :why :command-not-known :said agents}
                 {:could-not :read-the-command :why :command-not-known :said agents}
                 {:could-not :read-the-command :why :command-not-known :said runs}
                 {:could-not :read-the-command :why :command-not-known :said lanes}]
                [(read ["fly" "away"]) (read ["bogus" "--lane"]) (read [nil]) (read ["agent" "rename" "importer"]) (read ["agent"])
                 (read ["run"]) (read ["lane"])]))
           [(read ["fly" "away"]) (read ["bogus" "--lane"]) (read [nil]) (read ["agent" "rename" "importer"]) (read ["agent"])
            (read ["run"]) (read ["lane"])])
    (let [session (UUID/fromString "0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11")
          typed-as ["0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11" ":run.0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11"
                    "run.0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11"]
          not-a-run ["a-run" ":agent.0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11" ":run.a-run"]]
      (check "A run is named by its session's UUID, typed bare or as `run new` prints the run, `:run.<uuid>`, or as `run.<uuid>`: `run end` and the `--run` of a command are each handed the UUID. Anything else typed there is not run, and the result names the argument or the flag."
             (and (every? (fn [typed] (= {:flags {} :rest [session]} (dissoc (read ["run" "end" typed]) :does))) typed-as)
                  (every? (fn [typed] (= {:flags {:run session} :rest [:e :k :v]} (dissoc (read ["write" ":e" ":k" ":v" "--run" typed]) :does)))
                          typed-as)
                  (every? (fn [typed] (= [:argument-not-known typed] ((juxt :why :at) (read ["run" "end" typed])))) not-a-run)
                  (every? (fn [typed] (= [:argument-not-known "--run"] ((juxt :why :at) (read ["held" "--run" typed])))) not-a-run))
             (mapv (fn [typed] [(read ["run" "end" typed]) (read ["held" "--run" typed])]) (concat typed-as not-a-run))))
    (check "A command that could not be read is not run: `run` gives the same result as the reading, and calls no command's function."
           (= (read ["write" ":e" ":k" ":v" "--lane"]) (command 'run "write" [":e" ":k" ":v" "--lane"]))
           (command 'run "write" [":e" ":k" ":v" "--lane"]))))

;; ------------------------------------------------------------ a list of lanes

(def ^:private a-uuid
  (UUID/fromString "0d6ffa10-3c2e-4b9e-9a55-0f2f3c1b2a11"))

(defn- lanes-checks []
  (let [read (fn [[name & args]] (command 'read-command name args))
        why (fn [typed] (let [got (read typed)] (when (map? got) (select-keys got [:could-not :why :at]))))
        not-read (fn [why at] {:could-not :read-the-command :why why :at at})
        lanes-typed (str ":near," a-uuid ",:far")]
    (check "`--lanes a,b,c` is read as a list of lanes in the order typed, nearest first, each read as a value as `--lane` is: of `read :e :k --lanes :near,<uuid>,:far` and of `entity :e` with the same flag, the function is handed the keyword, the UUID and the keyword."
           (= (repeat 2 [:near a-uuid :far])
              (map (fn [typed] (get-in (read typed) [:flags :lanes]))
                   [["read" ":e" ":k" "--lanes" lanes-typed] ["entity" ":e" "--lanes" lanes-typed]]))
           (mapv read [["read" ":e" ":k" "--lanes" lanes-typed] ["entity" ":e" "--lanes" lanes-typed]]))
    (check "A list of lanes one of which begins as data and does not read is not run, and the result names `--lanes`."
           (= (not-read :value-does-not-read "--lanes") (why ["read" ":e" ":k" "--lanes" ":a,[:b"]))
           (read ["read" ":e" ":k" "--lanes" ":a,[:b"]))
    (check "`--lane` and `--lanes` together are not run: of `read` and `entity` the command line cannot say which lanes are meant. The result names the second of the two as it was typed."
           (= [(not-read :flags-not-together "--lanes") (not-read :flags-not-together "--lanes")
               (not-read :flags-not-together "--lane")]
              (mapv why [["read" ":e" ":k" "--lane" ":a" "--lanes" ":a,:b"] ["entity" ":e" "--lane" ":a" "--lanes" ":a,:b"]
                         ["read" ":e" ":k" "--lanes" ":a,:b" "--lane" ":a"]]))
           (mapv why [["read" ":e" ":k" "--lane" ":a" "--lanes" ":a,:b"] ["read" ":e" ":k" "--lanes" ":a,:b" "--lane" ":a"]]))
    (check "`raised e k` with no `--lanes` is not run, since it has no lane to hold the others against, and the result names `--lanes`; `raised` takes no `--lane`."
           (= [(not-read :flag-not-given "--lanes") (not-read :flag-not-known "--lane")]
              (mapv why [["raised" ":e" ":k"] ["raised" ":e" ":k" "--lane" ":a"]]))
           (mapv why [["raised" ":e" ":k"] ["raised" ":e" ":k" "--lane" ":a"]]))
    (check "`points-at` and `acts` are no commands now: the read path of act 1 answers neither (`R5/C-callers.md`, part C2), so each could not be read, as a command the command line does not know."
           (= [:command-not-known :command-not-known]
              (mapv (comp :why read) [["points-at" ":colour" ":green"] ["acts" "0" "5"]]))
           (mapv read [["points-at" ":colour" ":green"] ["acts" "0" "5"]]))))

;; -------------------------------------------------- reads on a stand-in line

(defn- on-a-stand-in-line
  "Runs a command as typed with the line stood in for: `with-line` hands the
  command the hello given and no connection, and the library's `say` keeps
  each word that the command says and answers it with `answer`, a function
  of the word. Gives {:said [each word] :result what the command gave}."
  [hello answer [name & args]]
  (let [said (atom [])
        say (fn ([_ word] (swap! said conj word) (answer word))
              ([_ word _] (swap! said conj word) (answer word)))
        line (fn ([_ f] (f nil hello)) ([_ f _] (f nil hello)))]
    (with-redefs-fn {(ns-resolve 'softland.command.main 'with-line) line
                     #'client/say say}
      (fn [] (let [result (command 'run name args)] {:said @said :result result})))))

(defn- read-checks []
  (let [who (keyword (str "agent." (UUID/randomUUID)))
        own (UUID/randomUUID)
        hello {:who who :root (UUID/randomUUID) :sign-in (UUID/randomUUID) :session (UUID/randomUUID) :own-lane own}
        nothing (fn [_] {:lanes [] :left-out []})
        said (fn [typed] (:said (on-a-stand-in-line hello nothing typed)))
        read-of (fn [asks through] {:word :read :query {:asks asks :asker who :through through}})]
    (check "Each read says one word, a read of facts as this program, in the read path's form: `read e k` asks [:place e k] and `entity e` [:entity e], through each lane of `--lanes` in its order, or the one lane of `--lane`, or, with neither, her own lane; each lane with its part, the part of `--part` or the tools' default part, the one whose id is the lane's (law 34: a read names its part)."
           (= [[(read-of [:place :chair-7 :colour] [[:near :near] [:far :far]])] [(read-of [:entity :chair-7] [[:near :near] [:far :far]])]
               [(read-of [:place :chair-7 :colour] [[own own]])] [(read-of [:entity :chair-7] [[:l :l]])]
               [(read-of [:place :chair-7 :colour] [[:l :p]])] [(read-of [:entity :chair-7] [[:near :p] [:far :p]])]]
              (mapv said [["read" ":chair-7" ":colour" "--lanes" ":near,:far"] ["entity" ":chair-7" "--lanes" ":near,:far"]
                          ["read" ":chair-7" ":colour"] ["entity" ":chair-7" "--lane" ":l"]
                          ["read" ":chair-7" ":colour" "--lane" ":l" "--part" ":p"] ["entity" ":chair-7" "--lanes" ":near,:far" "--part" ":p"]]))
           (mapv said [["read" ":chair-7" ":colour" "--lanes" ":near,:far"] ["read" ":chair-7" ":colour" "--lane" ":l" "--part" ":p"]]))
    (check "`held` asks what one lane answers, what this program holds there, as itself: [:held who] of `--lane` or her own lane."
           (= [[{:word :read :query {:asks [:held who] :asker who :lane own}}]
               [{:word :read :query {:asks [:held who] :asker who :lane :l}}]]
              (mapv said [["held"] ["held" "--lane" ":l"]]))
           (mapv said [["held"] ["held" "--lane" ":l"]]))
    (let [{:keys [said result]} (on-a-stand-in-line hello nothing ["raised" ":chair-7" ":colour" "--lanes" ":s,:d1"])]
      (check "`raised` is not built: reading an act back comes after act 1 (`R5/ACT-1-CUT.md`). It says so, asks nothing, throws nothing, and gives 1."
             (and (= [] said)
                  (= [:run-the-command :not-built-yet [:chair-7 :colour]] ((juxt :could-not :why :place) result))
                  (= 1 (command 'status-of result)))
             [said result]))))

;; --------------------------------------------------------------- the journal

(defn- journal-checks []
  (let [her (UUID/randomUUID)
        agent (UUID/randomUUID)
        journal (fn [who entries acts] (command 'journal-of who entries acts (fn [] (UUID/randomUUID))))
        act (fn [n] {:version 1 :facts [{:e :shelf :k (keyword (str "slot-" n)) :v n}]})
        acts [(act 0) (act 1) (act 2)]
        first-run (journal her nil acts)
        picks (:picks first-run)
        whole? (fn [got n] (and (= n (count (:picks got))) (every? uuid? (:picks got))))]
    (check "A file that is sent for the first time gets a pick for each act, each its own, and the journal keeps for each act who sent it, the act as the file holds it and its pick, in the file's order."
           (and (whole? first-run 3) (= 3 (count (set picks)))
                (= (:sent first-run) (mapv (fn [a u] {:who her :act a :pick u}) acts picks)))
           first-run)
    (let [again (journal her (:sent first-run) acts)]
      (check "The same file sent again by the same who gives the same picks, and the journal to keep is the one that was kept."
             (and (whole? again 3) (= picks (:picks again)) (= (:sent first-run) (:sent again)))
             again))
    (let [edited (journal her (:sent first-run) [(act 0) (act 7) (act 2)])]
      (check "When one act of a file is edited and the count stays, the edited act gets a new pick, the other acts keep theirs, and the entry of the act that the file holds no more is dropped."
             (and (whole? edited 3)
                  (= [(picks 0) (picks 2)] [((:picks edited) 0) ((:picks edited) 2)])
                  (not (contains? (set picks) ((:picks edited) 1)))
                  (= [(act 0) (act 7) (act 2)] (mapv :act (:sent edited))))
             edited))
    (let [turned (journal her (:sent first-run) [(act 2) (act 0) (act 1)])]
      (check "Acts in another order keep their picks: a pick belongs to its act and not to the act's place in the file."
             (and (whole? turned 3) (= [(picks 2) (picks 0) (picks 1)] (:picks turned)))
             turned))
    (let [twice (journal her nil [(act 0) (act 0)])
          twice-again (journal her (:sent twice) [(act 0) (act 0)])
          thrice (journal her (:sent twice) [(act 0) (act 0) (act 0)])]
      (check "Two equal acts in one file are two acts and take two picks; sent again they keep the two, and a third equal act gets a new one."
             (and (whole? twice 2) (= 2 (count (set (:picks twice))))
                  (= (:picks twice) (:picks twice-again))
                  (whole? thrice 3) (= (:picks twice) (subvec (:picks thrice) 0 2))
                  (not (contains? (set (:picks twice)) ((:picks thrice) 2))))
             [twice twice-again thrice]))
    (let [as-agent (journal agent (:sent first-run) acts)
          her-again (journal her (:sent as-agent) acts)]
      (check "The same acts sent by another who get new picks, the journal keeps both whos' entries, and when the first who sends the file again her acts keep their first picks."
             (and (whole? as-agent 3) (empty? (filter (set picks) (:picks as-agent)))
                  (= #{her agent} (set (map :who (:sent as-agent))))
                  (= picks (:picks her-again)))
             [as-agent her-again]))
    (let [own (UUID/randomUUID)
          got (journal her nil [(assoc (act 0) :pick own) (act 1)])
          again (journal her (:sent got) [(assoc (act 0) :pick own) (act 1)])]
      (check "An act of the file that holds its own pick keeps it, and the journal keeps it; sent again, both acts keep their picks."
             (and (whole? got 2) (= own (first (:picks got))) (= (:picks got) (:picks again)))
             [got again]))))

;; ------------------------------------------ a file sent again after a crash

(defn- a-store
  "A stand-in for the runtime and the store behind it, for the acts of a
  `:send-all`. Each act is prepared as the door prepares it
  (`softland.store.door.additions/prepared`), which makes its act id from
  who, lane and pick, and its digest. The first act under an act id is
  taken, and its answer says how many acts were taken when it came; an act
  under an id that is taken gets that first answer, or `:not-mine` when its
  digest differs. `crash` is :before, :after or nil: whether the command
  line's process ends before the store took the acts, after it took them
  and before their answers came back, or not at all."
  [log crash]
  (fn [_connection word]
    (when (= :before crash) (throw (RuntimeException. "the command line's process ends here")))
    (let [results (mapv (fn [act]
                          (let [{:keys [act-id digest lane] :as ready}
                                (additions/prepared act {:signed-in {:who (:who act) :verifier :deploy :at 0}
                                                         :door-time 1 :base-point (fn [_] 0)})]
                            (if (:could-not ready)
                              ready
                              (let [taken (get (swap! log (fn [l]
                                                            (if (contains? l act-id)
                                                              l
                                                              (assoc l act-id {:digest digest
                                                                               :answer {:answer :accepted :taken-as (inc (count l))}}))))
                                               act-id)]
                                {:lane lane :act-id act-id :digest digest
                                 :answer (if (= digest (:digest taken)) (:answer taken) {:answer :not-mine})}))))
                        (:acts word))]
      (when (= :after crash) (throw (RuntimeException. "the command line's process ends here")))
      {:results results})))

(defn- crash-and-resend
  "A file of three acts, sent by the command line's `send` (`send-file!`)
  through `a-store`: once with the process ending at `crash`, then again,
  after it starts anew, with no crash. Gives the results of the second
  sending and how many acts the store took in all."
  [crash]
  (let [dir (.toFile (java.nio.file.Files/createTempDirectory "softland-journal" (make-array java.nio.file.attribute.FileAttribute 0)))
        path (io/file dir "acts.edn")
        journal (io/file dir "acts.edn.sent.edn")
        lane (UUID/fromString "00000000-0000-4000-8000-000000000017")
        hello {:who (keyword (str "agent." (UUID/fromString "00000000-0000-4000-8000-000000000018"))) :root (UUID/randomUUID)
               :session (UUID/randomUUID) :own-lane lane}
        log (atom {})]
    (.deleteOnExit dir)
    (.deleteOnExit path)
    (.deleteOnExit journal)
    (spit path (str/join "\n" (map (fn [n] (pr-str (dissoc (acts/rows {:lane lane :stands-on [(UUID/fromString (format "00000000-0000-4000-8000-%012x" (+ 0x100 n)))]
                                                                         :facts [{:e :shelf :k (keyword (str "slot-" n)) :v n}]})
                                                              :who :pick)))
                                    (range 3))))
    (with-redefs [client/say (a-store log crash)]
      (try (command 'send-file! nil hello {} (.getPath path)) (catch RuntimeException _ :ended)))
    (let [again (with-redefs [client/say (a-store log nil)]
                  (command 'send-file! nil hello {} (.getPath path)))]
      {:results (:results again) :taken (count @log)})))

(defn- crash-checks []
  (let [after (crash-and-resend :after)
        before (crash-and-resend :before)
        first-answers (mapv (fn [n] {:answer :accepted :taken-as n}) [1 2 3])]
    (check "The same act sent again after a crash of the command line gets the first answer: a file of three acts whose sending ended with the process after the store took them, sent again by a command line that starts anew, is the same three acts, each with its act id and digest, since the journal kept their picks before anything was sent; each gets the answer that the store gave when it first took it, and the store took three acts in all. A sending that ended before the store took any is taken once, at the second sending."
           (and (= first-answers (mapv :answer (:results after)))
                (= 3 (:taken after))
                (every? (fn [r] (and (uuid? (:act-id r)) (re-matches #"[0-9a-f]{64}" (str (:digest r))))) (:results after))
                (= first-answers (mapv :answer (:results before)))
                (= 3 (:taken before)))
           [after before])))

;; --------------------------------- a file that is not sent, and its journal

(def ^:private a-lane
  (UUID/fromString "00000000-0000-4000-8000-000000000017"))

(defn- an-act-of-a-file
  "An act as a file holds one, with no who and no pick, and one row with the
  value `v`."
  [v]
  (dissoc (acts/rows {:lane a-lane :stands-on [(UUID/fromString "00000000-0000-4000-8000-000000000100")]
                      :facts [{:e :shelf :k :slot :v v}]})
          :who :pick))

(defn- sending
  "Sends files of acts, one after another under one name, by the command
  line's `send` (`send-file!`) through `a-store`. `journal` is the text of
  the journal that is there before, or nil. Gives, for each of `texts`,
  {:result :said :journal}: what the command gave, how many words it said
  to the runtime, and the journal's text after, nil when there is none."
  [journal texts]
  (let [dir (.toFile (java.nio.file.Files/createTempDirectory "softland-send" (make-array java.nio.file.attribute.FileAttribute 0)))
        path (io/file dir "acts.edn")
        kept (io/file dir "acts.edn.sent.edn")
        hello {:who :agent.00000000-0000-4000-8000-000000000018 :root (UUID/randomUUID) :session (UUID/randomUUID) :own-lane a-lane}
        store (a-store (atom {}) nil)
        said (atom 0)]
    (doseq [^java.io.File file [dir path kept (io/file dir "acts.edn.sent.edn.lock")]] (.deleteOnExit file))
    (when journal (spit kept journal))
    (mapv (fn [text]
            (reset! said 0)
            (spit path text)
            (let [result (with-redefs [client/say (fn [connection word] (swap! said inc) (store connection word))]
                           (try (command 'send-file! nil hello {} (.getPath path))
                                (catch Throwable t {:threw (.getName (class t))})))]
              {:result result :said @said :journal (when (.isFile kept) (slurp kept))}))
          texts)))

(defn- not-sent-checks []
  (let [good (pr-str (an-act-of-a-file 1))
        with-v (fn [written] (str/replace (pr-str (an-act-of-a-file :here)) ":here" written))
        times (fn [n piece] (apply str (repeat n piece)))
        pick (UUID/randomUUID)
        entry {:who :agent.00000000-0000-4000-8000-000000000018 :act (an-act-of-a-file 0) :pick pick}
        of-another (assoc entry :who :agent.00000000-0000-4000-8000-000000000019)
        a-journal (str (frame/write {:sent [entry of-another]}) "\n")
        told (fn [{:keys [result said]}] [(:could-not result) (:why result) (:at result) said])]
    (let [journals {"one of the form before, `{:uuids [...] :session s}`" (pr-str {:uuids [pick] :session (UUID/randomUUID)})
                    "entries with a UUID in place of a pick" (pr-str {:sent [(-> entry (dissoc :pick) (assoc :uuid pick))]})
                    "a pick that is no UUID" (pr-str {:sent [(assoc entry :pick "one")]})
                    "one entry of two that is none" (pr-str {:sent [entry 7]})
                    "an entry with no act" (pr-str {:sent [(dissoc entry :act)]})
                    "an entry that says no who" (pr-str {:sent [(dissoc entry :who)]})
                    "nothing under `:sent`" (pr-str {:sent nil})
                    "a map in place of the entries" (pr-str {:sent {}})
                    "a map without `:sent`" "{}"
                    "a thing that is no map" "[1 2]"
                    "a text that is no EDN" "{:sent [{:who"
                    "an empty file" ""}
          seen (update-vals journals (fn [journal] (first (sending journal [good]))))]
      (check (str "A journal that is on disk and does not hold, whole, who sent each act, the act and its pick is not written over: nothing is sent, the result says that the journal could not be read, and the file holds what it held. Such is " (str/join ", " (keys journals)) ".")
             (every? (fn [[named journal]]
                       (let [got (get seen named)]
                         (and (= [:run-the-command :journal-does-not-read nil 0] (told got))
                              (str/starts-with? (str (:said (:result got))) "The journal could not be read")
                              (= journal (:journal got)))))
                     journals)
             (update-vals seen (juxt told :journal))))
    (let [bad {"a decimal with more zeros than the door's ceiling" [(with-v (str "1" (times 65 "0") "M")) :a-decimal-with-too-many-zeros 1]
               "a number too long" [(with-v (times 301 "7")) :a-number-too-long 1]
               "a ratio" [(with-v "1/2") :a-ratio 1]
               "half of a surrogate pair" [(with-v "\"\\ud834\"") :an-unpaired-surrogate 1]
               "an instant, which the wire does not write" [(with-v "#inst \"2026-12-17\"") :a-form-the-wire-does-not-write 1]
               "a map left open" ["{:version 1" :not-edn nil]
               "a number short enough in base 16 and too long once it is written in base 10" [(with-v (str "0x" (times 296 "f"))) :a-number-too-long 1]}
          seen (update-vals bad (fn [[text _]] {:fresh (sending nil [(str good "\n" text) good good])
                                                :held (first (sending a-journal [(str good "\n" text)]))}))]
      (check (str "A file of acts that no journal and no frame could hold is not sent, and its journal is not touched: none is made, and one that is there stays as it was; the result names the act, where the file reads. So the file, mended, is sent, and sent again under the same picks. Such a file has, after an act that is whole, one with " (str/join ", " (keys bad)) ".")
             (every? (fn [[named [_ why at]]]
                       (let [{[first-time mended again] :fresh held :held} (get seen named)]
                         (and (= [:run-the-command why at 0] (told first-time) (told held))
                              (nil? (:journal first-time))
                              (= a-journal (:journal held))
                              (= [{:answer :accepted :taken-as 1}] (mapv :answer (:results (:result mended))) (mapv :answer (:results (:result again))))
                              (= (:journal mended) (:journal again)))))
                     bad)
             (update-vals seen (fn [{:keys [fresh held]}] [(mapv told fresh) (told held)]))))
    (let [one (an-act-of-a-file 1)
          picks ["one" nil 7 :a-pick (str pick)]
          no-maps ["7" "[1]" ":a" "\"an act\"" "nil" "#{}"]
          with-picks (mapv (fn [p] (first (sending a-journal [(str good "\n" (pr-str (assoc one :pick p)))]))) picks)
          with-no-maps (mapv (fn [text] (first (sending a-journal [(str good " " good " " text)]))) no-maps)
          own (first (sending nil [(str good "\n" (pr-str (assoc one :pick pick)))]))]
      (check "An act of a file that names a `:pick` that is no UUID, nil and a UUID's text among them, is not given another in its place: nothing is sent, the journal stays as it was, and the result gives the act's place in the file. A thing in the file that is no map gets the same. An act that names a UUID is sent under it."
             (and (every? (fn [got] (and (= [:run-the-command :pick-is-no-uuid 1 0] (told got)) (= a-journal (:journal got)))) with-picks)
                  (every? (fn [got] (and (= [:run-the-command :not-a-plain-map 2 0] (told got)) (= a-journal (:journal got)))) with-no-maps)
                  (= 1 (:said own))
                  (= pick (:pick (second (:sent (second (frame/read-one (:journal own))))))))
             [(mapv told with-picks) (mapv told with-no-maps) own]))
    (let [texts ["" " \n" "; nothing yet\n" "#_{:version 1}"]
          seen (mapv (fn [text] (first (sending a-journal [text]))) texts)]
      (check "A file that holds no act is not sent, and the picks that its journal keeps stay: a file that is empty, one of blank space, one of a comment and one whose act is thrown away by a `#_`."
             (every? (fn [got] (and (= [:run-the-command :no-acts nil 0] (told got)) (= a-journal (:journal got)))) seen)
             (mapv (juxt told :journal) seen)))))

;; -------------------------------------------- a file typed by hand, as sent

(defn- told
  [{:keys [result said]}]
  [(:could-not result) (:why result) (:at result) said])

(defn- head
  "The text of an act as a person types one, with one row whose value is
  the text `v`."
  [v]
  (str "{:version 1 :lane #uuid \"" a-lane "\" :place [:part #uuid \"" a-lane "\"] "
       ":stands-on [#uuid \"00000000-0000-4000-8000-000000000100\"] :facts [{:e :shelf :k :slot :v " v "}]}"))

(defn- typed-file-checks
  "RC1b, the second and the fourth break: a file that a person typed is no
  frame, and what the journal keeps and what is sent is the act as she
  typed it, told apart from another as the store tells it."
  []
  (let [changed {"a keyword whose namespace a `#:` takes away, `#:a{:_/a/b 1}`" "#:a{:_/a/b 1}"
                 "a symbol nil that a `#:` makes, `#:a{_/nil 1}`" "#:a{_/nil 1}"
                 "a symbol true, `#:a{_/true 1}`" "#:a{_/true 1}"
                 "a symbol -1, `#:a{_/-1 1}`" "#:a{_/-1 1}"
                 "a symbol -1.5M, `#:a{_/-1.5M 1}`" "#:a{_/-1.5M 1}"}
        seen (update-vals changed (fn [v] (sending nil [(str (head 0) "\n" (head v)) (str (head 0) "\n" (head v))])))]
    (check (str "What the journal keeps, read back, is what was read from the file, or nothing is written and nothing is sent: a file whose second act holds " (str/join "; " (keys changed)) ", each of which EDN reads as a value that is written as another, is not sent, twice, its journal is not made, and the result names the act. On C1b's code each was sent as the other value, and sent again under a new pick: two acts taken.")
           (every? (fn [[first-time again]]
                     (and (= [:run-the-command :changes-when-written 1 0] (told first-time) (told again))
                          (nil? (:journal first-time)) (nil? (:journal again))))
                   (vals seen))
           (update-vals seen (fn [runs] (mapv (fn [r] [(told r) (some-> (:result r) :results (->> (mapv :answer)))]) runs)))))
  (let [freely (sending nil [(str "#_" (head 9) "\n" (str/replace (head 1) "{:e :shelf :k :slot :v 1}" "#:softland{:e :shelf :k :slot :v 1}")
                                  " ; a note\n" (head 2))])
        [_ kept] (frame/read-one (or (:journal (first freely)) ""))]
    (check "A file that a person typed is read more freely than a frame, and sent as the wire writes it: an act after a `#_`, which is thrown away, a row typed in a map whose keys share a namespace, and a comment. Two acts are sent, and the journal holds each as it was read."
           (and (= [nil nil nil 1] (told (first freely)))
                (= [{:answer :accepted :taken-as 1} {:answer :accepted :taken-as 2}] (mapv :answer (:results (:result (first freely)))))
                (= [{:softland/e :shelf :softland/k :slot :softland/v 1} {:e :shelf :k :slot :v 2}]
                   (mapv (comp first :facts :act) (:sent kept))))
           [(told (first freely)) kept]))
  (let [runs (sending nil [(head "1") (head "1N") (head "1N")])
        journal (fn [acts] (command 'journal-of :person.asha nil acts (fn [] (UUID/randomUUID))))
        kept (journal [{:v 1} {:v [1 2]}])
        edited (command 'journal-of :person.asha (:sent kept) [{:v 1N} {:v '(1 2)}] (fn [] (UUID/randomUUID)))
        same (command 'journal-of :person.asha (:sent kept) [{:v 1} {:v [1 2]}] (fn [] (UUID/randomUUID)))]
    (check "The journal tells two acts apart as the store does, by the text of which the door takes its digest, and not by Clojure's equality: an act edited from `1` to `1N` is another act, gets a new pick and is taken, where C1b's journal sent it under the old pick and the store said `:not-mine`; sent again after a crash, it is the same act and gets its first answer. `[1 2]` and `(1 2)` are two acts too; the same acts keep their picks."
           (and (= [{:answer :accepted :taken-as 1} {:answer :accepted :taken-as 2} {:answer :accepted :taken-as 2}]
                   (mapv (comp :answer first :results :result) runs))
                (not-any? (set (:picks kept)) (:picks edited))
                (= (:picks kept) (:picks same)))
           [(mapv (comp :answer first :results :result) runs) (:picks kept) (:picks edited)]))
  (let [sig1 {:key (UUID/randomUUID) :bytes "aa"}
        sig2 {:key (UUID/randomUUID) :bytes "bb"}
        base-act (an-act-of-a-file 1)
        signed1 (assoc base-act :signature sig1)
        signed2 (assoc base-act :signature sig2)
        with-who (assoc base-act :who :person.other)
        j0 (command 'journal-of :agent.a nil [base-act] (fn [] (UUID/randomUUID)))
        j-sig1 (command 'journal-of :agent.a (:sent j0) [signed1] (fn [] (UUID/randomUUID)))
        j-sig1-again (command 'journal-of :agent.a (:sent j-sig1) [signed1] (fn [] (UUID/randomUUID)))
        j-sig2 (command 'journal-of :agent.a (:sent j-sig1) [signed2] (fn [] (UUID/randomUUID)))
        j-who (command 'journal-of :agent.a (:sent j0) [with-who] (fn [] (UUID/randomUUID)))]
    (check "The journal includes `:signature` in `act-key` (so adding or fixing a signature on a previously refused unsigned act gets a fresh pick, while resending the same signed act keeps its pick) and ignores `:who` (which `sent-of` always overwrites, so adding or removing `:who` sends no duplicate)."
           (and (not= (:picks j0) (:picks j-sig1))
                (= (:picks j-sig1) (:picks j-sig1-again))
                (not= (:picks j-sig1) (:picks j-sig2))
                (= (:picks j0) (:picks j-who)))
           {:j0 (:picks j0) :sig1 (:picks j-sig1) :sig1-again (:picks j-sig1-again)
            :sig2 (:picks j-sig2) :who (:picks j-who)}))
  (let [deep270 (str (apply str (repeat 270 "[")) 1 (apply str (repeat 270 "]")))
        unreadable {"overflowing BigDecimal 100E2147483647M" "100E2147483647M"
                    "a symbol" "foo"
                    "a character" "\\a"
                    "a 270-deep nested vector" deep270}
        seen (update-vals unreadable (fn [v] (first (sending nil [(str (head 0) "\n" (head v))]))))]
    (check (str "Values that the store's door cannot digest (`#unreadable`, `#other`, `#too-deep`) are refused before anything is sent or journaled: " (str/join ", " (keys unreadable)) ".")
           (every? (fn [r] (and (= [:run-the-command :not-door-readable 1 0] (told r))
                                (nil? (:journal r))))
                   (vals seen))
           (update-vals seen (juxt told :journal)))))

(defn- kept-on-disk-checks []
  (let [[write names] (map (partial ns-resolve 'softland.command.main) ['write-through! 'hold-names!])
        dir (.toFile (java.nio.file.Files/createTempDirectory "softland-keep" (make-array java.nio.file.attribute.FileAttribute 0)))
        target (io/file dir "kept.edn")
        calls (atom [])
        before (str (frame/write {:n 1}) "\n")
        after (str (frame/write {:n 2}) "\n")
        noting (fn [named f]
                 (fn [^java.nio.file.Path path & more]
                   (let [gave (apply f path more)]
                     (swap! calls conj {:named named :path (.toFile path) :target (slurp target)
                                        :holds (when (.isFile (.toFile path)) (slurp (.toFile path)))})
                     gave)))]
    (.deleteOnExit dir)
    (.deleteOnExit target)
    (spit target before)
    (when (and write names)
      (with-redefs-fn {write (noting :write-through @write) names (noting :hold-names @names)}
        (fn [] (command 'keep! target {:n 2}))))
    (let [[written held] @calls]
      (check "A file that the command line keeps is on the disk before it takes the name of the one that was there, and its name is on the disk before the command goes on: the bytes are forced while the new file has a name of its own and the old one is whole, then it is moved, then the directory is forced. A directory that cannot be opened as a file is passed over."
             (and (= [:write-through :hold-names] (mapv :named @calls))
                  (= [before after] [(:target written) (:holds written)])
                  (not= target (:path written)) (= dir (.getParentFile ^java.io.File (:path written)))
                  (= [after dir] [(:target held) (:path held)])
                  (= [target] (vec (.listFiles dir)))
                  (nil? (command 'hold-names! (.toPath (io/file dir "no-such-directory")))))
             @calls))))

;; ------------------------------------------------------ the row of a `write`

(defn- write-checks []
  (let [hello {:who (keyword (str "agent." (UUID/randomUUID))) :root (UUID/randomUUID) :session (UUID/randomUUID) :own-lane (UUID/randomUUID)}
        stands-on (str (UUID/randomUUID))
        sent (fn [typed] (let [{[word & others] :said} (on-a-stand-in-line hello (fn [_] {}) ["write" ":chair-7" ":colour" typed "--stands-on" stands-on])]
                           (when (nil? others) (:act word))))
        rows (fn [typed] (:facts (sent typed)))]
    (check "`write e k nil` sends a retract that the store's form takes: a row that says `:is :hide` and holds no value, since a row says its state by a slot of its own (law 38). Any other value is sent as the row's value, `false`, an empty text and a map of nothing among them."
           (and (= [{:e :chair-7 :k :colour :is :hide}] (rows "nil"))
                (= [[{:e :chair-7 :k :colour :v :green}] [{:e :chair-7 :k :colour :v false}] [{:e :chair-7 :k :colour :v ""}] [{:e :chair-7 :k :colour :v {}}]]
                   (mapv rows [":green" "false" "\"\"" "{}"]))
                (every? (fn [typed] (contains? (act/parse (sent typed)) :ok)) ["nil" ":green" "false" "\"\"" "{}"]))
           [(rows "nil") (act/parse (sent "nil"))])))

;; ------------------------------------------- no act id of the form before

(def ^:private names-of-before
  "The names by which a caller made, wrote or read an act's id, or built an
  act, in the list of fields before brief A: the door's `act-id-for`, a
  making act's UUID that Auth kept, the system's sends and its
  `:make-lane`, and the parts of a permission of the form before."
  #"(?<![\w-])(?:act-ids?-for|permission-key|permission-value|owner-allows|limits-key|limits-value|first-permission-id|first-anyone-id|making-uuid|send-as-system|make-lane-now|making-of-a-lane|:make-lane|:lent-from|:given-by)(?![\w-])")

(defn- before-in
  "Each place under `root` where a file of the runtime, the command line,
  Auth or the wire names a thing of `names-of-before`, or sends an act
  beside an act id, `{:act … :act-id …}`, with its strings and comments
  left out: [path name]."
  [root]
  (let [files (for [tree ["src-runtime" "src-command" "src-auth" "src-wire"]
                    f (file-seq (io/file root tree))
                    :when (and (.isFile ^java.io.File f) (str/ends-with? (.getName ^java.io.File f) ".clj"))]
                f)
        code (fn [text] (-> text
                            (str/replace #"\\\"" " ")
                            (str/replace #"(?s)\"(?:[^\"\\]|\\.)*\"" "\"\"")
                            (str/replace #"(?m);.*$" "")))]
    (vec (for [^java.io.File f files
               :let [text (code (slurp f))
                     path (str (.relativize (.toPath (io/file root)) (.toPath f)))]
               found (concat (map (fn [m] (if (string? m) m (first m))) (re-seq names-of-before text))
                             (map (fn [_] "{:act … :act-id …}") (re-seq #"(?s)\{[^{}]*:act\s[^{}]*:act-id\s|\{[^{}]*:act-id\s[^{}]*:act\s" text)))]
           [path found]))))

(defn- before-checks []
  (let [found (before-in ".")
        her (keyword (str "person." (UUID/randomUUID)))
        agent (keyword (str "agent." (UUID/randomUUID)))
        lane (UUID/randomUUID)
        hello {:who agent :root (UUID/randomUUID) :session (UUID/randomUUID) :own-lane lane}
        built [(acts/making {:maker her :person her :pick (UUID/randomUUID) :stands-on []})
               (acts/making {:maker agent :person her :pick (UUID/randomUUID) :stands-on [(UUID/randomUUID)]
                             :settings {:builds-on [lane] :marked-keys #{:colour}}})
               (command 'act-of hello {} (UUID/randomUUID) [{:e :chair :k :colour :v "oak"}])
               (command 'act-of hello {:part :a-part :lane (UUID/randomUUID)} (UUID/randomUUID) [{:e :chair :k :legs :v 4}])
               (acts/rows {:who her :lane lane :pick (UUID/randomUUID) :stands-on [(UUID/randomUUID)]
                           :facts [{:e her :k :person/name :v "Asha"}]})
               (acts/permission {:who her :lane lane :pick (UUID/randomUUID) :holder agent :from (UUID/randomUUID)
                                 :rights #{:see :write} :lent? true})
               (acts/permission {:who agent :lane lane :pick (UUID/randomUUID) :holder her :from (UUID/randomUUID)
                                 :rights #{:see} :lent? false})]
        parsed (mapv (fn [a] (let [got (act/parse a)] (if (contains? got :ok) :ok got))) built)]
    (check "No caller writes or reads an act id of the form before: no file of the runtime, the command line, Auth or the wire names the door's act-id-for, a making act's UUID, a send as the system or its :make-lane, or a part of a permission of the form before, and none sends an act beside an act id; and every kind of act that they build, a lane's making by her and by an agent, rows from the command line and her name, a lend and a give, is in the store's list of fields, with a pick and no act id."
           (and (empty? found)
                (every? #{:ok} parsed)
                (every? (fn [a] (and (uuid? (:pick a)) (not (contains? a :act-id)))) built))
           {:found found :parsed parsed})))

;; ------------------------------------------- the permission that an act names

(defn- permission-checks []
  (let [who (keyword (str "agent." (UUID/randomUUID)))
        hello {:who who :root (UUID/randomUUID) :sign-in (UUID/randomUUID)
               :session (UUID/randomUUID) :own-lane (UUID/randomUUID)}
        [sees writes both exact other-part named owns] (repeatedly 7 #(UUID/randomUUID))
        right (fn [id part rights & more] (merge {:id id :kind :lent :holder who :given-from (UUID/randomUUID) :part part
                                                   :see (contains? rights :see) :write (contains? rights :write) :give (contains? rights :give)}
                                                  (apply hash-map more)))
        held {:held [(right exact :p #{:see :write :give} :exact (UUID/randomUUID))
                     (right other-part :q #{:see :write :give})
                     (right both :p #{:see :write})
                     (right writes :p #{:write})
                     (right sees :p #{:see})]
              :more false}
        owner {:held [{:id owns :kind :ownership :holder who :weight 1} (right both :p #{:see :write})] :more false}
        chosen [(command 'allowing held #{:write} :p) (command 'allowing held #{:see} :p) (command 'allowing held #{:see :write} :p)
                (command 'allowing held #{:see :give} :p) (command 'allowing held #{:see} :r)
                (command 'allowing owner #{:see :write :give} :r)]
        query (command 'held-query hello {} :a-lane)
        run (keyword (str "run." (:session hello)))
        as-the-run (command 'held-query hello {:run (:session hello)} :a-lane)
        by-default (command 'act-of hello {} both [])
        by-the-run (command 'act-of hello {:run (:session hello)} both [])
        elsewhere (command 'act-of hello {:lane :a-lane} both [])
        by-flag (command 'stands-on-for nil hello {:stands-on named} :a-lane :a-lane #{:write})]
    (check "With no `--stands-on`, an act stands on the first entry of what the read of what this program holds gives (the store's order: her ownerships first, then her permissions that stand, the latest first) that backs it on its part: an ownership, on any part; or a permission on that part whose every right the act needs is true and that covers no one exact act. Writing for `write`, seeing for `give … see`, and the right to give too when the holder is not this program's own; none when none backs it. That read is asked as the program itself, of the act's lane, and names no session; the act goes into her own lane unless `--lane` names another, and its who is the program's. With `--run`, the read asks what the run holds, as the run, `:run.<session>` of the session that the command connected in, and the act's who is the run. No act names a session. With the flag, it stands on what the flag gives, and nothing is read. The act is in the store's list of fields, with a pick of its own and no act id, and writes into the tools' default part, the one whose id is the lane's, unless `--part` names another."
           (and (= [both both both nil nil owns] chosen)
                (= {:asks [:held who] :asker who :lane :a-lane} query)
                (= {:asks [:held run] :asker run :lane :a-lane} as-the-run)
                (= [[both] (:own-lane hello) who] [(:stands-on by-default) (:lane by-default) (:who by-default)])
                (= [[:part (:own-lane hello)] [:part :a-lane]] [(:place by-default) (:place elsewhere)])
                (= [:part :a-part] (:place (command 'act-of hello {:part :a-part} both [])))
                (every? (fn [a] (and (uuid? (:pick a)) (not (contains? a :act-id)))) [by-default by-the-run elsewhere])
                (contains? (act/parse (command 'act-of hello {} both [{:e :chair :k :colour :v "oak"}])) :ok)
                (= run (:who by-the-run))
                (not-any? (fn [act] (contains? act :session)) [by-default by-the-run elsewhere])
                (= :a-lane (:lane elsewhere))
                (= [:ok named] by-flag))
           [chosen query as-the-run by-default by-the-run by-flag])))

(defn- a-kept-file
  "A sign-in file of the proof's own, holding `form`, in a directory of its
  own that is removed when the process ends."
  [form]
  (let [dir (.toFile (java.nio.file.Files/createTempDirectory "softland-give" (make-array java.nio.file.attribute.FileAttribute 0)))
        file (io/file dir "sign-in.edn")]
    (.deleteOnExit dir)
    (.deleteOnExit file)
    (spit file (str (frame/write form) "\n"))
    file))

(defn- give-checks []
  (let [who (keyword (str "agent." (UUID/randomUUID)))
        session (UUID/randomUUID)
        run (keyword (str "run." session))
        other-run (keyword (str "run." (UUID/randomUUID)))
        refused-run (keyword (str "run." (UUID/randomUUID)))
        hello {:who who :root (UUID/randomUUID) :sign-in (UUID/randomUUID) :session session :own-lane (UUID/randomUUID)}
        lane (UUID/randomUUID)
        [plain giving] (repeatedly 2 #(UUID/randomUUID))
        held {:held [{:id plain :kind :lent :holder who :given-from (UUID/randomUUID) :part lane :see true :write true :give false}
                     {:id giving :kind :lent :holder who :given-from (UUID/randomUUID) :part lane :see true :write true :give true}]
              :more false}
        answer (fn [{:keys [word act]}]
                 (case word
                   :read held
                   :send {:answer {:answer (if (= refused-run (get-in act [:facts 0 :softland.store/lent :holder]))
                                             :refused
                                             :accepted)}}
                   {}))
        file (a-kept-file {:url "http://127.0.0.1:1"})
        give (fn [holder what] (on-a-stand-in-line hello answer ["give" (str holder) (str lane) what "--as" (str file)]))
        [to-person to-own-run to-other-run to-refused-run]
        [(give :person.asha "act") (give run "act") (give other-run "see") (give refused-run "act")]
        act-of (fn [{:keys [said]}] (:act (last said)))
        kept-after (second (frame/read-one (slurp file)))]
    (check "`give` from this program (an agent or a run) always stands on what holds `:give` too (laws 24, 60), for another person, its own session's run, and another run alike: when a newer permission lacks `:give`, it chooses the one that holds `:give`."
           (= [[giving] [giving] [giving]] (mapv (comp :stands-on act-of) [to-person to-own-run to-other-run]))
           (mapv act-of [to-person to-own-run to-other-run]))
    (check "`give` gives what the send gave, and `:permission`, the id of the permission it gives: the item at index 0 of its act, which the store makes from the act's who, lane and pick."
           (every? (fn [r] (let [a (act-of r)]
                             (and (= :accepted (get-in r [:result :answer :answer]))
                                  (= (ids/item-id (ids/act-id (:who a) (:lane a) (:pick a)) 0)
                                     (get-in r [:result :permission])))))
                   [to-person to-own-run to-other-run])
           (mapv :result [to-person to-own-run to-other-run]))
    (check "A give to a run is kept in the sign-in file before it is sent, under the run's session, with who lent it, the lane, the part, what it stands on and the permission's id, so that `run end` ends it; a give to a person is not kept, and a lend that the gate definitively refuses is removed again."
           (and (= :refused (get-in to-refused-run [:result :answer :answer]))
                (= {(str session) [{:who who :lane lane :part lane :from giving :permission (get-in to-own-run [:result :permission])}]
                    (subs (name other-run) 4) [{:who who :lane lane :part lane :from giving :permission (get-in to-other-run [:result :permission])}]}
                   (:lent-to-runs kept-after)))
           kept-after)))

(defn- run-end-checks []
  (let [who (keyword (str "agent." (UUID/randomUUID)))
        session (UUID/randomUUID)
        other-run (UUID/randomUUID)
        hello {:who who :root (UUID/randomUUID) :sign-in (UUID/randomUUID) :session session :own-lane (UUID/randomUUID)}
        [lane from p1 p2 p3 p-live p-err p-cross] (repeatedly 8 #(UUID/randomUUID))
        lent [{:who who :lane lane :part lane :from from :permission p1}
              {:who who :lane lane :part :p :from from :permission p2}]
        other {(str (UUID/randomUUID)) [{:who who :lane lane :part lane :from from :permission p3}]}
        file (a-kept-file {:url "http://127.0.0.1:1" :lent-to-runs (assoc other (str session) lent)})
        closed? (atom false)
        run-end (fn [respond]
                  (let [said (atom [])
                        sessions-used (atom [])
                        say (fn say ([_ word] (swap! said conj word)
                                 (case (:word word)
                                   :send (respond (:act word))
                                   :close-session (do (reset! closed? true) {:closed session})
                                   {}))
                              ([c word _] (say c word)))
                        line (fn [flags f _]
                               (swap! sessions-used conj (:run flags))
                               (if (and (= session (:run flags)) @closed?)
                                 {:could-not :find-her-session :why :closed}
                                 (f nil (assoc hello :session (:run flags)) nil nil)))]
                    (with-redefs-fn {(ns-resolve 'softland.command.main 'with-line*) line
                                     #'client/say say}
                      (fn [] (let [res (command 'run "run" ["end" (str session) "--as" (str file)])]
                               {:result res
                                :status (command 'status-of res)
                                :said @said
                                :sessions @sessions-used
                                :closed? @closed?
                                :kept (second (frame/read-one (slurp file)))})))))
        first-end (run-end (fn [a] {:answer {:answer (if (= p2 (first (:ends a))) :nothing-yet :accepted)}}))
        again (run-end (fn [_] {:answer {:answer :accepted}}))
        sent (filterv #(= :send (:word %)) (:said first-end))]
    (check "`run end` sends an act that ends each permission this program lent to the run (B8), standing on what it was lent from (law 59) under a deterministic pick, and does NOT close the run's session while any lend fails to end: on timeout (`:nothing-yet`), the session stays open, the command exits 1, and retrying `run end` sends the remaining act under the same pick and then closes the session with exit 0."
           (and (= [:send :send] (mapv :word (:said first-end)))
                (false? (:closed? first-end))
                (= 1 (:status first-end))
                (= [[p1] [p2]] (mapv (comp :ends :act) sent))
                (every? (fn [{a :act}] (and (= who (:who a)) (= lane (:lane a)) (= [from] (:stands-on a)) (= [] (:facts a))
                                            (contains? (act/parse a) :ok)))
                        sent)
                (= [[:part lane] [:part :p]] (mapv (comp :place :act) sent))
                (= [:send :close-session] (mapv :word (:said again)))
                (true? (:closed? again))
                (= 0 (:status again))
                (= [(:act (second sent))] (mapv :act (filter #(= :send (:word %)) (:said again)))))
           {:first first-end :again again})
    (check "A permission whose end was taken is no longer kept, and one that did not settle stays for retry; what was lent to other runs stays untouched."
           (and (= {(str session) [(second lent)]} (select-keys (:lent-to-runs (:kept first-end)) [(str session)]))
                (= other (dissoc (:lent-to-runs (:kept again)) (str session)))
                (not (contains? (:lent-to-runs (:kept again)) (str session)))
                (= {:ended [{:permission p1 :answer :accepted} {:permission p2 :answer :nothing-yet}] :closed nil}
                   (:result first-end))
                (= {:ended [{:permission p2 :answer :accepted}] :closed {:closed session}}
                   (:result again)))
           [(:result first-end) (:result again) (:kept first-end) (:kept again)])
    ;; Failed answer read projects `:could-not` under `:answer` (never nil) and does not close session.
    (let [_ (reset! closed? false)
          _ (spit file (str (frame/write {:url "http://127.0.0.1:1"
                                          :lent-to-runs {(str session) [{:who who :lane lane :part lane :from from :permission p-err}]}}) "\n"))
          err-end (run-end (fn [_] {:lane lane :act-id (UUID/randomUUID) :answer {:could-not :read-the-answer}}))]
      (check "`run end` projects `(:could-not (:answer sent))` so a failed answer read reports `:read-the-answer` (never `nil`), keeps the lend, leaves the session open, and exits 1."
             (and (= 1 (:status err-end))
                  (false? (:closed? err-end))
                  (= {:ended [{:permission p-err :answer :read-the-answer}] :closed nil} (:result err-end))
                  (= [p-err] (mapv :permission (get-in (:kept err-end) [:lent-to-runs (str session)]))))
             err-end))
    ;; Already-gone lend (`:refused :live`) is pruned cleanly, reports `:reason :live` and exit 1,
    ;; leaves the session open, and retrying `run end` closes cleanly with exit 0.
    (let [_ (reset! closed? false)
          _ (spit file (str (frame/write {:url "http://127.0.0.1:1"
                                          :lent-to-runs {(str session) [{:who who :lane lane :part lane :from from :permission p-live}]}}) "\n"))
          live1 (run-end (fn [_] {:answer {:answer :refused :reason :live}}))
          live2 (run-end (fn [_] {:answer {:answer :accepted}}))]
      (check "An already-gone lend refused `:live` by the gate is pruned from `:lent-to-runs`, reported with `:reason :live` and exit 1 without silently closing with exit 0, and retrying `run end` then closes the session with exit 0."
             (and (= 1 (:status live1))
                  (false? (:closed? live1))
                  (= {:ended [{:permission p-live :answer :refused :reason :live}] :closed nil} (:result live1))
                  (nil? (:lent-to-runs (:kept live1)))
                  (= 0 (:status live2))
                  (true? (:closed? live2))
                  (= {:ended [] :closed {:closed session}} (:result live2)))
             [live1 live2]))
    ;; Cross-run lend connects in the lender's own run session.
    (let [_ (reset! closed? false)
          _ (spit file (str (frame/write {:url "http://127.0.0.1:1"
                                          :lent-to-runs {(str session) [{:who (keyword (str "run." other-run))
                                                                         :lane lane :part lane :from from :permission p-cross}]}}) "\n"))
          cross (run-end (fn [_] {:answer {:answer :accepted}}))]
      (check "A lend made by another run (`--run <other>`) has its ending act sent over `<other>`'s own run session, and once accepted closes the target run with exit 0."
             (and (= 0 (:status cross))
                  (= [session other-run] (:sessions cross))
                  (true? (:closed? cross))
                  (= {:ended [{:permission p-cross :answer :accepted}] :closed {:closed session}} (:result cross)))
             cross))))

;; ------------------------------------------------------------ the exit status

(defn- status-checks []
  (let [status (fn [result] (command 'status-of result))
        could-not {:could-not :reach-the-runtime :said "the connection was closed"}
        answer-could-not {:lane (UUID/randomUUID) :act-id (UUID/randomUUID) :ack :gate-ran :answer {:could-not :read-the-answer}}
        accepted {:answer {:answer :accepted}}
        refused {:answer {:answer :refused}}]
    (check "A command that could not be read gives 2."
           (= 2 (status {:could-not :read-the-command :said "write e k v"}))
           (status {:could-not :read-the-command :said "write e k v"}))
    (check "A result that holds `:could-not`, or whose `:answer` holds `:could-not`, gives 1."
           (= [1 1] [(status could-not) (status answer-could-not)])
           [(status could-not) (status answer-could-not)])
    (check "A `send` one of whose results or `:answer`s holds `:could-not` gives 1."
           (= [1 1] [(status {:results [accepted could-not]}) (status {:results [accepted answer-could-not]})])
           [(status {:results [accepted could-not]}) (status {:results [accepted answer-could-not]})])
    (check "A `send` that holds both a refusal and a \"could not\" gives 1, also when the \"could not\" is under `:answer`: the run did not finish."
           (= [1 1] [(status {:results [refused could-not]}) (status {:results [refused answer-could-not]})])
           [(status {:results [refused could-not]}) (status {:results [refused answer-could-not]})])
    (check "A `watch` that ended with a word that holds `:could-not` gives 1."
           (= 1 (status {:ended could-not})) (status {:ended could-not}))
    (check "A `run end` with any unsettled, refused, timed-out, or nil `:ended` entry, or a `:closed` that failed or is nil, gives 1; one whose every end was accepted and whose session closed gives 0."
           (= [1 1 1 1 1 1 0 0]
              (mapv status [{:ended [] :closed {:could-not :reach-auth}}
                            {:ended [{:permission (UUID/randomUUID) :answer :nothing-yet}] :closed nil}
                            {:ended [{:permission (UUID/randomUUID) :answer :refused}] :closed {:closed (UUID/randomUUID)}}
                            {:ended [{:permission (UUID/randomUUID) :answer :read-the-answer}] :closed nil}
                            {:ended [{:permission (UUID/randomUUID) :answer nil}] :closed {:closed (UUID/randomUUID)}}
                            {:ended [{:permission (UUID/randomUUID) :answer :accepted}] :closed nil}
                            {:ended [{:permission (UUID/randomUUID) :answer :accepted}] :closed {:closed (UUID/randomUUID)}}
                            {:ended [] :closed {:closed (UUID/randomUUID)}}]))
           (mapv status [{:ended [] :closed {:could-not :reach-auth}}
                         {:ended [{:permission (UUID/randomUUID) :answer :nothing-yet}] :closed nil}]))
    (check "A `sign-in` whose ask ran out, `{:state :over}`, gives 1."
           (= 1 (status {:state :over})) (status {:state :over}))
    (check "An act that a gate refused gives 3, as the result and as a result of `send`."
           (= [3 3] [(status refused) (status {:results [accepted refused]})])
           [(status refused) (status {:results [accepted refused]})])
    (check "Her no to the sign-in, `{:state :no}`, gives 3."
           (= 3 (status {:state :no})) (status {:state :no}))
    (check "A `send` one of whose results the store answered `:not-mine` gives 1, also beside acts that were accepted: the store took that act from no sending of this one."
           (= [1 1] [(status {:results [accepted {:answer {:answer :not-mine}}]})
                     (status {:results [{:answer {:answer :not-mine}} {:answer {:answer :not-mine}}]})])
           [(status {:results [accepted {:answer {:answer :not-mine}}]})])
    (check "Everything else gives 0: an act that was accepted, a `send` whose every act was accepted, a hello, a place that was read, a read through lanes one of which is left out; and an answer of `:nothing-yet`, which is neither a \"could not\" nor a refusal."
           (every? (fn [result] (= 0 (status result)))
                   [accepted {:results [accepted accepted]} {:who (UUID/randomUUID) :session (UUID/randomUUID)}
                    {:place {:value :green}} {:lanes [:a :b] :left-out [{:lane :b :why :may-not-see}] :place {:holds :no-fact-given}}
                    {:answer {:answer :nothing-yet}}])
           (mapv status [accepted {:results [accepted accepted]} {:who (UUID/randomUUID)}
                         {:place {:value :green}} {:answer {:answer :nothing-yet}}]))))

;; ------------------------------------------- what crosses before her yes

(defn- stand-in
  "A runtime's two requests of a program's sign-in, as far as the library
  needs them: the ask is given a code, and the ask's state is `:waiting`
  twice and then `:yes`. `posted` is an atom of `[path body]`, each body as
  its text."
  [posted answer]
  (let [polls (atom 0)
        handler (reify HttpHandler
                  (handle [_ exchange]
                    (let [^HttpExchange exchange exchange
                          path (.getPath (.getRequestURI exchange))
                          body (String. (.readAllBytes (.getRequestBody exchange)) StandardCharsets/UTF_8)
                          _ (swap! posted conj [path body])
                          gives (if (= "/sign-in/program" path)
                                  {:code "ABCD2345" :shown "ABCD-2345" :link "a link" :ends 1}
                                  (if (< (swap! polls inc) 3) {:state :waiting} (assoc answer :state :yes)))
                          bytes (.getBytes ^String (frame/write gives) StandardCharsets/UTF_8)]
                      (.sendResponseHeaders exchange 200 (alength bytes))
                      (with-open [out (.getResponseBody exchange)]
                        (.write out bytes)))))]
    (doto (HttpServer/create (InetSocketAddress. (InetAddress/getLoopbackAddress) 0) 0)
      (.createContext "/" handler)
      (.start))))

(defn- sign-in-checks []
  (let [posted (atom [])
        answer {:root (UUID/randomUUID) :actor (UUID/randomUUID) :sign-in (UUID/randomUUID)}
        ^HttpServer server (stand-in posted answer)]
    (try
      (let [url (str "http://127.0.0.1:" (.getPort (.getAddress server)))
            asked (client/ask url "the proof")
            waits (vec (repeatedly 3 #(client/waited url asked)))
            before-her-yes @posted
            secret (:secret (credential/parts (:credential (peek waits))))
            read-body (fn [[_ body]] (second (frame/read-one body)))
            [ask-form & poll-forms] (map read-body before-her-yes)]
        (check "The secret that becomes a program's credential crosses no wire before her yes: of what the library posts to ask and to wait, three times, no body holds it; the ask holds its hash and the hash of a second secret, and each wait holds that second secret and the code alone."
               (and (= [:waiting :waiting :yes] (mapv :state waits))
                    (credential/secret? secret)
                    (= 4 (count before-her-yes))
                    (not-any? (fn [[_ body]] (str/includes? body secret)) before-her-yes)
                    (= #{:hash :asking-hash :asks} (set (keys ask-form)))
                    (= (credential/hash-of secret) (:hash ask-form))
                    (not= (:hash ask-form) (:asking-hash ask-form))
                    (every? (fn [form] (and (= #{:code :asking-secret} (set (keys form)))
                                            (= (:asking-hash ask-form) (credential/hash-of (:asking-secret form)))))
                            poll-forms))
               {:states (mapv :state waits) :posted (mapv first before-her-yes)})
        (check "At her yes the library puts the credential together from what the runtime said and the secret that it kept."
               (= (credential/text (:root answer) (:sign-in answer) (:secret asked)) (:credential (peek waits)))))
      (finally (.stop server 0)))))

(defn -main
  "Runs every check, prints the counts, and ends the process with a status."
  [& _]
  (argument-checks)
  (lanes-checks)
  (read-checks)
  (journal-checks)
  (crash-checks)
  (not-sent-checks)
  (typed-file-checks)
  (kept-on-disk-checks)
  (write-checks)
  (before-checks)
  (permission-checks)
  (give-checks)
  (run-end-checks)
  (status-checks)
  (sign-in-checks)
  (finish))
