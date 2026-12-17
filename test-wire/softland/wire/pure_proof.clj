(ns softland.wire.pure-proof
  "The proof of the wire's forms. It needs no cluster. One command, from the
  repository root:

    clojure -M:wire -m softland.wire.pure-proof

  It checks, each by cases: a credential (`softland.wire.credential`), the
  words and their check (`softland.wire.words`), one frame
  (`softland.wire.frame`), the acts that a caller builds
  (`softland.wire.acts`), and what waits for a slow reader
  (`softland.wire.watching`). The checks of a frame and of what waits are
  the ones of the server's pure proof of 20 November 2026, carried as they
  were: the two namespaces came over unchanged but for their names. Two
  checks of a frame were added on 7 December 2026, with the frame's test of
  half of a surrogate pair; and on the same day, the checks of the scan
  that passes over a string, one of them over texts that test.check makes.
  The checks of what a number can be, with the frames that took the reader
  milliseconds each before, are of 17 December 2026 (RC1, C1b).

  State. It changes nothing outside its own process."
  (:require [clojure.edn :as edn]
            [clojure.string :as str]
            [clojure.test.check :as tc]
            [clojure.test.check.generators :as gen]
            [clojure.test.check.properties :as prop]
            [softland.store.act :as act]
            [softland.store.door.additions :as additions]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.ids :as ids]
            [softland.store.door.text :as text]
            [softland.wire.acts :as acts]
            [softland.wire.credential :as credential]
            [softland.wire.frame :as frame]
            [softland.wire.proof :refer [check finish]]
            [softland.wire.watching :as watching]
            [softland.wire.words :as words])
  (:import [java.io PushbackReader StringReader]
           [java.lang StackWalker StackWalker$StackFrame]
           [java.util ArrayList Random UUID]
           [java.util.function Function]))

;; ------------------------------------------------------------------ a credential

(defn- credential-checks []
  (let [root (UUID/randomUUID)
        sign-in (UUID/randomUUID)
        secret (credential/make-secret)
        text (credential/text root sign-in secret)
        hash (credential/hash-of secret)]
    (check "A secret that is made has the form of a secret, and two are not the same."
           (and (credential/secret? secret) (not= secret (credential/make-secret))))
    (check "A secret's hash is 64 lower-case hex characters, and a text of another form has none."
           (and (credential/hash? hash) (nil? (credential/hash-of "short")) (nil? (credential/hash-of nil))))
    (check "A credential's text gives back its three parts, the two ids as UUIDs."
           (= {:root root :sign-in sign-in :secret secret} (credential/parts text)))
    (check "A text that has not the form of a credential has no parts: a wrong prefix, a part missing, an id that is no UUID, a secret of another length, and a thing that is no text."
           (every? nil? [(credential/parts (str "sl1_" (subs text 4)))
                         (credential/parts (str "sl2_" root "." secret))
                         (credential/parts (str "sl2_nobody." sign-in "." secret))
                         (credential/parts (str text "x"))
                         (credential/parts 7)]))
    (check "A credential is put together only from two UUIDs and a secret."
           (and (nil? (credential/text "root" sign-in secret)) (nil? (credential/text root sign-in "secret"))))
    (check "Two hashes are the same only when both are hashes and equal."
           (and (credential/same-hash? hash hash)
                (not (credential/same-hash? hash (credential/hash-of (credential/make-secret))))
                (not (credential/same-hash? hash nil))
                (not (credential/same-hash? "x" "x"))))
    (check "A code is eight characters of an alphabet without 0, O, 1, I and L, and is shown in two fours."
           (let [code (credential/make-code)]
             (and (credential/code? code)
                  (not-any? (set "0O1IL") code)
                  (= 9 (count (credential/shown code)))
                  (= code (credential/of-shown (credential/shown code))))))
    (check "What a person typed is read as a code when its letters are small and it holds blank space or a dash; a text that is no code gives none."
           (and (= "ABCD2345" (credential/of-shown " abcd-2345 "))
                (nil? (credential/of-shown "ABCD-234"))
                (nil? (credential/of-shown "ABCD-2O45"))))
    (check "A credential is read from an Authorization header that says Bearer, in any case of the word, and from nothing else in a header."
           (and (= text (credential/of-header (str "Bearer " text)))
                (= text (credential/of-header (str "bearer   " text)))
                (nil? (credential/of-header (str "Basic " text)))
                (nil? (credential/of-header "Bearer nothing"))))
    (check "A credential is read from the runtime's cookie among others, and a header that holds the cookie twice gives none."
           (and (= text (credential/of-cookie (str "a=1; " credential/cookie-name "=" text "; b=2")))
                (nil? (credential/of-cookie (str credential/cookie-name "=" text "; " credential/cookie-name "=" text)))
                (nil? (credential/of-cookie "a=1"))))))

;; ------------------------------------------------------------------- the words

(def ^:private an-act
  (acts/rows {:who :person.asha :lane (UUID/randomUUID) :pick (UUID/randomUUID) :stands-on [(UUID/randomUUID)]
              :facts [{:e :chair-7 :k :colour :v :green}]}))

(def ^:private a-query {:asks [:place :chair-7 :colour] :asker :person.asha :lanes [(:lane an-act)]})

(def ^:private a-hash (apply str (repeat 64 "a")))

