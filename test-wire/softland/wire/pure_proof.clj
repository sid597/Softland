(ns softland.wire.pure-proof
  "The proof of the wire's forms. It needs no cluster. One command, from the
  repository root:

    clojure -M:wire -m softland.wire.pure-proof

  It checks, each by cases: a credential (`softland.wire.credential`), the
  words and their check (`softland.wire.words`), one frame
  (`softland.wire.frame`), and what waits for a slow reader
  (`softland.wire.watching`). The checks of a frame and of what waits are
  the ones of the server's pure proof of 20 November 2026, carried as they
  were: the two namespaces came over unchanged but for their names. Two
  checks of a frame were added on 7 December 2026, with the frame's test of
  half of a surrogate pair; and on the same day, the checks of the scan
  that passes over a string, one of them over texts that test.check makes.

  State. It changes nothing outside its own process."
  (:require [clojure.edn :as edn]
            [clojure.string :as str]
            [clojure.test.check :as tc]
            [clojure.test.check.generators :as gen]
            [clojure.test.check.properties :as prop]
            [softland.store.act :as act]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.ids :as ids]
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
    (check "A send carries no act id: the door makes it from the act's who, lane and pick. A send or a series that names one beside its act, as the words before did, is turned away at that part, and so is the series' entry of the form before, an act with its act id."
           (= [{:refuse :part-not-known :at :act-id} {:refuse :part-not-known :at :act-id}
               {:refuse :not-a-plain-map :at :acts}]
              [(refused (assoc (:send each) :act-id uuid))
               (refused (assoc (:send-all each) :act-id uuid))
               (refused {:word :send-all :acts [[uuid an-act]]})])
           [(refused (assoc (:send each) :act-id uuid)) (refused {:word :send-all :acts [[uuid an-act]]})])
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
                (every? (fn [[_ {:keys [says status]}]] (and (string? says) (integer? status))) words/could-nots)))))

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

(defn- longest-read-token
  "The length of the longest token that clojure.edn reads of a text, as the
  reader itself reads it: it reads one form after another until the text
  ends or a form is no EDN. A token is a run of reads that `readToken` or
  `readNumber` asks for; each such run ends with the one read that the
  token does not keep, which stands for the token's first character, read
  by its caller. Between two tokens the reader always reads once for
  itself, so two runs never touch."
  [^String text]
  (let [runs (ArrayList.)
        run (long-array 1)
        close! (fn [] (when (pos? (aget run 0)) (.add runs (aget run 0)) (aset run 0 0)))
        reader (proxy [PushbackReader] [(StringReader. text)]
                 (read
                   ([] (if (contains? reads-of-a-token (caller-of-read))
                         (aset run 0 (inc (aget run 0)))
                         (close!))
                       (proxy-super read))
                   ([buffer] (proxy-super read buffer))
                   ([buffer offset length] (proxy-super read buffer offset length))))
        end (Object.)]
    (try
      (loop [] (when-not (identical? end (edn/read {:eof end} reader)) (recur)))
      (catch Throwable _ nil))
    (close!)
    (reduce max 0 runs)))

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
                                 "a" "é" "ᄀ" "\u2028"])]
               [3 (gen/fmap (fn [[piece n]] (apply str (repeat n piece)))
                            (gen/tuple (gen/elements ["7" "0" "a" "f" "N" "#" "'" "x" "ᄀ"]) (gen/choose 0 120)))]
               [2 (gen/elements ["\\\"" "\\\\" "\\u0041" "\\1" "\\n" "\\newline" "\\u" "\\o" "#_" "#{" "#:a{"
                                 "##Inf" "#inst \"2020\"" "#uuid " "#a " "1/2" "1.5e3M" "0x1F" "2r101" "+1" "-7"
                                 ":a/b" "nil" "true" "\"a\\\"b\"" "; x\n"])]
               [2 (gen/fmap frame/write gen/any-printable-equatable)]])
             0 40)))

(defn- frame-checks []
  (check "A text that holds one EDN form gives the form, with a UUID and a set as what they are."
         (= [:ok {:word :send :act {:facts #{1 2} :id #uuid "36f0101c-7668-4998-8ae8-239266573e6b"}}]
            (frame/read-one "  {:word :send :act {:facts #{1 2} :id #uuid \"36f0101c-7668-4998-8ae8-239266573e6b\"}}\n")))
  (check "A text with no form, with two forms, with a form that does not end, or with a tag that EDN does not know is no frame."
         (= [[:no :empty] [:no :more-than-one-form] [:no :not-edn] [:no :not-edn] [:no :not-edn] [:no :not-edn]]
            [(frame/read-one "  ") (frame/read-one "{} {}") (frame/read-one "{:word") (frame/read-one "#=(+ 1 2)")
             (frame/read-one "#softland/evil {}") (frame/read-one nil)]))
  (check "The longest token of a text is its longest run outside a string with no blank space, comma or character at which EDN ends a symbol: a string is passed over, `#` and `'` count as in a symbol, the character after a backslash begins a run whatever it is, a comment's runs count, and the rest of a string that does not end is one run."
         (= [0 2 5 4 7 5 4 2 4 6 3]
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
  (check "A token at the bound is read, a number of that many digits; and a string is held to no token's bound: a string as long as the store's longest value, with no blank space in it, is read."
         (let [digits (apply str (repeat frame/max-token-chars "7"))
               longest (apply str (repeat (:value-bytes declaration/text-ceilings) "7"))]
           (and (= :ok (first (frame/read-one digits)))
                (= [:ok longest] (frame/read-one (str "\"" longest "\""))))))
  (let [trials 3000
        result (tc/quick-check trials (prop/for-all [text texts-at-random]
                                        (<= (longest-read-token text) (frame/longest-token text))))]
    (check (str "For " trials " texts that test.check makes of EDN's own characters, runs of digits and letters, escapes, tags and printed forms, no token that clojure.edn reads outside a string is longer than the scan counts: so when the scan passes a text, the reader reads no token over the bound.")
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
  (check "Metadata is walked as the form is: a text whose metadata holds half of a surrogate pair alone, on the whole form or on a part of it, is no frame; metadata that holds none leaves the frame as it is."
         (= [[:no :an-unpaired-surrogate] [:no :an-unpaired-surrogate] [:ok {:word :who-am-i}]]
            [(frame/read-one "^{:x \"a\\ud834\"} {:word :who-am-i}")
             (frame/read-one "[^\"a\\ud834\" sym]")
             (frame/read-one "^{:x \"ok\"} {:word :who-am-i}")]))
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
  (watching-checks)
  (finish))