(defn- words-checks []
  (let [uuid (UUID/randomUUID)
        each {:who-am-i {:word :who-am-i}
              :send {:word :send :act an-act :wait-ms 5}
              :send-all {:word :send-all :acts [an-act] :wait-ms 5}
              :answer {:word :answer :lane (:lane an-act) :act-id uuid :digest a-hash :wait-ms 5}
              :read {:word :read :query a-query}
              :watch {:word :watch :query a-query}
              :leave {:word :leave :watch 3}
              :replace-secret {:word :replace-secret :hash a-hash}
              :sign-out {:word :sign-out}
              :open-session {:word :open-session :driven-by {:kind :person}}
              :close-session {:word :close-session}
              :invite {:word :invite :uuid uuid :claim {:by :email :email "asha@example.com"} :herself false}
              :take-back-invite {:word :take-back-invite :claim {:by :code :hash a-hash}}
              :accounts {:word :accounts}
              :unlink-account {:word :unlink-account :account [:google "1082"] :link uuid}
              :make-agent {:word :make-agent :uuid uuid :label "importer" :hash a-hash}
              :end-agent {:word :end-agent :agent uuid}
              :under {:word :under}
              :end-sign-in {:word :end-sign-in :sign-in uuid}}
        refused (fn [thing] (select-keys (words/check thing) [:refuse :at]))]
    (check "Every declared word has a case here, and each in its form passes the check and comes back as it went in."
           (and (= (set (keys words/words)) (set (keys each)))
                (every? (fn [[_ word]] (= {:ok word} (words/check word))) each)))
    (check "A wait that is left out is the default for a send and nothing for an answer, and a wait that is longer than the longest is cut to it."
           (= [words/default-wait-ms 0 words/longest-wait-ms]
              [(:wait-ms (:ok (words/check (dissoc (:send each) :wait-ms))))
               (:wait-ms (:ok (words/check (dissoc (:answer each) :wait-ms))))
               (:wait-ms (:ok (words/check (assoc (:send each) :wait-ms 999999999))))]))
    (check "The act and the query come through the check as they arrived, with their who and their asker: the check reads nothing inside them."
           (and (= an-act (:act (:ok (words/check (:send each)))))
                (= a-query (:query (:ok (words/check (:read each)))))))
    (check "An act of a wrong form passes the check: a gate refuses it, and the log keeps it."
           (contains? (words/check {:word :send :act {:nothing :of-an-act}}) :ok))
    (check "An answer is asked by the act's lane and its act id, each a UUID, as the door's receipt gives them: an act id of the form before, a lane and a UUID, and one with a depot word in it, are turned away at the act id; a lane left out or of another kind at the lane."
           (= [true
               {:refuse :act-id-is-no-uuid :at :act-id} {:refuse :act-id-is-no-uuid :at :act-id}
               {:refuse :lane-not-given :at :lane} {:refuse :lane-is-no-uuid :at :lane}]
              [(contains? (words/check (:answer each)) :ok)
               (refused (assoc (:answer each) :act-id [(:lane an-act) uuid]))
               (refused (assoc (:answer each) :act-id [:notes :streaming uuid]))
               (refused (dissoc (:answer each) :lane))
               (refused (assoc (:answer each) :lane :notes))])
           [(refused (assoc (:answer each) :act-id [(:lane an-act) uuid])) (refused (dissoc (:answer each) :lane))])
    (check "A send carries no act id: the door makes it from the act's who, lane and pick. A send or a series that names one beside its act, as the words before did, is turned away at that part. So is, at `:acts`, a series one of whose entries is the entry of the form before, `{:act act :act-id uuid}`, first or after an act, one that holds the `:act` alone, and an act that holds an act id of its own; and an entry that is a pair is no map."
           (= [{:refuse :part-not-known :at :act-id} {:refuse :part-not-known :at :act-id}
               {:refuse :part-not-known :at :acts} {:refuse :part-not-known :at :acts} {:refuse :part-not-known :at :acts}
               {:refuse :part-not-known :at :acts} {:refuse :not-a-plain-map :at :acts}]
              [(refused (assoc (:send each) :act-id uuid))
               (refused (assoc (:send-all each) :act-id uuid))
               (refused {:word :send-all :acts [{:act an-act :act-id uuid}]})
               (refused {:word :send-all :acts [an-act {:act an-act :act-id uuid}]})
               (refused {:word :send-all :acts [{:act an-act}]})
               (refused {:word :send-all :acts [(assoc an-act :act-id uuid)]})
               (refused {:word :send-all :acts [[uuid an-act]]})])
           (mapv (fn [acts] (refused {:word :send-all :acts acts}))
                 [[{:act an-act :act-id uuid}] [an-act {:act an-act :act-id uuid}] [{:act an-act}] [(assoc an-act :act-id uuid)] [[uuid an-act]]]))
    (check "A lane is made by sending its making act, which its maker builds: `:make-lane` is no word."
           (= {:refuse :word-not-known :at :word}
              (refused {:word :make-lane :uuid uuid})))
    (check "A thing that is no word is turned away with a reason and the part: no map, an unknown word, a part that the word has not, a part that carries the store's form absent or no map."
           (= [{:refuse :not-a-word :at nil} {:refuse :word-not-known :at :word}
               {:refuse :part-not-known :at :more} {:refuse :not-given :at :query}
               {:refuse :not-a-plain-map :at :act}]
              [(refused [:send]) (refused {:word :fly})
               (refused {:word :sign-out :more 1}) (refused {:word :read})
               (refused {:word :send :act [1]})]))
    (check "A series of acts is a vector of 1 to the most of plain maps, each an act: an empty one, one that is too long, one that is no vector, an entry that is no map and an entry that is left out are turned away at `:acts`."
           (= [{:refuse :acts-not-a-series :at :acts} {:refuse :too-many-acts :at :acts}
               {:refuse :acts-not-a-series :at :acts} {:refuse :not-a-plain-map :at :acts}
               {:refuse :not-given :at :acts}]
              [(refused {:word :send-all :acts []})
               (refused {:word :send-all :acts (vec (repeat (inc words/max-acts-of-one-word) an-act))})
               (refused {:word :send-all :acts (list an-act)})
               (refused {:word :send-all :acts [an-act 7]})
               (refused {:word :send-all :acts [an-act nil]})]))
    (check "A hash that is not 64 hex characters, a label that is empty or too long, and a digest that is no text are turned away at their parts."
           (= [{:refuse :hash-has-no-form :at :hash} {:refuse :label-is-no-text :at :label}
               {:refuse :label-is-no-text :at :label} {:refuse :digest-is-no-text :at :digest}]
              [(refused (assoc (:replace-secret each) :hash "abc"))
               (refused (assoc (:make-agent each) :label ""))
               (refused (assoc (:make-agent each) :label (apply str (repeat (inc words/max-text) "x"))))
               (refused (assoc (:answer each) :digest 7))]))
    (check "A claim is an email with an at-sign in it or the hash of a code, and nothing else: another way, a part too many, an email with none, and a hash of another form are turned away."
           (and (words/claim? {:by :email :email "a@b"})
                (words/claim? {:by :code :hash a-hash})
                (every? (fn [claim] (= {:refuse :claim-has-no-form :at :claim}
                                       (refused (assoc (:invite each) :claim claim))))
                        [{:by :phone :phone "1"} {:by :email :email "a@b" :more 1}
                         {:by :email :email "nobody"} {:by :code :hash "abc"}])))
    (check "An invitation names the caller herself only with `:herself true`, which is a yes or a no; left out, it is no; and a take-back names its claim in the invitation's own form."
           (and (nil? (:herself (:ok (words/check (dissoc (:invite each) :herself)))))
                (true? (:herself (:ok (words/check (assoc (:invite each) :herself true)))))
                (= {:refuse :herself-is-no-yes :at :herself} (refused (assoc (:invite each) :herself :yes)))
                (= {:refuse :claim-not-given :at :claim} (refused (dissoc (:take-back-invite each) :claim)))
                (= {:refuse :claim-has-no-form :at :claim}
                   (refused (assoc (:take-back-invite each) :claim {:by :email :email "nobody"}))))
           [(words/check (assoc (:invite each) :herself :yes)) (words/check (dissoc (:take-back-invite each) :claim))])
    (check "An account is unlinked by its [provider subject] and its link: a provider that is no keyword, a subject that is no text or is too long, a vector of another length, and a link that is no UUID or is left out are turned away at their parts."
           (and (every? (fn [account] (= {:refuse :account-has-no-form :at :account}
                                         (refused (assoc (:unlink-account each) :account account))))
                        [["google" "1082"] [:google 1082] [:google ""] [:google (apply str (repeat (inc words/max-text) "x"))]
                         [:google] [:google "1082" "more"]])
                (= {:refuse :link-is-no-uuid :at :link} (refused (assoc (:unlink-account each) :link "one")))
                (= {:refuse :link-not-named :at :link} (refused (dissoc (:unlink-account each) :link))))
           (mapv (fn [account] (refused (assoc (:unlink-account each) :account account))) [["google" "1082"] [:google 1082]]))
    (check "An :open-session word takes {:kind :person}, {:kind :model :model text} up to 256 characters, or no :driven-by, and turns away any other :driven-by."
           (and (= {:ok {:word :open-session :driven-by nil}} (words/check {:word :open-session}))
                (= {:ok {:word :open-session :driven-by nil}} (words/check {:word :open-session :driven-by nil}))
                (= {:ok {:word :open-session :driven-by {:kind :person}}}
                   (words/check {:word :open-session :driven-by {:kind :person}}))
                (= {:ok {:word :open-session :driven-by {:kind :model :model "claude-opus-4-6"}}}
                   (words/check {:word :open-session :driven-by {:kind :model :model "claude-opus-4-6"}}))
                (every? (fn [d] (= {:refuse :driven-by-has-no-form :at :driven-by}
                                   (refused {:word :open-session :driven-by d})))
                        [{:kind :robot} {:kind :person :extra 1} {:kind :model}
                         {:kind :model :model ""}
                         {:kind :model :model (apply str (repeat (inc words/max-text) "x"))}
                         "person"])))
    (check "A text is a string of 1 to the most characters in which each surrogate is half of a pair, so that UTF-8 carries it: an emoji and a musical symbol are in a text; half of a pair alone, high or low, is not."
           (= [true true false false] (mapv words/text? ["🚀" "importer 𝄞" "a\ud834" "\udd1e"]))
           (mapv words/text? ["🚀" "importer 𝄞" "a\ud834" "\udd1e"]))
    (check "A word whose own text holds half of a surrogate pair alone is turned away at that part, at its top and inside it: a label, a digest, the email of a claim, the subject of an account, the model that drives a session. With an emoji in its place, a label, an email, a subject and a model pass."
           (= [[{:refuse :label-is-no-text :at :label} {:refuse :digest-is-no-text :at :digest}
             {:refuse :claim-has-no-form :at :claim} {:refuse :account-has-no-form :at :account}
             {:refuse :driven-by-has-no-form :at :driven-by}]
            [true true true true]]
           [[(refused (assoc (:make-agent each) :label "importer\ud834"))
             (refused (assoc (:answer each) :digest (str (subs a-hash 1) "\udd1e")))
             (refused (assoc (:invite each) :claim {:by :email :email "asha\ud834@example.com"}))
             (refused (assoc (:unlink-account each) :account [:google "10\udd1e82"]))
             (refused {:word :open-session :driven-by {:kind :model :model "claude\ud834"}})]
            (mapv #(contains? (words/check %) :ok)
                  [(assoc (:make-agent each) :label "importer 🚀")
                   (assoc (:invite each) :claim {:by :email :email "asha🚀@example.com"})
                   (assoc (:unlink-account each) :account [:google "10🚀82"])
                   {:word :open-session :driven-by {:kind :model :model "claude 𝄞"}}])]))
    (check "The check reads nothing inside an act, so an act that holds half of a surrogate pair alone passes it: the frame that carried it is turned away first, and the store's door appends no such act."
           (contains? (words/check (assoc (:send each) :act {:facts [{:e :n :k :text :v "a\ud834"}]})) :ok))
    (check "Every reason that the check gave above is one of the declared reasons."
           (every? words/reasons
                   (keep :refuse [(words/check [:send]) (words/check {:word :fly})
                                  (words/check {:word :sign-out :more 1}) (words/check {:word :read})
                                  (words/check (assoc (:send each) :act-id uuid))
                                  (words/check (dissoc (:answer each) :lane))
                                  (words/check {:word :send-all :acts [an-act 7]})
                                  (words/check (assoc (:replace-secret each) :hash "abc"))
                                  (words/check (assoc (:invite each) :claim {:by :phone}))
                                  (words/check (assoc (:invite each) :herself 1))
                                  (words/check (assoc (:unlink-account each) :account [:google]))
                                  (words/check (dissoc (:unlink-account each) :link))
                                  (words/check {:word :send-all :acts []})])))
    (check "A word of the runtime's own is made only when it is declared, and each has what it says and a status."
           (and (= {:could-not :find-her-sign-in :why :over} (words/could-not :find-her-sign-in {:why :over}))
                (nil? (words/could-not :make-tea nil))
                (every? (fn [[_ {:keys [says status]}]] (and (string? says) (integer? status))) words/could-nots))))
  (let [says (get-in words/could-nots [:read-the-frame :says])
        unsaid (remove (fn [why] (str/includes? says (str "`" why "`"))) (conj frame/faults :too-large))]
    (check "What the runtime says when it could not read a frame names every word with which a text is turned away, and `:too-large`."
           (and (seq frame/faults) (empty? unsaid))
           (vec unsaid))))

;; ------------------------------------------------------------------- one frame

(defn- caller-of-read
  "The class and the method of EDN's reader that asked for the read under
  way: the frame after `EdnReader.read1`, through which the reader takes
  each character."
  ^String []
  (.walk (StackWalker/getInstance)
         (reify Function
           (apply [_ frames]
             (let [it (.iterator ^java.util.stream.Stream frames)]
               (loop [after-read1 false]
                 (when (.hasNext it)
                   (let [^StackWalker$StackFrame f (.next it)]
                     (cond
                       after-read1 (str (.getClassName f) "." (.getMethodName f))
                       (and (= "clojure.lang.EdnReader" (.getClassName f)) (= "read1" (.getMethodName f))) (recur true)
                       :else (recur false))))))))))

(def ^:private reads-of-a-token
  #{"clojure.lang.EdnReader.readToken" "clojure.lang.EdnReader.readNumber"})

(defn- tokens-read
  "The tokens that clojure.edn reads of a text, as the reader itself reads
  them, in order, each as [whether it is read as a number, its length]: it
  reads one form after another until the text ends or a form is no EDN. A
  token is a run of reads that `readToken` or `readNumber` asks for; each
  such run ends with the one read that the token does not keep, which
  stands for the token's first character, read by its caller. Between two
  tokens the reader always reads once for itself, so two runs never touch."
  [^String text]
  (let [runs (ArrayList.)
        run (long-array 1)
        asks (volatile! nil)
        close! (fn [] (when (pos? (aget run 0))
                        (.add runs [(= "clojure.lang.EdnReader.readNumber" @asks) (aget run 0)])
                        (aset run 0 0)))
        reader (proxy [PushbackReader] [(StringReader. text)]
                 (read
                   ([] (let [caller (caller-of-read)]
                         (if (contains? reads-of-a-token caller)
                           (do (vreset! asks caller) (aset run 0 (inc (aget run 0))))
                           (close!)))
                       (proxy-super read))
                   ([buffer] (proxy-super read buffer))
                   ([buffer offset length] (proxy-super read buffer offset length))))
        end (Object.)]
    (try
      (loop [] (when-not (identical? end (edn/read {:eof end} reader)) (recur)))
      (catch Throwable _ nil))
    (close!)
    (vec runs)))

(defn- tokens-scanned
  "The tokens that the scan hands on, in order, in the form of
  `tokens-read`."
  [text]
  (let [tokens (ArrayList.)]
    (#'frame/scan text (fn [start end kind] (when-not (= :dispatch kind) (.add tokens [(boolean kind) (- (long end) (long start))])) nil))
    (vec tokens)))

(defn- scanned-as-read?
  "Whether the scan hands on every token that the reader reads, in the
  reader's order, each number as a number and whole. A symbol at which the
  reader gives up, at an `@` in it for one, can go on in the scan."
  [text]
  (let [read (tokens-read text)
        scanned (tokens-scanned text)]
    (and (<= (count read) (count scanned))
         (every? true? (map (fn [[number? length] [as-number? scanned-length]]
                              (and (= number? as-number?)
                                   (if number? (= length scanned-length) (<= (long length) (long scanned-length)))))
                            read scanned)))))

(def ^:private texts-at-random
  "Texts of EDN's own characters, among them the ones where a token, a
  string, a comment and a character begin and end; runs of digits and
  letters, long and short; escapes, tags and numbers of every form; and
  forms as `frame/write` prints them."
  (gen/fmap str/join
            (gen/vector
             (gen/frequency
              [[6 (gen/elements [" " "," "\n" "\r" "\t" "\"" "\\" ";" "^" "(" ")" "[" "]" "{" "}" "#" "'"
                                 ":" "/" "@" "~" "`" "_" "<" "." "+" "-" "N" "M" "u" "o" "x" "e" "r" "0" "7"
                                 "a" "é" "ᄀ" "٣" "\u2028"])]
               [3 (gen/fmap (fn [[piece n]] (apply str (repeat n piece)))
                            (gen/tuple (gen/elements ["7" "0" "a" "f" "N" "#" "'" "x" "ᄀ"]) (gen/choose 0 120)))]
               [2 (gen/elements ["\\\"" "\\\\" "\\u0041" "\\1" "\\n" "\\newline" "\\u" "\\o" "#_" "#{" "#:a{"
                                 "##Inf" "#inst \"2020\"" "#uuid " "#a " "1/2" "1.5e3M" "0x1F" "2r101" "+1" "-7"
                                 ":a/b" "nil" "true" "\"a\\\"b\"" "; x\n" "1#_" "#_7" "#_#_" "a#_7" ":a#7/b" "-7#"
                                 "#:7" "##7" "#a#7 " "^7 " "\\7" "+#_7" "7'7"])]
               [2 (gen/fmap frame/write gen/any-printable-equatable)]])
             0 40)))

(defn- times [n piece] (apply str (repeat n piece)))

(defn- why
  "The word with which a text is turned away, or `:ok`."
  [text]
  (let [[outcome got] (frame/read-one text)]
    (if (= :ok outcome) :ok got)))

(defn- a-series-of
  "A `:send-all` of `n` acts of as many rows each."
  [n rows]
  (let [lane (UUID/randomUUID)
        stands-on (UUID/randomUUID)]
    {:word :send-all :wait-ms 5
     :acts (mapv (fn [i] (acts/rows {:who :person.asha :lane lane :pick (UUID/randomUUID) :stands-on [stands-on]
                                     :facts (mapv (fn [k] {:e (keyword (str "e" i)) :k (keyword (str "k" k)) :v k}) (range rows))}))
                 (range n))}))

(defn- number-checks []
  (let [most (long frame/max-decimal-zeros)
        zeros (times most "0")
        over (times (inc most) "0")]
    (check "A decimal's digits end in at most as many zeros as the door's ceiling, 64: with 64 it is read and with 65 it is not, with a sign and without, behind zeros that lead, with its zeros before the point, after it or on both sides, and with an exponent, which moves no digit."
           (and (= 64 most)
                (every? (fn [of] (= [:ok :a-decimal-with-too-many-zeros] [(why (of zeros)) (why (of over))]))
                        [(fn [z] (str "1" z "M")) (fn [z] (str "-1" z "M")) (fn [z] (str "+1" z "M")) (fn [z] (str "001" z "M"))
                         (fn [z] (str "1." z "M")) (fn [z] (str "3" (subs z 0 30) "." (subs z 30) "M"))
                         (fn [z] (str "1" z "E5M")) (fn [z] (str "1" z "e-5M")) (fn [z] (str "-2.5" z "E+7M"))])))
    (check "The zeros are counted only where they cost: a decimal whose digits are all zeros is zero and is read, and so are zeros that no digit comes before them, an exponent of any size in the normal form, and a whole number and a double, which end in no M. The count itself says so: nil for what is no decimal and for zero."
           (and (= (repeat 7 :ok) (mapv why [(str "0." over "M") (str "0" over "M") (str "-0." over "M") (str "0." over "1M") "1E+10000M" (str "1" over) (str "1" over ".0")]))
                (= [2 4 0 64 nil nil nil nil nil]
                   (mapv (fn [text] (frame/decimal-zeros text 0 (count text)))
                         ["100M" "100.00M" "1E+10000M" (str "1" zeros "M") "0.000M" "100" "1x0M" "M" "100M0"]))))
    (check "A decimal with too many zeros, a number too long and a ratio are nothing to the wire inside a string, inside a comment, and in the name of a keyword or a symbol that goes on through a `#`."
           (every? (fn [number] (= (repeat 5 :ok) (mapv why [(str "\"" number "\"") (str "[\"a\\\" " number "\"]") (str "[1 ; " number "\n 2]")
                                                             (str ":a#" (str/replace number "/" "x")) (str "[a#" (str/replace number "/" "#") " 1]")])))
                   [(str "1" over "M") (times 301 "7") "1/2"])))
  (let [;; each way to write a number, as a function of its length
        forms {"a whole number" (fn [n] (times n "7"))
               "one with a sign" (fn [n] (str "-" (times (dec n) "7")))
               "one with an N" (fn [n] (str (times (dec n) "7") "N"))
               "one padded with zeros" (fn [n] (str (times (dec n) "0") "1"))
               "a decimal" (fn [n] (str (times (dec n) "7") "M"))
               "a decimal with a point" (fn [n] (str "+0." (times (- n 4) "7") "M"))
               "a double" (fn [n] (str "0." (times (- n 2) "7")))
               "one in hex" (fn [n] (str "0x" (times (- n 2) "f")))
               "one in octal" (fn [n] (str "0" (times (dec n) "7")))
               "one in base 2" (fn [n] (str "-2r" (times (- n 3) "1")))
               "one in base 36" (fn [n] (str "36r" (times (- n 3) "z")))}
        at-bound (update-vals forms (fn [of] [(count (of 300)) (why (of 300)) (why (of 301))]))]
    (check (str "A number of 300 characters is read and one of 301 is not, however it is written: " (str/join ", " (keys forms)) ".")
           (and (= 300 frame/max-number-chars) (every? #{[300 :ok :a-number-too-long]} (vals at-bound)))
           at-bound))
  (let [number (times 301 "7")
        hidden {"in a set" (str "#{" number "}") "in a set after a number" (str "[1#{" number "}]")
                "right after a string" (str "[\"a\"" number "]") "after a comment" (str "; a\n" number)
                "after a tag" (str "#uuid " number) "in a map" (str "{:a#_b " number "}") "after a character" (str "[\\a " number "]")}
        before {"after a #_" (str "[#_" number " 1]") "after a number and a #_" (str "[1#_" number "]")
                "after two of them" (str "[#_#_1 " number " 2]") "after a number and a #" (str "[1#" number "]")
                "after a #:" (str "#:" number "{}") "after a ##" (str "##" number) "as metadata" (str "^" number " {}")
                "with a sign after a #_" (str "[1#_-" number "]")}
        seen (update-vals hidden why)
        seen-before (update-vals before why)]
    (check (str "No place hides a number from the scan: one that is too long is found " (str/join ", " (keys hidden)) ". The places that hid one from scans before are no frame, whatever follows them: " (str/join ", " (keys before)) ".")
           (and (every? #{:a-number-too-long} (vals seen))
                (every? #{:a-form-the-wire-does-not-write} (vals seen-before))
                (= (repeat 4 :a-form-the-wire-does-not-write)
                   (mapv why [(str "[#_7" (times 65 "0") "M 1]") (str "[1#_7" (times 65 "0") "M]") "[#_1/2 1]" "[1#_32764/32764]"])))
           [seen seen-before]))
  (check "A ratio is no frame: 1/2, one with a sign, one of equal halves, one inside an act, and 4/2, which EDN reads as 2. A `/` in a symbol, in a keyword, and alone is no ratio."
         (= [:a-ratio :a-ratio :a-ratio :a-ratio :a-ratio :ok :ok :ok]
            (mapv why ["1/2" "-1/2" "32764/32764" "{:word :send :act {:facts [{:e :n :k :v :v 1/2}]}}" "4/2" "[a/b]" ":a/b" "/"])))
  (let [id :a#1/b
        act (assoc an-act :facts [{:e id :k id :v 1}])]
    (check "Of what EDN writes with a `#`, a UUID and a set are read, and a keyword with a `#` in it, `:a#1/b`, which the store takes as an id, in an act; an instant, a number that is none, a map whose keys share a namespace and a form that is thrown away, also right after a number, are no frame."
           (and (= [[:ok [#uuid "36f0101c-7668-4998-8ae8-239266573e6b" #{1 -2}]]
                    [:no :a-form-the-wire-does-not-write] [:no :a-form-the-wire-does-not-write] [:no :a-form-the-wire-does-not-write]
                    [:no :a-form-the-wire-does-not-write] [:no :a-form-the-wire-does-not-write] [:no :a-form-the-wire-does-not-write]]
                   (mapv frame/read-one ["[#uuid \"36f0101c-7668-4998-8ae8-239266573e6b\" #{1 -2}]" "[#inst \"2026-12-17\"]" "[##Inf]" "#:a{:b 1}"
                                         "[1#_2 3]" "[#_#_1 :two #_[3] 4]" "{:k #_:old 2}"]))
                (contains? (act/parse act) :ok)
                (= [:ok {:word :send :act act}] (frame/read-one (frame/write {:word :send :act act}))))
           (act/parse act)))
  (let [random (Random. 20261217)
        whole (fn [] (let [n (BigInteger. (int (inc (.nextInt random 256))) random)] (if (.nextBoolean random) n (.negate n))))
        numbers (concat (repeatedly 2000 (fn [] (bigint (whole))))
                        (remove (fn [n] (= :trailing-zeros (ceilings/over {:v n})))
                                (repeatedly 2000 (fn [] (BigDecimal. ^BigInteger (whole) (int (- (.nextInt random 2000000) 1000000))))))
                        (repeatedly 2000 (fn [] (Double/longBitsToDouble (.nextLong random))))
                        [(bigint (.subtract (.pow BigInteger/TWO 256) BigInteger/ONE)) (bigint (.negate (.pow BigInteger/TWO 255)))
                         Double/MAX_VALUE Double/MIN_VALUE Long/MIN_VALUE (BigDecimal. (.pow BigInteger/TEN 64))])
        numbers (remove (fn [n] (and (double? n) (Double/isNaN n))) numbers)
        longest (reduce max (map (comp count frame/write) numbers))
        not-back (remove (fn [n] (= [:ok n] (frame/read-one (frame/write n)))) numbers)]
    (check (str "Every number that the door's ceilings let through is read back from what is written of it: " (count numbers) " whole numbers, decimals and doubles at random, up to 256 bits, with exponents up to a million, and the largest of each kind; the longest is written in " longest " characters. The longest way to write 256 bits, in base 2 with a sign, is read too.")
           (and (every? (fn [n] (nil? (ceilings/over {:v n}))) numbers) (empty? not-back) (< longest frame/max-number-chars)
                (= :ok (why (str "-2r" (times 256 "1")))))
           (vec (take 3 not-back))))
  (let [digits (fn [seed] (let [random (Random. seed)] (apply str "7" (repeatedly 32699 #(.nextInt random 10)))))
        numbers {"#_7000...0M" (str "#_7" (times 65000 "0") "M 1") "1#_7000...0M" (str "1#_7" (times 65000 "0") "M")
                 "9999...9M" (str (times 65000 "9") "M") "36rzzz" (str "36r" (times 65000 "z")) "1#_36rzzz" (str "1#_36r" (times 65000 "z"))
                 "0xfff" (str "0x" (times 65000 "f")) "0777" (str "0" (times 65000 "7")) "a ratio" (str (digits 1) "/" (digits 2))
                 "1#_ and a ratio" (str "1#_" (digits 1) "/" (digits 2)) "32764/32764" "32764/32764" "1#_32764/32764" "1#_32764/32764"}
        frames (into {} (mapcat (fn [[named number]] [[[1 named] (str "[" number "]")] [[50 named] (str "[" (str/join " " (repeat 50 number)) "]")]])) numbers)
        timed (fn [text] (let [began (System/nanoTime) got (frame/read-one text)] [got (/ (- (System/nanoTime) began) 1e6)]))
        _ (doseq [_ (range 3) text (vals frames)] (frame/read-one text))
        seen (update-vals frames timed)]
    (check (str "A frame with a number that costs the reader time is turned away in under 10 ms, before the number is read: in one frame that a visitor can send, of at most " words/max-visitor-frame-bytes " bytes, and in a frame of fifty of them: " (str/join ", " (keys numbers)) ". Timed on a wire that has refused such frames before, as a running one has.")
           (and (every? (fn [[[n _] text]] (or (not= 1 n) (<= (count text) words/max-visitor-frame-bytes))) frames)
                (every? (fn [[got ms]] (and (= :no (first got)) (contains? #{:a-number-too-long :a-ratio :a-decimal-with-too-many-zeros :a-form-the-wire-does-not-write} (second got)) (< ms 10.0)))
                        (vals seen)))
           (update-vals seen (fn [[got ms]] [got (format "%.2f ms" ms)])))
    (println "       the slowest of them:" (format "%.2f ms" (reduce max (map second (vals seen))))))
  (let [series (a-series-of words/max-acts-of-one-word 12)
        text (frame/write series)
        tokens (count (tokens-scanned text))]
    (check (str "A frame is held to no count of tokens: a `:send-all` of the most acts that one word carries, " words/max-acts-of-one-word " of twelve rows each, " tokens " tokens, more than the parts that the door lets one act have, each act in the store's form and within the door's ceilings, is within the bound on a frame's bytes, is read back as it was and passes the words' check.")
           (and (< (long (:parts ceilings/ceilings)) tokens)
                (<= (count text) words/max-frame-bytes)
                (every? (fn [act] (and (contains? (act/parse act) :ok) (nil? (ceilings/over act)))) (:acts series))
                (= [:ok series] (frame/read-one text))
                (= {:ok series} (words/check series)))
           {:tokens tokens :chars (count text) :why (why text)}))
  (check "A text of many forms is read form by form under the rules of one frame: each in its order, none of an empty text, and the word for the first thing that no frame could carry, or for a text that is no EDN to its end."
         (= [[:ok [{:a 1} {:b 2} [3]]] [:ok []] [:ok []] [:no :a-ratio] [:no :a-form-the-wire-does-not-write] [:no :an-unpaired-surrogate] [:no :not-edn] [:no :a-form-the-wire-does-not-write] [:no :not-edn]]
            (mapv frame/read-each ["{:a 1}\n{:b 2} ; two\n[3]" "" " ; nothing\n" "{:a 1} {:b 1/2}" (str "{:a 1} #_" (times 301 "7")) "{:a 1} \"\\ud834\""
                                   "{:a 1} {:b" "{:a 1}] #_[2" nil]))))

(defn- frame-checks []
  (check "A text that holds one EDN form gives the form, with a UUID and a set as what they are."
         (= [:ok {:word :send :act {:facts #{1 2} :id #uuid "36f0101c-7668-4998-8ae8-239266573e6b"}}]
            (frame/read-one "  {:word :send :act {:facts #{1 2} :id #uuid \"36f0101c-7668-4998-8ae8-239266573e6b\"}}\n")))
  (check "A text with no form, with two forms, with a form that does not end, or with a tag that EDN does not know is no frame; a tag is one that the wire does not write."
         (= [[:no :empty] [:no :more-than-one-form] [:no :not-edn] [:no :a-form-the-wire-does-not-write] [:no :a-form-the-wire-does-not-write] [:no :not-edn]]
            [(frame/read-one "  ") (frame/read-one "{} {}") (frame/read-one "{:word") (frame/read-one "#=(+ 1 2)")
             (frame/read-one "#softland/evil {}") (frame/read-one nil)]))
  (check "The longest token of a text is the longest that EDN's reader can read outside a string: a string and a comment are passed over, a symbol goes on through `#` and `'`, the character after a backslash begins a token whatever it is, and the rest of a string that does not end is one token."
         (= [0 2 5 4 7 5 4 2 4 0 3]
            (mapv frame/longest-token ["" "{:a 1}" "[12345 \"ab cd\"]" "1234,5678" "#{1234567}" "a#b'c"
                                       "\\\"abc\"" "\"a\\\"bc\" 12" "; \"x\n1234" ";abcdef" "\"abc"])))
  (check "A text with a token over the bound outside a string is no frame, and is turned away before it is read, in less time than reading the token takes: a number alone, in a query, and in hex; after a quote inside a comment, after a backslash and a quote, which is a character, and inside a string that does not end."
         (let [long-number (apply str (repeat (inc frame/max-token-chars) "7"))
               began (System/nanoTime)
               got [(frame/read-one long-number)
                    (frame/read-one (str "{:word :read :query {:asks [:points-at :k " long-number "]}}"))
                    (frame/read-one (str "0x" (apply str (repeat frame/max-token-chars "f"))))
                    (frame/read-one (str "[; \"\n" long-number "\n\"]"))
                    (frame/read-one (str "[\\\" " long-number " \"]"))
                    (frame/read-one (str "\"" long-number))]
               ms (quot (- (System/nanoTime) began) 1000000)]
           (and (every? #(= [:no :a-token-too-long] %) got) (< ms 2000)))
         :too-slow-or-read)
  (let [decimal (fn [k zeros] (str k (apply str (repeat zeros "0")) "M"))
        s-1 (decimal 7 (- frame/max-token-chars 3))
        a-set (fn [n] (str "#{" (str/join " " (map (fn [k] (decimal k (- frame/max-token-chars 3))) (range 1 (inc n)))) "}"))
        a-map (str "{" (str/join " " (map (fn [k] (str (decimal k (- frame/max-token-chars 3)) " " k)) (range 1 10))) "}")
        frames [(a-set 1) (a-set 2) (a-set 4) (a-set 8) a-map
                (str "{:word :send :act {:facts [{:e :n :k :v :v #{" s-1 "}}]}}")]
        _ (dotimes [_ 3] (frame/read-one (str "[" (decimal 3 (- frame/max-token-chars 3)) "]")))
        timed (mapv (fn [text]
                      (let [began (System/nanoTime)
                            got (frame/read-one text)]
                        [got (/ (- (System/nanoTime) began) 1e6)]))
                    frames)]
    (check "The frame of S-1 is refused in under 10 ms: a decimal whose digits end in more zeros than the door's ceiling lets through, 65,533 of them, alone in a set, two, four and eight of them in a set, nine as the keys of a map, and one in the value of an act's row, is no frame, and is turned away before the reader builds a set or a map, so before any of them is hashed. Timed on a wire that has refused such a frame before, as a running one has."
           (every? (fn [[got ms]] (and (= [:no :a-decimal-with-too-many-zeros] got) (< ms 10.0))) timed)
           (mapv (fn [[got ms]] [got (format "%.2f ms" ms)]) timed)))
  (check "A token at the bound is read, a keyword of that many characters; and a string is held to no token's bound: a string as long as the store's longest value, with no blank space in it, is read."
         (let [letters (apply str (repeat (dec frame/max-token-chars) "k"))
               longest (apply str (repeat (:value-bytes declaration/text-ceilings) "7"))]
           (and (= [:ok (keyword letters)] (frame/read-one (str ":" letters)))
                (= [:no :a-token-too-long] (frame/read-one (str ":k" letters)))
                (= [:ok longest] (frame/read-one (str "\"" longest "\""))))))
  (let [trials 3000
        result (tc/quick-check trials (prop/for-all [text texts-at-random] (scanned-as-read? text)))]
    (check (str "For " trials " texts that test.check makes of EDN's own characters, runs of digits and letters, escapes, tags, discards and printed forms, the scan hands on each token that clojure.edn reads outside a string, in the reader's order, and each number as a number, whole: so when the scan passes a text, the reader reads no token over the bounds.")
           (:pass? result)
           (select-keys result [:seed :shrunk])))
  (check "A text that nests deeper than the reader's stack is turned away and does not throw."
         (= [:no :not-edn] (frame/read-one (apply str (repeat 200000 "[")))))
  (check "A text that is whole UTF-8 but whose form holds half of a surrogate pair alone, which EDN's reader makes of an escape, is no frame: in a string, as a map's key, and deep inside the act of a word. A character of half a pair is no EDN. A pair given as two escapes is read, and so is an emoji written out."
         (= [[:no :an-unpaired-surrogate] [:no :an-unpaired-surrogate] [:no :an-unpaired-surrogate] [:no :not-edn]
             [:ok "🚀"] [:ok {:label "🚀"}]]
            [(frame/read-one "\"a\\ud834\"")
             (frame/read-one "{\"\\udd1e\" 1}")
             (frame/read-one "{:word :send :act {:facts [{:e :n :k :text :v [\"x\" \"\\ud834\"]}]}}")
             (frame/read-one "[\\uD834]")
             (frame/read-one "\"\\ud83d\\ude80\"")
             (frame/read-one "{:label \"🚀\"}")]))
  (check "A form made in memory with half of a surrogate pair alone, in a string, a keyword, a symbol or a character, is written as a text that is read as no frame, so a writer that reads its frame back before it sends it sends none; a form with an emoji is read back as itself."
         (= [[:no :an-unpaired-surrogate] [:no :an-unpaired-surrogate] [:no :an-unpaired-surrogate] [:no :an-unpaired-surrogate]
             [:ok {:k "🚀"}]]
            (mapv (comp frame/read-one frame/write)
                  [{:word :send :act {:facts [{:v "a\ud834"}]}} {:k (keyword "a\ud834")} {:k (symbol "a\ud834")}
                   {:k (char 0xD834)} {:k "🚀"}])))
  (check "Metadata is no frame, since `write` writes none: on the whole form or on a part of it, with half of a surrogate pair alone in it or with none. The walk of a form read in memory still goes through its metadata."
         (and (= [[:no :a-form-the-wire-does-not-write] [:no :a-form-the-wire-does-not-write] [:no :a-form-the-wire-does-not-write]]
                 [(frame/read-one "^{:x \"a\\ud834\"} {:word :who-am-i}")
                  (frame/read-one "[^\"a\\ud834\" sym]")
                  (frame/read-one "^{:x \"ok\"} {:word :who-am-i}")])
              (false? (#'frame/carried-whole? (with-meta {:word :who-am-i} {:x "a\ud834"})))))
  (check "What is written is one line that reads back as the same thing, also when a string holds a line end."
         (let [thing {:softland.store/depot :streaming :text "a\nb" :n 12345678901234567890N :id (UUID/randomUUID)}
               text (frame/write thing)]
           (and (not (str/includes? text "\n")) (= [:ok thing] (frame/read-one text)))))
  (let [letters (fn [tag n] (str tag (apply str (repeat (- n (count tag)) "ᄀ"))))
        who (keyword (str "person." (letters "" 248)))
        lane (UUID/randomUUID)
        most (long (:thing-bytes ceilings/ceilings))
        ids-of (fn [n] (vec (repeatedly n #(UUID/randomUUID))))
        ;; the form around the values: each id at its limit in letters of
        ;; three bytes, every list at its count
        shell (fn [values]
                {:version 1 :who who :lane lane :pick (UUID/randomUUID)
                 :place [:part (keyword (letters "p" 255))]
                 :stands-on (ids-of (:stands-on ceilings/ceilings))
                 :based-on (into {} (map (fn [_] [(UUID/randomUUID) 4611686018427387903])) (range (:based-on ceilings/ceilings)))
                 :ends (ids-of (:ends ceilings/ceilings))
                 :facts (mapv (fn [i v] {:e (keyword (letters (str "e" i) 255)) :k (keyword (letters "k" 255))
                                         :v v :replaces (UUID/randomUUID)})
                              (range (:facts ceilings/ceilings)) values)})
        ;; the largest value of one kind, for every row, that keeps the
        ;; thing within the bytes: found by halving, with the door's own count
        fill (fn [value-of]
               (loop [low 0 high (quot most (:facts ceilings/ceilings))]
                 (if (< low high)
                   (let [mid (quot (+ low high 1) 2)]
                     (if (ceilings/small? (shell (repeat (value-of mid))) most) (recur mid high) (recur low (dec mid))))
                   (shell (repeat (value-of low))))))
        ;; a string of n letters; a map of entries of a number and a short
        ;; string, which prints a comma between two entries that the one
        ;; text leaves out, as many as the parts let one row hold
        a-string (fn [n] (apply str (repeat n "x")))
        a-map (fn [n] (into {} (map (fn [k] [k (a-string (quot n 20))])) (range 20)))
        things [(fill a-string) (fill a-map)]
        seen (mapv (fn [thing]
                     (let [sent {:word :send :act thing :wait-ms 60000}
                           text (frame/write sent)]
                       {:over (ceilings/over thing)
                        :near (not (ceilings/small? thing (- most 65536)))
                        :parsed (or (:refuse (act/parse thing)) :ok)
                        :bytes (count (.getBytes ^String text "UTF-8"))
                        :read-back (= [:ok sent] (frame/read-one text))}))
                   things)]
    (check "An act at the door's ceilings at once, each id at its limit in letters of three bytes: 1,024 facts, each replacing a row, 1,024 ids it stands on, 1,024 it ends and 4,096 entries of based-on; once with its values strings that fill the bytes of one thing to within 64 KiB of the ceiling, and once maps of twenty entries, which print a comma between two entries that their one text leaves out. Each is within the door's ceilings and has the act's form; sent in a `:send`, each is one frame within the bound of a signed-in person's frame and reads back as the word."
           (every? (fn [{:keys [over near parsed bytes read-back]}]
                     (and (nil? over) near (= :ok parsed) (<= bytes words/max-frame-bytes) read-back))
                   seen)
           {:seen seen :bound words/max-frame-bytes}))
  (check "A map whose keys share a namespace is written whole, with no prefix in front of the map."
         (str/starts-with? (frame/write {:softland.store/depot 1 :softland.store/permission 2}) "{:softland.store/")))

;; ------------------------------------------- what the writer of a frame writes

(def ^:private a-form-not-written
  "The word with which the scan turns away a form that `frame/write` does not
  make. Named here as a keyword, so that the checks read on a scan that has
  no such word."
  :a-form-the-wire-does-not-write)

(defn- hash-heads
  "Each form of a text written by `frame/write` that begins with `#` or `^`,
  as its head: `#{`, or `#` and the tag that follows, or `#` and the one
  character after it, or `^`. Read off the text by a walk of its own and not
  by the scan's: strings are passed over, and a `#` counts only where a
  token begins, at the start, after blank space, a comma, or a bracket."
  [^String text]
  (let [no-strings (str/replace text #"\"(?:\\.|[^\"\\])*\"" "\"\"")]
    (set (map first (re-seq #"(?<=^|[\s,\[\]{}()])(#\{|#[\p{L}][^\s,\[\]{}()\"]*|#.?|\^)" no-strings)))))

(def ^:private scalars-the-door-takes
  "Values of every kind that a fact can hold (`softland.store.act/value?`),
  among them strings and keywords that hold `#`, `^` and the other
  characters where a form begins, numbers of each class to 256 bits, and
  decimals with exponents to a million."
  (let [bits (gen/choose 1 256)
        big (gen/fmap (fn [[n seed neg?]] (let [b (BigInteger. (int n) (Random. seed))] (if neg? (.negate b) b)))
                      (gen/tuple bits gen/large-integer gen/boolean))]
    (gen/one-of
     [(gen/return nil) gen/boolean gen/string gen/string-ascii
      (gen/fmap str/join (gen/vector (gen/elements ["a" "#" "#_" "#:" "##Inf" "#inst" "#uuid" "^" "\"" "\\" "{" "}" ";" " " "\n" "é" "🚀" "/"]) 0 8))
      gen/keyword gen/keyword-ns
      (gen/elements (map keyword ["a#1/b" "a#_" "a##" "a#:b" "a^b" "a#uuid"]))
      gen/uuid gen/large-integer
      (gen/fmap bigint big) big
      (gen/double* {:NaN? false :infinite? false})
      (gen/fmap (fn [[u scale]] (BigDecimal. ^BigInteger u (int scale))) (gen/tuple big (gen/choose -1000000 1000000)))])))

(def ^:private values-the-door-takes
  (gen/such-that (fn [v] (and (act/value? v) (nil? (ceilings/over {:v v}))))
                 (gen/recursive-gen (fn [inner] (gen/one-of [(gen/vector inner 0 4) (gen/set inner {:max-elements 4})
                                                             (gen/map inner inner {:max-elements 4})]))
                                    scalars-the-door-takes)
                 100))

(defn- holds-a-big-integer?
  "Whether a value holds a `java.math.BigInteger`. `write` prints one with
  no `N`, so one that fits in a long is read back as a long, whose one text
  in the door has no `N` either: another digest. EDN's reader makes no
  `BigInteger`, so no act read from a text holds one; `callers-report.md`,
  C2a, says so."
  [v]
  (boolean (some (fn [x] (instance? BigInteger x)) (tree-seq coll? seq v))))

(defn- written-checks []
  (let [trials 2000
        heads (atom #{})
        result (tc/quick-check trials
                               (prop/for-all [v values-the-door-takes]
                                 (let [text (frame/write v)
                                       [outcome back] (frame/read-one text)]
                                   (swap! heads into (hash-heads text))
                                   (and (= :ok outcome) (= v back)
                                        (or (holds-a-big-integer? v) (= (text/text v) (text/text back)))))))
        named (some-> (resolve 'softland.wire.frame/written-hash-forms) deref)]
    (check (str "A frame is a text that `frame/write` could have written. Of " trials " values that the door takes, at random and of each kind, nested, with `#`, `^` and quotes in their strings and keywords, what `write` makes begins a form with `#` only as " (pr-str (sort @heads)) ", and never with `^`; these are `frame/written-hash-forms`, and each text is a frame, read back as the value it was, and as the same one text in the door, but where a `java.math.BigInteger` that fits in a long is read back as that long.")
           (and (:pass? result) (= #{"#uuid" "#{"} @heads) (= @heads named))
           {:result (select-keys result [:pass? :seed :shrunk]) :heads @heads :named named}))
  (let [acts-made [an-act (acts/making {:maker :person.asha :person :person.asha :pick (UUID/randomUUID) :stands-on []})
                   (acts/permission {:who :person.asha :lane (UUID/randomUUID) :pick (UUID/randomUUID) :holder :agent.00000000-0000-4000-8000-0000000000a2
                                     :from (UUID/randomUUID) :rights #{:see :write} :lent? true})]
        texts (map (fn [act] (frame/write {:word :send :act act :wait-ms 5})) acts-made)]
    (check "Every act that a caller builds, sent in a word, is written with no `#` form but `#uuid` and `#{`, and is read back as it went."
           (and (every? (fn [text] (every? #{"#uuid" "#{"} (hash-heads text))) texts)
                (every? (fn [[act text]] (= [:ok {:word :send :act act :wait-ms 5}] (frame/read-one text))) (map vector acts-made texts)))))
  (let [after-hash (map char (concat (range 0 0x300) [0x2028 0xD834 0xFFFF 0x1100 0x3B1]))
        cases (for [c after-hash
                    :when (not= \{ c)
                    wrap [(fn [f] f) (fn [f] (str "[1 " f " 2]")) (fn [f] (str "{:a " f "}"))]]
                (wrap (str "#" c "x")))
        tags ["#inst \"2026-12-17\"" "#UUID \"36f0101c-7668-4998-8ae8-239266573e6b\"" "#uuid2 \"36f0101c-7668-4998-8ae8-239266573e6b\""
              "#uuidx 1" "#uui \"a\"" "#u 1" "#a.b/c {}" "#softland/evil {}" "#object[a]" "#js {}" "#queue []" "#inst\"2026\""]
        others ["#:a{:b 1}" "#:a{_/nil 1}" "#::{:b 1}" "#_1 2" "[1#_2 3]" "{:k #_:old 2}" "##Inf" "##-Inf" "##NaN" "#=(+ 1 2)" "#\"re\""
                "#'v" "#<x>" "#^:a b" "#?(:clj 1)" "#!x" "#" "[#]" "1#2" "[1#{} 2]#" "^:a {}" "^{:x 1} {:word :who-am-i}" "[^\"s\" sym]" "{:a ^:b [1]}"]
        refused (fn [text] (= [:no a-form-not-written] (frame/read-one text)))
        not-refused (remove refused (concat cases tags others))]
    (check (str "No other form that begins with `#` is a frame, and no metadata: `#` followed by each of " (count after-hash) " characters but `{`, alone, in a vector and in a map; every tag but `uuid`, `#inst` among them; and `#:`, `#_`, `##`, `#=`, `#\"`, `#'`, `#<`, `#^`, `#?`, a `#` that ends a text, and `^`. Each is `" a-form-not-written "`, before the text is read.")
           (empty? not-refused)
           (vec (take 8 not-refused))))
  (let [base52 (fn [i] (let [alpha "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"]
                         (loop [n (long i) sb (StringBuilder.)]
                           (.append sb (.charAt alpha (int (mod n 52))))
                           (let [q (quot n 52)] (if (pos? q) (recur (dec q) sb) (.toString sb))))))
        ns-map (fn [ns-len n-keys kw?] (let [sb (StringBuilder. (str "#:" (times ns-len "a") "{"))]
                                        (dotimes [i n-keys] (.append sb (str (when kw? ":") (base52 i) " 0 ")))
                                        (.toString (.append sb "}"))))
        frames {"a visitor's, a namespace of 32,768 letters over 5,800 symbols" (ns-map 32768 5800 false)
                "a visitor's, the same over 5,000 keywords" (ns-map 32768 5000 true)
                "a signed-in person's, a namespace of 65,535 letters over 200,000 symbols" (ns-map 65535 200000 false)
                "one key whose name and namespace are each at the bound of a token" (str "#:" (times 65536 "a") "{:" (times 65535 "b") " 1}")}
        _ (dotimes [_ 3] (doseq [t (vals frames)] (frame/read-one t)))
        timed (update-vals frames (fn [t] (let [began (System/nanoTime) got (frame/read-one t)] [got (/ (- (System/nanoTime) began) 1e6) (count t)])))]
    (check (str "The frames of RC1b's first break are refused in under 10 ms, before the reader builds a keyword: " (str/join "; " (keys frames)) ". Timed on a wire that has refused them before.")
           (and (<= (count (frames "a visitor's, a namespace of 32,768 letters over 5,800 symbols")) words/max-visitor-frame-bytes)
                (every? (fn [[got ms]] (and (= [:no a-form-not-written] got) (< ms 10.0))) (vals timed)))
           (update-vals timed (fn [[got ms n]] [(if (= :ok (first got)) :ok got) (format "%.2f ms" ms) n])))))

;; -------------------------------------------------------- the acts of a caller

(defn- acts-checks []
  (let [her :person.00000000-0000-4000-8000-0000000000a1
        agent :agent.00000000-0000-4000-8000-0000000000a2
        run :run.00000000-0000-4000-8000-0000000000a3
        [lane other-lane lend row] (repeatedly 4 #(UUID/randomUUID))
        pick (fn [] (UUID/randomUUID))
        making (acts/making {:maker her :person her :pick (pick) :stands-on []})
        held (acts/ownership-of making)
        in-hers (fn [f more] (f (merge {:who her :lane (:lane making) :pick (pick)} more)))
        built {"a lane's making act by her" making
               "one by an agent of hers, with settings and signatures"
               (acts/making {:maker agent :person her :pick (pick) :stands-on [lend] :signatures? true
                             :settings {:builds-on [lane other-lane] :marked-keys #{:colour :owner} :depot :streaming :who-may-read-acts :members}})
               "rows" (in-hers acts/rows {:stands-on [held] :facts [{:e :chair-7 :k :colour :v :green} {:e her :k :person/name :v "Asha"}]})
               "rows in a part by name, that hide, inherit and replace, based on what she read"
               (in-hers acts/rows {:who agent :part :a-part :stands-on [lend] :based-on {row 4}
                                   :facts [{:e :chair-7 :k :colour :is :hide} {:e :chair-7 :k :legs :is :inherit} {:e :chair-7 :k :name :v nil :is :hide}
                                           {:e :chair-7 :k :age :v 3 :replaces row}]})
               "a right lent to an agent" (in-hers acts/permission {:holder agent :from held :rights #{:see :write} :lent? true})
               "one lent on to a run, in a part by name" (in-hers acts/permission {:who agent :holder run :part :a-part :from lend :rights #{:see} :lent? true})
               "a right given to a person" (in-hers acts/permission {:holder :person.00000000-0000-4000-8000-0000000000b2 :from held :rights #{:see :write :give} :lent? false})}
        built (update built "rows in a part by name, that hide, inherit and replace, based on what she read"
                      (fn [act] (update act :facts (fn [facts] (mapv (fn [fact] (if (:is fact) (dissoc fact :v) fact)) facts)))))
        through (fn [act]
                  (let [ready (additions/prepared act {:signed-in {:who (:who act) :verifier :deploy :at 0} :door-time 1 :base-point (fn [_] 0)})
                        arrived (declaration/check (:thing ready))]
                    {:parsed (or (:refuse (act/parse act)) :ok)
                     :door (or (:could-not ready) :ok)
                     :arrived (or (:refuse arrived) (:stray arrived) (when (contains? arrived :ok) :ok))
                     :frame (= [:ok {:word :send :act act}] (frame/read-one (frame/write {:word :send :act act})))
                     :ids (= [(:lane act) (ids/act-id (:who act) (:lane act) (:pick act))] [(:lane ready) (:act-id ready)])
                     :no-act-id (not-any? (partial contains? act) declaration/stamp-parts)}))
        seen (update-vals built through)]
    (check (str "Each act that a caller builds is in the store's form, is prepared by the door under the id made from its who, lane and pick, and passes the check with which a gate begins, and a frame carries it as it is; none names an act id or another stamp of the door's: " (str/join "; " (keys built)) ".")
           (every? #{{:parsed :ok :door :ok :arrived :ok :frame true :ids true :no-act-id true}} (vals seen))
           (into {} (remove (fn [[_ got]] (= #{:ok true} (set (vals got))))) seen))
    (let [made-by-agent (get built "one by an agent of hers, with settings and signatures")
          by-index (fn [act i] (ids/item-id (ids/act-id (:who act) (:lane act) (:pick act)) i))
          state (fn [act] (get-in act [:facts 2 :softland.store/owner-state]))
          lent (get-in (get built "a right lent to an agent") [:facts 0 :softland.store/lent])
          given (get-in (get built "a right given to a person") [:facts 0 :softland.store/given])]
      (check "A making act's lane is made from its maker and its pick, whoever the owner is; its one seat is the person's, under the ownership that the act starts at its index 1, which `ownership-of` names; T and her weight are 1, and it signs only where it is told to. Its settings come in the order of their names."
             (and (= [(ids/lane-id her (:pick making)) (ids/lane-id agent (:pick made-by-agent))] [(:lane making) (:lane made-by-agent)])
                  (= (by-index making 1) held) (= (by-index made-by-agent 1) (acts/ownership-of made-by-agent))
                  (= [[{:ownership held :person her :weight 1}] 1 false] ((juxt :seats :T :signatures) (state making)))
                  (= [[{:ownership (by-index made-by-agent 1) :person her :weight 1}] 1 true] ((juxt :seats :T :signatures) (state made-by-agent)))
                  (= [:builds-on :depot :marked-keys :who-may-read-acts]
                     (mapv (comp :name :softland.store/setting) (subvec (:facts made-by-agent) 3))))
             [making made-by-agent])
      (check "Rows and a right go into the part whose id is the lane's when none is named, and into the one that is named; a right names what it is from, on which its act stands, its holder, and the rights that it carries and no other."
             (and (= [:part (:lane making)] (:place (get built "rows")) (:place (get built "a right lent to an agent")) (:covers lent) (:covers given))
                  (= [:part :a-part] (:covers (get-in (get built "one lent on to a run, in a part by name") [:facts 0 :softland.store/lent])))
                  (= {:holder agent :covers [:part (:lane making)] :from held :see true :write true} lent)
                  (= [held true true true] ((juxt :from :see :write :give) given))
                  (= [held] (:stands-on (get built "a right lent to an agent"))))
             [lent given]))))

;; ------------------------------------------------------ what waits for a reader

(defn- random-messages
  "Gives a random run of messages of one live read over a few places: a
  whole answer first, then changes and whole answers, and sometimes an end
  as its last thing."
  [^Random random]
  (let [places [[:a :k] [:b :k] [:c :k] [:d :k]]
        place-answer (fn [] (if (zero? (.nextInt random 4))
                              {:holds :no-fact-given}
                              {:holds :value :value (.nextInt random 100) :stamp (.nextInt random 1000)}))
        whole (fn [] {:anew {:lanes [:l] :left-out []
                             :places (into {} (keep (fn [place] (let [pa (place-answer)]
                                                                  (when-not (= :no-fact-given (:holds pa)) [place pa]))))
                                           places)}})
        change (fn [] {:changed (into {} (map (fn [_] [(nth places (.nextInt random 4)) (place-answer)]))
                                      (range (inc (.nextInt random 3))))})
        body (repeatedly (.nextInt random 12) (fn [] (if (zero? (.nextInt random 6)) (whole) (change))))]
    (cond-> (into [(whole)] body)
      (zero? (.nextInt random 3)) (conj {:ended {:could-not :keep-the-read-live}}))))

(defn- watching-checks []
  (check "A whole answer anew takes the place of the answer and the changes that wait."
         (= {:anew {:n 2}} (watching/merged {:anew {:n 1} :changed {[:a :k] 1}} {:anew {:n 2}})))
  (check "Of two changes of one place the later one stays, and a change of another place is kept beside it."
         (= {:anew {:n 1} :changed {[:a :k] 2 [:b :k] 1}}
            (-> {:anew {:n 1}}
                (watching/merged {:changed {[:a :k] 1 [:b :k] 1}})
                (watching/merged {:changed {[:a :k] 2}}))))
  (check "Nothing comes after an end: what waits with an end stays as it is."
         (let [waits (watching/merged {:changed {[:a :k] 1}} {:ended :word})]
           (= waits (-> waits (watching/merged {:anew {:n 9}}) (watching/merged {:changed {[:a :k] 9}})))))
  (check "What waits is handed on in order: the whole answer, the changes, the end; and nothing for nothing."
         (= [[{:anew {:n 1}} {:changed {[:a :k] 1}} {:ended :word}] [{:ended :word}] []]
            [(watching/messages {:anew {:n 1} :changed {[:a :k] 1} :ended :word})
             (watching/messages {:changed {} :ended :word})
             (watching/messages {})]))
  (check "A change of a read of many places puts a place in, and takes a place out that says no fact."
         (= {:places {[:b :k] {:holds :value :value 2}}}
            (watching/answer-after {:places {[:a :k] {:holds :value :value 1}}}
                                   {:changed {[:a :k] {:holds :no-fact-given} [:b :k] {:holds :value :value 2}}})))
  (check "A change of a read of one place puts its place-answer under :place."
         (= {:place {:holds :value :value 2}}
            (watching/answer-after {:place {:holds :no-fact-given}} {:changed {[:a :k] {:holds :value :value 2}}})))
  (let [random (Random. 20261120)
        runs (repeatedly 500 (fn [] (random-messages random)))
        slow-ok? (fn [messages]
                   ;; A reader who takes every message, and a reader for whom
                   ;; everything after a random point waited and was merged,
                   ;; hold the same answer at the end and both see the end.
                   (let [cut (.nextInt random (inc (count messages)))
                         [head tail] (split-at cut messages)
                         merged (if (seq tail) (watching/messages (reduce watching/merged tail)) [])
                         fast (reduce watching/answer-after nil messages)
                         slow (reduce watching/answer-after nil (concat head merged))]
                     (and (= fast slow)
                          (= (boolean (some :ended messages)) (boolean (some :ended (concat head merged))))
                          (<= (count merged) 3))))]
    (check "For 500 random runs of a live read's messages, a reader for whom a part of the run waited and was merged ends with the same answer as a reader who took each message, sees the end when there is one, and is handed three things at most for what waited."
           (every? slow-ok? runs)))
  (check "The transducer that ends a flow hands on the thing that ends it, and nothing after."
         (= [1 2 :end] (into [] (watching/through #{:end}) [1 2 :end 3 4]))))


(defn -main
  "Runs every check, prints the counts, and ends the process with a status."
  [& _]
  (credential-checks)
  (words-checks)
  (frame-checks)
  (number-checks)
  (acts-checks)
  (written-checks)
  (watching-checks)
  (finish))
