(ns softland.store.door-proof
  "The proof of what the door does before the depot: the ceilings, the act
  id, the five stamps, the two digests, the signature check and the pacing.
  It needs no cluster. One command, from the repository root:

    clojure -M:store -m softland.store.door-proof

  It prints each of its sentences after PASSED or FAILED, prints each thing
  that it showed on a line that starts with SHOWN, prints those lines again
  together at the end, and exits with a status that is not zero when a
  check fails. A sentence of brief A (`R4/builds/A.md`, \"What done is\")
  starts with its number, as `[A 14]`.

  What it holds, and how far. `softland.store.door/send-act` hands each
  thing to `softland.store.door.additions/prepared` and appends what that
  gives, the `:thing`, to the lane's depot, and nothing when it gives a
  word. So this proof holds `prepared`: \"appended\" here is a `:thing` to
  append, and \"nothing appended\" is a word with none. The append itself,
  the read of a lane's depot and the answer by act id are Rama's calls in
  `door.clj`, and no proof on this branch runs them: the gates and the
  module that answer them are brief H's, and take this form only when H
  wires it. A frame's text is read before the door, by the wire's reader
  (`softland.wire.frame/read-one`), which this proof does not cover.

  The proof makes its keys with the JDK's Ed25519, and signs law 54's
  digest with them, as her tool would.

  State. The proof owns one atom: the lines that it showed, for the recap."
  (:require [clojure.test :refer [deftest is run-tests]]
            [softland.store.act :as act]
            [softland.store.door.additions :as additions]
            [softland.store.door.ceilings :as ceilings]
            [softland.store.door.declaration :as declaration]
            [softland.store.door.digest :as digest]
            [softland.store.door.ids :as ids]
            [softland.store.door.pacing :as pacing]
            [softland.store.door.signature :as signature]
            [softland.store.door.text :as text]
            [softland.store.door.words :as words])
  (:import [java.math BigDecimal BigInteger]
           [java.security KeyFactory KeyPairGenerator Signature]
           [java.security.spec PKCS8EncodedKeySpec]
           [java.util HexFormat UUID]))

(defonce ^{:private true
           :doc "The lines that the proof has printed with SHOWN, in order."}
  shown-lines (atom []))

(defn- shown
  [& xs]
  (let [line (apply print-str "SHOWN" xs)]
    (swap! shown-lines conj line)
    (println line)
    (flush)))

;; ------------------------------------------------------------------ cases

(defn- outcome
  [[_ f _]]
  (try (f)
       (catch Throwable t [:threw (.getSimpleName (class t)) (.getMessage t)])))

(defn- holds
  "Checks each case of a group: its function must give what the case says.
  Prints each case's sentence after PASSED or FAILED."
  [cases]
  (doseq [[what _ expected :as c] cases]
    (let [got (outcome c)
          ok (is (= expected got) what)]
      (println (if ok "PASSED" "FAILED") what)
      (when-not ok (println "  expected:" (pr-str expected)) (println "  got:     " (pr-str got)))))
  (count cases))

;; ---------------------------------------------------------------- fixtures

(defn- u [n] (UUID. 0 n))

(def ^:private asha :person.asha)
(def ^:private zed :person.zed)
(def ^:private lane (ids/lane-id asha (u 1)))
(def ^:private sign-in {:who asha :verifier (u 40) :at 12})

(def ^:private her-act
  {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes]
   :stands-on [(u 3)] :based-on {(u 61) 41}
   :facts [{:e :note-17 :k :title :v "Groceries, Friday" :replaces (u 60)}]})

(defn- given
  "What the door is given for one send: the sign-in, the time and the
  function of the base point."
  ([] (given 1797300000123 (fn [_] 4812) sign-in))
  ([time point] (given time point sign-in))
  ([time point who-signed-in] {:door-time time :base-point point :signed-in who-signed-in}))

(defn- through-the-door
  ([thing] (additions/prepared thing (given)))
  ([thing g] (additions/prepared thing g)))

(defn- word-of
  "The door's word, with what it carries, or :appended for a thing to
  append."
  [ready]
  (if (:could-not ready) (dissoc ready :appended) :appended))

(defn- hex [^bytes b] (.formatHex (HexFormat/of) b))

(defn- key-pair []
  (.generateKeyPair (KeyPairGenerator/getInstance "Ed25519")))

(defn- signed
  "Her signature of the act's law 54 digest with a key pair, under a key id."
  [thing kp key-id]
  (let [s (doto (Signature/getInstance "Ed25519")
            (.initSign (.getPrivate kp))
            (.update ^bytes (digest/digest thing)))]
    {:key key-id :bytes (hex (.sign s))}))

(def ^:private key-1 (key-pair))
(def ^:private key-2 (key-pair))
(def ^:private public-1 {:scheme :ed25519 :public (signature/public-hex (.getPublic key-1))})
(def ^:private public-2 {:scheme :ed25519 :public (signature/public-hex (.getPublic key-2))})

(defn- feeds-while
  "How many times the one text was fed while f ran, and what f gave: every
  digest is taken through `softland.store.door.text/feed`."
  [f]
  (let [n (atom 0)
        feed text/feed]
    (with-redefs [text/feed (fn [& args] (swap! n inc) (apply feed args))]
      (let [got (f)] [@n got]))))

(defn- ms-of
  "[milliseconds, what f gave]."
  [f]
  (let [t0 (System/nanoTime)
        got (f)]
    [(/ (- (System/nanoTime) t0) 1e6) got]))

;; ---------------------------------------------------------------- digests

(def ^:private stem
  "68 UTF-16 units, a quote, a new line and a letter outside the first plane
  among them: two texts that start with it are alike past the 64 characters
  that a made text keeps as its prefix, so their order is read piece by
  piece (`softland.store.door.text`)."
  (str (apply str (repeat 30 "s")) "\"q\"\n日本😀" (apply str (repeat 30 "t"))))

(def ^:private fixed-act
  "An act that holds a value of each class the form takes, for the
  literals that pin the bytes kept for good (B4); and collections inside a
  set and as keys of a map, whose texts are made as pieces and sorted, each
  alike to another past the 64th character (RA2, Break 2). The first set
  ends one vector in U+1F600, two UTF-16 units from D83D, and the other in
  U+FF61: by UTF-16 units the first comes first, by code points the second."
  {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes]
   :stands-on [(u 3)] :based-on {(u 61) 41}
   :facts [{:e :note-17 :k :title :v "Groceries, \"Friday\"\n日本 😀" :replaces (u 60)}
           {:e :note-17 :k :each
            :v [nil true false "" :word :ns/word (u 7) -42 Long/MAX_VALUE 12345678901234567890N
                (biginteger -98765432109876543210N) 2.0E23 -0.5 0.1 1.500M -2E+70M #{2 1 "b" "a"} {:b [2] :a {nil 1}}
                #{[(str stem "｡")] [(str stem "😀")]}
                #{#{(str stem "b") 1} #{(str stem "a")}}
                #{{:k (str stem "b") :j stem} {:k (str stem "a") :j stem}}
                {{:k (str stem "b")} 4 [(str stem "b")] 2 {:k (str stem "a")} 3 [(str stem "a")] 1}]}]
   :ends []})

(def ^:private fixed-other
  "A thing that no gate takes, for the literals that pin the bytes of what
  a gate refuses and keeps the digest of (RA2, Break 2): a list, a symbol, a
  ratio, bytes, not-a-number, infinity and two keywords that do not read
  back, each where the walk writes it as it meets it, and inside a set or a
  key, where its text is made as pieces and sorted."
  {:version 1 :who asha :lane lane :pick (u 2) :place [:part :notes] :stands-on [(u 3)]
   :facts [{:e :note-17 :k :each
            :v [(list 1 "a") 'a-symbol 1/3 (byte-array [0 1 -1]) Double/NaN Double/NEGATIVE_INFINITY
                (keyword nil "a/b") (keyword "a b")
                #{(list (str stem "b")) (list (str stem "a"))}
                #{[(str stem "a") (byte-array [2 3])] [(str stem "a") (byte-array [2])]}
                {[(str stem "a") 'x] 1 [(str stem "a") 1/3] 2 [(str stem "a") Double/NaN (keyword nil "c/d")] 3}]}]})

(def ^:private rfc-8032-key
  "The secret key of RFC 8032's first test of Ed25519 (section 7.1), as the
  JDK takes it, and its public key as the RFC gives it."
  {:private (.generatePrivate (KeyFactory/getInstance "Ed25519")
                              (PKCS8EncodedKeySpec.
                               (.parseHex (HexFormat/of) (str "302e020100300506032b657004220420"
                                                              "9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60"))))
   :public {:scheme :ed25519 :public "d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a"}})

(defn- rfc-8032-signature
  [^bytes message]
  (hex (.sign (doto (Signature/getInstance "Ed25519")
                (.initSign (:private rfc-8032-key))
                (.update message)))))

(def ^:private digest-cases
  [["The bytes kept for good are held to literals (B4): the base's id; her act's id; the one text of a fixed act that holds a value of each class, and collections inside a set and as keys of a map that are alike past their 64th character, its law 54 digest and its content digest; the signature of RFC 8032's first test, by the JDK; the signature of that act's digest by the RFC's first key, which the door's check takes under the RFC's public key; and the one text and the law 54 digest of a thing that no gate takes, which holds a list, a symbol, a ratio, bytes, not-a-number and keywords that do not read back, as the walk meets them and inside a set or a key (RA2, Break 2), which the door turns away. A change to the words an id is made from, to the hash, to the text of a part on either path by which it is written, to the order of a set or a map, or to the JVM's Ed25519 fails here."
    (fn []
      (let [ready (through-the-door fixed-act)
            sig (rfc-8032-signature (digest/digest fixed-act))]
        [(str ids/base-lane)
         (str (:act-id (through-the-door her-act)))
         (text/text (digest/what-was-sent fixed-act))
         (:digest ready)
         (digest/content-hex fixed-act)
         (rfc-8032-signature (byte-array 0))
         sig
         (signature/fault (:public rfc-8032-key) (digest/digest fixed-act) {:key (u 71) :bytes sig})
         (text/text (digest/what-was-sent fixed-other))
         (digest/hex-of fixed-other)
         (word-of (through-the-door fixed-other))]))
    ["854baadd-043a-8101-a02d-6512de3ba73c"
     "e2a6cc9a-965b-8c4f-a6f2-6b4fcc1ba36f"
     "{:based-on {#uuid \"00000000-0000-0000-0000-00000000003d\" 41} :ends [] :facts [{:e :note-17 :k :title :replaces #uuid \"00000000-0000-0000-0000-00000000003c\" :v \"Groceries, \\\"Friday\\\"\\n日本 😀\"} {:e :note-17 :k :each :v [nil true false \"\" :word :ns/word #uuid \"00000000-0000-0000-0000-000000000007\" -42 9223372036854775807 12345678901234567890N -98765432109876543210N 2.0E23 -0.5 0.1 1.5M -2E+70M #{\"a\" \"b\" 1 2} {:a {nil 1} :b [2]} #{[\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttt😀\"] [\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttt｡\"]} #{#{\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\"} #{\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀ttttttttttttttttttttttttttttttb\" 1}} #{{:j \"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttt\" :k \"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\"} {:j \"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttt\" :k \"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀ttttttttttttttttttttttttttttttb\"}} {[\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\"] 1 [\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀ttttttttttttttttttttttttttttttb\"] 2 {:k \"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\"} 3 {:k \"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀ttttttttttttttttttttttttttttttb\"} 4}]}] :lane #uuid \"85548ac1-603d-83f5-adba-c8e0ca195662\" :pick #uuid \"00000000-0000-0000-0000-000000000002\" :place [:part :notes] :stands-on [#uuid \"00000000-0000-0000-0000-000000000003\"] :version 1 :who :person.asha}"
     "cbbff61adf1f761e1219c85594fe241bda7dd7f092dc9a89a303926b0652a71e"
     "89d3eef2e98f29afa7ec6aadfc9696e036e9bd3ffde7330a333a5829335a9b59"
     "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e065224901555fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b"
     "40858da137b57eca315d059610ce964205f368c115491c5a6235821ebbee8a82c032d8b522790016483ac25e9714ee4f18872314c2a174566bd6a18d92c56c0f"
     nil
     "{:facts [{:e :note-17 :k :each :v [(1 \"a\") #other clojure.lang.Symbol #other clojure.lang.Ratio #bytes 3 \"0001ff\" #double \"NaN\" #double \"-Infinity\" #keyword nil \"a/b\" #keyword nil \"a b\" #{(\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\") (\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀ttttttttttttttttttttttttttttttb\")} #{[\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\" #bytes 1 \"02\"] [\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\" #bytes 2 \"0203\"]} {[\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\" #double \"NaN\" #keyword nil \"c/d\"] 3 [\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\" #other clojure.lang.Ratio] 2 [\"ssssssssssssssssssssssssssssss\\\"q\\\"\\n日本😀tttttttttttttttttttttttttttttta\" #other clojure.lang.Symbol] 1}]}] :lane #uuid \"85548ac1-603d-83f5-adba-c8e0ca195662\" :pick #uuid \"00000000-0000-0000-0000-000000000002\" :place [:part :notes] :stands-on [#uuid \"00000000-0000-0000-0000-000000000003\"] :version 1 :who :person.asha}"
     "c5be17bbdaed0d44f20bd2bab7f0fc9dbc6954b7fc9fcb439b79f1112678360c"
     {:could-not :read-the-act}]]

   ["The text of a double is the JVM's Double/toString, which since JDK 19 is the shortest text that reads back as the same double; the store requires JDK 21 or later (src-store/README.md), this JVM is one, and these texts are pinned (sitting 3, A2's line 8): 2.0E23, which a JDK before 19 writes 1.9999999999999998E23; 8.41E21; the least double and the least normal one; the greatest; 2^63 and 2^53 + 1, which reads as 2^53; and negative zero, which the text writes as 0.0."
    (fn []
      [(<= 21 (.feature (Runtime/version)))
       (mapv text/text [2.0E23 1.0E23 8.41E21 0.1 (/ 1.0 3) 1.0E-7 1.0E7 123456.789 -1.5E-300 4.9E-324
                        2.2250738585072014E-308 Double/MAX_VALUE 9.223372036854776E18 9.007199254740993E15 -0.0])])
    [true ["2.0E23" "1.0E23" "8.41E21" "0.1" "0.3333333333333333" "1.0E-7" "1.0E7" "123456.789" "-1.5E-300" "4.9E-324"
           "2.2250738585072014E-308" "1.7976931348623157E308" "9.223372036854776E18" "9.007199254740992E15" "0.0"]]]

   ["The store does not load on a JVM that writes a double as another text (RA2, Break 7): text.clj, as it loads, has the JVM's Double/toString write 2e23 and throws when the text is not 2.0E23, naming the text and JDK 21; the same test given JDK 17's text of 2e23, 1.9999999999999998E23, throws so, and on this JVM it passes."
    (fn []
      (let [jdk-17 (fn [_] "1.9999999999999998E23")
            thrown (try (text/check-double-text! jdk-17) :no-throw
                        (catch clojure.lang.ExceptionInfo e
                          [(:written (ex-data e)) (boolean (re-find #"JDK 21" (.getMessage e)))]))]
        [(text/check-double-text! (fn [d] (Double/toString d))) thrown]))
    [nil ["1.9999999999999998E23" true]]]

   ["[A 12] Law 54's digest is of what she sent: the same act through two doors, at two times, at two base points, and signed by two of her keys, has one digest; a changed field or a changed pick has another."
    (fn []
      (let [one (through-the-door (assoc her-act :signature (signed her-act key-1 (u 71)))
                                  (given 1797300000123 (fn [_] 4812)))
            two (through-the-door (assoc her-act :signature (signed her-act key-2 (u 72)))
                                  (given 1797300999999 (fn [_] 4900) (assoc sign-in :at 4899)))
            changed [(assoc her-act :pick (u 9)) (assoc her-act :place [:fixed-path])
                     (assoc her-act :stands-on []) (assoc her-act :based-on {})
                     (update-in her-act [:facts 0 :v] str "!") (assoc her-act :ends [(u 5)])
                     (dissoc her-act :based-on) (assoc her-act :facts (list (first (:facts her-act))))]]
        [(= (:digest one) (:digest two))
         (= (:digest one) (digest/hex-of (:thing one)) (digest/hex-of (:thing two)) (digest/hex-of her-act))
         (java.util.Arrays/equals ^bytes (digest/digest her-act) ^bytes (:digest (digest/weighed (:thing two) 1000000)))
         (count (set (cons (:digest one) (map #(:digest (through-the-door %)) changed))))]))
    [true true true 9]]

   ["the door's digest is 32 bytes, as 64 hex digits, and the gate's weight of the record is the bytes of its one text"
    (fn [] (let [ready (through-the-door her-act)]
             [(alength ^bytes (digest/digest her-act)) (count (:digest ready))
              (= (:weight (digest/weighed (:thing ready) 1000000))
                 (count (.getBytes ^String (text/text (:thing ready)) "UTF-8")))]))
    [32 64 true]]

   ["[A 13] The content digest is the same for two acts that differ only in :who, :pick, :lane, :stands-on or :based-on, and differs when :version, :place, :facts or :ends differs. It is 32 bytes."
    (fn []
      (let [c (digest/content-hex her-act)
            same [(assoc her-act :who zed) (assoc her-act :pick (u 9)) (assoc her-act :lane (ids/lane-id zed (u 1)))
                  (assoc her-act :stands-on [(u 8) (u 9)]) (assoc her-act :based-on "something else")
                  (dissoc her-act :based-on :stands-on :who :pick :lane)]
            other [(assoc her-act :version 2) (assoc her-act :place [:part :other])
                   (update-in her-act [:facts 0 :v] str "!") (assoc her-act :ends [(u 5)])]]
        [(mapv #(= c (digest/content-hex %)) same)
         (mapv #(= c (digest/content-hex %)) other)
         (digest/content-hex (assoc her-act :version 2))
         (alength ^bytes (digest/content-digest her-act))
         (= c (digest/content-hex (assoc her-act :ends [] :facts (list (first (:facts her-act))))))]))
    [(vec (repeat 6 true)) (vec (repeat 4 false)) nil 32 true]]

   ["the text of a string is the string as Clojure prints it to be read back: escape-of gives char-escape-string for each of the 65,536 UTF-16 units, and the text of a string that holds each of them, and of strings that start or end with an escaped character, is pr-str's"
    (fn []
      (let [every-unit (apply str (map char (range 65536)))]
        [(every? (fn [c] (= (text/escape-of c) (char-escape-string (char c)))) (range 65536))
         (mapv #(= (text/text %) (pr-str %)) [every-unit "" "\"" "a\\" "\nb\n" "\b\f\r\t" "plain" "日本\"語"])]))
    [true (vec (repeat 8 true))]]

   ["An item that the act itself starts is named in its content by its place in the act, not by its id (sitting 3, line 4): an owner act that seats Ben by the ownership it starts has one content digest from Asha with pick 2, from Asha with pick 3 and from Zed with pick 2, and its content names that ownership 0; a lend from a permission the same act gives names it 0 too. The act as she sends it keeps the hash id. Zed sending her facts as she wrote them has another content digest: that seat names no item of his act."
    (fn []
      (let [x (u 33)
            state (u 34)
            owner-act (fn [who pick]
                        (let [own (ids/item-id (ids/act-id who lane pick) 0)]
                          {:version 1 :who who :lane lane :pick pick :place [:fixed-path] :stands-on [x state]
                           :facts [{:softland.store/ownership {:person :person.ben}}
                                   {:softland.store/owner-state
                                    {:seats [{:ownership x :person asha :weight 1} {:ownership own :person :person.ben :weight 1}]
                                     :T 2 :counting :weights :signatures false
                                     :voice {:dies-with-state true :taken-back true :lent false}
                                     :stops-clock :any-taken-act-on-the-fixed-path}}]}))
            lending (fn [who pick]
                      (let [own (ids/item-id (ids/act-id who lane pick) 0)]
                        (assoc her-act :who who :pick pick
                               :facts [{:softland.store/given {:holder :person.ben :covers [:part :notes] :see true :from (u 30)}}
                                       {:softland.store/lent {:holder (ids/party :agent (ids/agent-id who (u 7)))
                                                              :covers [:part :notes] :see true :from own}}])))
            a1 (owner-act asha (u 2))
            seat-of (fn [x i] (get-in x [:facts 1 :softland.store/owner-state :seats i :ownership]))]
        [(count (set (map digest/content-hex [a1 (owner-act asha (u 3)) (owner-act zed (u 2))])))
         [(seat-of (act/content a1) 1) (seat-of (act/content a1) 0)]
         (= (seat-of a1 1) (ids/item-id (ids/act-id asha lane (u 2)) 0))
         (= (digest/content-hex a1) (digest/content-hex (assoc (owner-act zed (u 2)) :facts (:facts a1))))
         (get-in (act/content (lending asha (u 2))) [:facts 1 :softland.store/lent :from])
         (= (digest/content-hex (lending asha (u 2))) (digest/content-hex (lending asha (u 5))))]))
    [1 [0 (u 33)] true false 0 true]]

   ["An own item is renamed by the part that holds it, as the form declares (:names-an-item), not by the kind of leaf (RA2, Break 6): one act from Asha with pick 2, from Asha with pick 3 and from Zed with pick 2 has one content, and its content names the item 0, where it is a seat, a lend's :from, a narrowing's :of, a voice's :under, a challenge's :against, a row's entity :e, a row's key :k, the place, a cover and :ends; the :pick of \"whose agent\", which is no item, is kept as she wrote it, though it is an own item's id, so the three acts have three contents."
    (fn []
      (let [own (fn [who pick i] (ids/item-id (ids/act-id who lane pick) i))
            senders [[asha (u 2)] [asha (u 3)] [zed (u 2)]]
            act-of (fn [who pick place facts & more]
                     (merge {:version 1 :who who :lane lane :pick pick :place place :stands-on [(u 3)] :facts facts}
                            (apply hash-map more)))
            ben :person.ben
            seats (fn [o] {:softland.store/owner-state
                           {:seats [{:ownership (u 33) :person asha :weight 1} {:ownership o :person ben :weight 1}]
                            :T 2 :counting :weights :signatures false
                            :voice {:dies-with-state true :taken-back true :lent false}
                            :stops-clock :any-taken-act-on-the-fixed-path}})
            own-ship {:softland.store/ownership {:person ben}}
            given {:softland.store/given {:holder ben :covers [:part :notes] :see true :from (u 30)}}
            places [[(fn [o] [[:fixed-path] [own-ship (seats o)]]) [:facts 1 :softland.store/owner-state :seats 1 :ownership]]
                    [(fn [o] [[:part :notes] [given {:softland.store/lent {:holder ben :covers [:part :notes] :see true :from o}}]]) [:facts 1 :softland.store/lent :from]]
                    [(fn [o] [[:part :notes] [given {:softland.store/narrowing {:of o :to {:covers [:part :notes] :see true}}}]]) [:facts 1 :softland.store/narrowing :of]]
                    [(fn [o] [[:fixed-path] [(seats (u 34)) {:softland.store/voice {:agrees-to (apply str (repeat 64 "a")) :under o}}]]) [:facts 1 :softland.store/voice :under]]
                    [(fn [o] [[:fixed-path] [own-ship {:softland.store/challenge {:against o}}]]) [:facts 1 :softland.store/challenge :against]]
                    [(fn [o] [[:part :notes] [given {:e o :k :why :v "asked"}]]) [:facts 1 :e]]
                    [(fn [o] [[:part :notes] [given {:e :doc :k o :v "asked"}]]) [:facts 1 :k]]
                    [(fn [o] [[:part o] [given]]) [:place 1]]
                    [(fn [o] [[:part :notes] [(assoc-in given [:softland.store/given :covers] [:part o])]]) [:facts 0 :softland.store/given :covers 1]]
                    [(fn [o] [[:part :notes] [given] :ends [o]]) [:ends 0]]]
            one (fn [[make at]]
                  (let [acts (mapv (fn [[who pick]] (let [[place facts & more] (make (own who pick 0))]
                                                      (apply act-of who pick place facts more)))
                                   senders)]
                    [(count (set (map digest/content-hex acts))) (get-in (act/content (first acts)) at)]))
            agent-act (fn [who pick] (act-of who pick [:part :notes]
                                             [{:softland.store/whose-agent {:agent (ids/party :agent (ids/agent-id who (u 7))) :pick (own who pick 0)}}]))]
        [(mapv one places)
         (count (set (map (fn [[who pick]] (digest/content-hex (agent-act who pick))) senders)))
         (= (own asha (u 2) 0) (get-in (act/content (agent-act asha (u 2))) [:facts 0 :softland.store/whose-agent :pick]))]))
    [(vec (repeat 10 [1 0])) 3 true]]])

;; ---------------------------------------------------------------- the stamps

(def ^:private stamp-cases
  [["[A 14] The door adds the five stamps and nothing else; what she sent, her pick and her signature with it, is on the record unchanged."
    (fn []
      (let [sig (signed her-act key-1 (u 71))
            thing (assoc her-act :signature sig)
            {record :thing} (through-the-door thing)]
        [(sort (remove (set (keys thing)) (keys record)))
         (= thing (apply dissoc record declaration/stamp-parts))
         (identical? (:pick thing) (:pick record))
         (identical? sig (:signature record))
         (identical? (:facts thing) (:facts record))
         (select-keys record [:door-time :rules-edition :base-point :signed-in])]))
    [(sort [:act-id :door-time :rules-edition :base-point :signed-in]) true true true true
     {:door-time 1797300000123 :rules-edition 1 :base-point 4812 :signed-in sign-in}]]

   ["a thing that already holds a part that the door stamps is not appended: the door writes over nothing"
    (fn [] (mapv #(word-of (through-the-door (assoc her-act % nil))) declaration/stamp-parts))
    (mapv (fn [p] {:could-not :add-its-parts :at p}) [:act-id :door-time :rules-edition :base-point :signed-in])]

   ["[A 15] The act id the door stamps is the one made from her :who, :lane and :pick."
    (fn []
      (let [{record :thing act-id :act-id} (through-the-door her-act)]
        [(= act-id (:act-id record) (ids/act-id asha lane (u 2)))
         (ids/made-from? :act act-id asha lane (u 2))
         (declaration/stray-reason record)
         (= act-id (:act-id (through-the-door her-act (given 1 (fn [_] 0)))))
         (not= act-id (:act-id (through-the-door (assoc her-act :pick (u 9)))))
         (declaration/stray-reason (assoc record :act-id (u 9)))
         (declaration/stray-reason (assoc record :pick (u 9)))]))
    [true true nil true true :act-id-not-made-from-the-act :act-id-not-made-from-the-act]]

   ["A thing whose sign-in names another party than its :who is a stray, answered under no id, so nobody else can use her id (law 54): Zed, signed in, sending another thing under Asha's :who, lane and pick, or her own act bit for bit; a thing with no sign-in, or one that names nobody. Her own act, sent by her, is no stray."
    (fn []
      (let [as-zed (given 5 (fn [_] 1) (assoc sign-in :who zed))
            {hers :thing} (through-the-door her-act)
            his (through-the-door (assoc her-act :facts [{:e :x :k :y :v "anything"}]) as-zed)
            copy (through-the-door her-act as-zed)]
        [(declaration/stray-reason hers)
         (declaration/stray-reason (:thing his))
         (declaration/stray-reason (:thing copy))
         (= (:act-id hers) (:act-id his) (:act-id copy))
         (declaration/stray-reason (dissoc hers :signed-in))
         (declaration/stray-reason (assoc hers :signed-in "asha"))
         (declaration/stray-reason (assoc hers :signed-in {:verifier (u 40) :at 12}))]))
    [nil :sender-not-who-signed-in :sender-not-who-signed-in true
     :sender-not-who-signed-in :sender-not-who-signed-in :sender-not-who-signed-in]]

   ["The gate's check gives a stray's word itself, first, apart from a refusal, so a gate that calls the check alone takes no stray (RA2, Break 4): {:stray word} for Zed's thing under Asha's :who, lane and pick, for her own act bit for bit sent by Zed, for a record whose act id is not made from it, for one with no act id, and for a stray that is over a ceiling too; her own act is :ok."
    (fn []
      (let [as-zed (given 5 (fn [_] 1) (assoc sign-in :who zed))
            {hers :thing} (through-the-door her-act)
            his (:thing (through-the-door (assoc her-act :facts [{:e :x :k :y :v "anything"}]) as-zed))
            copy (:thing (through-the-door her-act as-zed))
            over (assoc-in his [:facts 0 :v] (vec (repeat 70000 1)))]
        [(declaration/check his)
         (declaration/check copy)
         (declaration/check (assoc hers :act-id (u 9)))
         (declaration/check (dissoc hers :act-id))
         (declaration/check over)
         (contains? (declaration/check hers) :ok)]))
    [{:stray :sender-not-who-signed-in} {:stray :sender-not-who-signed-in} {:stray :act-id-not-made-from-the-act}
     {:stray :no-act-id} {:stray :sender-not-who-signed-in} true]]

   ["no act id is made from a thing whose :who, :lane or :pick is not usable, and nothing is appended"
    (fn [] (mapv #(word-of (through-the-door %))
                 [(assoc her-act :who "asha") (assoc her-act :lane :alice) (dissoc her-act :pick)]))
    [{:could-not :make-an-act-id :at :who} {:could-not :make-an-act-id :at :lane}
     {:could-not :make-an-act-id :at :pick}]]

   ["[A 16] The base point the door stamps is never ahead of the one its function gave it."
    (fn []
      [(mapv (fn [p] (:base-point (:thing (through-the-door her-act (given 5 (fn [_] p)))))) [0 7 4812 Long/MAX_VALUE])
       (mapv (fn [f] (word-of (through-the-door her-act (given 5 f))))
             [(fn [_] -1) (fn [_] "4812") (fn [_] 4812.0) (fn [_] (throw (ex-info "the task is away" {}))) nil])
       (let [asked (atom nil)]
         (through-the-door her-act (given 5 (fn [l] (reset! asked l) 3))) (= lane @asked))])
    [[0 7 4812 Long/MAX_VALUE]
     (vec (repeat 5 {:could-not :stamp-the-base-point :lane lane}))
     true]]

   ["the sign-in outcome is stamped as its caller gave it in its one form: who signed in, the id of the sign-in way, a base point; an outcome of another form is not stamped and nothing is appended"
    (fn [] [(:signed-in (:thing (through-the-door her-act (given 5 (fn [_] 1) {:who :agent.x :verifier (u 40) :at 0}))))
            (:signed-in (:thing (through-the-door her-act (given 5 (fn [_] 1) {:who (ids/party :agent (ids/agent-id asha (u 7))) :verifier (u 40) :at 0}))))
            (mapv #(word-of (through-the-door her-act (given 5 (fn [_] 1) %)))
                  [nil {:who asha :verifier (u 40)} {:who asha :verifier :google :at 1} {:who "asha" :verifier (u 40) :at 1}])])
    [nil {:who (ids/party :agent (ids/agent-id asha (u 7))) :verifier (u 40) :at 0}
     (vec (repeat 4 {:could-not :stamp-the-sign-in}))]]

   ["The sign-in way of a sign-in is the id of a sign-in way or the word :deploy, which the base's first acts carry (sitting 3, line 7 and answer B): the door stamps :deploy as its caller gives it, and the gate's check takes it on any record, her act and an \"I am here\" among them; whether the deploy may say an act is the gate's rule, not the form's. Another word, a text or nil is no sign-in way, and nothing is appended."
    (fn []
      (let [deploy {:who asha :verifier :deploy :at 0}
            here (assoc her-act :place [:fixed-path] :facts [{:softland.store/i-am-here {}}])
            ready (mapv #(through-the-door % (given 5 (fn [_] 1) deploy)) [her-act here])]
        [(mapv #(get-in % [:thing :signed-in :verifier]) ready)
         (mapv #(contains? (declaration/check (:thing %)) :ok) ready)
         (mapv #(word-of (through-the-door her-act (given 5 (fn [_] 1) (assoc sign-in :verifier %))))
               [:google :deploy/x "deploy" nil])]))
    [[:deploy :deploy] [true true] (vec (repeat 4 {:could-not :stamp-the-sign-in}))]]

   ["[A 17] No record holds a token or an email: the form refuses every field that is not declared, on the act, in the sign-in and in the signature."
    (fn []
      (let [{record :thing} (through-the-door her-act)]
        [(:refuse (declaration/check (assoc record :token "ya29.x")))
         (:refuse (declaration/check (assoc record :email "asha@example.org")))
         (:refuse (declaration/check (assoc-in record [:signed-in :email] "asha@example.org")))
         (:refuse (declaration/check (assoc record :signature {:key (u 71) :bytes "00" :token "x"})))
         (word-of (through-the-door her-act (given 5 (fn [_] 1) (assoc sign-in :email "asha@example.org"))))
         (word-of (through-the-door her-act (given 5 (fn [_] 1) (assoc sign-in :token "ya29.x"))))
         (:refuse (act/parse (assoc her-act :email "asha@example.org")))]))
    [:unknown-part :unknown-part :unknown-part :unknown-part
     {:could-not :stamp-the-sign-in} {:could-not :stamp-the-sign-in} :unknown-part]]

   ["the gate's check of the record: the act in its one form with its five stamps, its rows' values as text; whether its sign-in names its :who is the test for a stray, whose word is a stray's and not one of the check's refusals"
    (fn [] (let [{record :thing} (through-the-door her-act)
                 {checked :ok} (declaration/check record)]
             [(first (:facts checked)) (:ends checked) (:base-point checked)
              (contains? (set declaration/stray-reasons) :sender-not-who-signed-in)
              (contains? declaration/reasons :sender-not-who-signed-in)]))
    [{:e :note-17 :k :title :text "\"Groceries, Friday\"" :replaces (u 60)} [] 4812 true false]]])

;; ---------------------------------------------------------------- what she had seen

(def ^:private based-on-cases
  [["[A 9, the record] :based-on of its form, a map from a 16-byte id to a whole number from 0 to 2^62 - 1, is on the depot's record as it was sent, and the gate's check takes it. For a :based-on of another form the door appends nothing, :take-its-based-on, and the gate's check of such a thing that reached a depot without a door refuses it for its form."
    (fn []
      (let [taken [{(u 61) 41} {} nil (into {} (map (fn [i] [(u (+ 1000 i)) i])) (range 4096))]
            refused [{(u 61) -5} [(u 61)] "the morning's list" {:any {:thing #{1 2}}} {(u 61) 41.5}
                     {(u 61) (apply str (repeat 1000000 "x"))}]
            stamped (fn [x] (assoc x :act-id (ids/act-id asha lane (u 2)) :door-time 1 :rules-edition 1 :base-point 0 :signed-in sign-in))]
        [(mapv #(identical? % (:based-on (:thing (through-the-door (assoc her-act :based-on %))))) taken)
         (mapv #(contains? (declaration/check (:thing (through-the-door (assoc her-act :based-on %)))) :ok) taken)
         (mapv #(word-of (through-the-door (assoc her-act :based-on %))) refused)
         (mapv #(:refuse (declaration/check (stamped (assoc her-act :based-on %)))) refused)]))
    [(vec (repeat 4 true)) (vec (repeat 4 true))
     (vec (repeat 6 {:could-not :take-its-based-on}))
     (vec (repeat 6 :based-on-not-ids-to-whole-numbers))]]])

;; ---------------------------------------------------------------- ceilings

(defn- over-each
  "One thing over each ceiling, and one just within it."
  []
  (let [many (fn [n f] (vec (map f (range n))))
        row (fn [v] {:e :n :k :t :v v})
        nested (fn [n] (loop [v 1 i 0] (if (< i n) (recur [v] (inc i)) v)))
        zeros (fn [n] (BigDecimal. (.pow BigInteger/TEN (int n))))]
    {:facts          [(assoc her-act :facts (many 1025 #(row %))) (assoc her-act :facts (many 1024 #(assoc (row %) :e (keyword (str "n" %)))))]
     :stands-on      [(assoc her-act :stands-on (many 1025 u)) (assoc her-act :stands-on (many 1024 u))]
     :ends           [(assoc her-act :ends (many 1025 u)) (assoc her-act :ends (many 1024 u))]
     :based-on       [(assoc her-act :based-on (into {} (map (fn [i] [(u i) i])) (range 4097)))
                      (assoc her-act :based-on (into {} (map (fn [i] [(u i) i])) (range 4096)))]
     :depth          [(assoc her-act :facts [(row (nested 258))]) (assoc her-act :facts [(row (nested 257))])]
     :id-text        [(assoc her-act :facts [{:e (keyword (apply str (repeat 256 "e"))) :k :t :v 1}])
                      (assoc her-act :facts [{:e (keyword (apply str (repeat 255 "e"))) :k :t :v 1}])]
     :keyword-bytes  [(assoc her-act :facts [(row (keyword (apply str (repeat 1024 "v"))))])
                      (assoc her-act :facts [(row (keyword (apply str (repeat 1023 "v"))))])]
     :number-bits    [(assoc her-act :facts [(row (.shiftLeft BigInteger/ONE (int (:number-bits ceilings/ceilings))))])
                      (assoc her-act :facts [(row (.shiftLeft BigInteger/ONE (int (dec (:number-bits ceilings/ceilings)))))])]
     :trailing-zeros [(assoc her-act :facts [(row (zeros 65))]) (assoc her-act :facts [(row (zeros 64))])]
     :parts          [(assoc her-act :facts [(row (vec (repeat (:parts ceilings/ceilings) 0)))])
                      (assoc her-act :facts [(row (vec (repeat (- (:parts ceilings/ceilings) 100) 0)))])]
     :thing-bytes    [(assoc her-act :facts [(row (apply str (repeat (:thing-bytes ceilings/ceilings) "b")))])
                      (assoc her-act :facts [(row (apply str (repeat (- (:thing-bytes ceilings/ceilings) 1000) "b")))])]}))

(def ^:private ceiling-cases
  [["The numbers are held to literals, so a change to one fails here (RA2, Break 2; a ceiling cannot be lowered while an edition that took more is read, law 49): the eleven ceilings, :facts, :stands-on and :ends 1,024, :based-on 4,096, :depth 260, :id-text 256, :keyword-bytes 1,024, :number-bits 256, :trailing-zeros 64, :parts 65,536 and :thing-bytes 25,165,824, 24 MiB; :value-bytes 1,048,576 and :act-bytes 18,874,368; and the pacing's two, 64 of each of its two kinds in a window and 8,192 bytes for a thing of either (Sid, 16 December 2026, on R5/A2-read.md questions 1 to 3). :keyword-bytes is H4m's, a session's number put to Sid and not typed by him; the bound on a token's text, 65,536 characters, stays the declaration's."
    (fn [] [ceilings/ceilings ceilings/ceiling-order declaration/text-ceilings pacing/free-pace pacing/free-bytes declaration/max-token-text])
    [{:facts 1024 :stands-on 1024 :ends 1024 :based-on 4096 :depth 260 :id-text 256 :keyword-bytes 1024
      :number-bits 256 :trailing-zeros 64 :parts 65536 :thing-bytes 25165824}
     [:facts :stands-on :ends :based-on :depth :id-text :keyword-bytes :number-bits :trailing-zeros :parts :thing-bytes]
     {:value-bytes 1048576 :act-bytes 18874368}
     {:takes-away 64 :i-am-here 64}
     8192
     65536]]

   ["[A 18] A thing over a ceiling (bytes, parts, depth, entries of :facts, :stands-on, :ends or :based-on, id length, the length of a keyword in a value, bits of a number, zeros of a decimal) is turned away with nothing appended and no digest taken."
    (fn []
      (let [each (over-each)]
        (into {}
              (map (fn [c]
                     (let [[over within] (get each c)
                           [fed-over ready-over] (feeds-while #(through-the-door over))
                           [fed-within ready-within] (feeds-while #(through-the-door within))]
                       [c [(word-of ready-over) fed-over (word-of ready-within) (pos? (long fed-within))]])))
              ceilings/ceiling-order)))
    (into {} (map (fn [c] [c [{:could-not :fit-the-ceilings :ceiling c} 0 :appended true]])) ceilings/ceiling-order)]

   ["the gate holds a thing that reached its depot without a door to the same ceilings, first, each with its word"
    (fn []
      (let [each (over-each)
            stamped (fn [x] (assoc x :act-id (ids/act-id asha lane (u 2)) :door-time 1 :rules-edition 1 :base-point 0 :signed-in sign-in))]
        (into {} (map (fn [c] [c (:refuse (declaration/check (stamped (first (get each c)))))])) ceilings/ceiling-order)))
    (into {} (map (fn [c] [c (get ceilings/refusal-words c)])) ceilings/ceiling-order)]

   ["An id or a word in a setting's or a piece's value is held to the length of an id, as a row's key is: a marked key of 256 letters, or of 60,000, in a setting's value, and a sign-in way of 256 letters in a piece's, are turned away by :id-text, and a marked key of 255 letters is appended. A keyword of 300 letters in a row's value is a value's, held to :keyword-bytes, and is appended; in :based-on, which holds ids and numbers and no value, it is held to :id-text."
    (fn []
      (let [kw (fn [n] (keyword (apply str (repeat n "k"))))
            marked (fn [n] (assoc her-act :place [:fixed-path] :facts [{:softland.store/setting {:name :marked-keys :value #{(kw n)}}}]))]
        (mapv #(word-of (through-the-door %))
              [(marked 256) (marked 60000)
               (assoc her-act :lane ids/base-lane :place [:policy] :facts [{:softland.store/piece {:piece :sign-in-way :value (kw 256)}}])
               (marked 255)
               (assoc-in her-act [:facts 0 :v] (kw 300))
               (assoc her-act :based-on {(u 61) (kw 300)})])))
    [{:could-not :fit-the-ceilings :ceiling :id-text} {:could-not :fit-the-ceilings :ceiling :id-text}
     {:could-not :fit-the-ceilings :ceiling :id-text} :appended :appended {:could-not :fit-the-ceilings :ceiling :id-text}]]

   ["A keyword in a value is held to the bytes of the UTF-8 of its printed text, colon, namespace and name, which Rama's writer counts in 16 bits and cannot write from 32,768 (RH2 4, H4m): 341 'あ' (1,024 bytes) are appended and 342 (1,027) turned away, as are a namespace and a name of 511 letters each (1,024) and of 512 (1,026); RH2's keyword of 25,000 'あ' (25,001 characters, 75,000 bytes), and one of 32,768 letters, are turned away by :keyword-bytes, and the gate's check refuses each that reached its depot without a door as :number-or-keyword-too-long."
    (fn []
      (let [in-v (fn [kw] (assoc-in her-act [:facts 0 :v] kw))
            kw (fn [n s] (keyword (apply str (repeat n s))))
            stamped (fn [x] (assoc x :act-id (ids/act-id asha lane (u 2)) :door-time 1 :rules-edition 1 :base-point 0 :signed-in sign-in))
            things [(in-v (kw 341 "あ")) (in-v (kw 342 "あ"))
                    (in-v (keyword (apply str (repeat 511 "n")) (apply str (repeat 511 "k"))))
                    (in-v (keyword (apply str (repeat 512 "n")) (apply str (repeat 512 "k"))))
                    (in-v (kw 25000 "あ")) (in-v (kw 32768 "k"))]]
        [(mapv #(word-of (through-the-door %)) things)
         (mapv #(:refuse (declaration/check (stamped %))) (drop 4 things))]))
    (let [over {:could-not :fit-the-ceilings :ceiling :keyword-bytes}]
      [[:appended over :appended over over over]
       [:number-or-keyword-too-long :number-or-keyword-too-long]])]

   ["The door and the gate's check hold one thing to one ceiling: the check walks the record without the door's five stamps, whose own form bounds them, so a thing at the edge of the parts or of the bytes that the door appends is not refused by the check for that ceiling, and one a part or a byte past it is turned away by the door and refused by the check of a record that holds it (RA2, Break 5): a vector of the most numbers within the parts, and a string of the most letters within the bytes, which the check refuses as a value over 1 MiB."
    (fn []
      (let [row (fn [v] (assoc her-act :facts [{:e :n :k :t :v v}]))
            greatest (fn [make lo hi]
                       (loop [lo lo hi hi]
                         (if (>= lo hi) lo
                             (let [mid (quot (+ lo hi 1) 2)]
                               (if (nil? (ceilings/over (make mid))) (recur mid hi) (recur lo (dec mid)))))))
            numbers (fn [n] (row (vec (repeat n 7))))
            letters (fn [n] (row (apply str (repeat n "b"))))
            stamped (fn [x] (assoc x :act-id (ids/act-id asha lane (u 2)) :door-time 1797300000123 :rules-edition 1
                                   :base-point 4812 :signed-in sign-in))
            both (fn [make n]
                   (let [ready (through-the-door (make n))]
                     [(word-of ready)
                      (:refuse (declaration/check (if (:could-not ready) (stamped (make n)) (:thing ready))) :ok)]))
            n (greatest numbers 1 70000)
            m (greatest letters 1 26000000)]
        [(both numbers n) (both numbers (inc n)) (both letters m) (both letters (inc m))]))
    [[:appended :ok] [{:could-not :fit-the-ceilings :ceiling :parts} :too-many-parts-for-the-store]
     [:appended :value-too-large-for-the-store] [{:could-not :fit-the-ceilings :ceiling :thing-bytes} :thing-too-large-for-the-store]]]

   ["the counts are read before the walk, each with a count that stops one past its ceiling, so a list with no end is turned away by its count"
    (fn [] [(word-of (through-the-door (assoc her-act :facts (repeat {:e :n :k :t :v 1}))))
            (word-of (through-the-door (assoc her-act :stands-on (map u (range)))))
            (word-of (through-the-door (assoc her-act :based-on (repeat 1))))])
    [{:could-not :fit-the-ceilings :ceiling :facts} {:could-not :fit-the-ceilings :ceiling :stands-on}
     {:could-not :fit-the-ceilings :ceiling :based-on}]]

   ["a decimal in its normal form passes, however many zeros its number has: 1E+10000M"
    (fn [] (word-of (through-the-door (assoc her-act :facts [{:e :n :k :t :v (.stripTrailingZeros (BigDecimal. (.pow BigInteger/TEN 10000)))}]))))
    :appended]

   ["[A 19] The door turns away a thing over a ceiling in less than the time bound that the proof prints, before any digest, whatever the thing holds: an act of 800 decimals of 10,000 zeros, which took 32 seconds to refuse on 15 December and is now over the bits of a number; a value 600 sets deep; and the two that the review of 16 December found over the bound, a frame's worth of one-digit numbers and as many empty vectors as fit, which the count of parts now turns away. A thing within every ceiling that the door turns away after its digest, for half of a surrogate pair or a base point it cannot stamp, is not among these: it costs the door's whole step, which the next sentence times."
    (fn []
      (let [bound-ms 100
            ten-k (.pow BigInteger/TEN 10000)
            decimals (vec (map (fn [i] (BigDecimal. (.multiply ten-k (BigInteger/valueOf (inc i))))) (range 800)))
            as-rows (assoc her-act :facts (vec (map-indexed (fn [i d] {:e (keyword (str "n" i)) :k :t :v d}) decimals)))
            as-one (assoc her-act :facts [{:e :n :k :t :v decimals}])
            sets (assoc her-act :facts [{:e :n :k :t :v (nth (iterate hash-set 1) 600)}])
            digits (assoc her-act :facts [{:e :n :k :t :v (vec (repeat 14900000 7))}])
            empties (assoc her-act :facts [{:e :n :k :t :v (vec (repeat 9900000 []))}])
            timed (mapv (fn [[what thing]]
                          (through-the-door thing)
                          (let [[ms ready] (ms-of #(through-the-door thing))]
                            (shown what "turned away in" (format "%.3f" ms) "ms, the bound" bound-ms "ms:" (pr-str (word-of ready)))
                            [(word-of ready) (< ms bound-ms)]))
                        [["800 decimals of a 1 and 10,000 zeros, one in each of 800 rows," as-rows]
                         ["800 decimals of a 1 and 10,000 zeros, in one row's value," as-one]
                         ["a value 600 sets deep" sets]
                         ["14,900,000 one-digit numbers in one value, a frame's worth," digits]
                         ["9,900,000 empty vectors in one value" empties]])]
        (shown "800 such decimals as EDN:" (count (pr-str decimals)) "characters; a signed-in frame is"
               29884416 "bytes at most (softland.wire.words/max-frame-bytes)")
        timed))
    [[{:could-not :fit-the-ceilings :ceiling :number-bits} true]
     [{:could-not :fit-the-ceilings :ceiling :number-bits} true]
     [{:could-not :fit-the-ceilings :ceiling :depth} true]
     [{:could-not :fit-the-ceilings :ceiling :parts} true]
     [{:could-not :fit-the-ceilings :ceiling :parts} true]]]

   ["The door's whole step on the heaviest things within every ceiling takes about a tenth of a second (law 49; sitting 3, N3); the proof prints each time, the middle of three after one to warm, and holds it under 250 ms: a set of whole numbers of the bits of a number, the parts' worth; a set of decimals of those bits that end in 64 zeros; a string of the bytes ceiling's worth; a set of strings alike but for their last six letters, which fills the bytes and the parts together; a set of 32,718 vectors, each of one string alike but for its last six letters, and a map of 21,812 such vectors as keys, whose order is read past the 64th character of each text (RA2, Break 1: 0.63 to 0.69 s before change 2); and the 17 rows that a gate takes, each a set of 1,900 such vectors under 1 MiB, whose gate's check is :ok and is held under the same bound."
    (fn []
      (let [bound-ms 250
            P (- (long (:parts ceilings/ceilings)) 100)
            B (- (long (:thing-bytes ceilings/ceilings)) 4000)
            NB (long (:number-bits ceilings/ceilings))
            n (min P (quot B (+ 5 (long (* NB 0.30103)))))
            ten-64 (.pow BigInteger/TEN 64)
            one (fn [v] (assoc her-act :facts [{:e :n :k :t :v v}]))
            S (- (quot B P) 3)
            alike (fn [n i] (str (apply str (repeat (- n 6) "s")) (format "%06d" i)))
            nv (quot P 2)
            Sv (- (quot B nv) 8)
            nm (quot P 3)
            Sm (- (quot B nm) 12)
            Sg (- (quot 1040000 1900) 8)
            rows (assoc her-act :facts (mapv (fn [r] {:e (keyword (str "n" r)) :k :t :v (into #{} (map (fn [i] [(alike Sg i)])) (range 1900))})
                                             (range 17)))
            middle (fn [f]
                     (f)
                     (let [runs (mapv (fn [_] (ms-of f)) (range 3))]
                       [(nth (sort (map first runs)) 1) runs]))
            things [[(str "a set of " n " whole numbers of " NB " bits")
                     (one (into #{} (map (fn [i] (.add (.shiftLeft BigInteger/ONE (int (dec NB))) (BigInteger/valueOf (inc (* 2 i)))))) (range n)))]
                    [(str "a set of " n " decimals of " NB " bits that end in 64 zeros")
                     (one (into #{} (map (fn [i] (BigDecimal. (.multiply ten-64 (.add (.shiftLeft BigInteger/ONE (int (- NB 215))) (BigInteger/valueOf (inc (* 10 i)))))))) (range n)))]
                    [(str "a string of " B " letters") (one (apply str (repeat B "b")))]
                    [(str "a set of " P " strings of " S " letters alike but for their last six")
                     (one (into #{} (map (fn [i] (alike S i))) (range P)))]
                    [(str "a set of " nv " vectors, each of one string of " Sv " letters alike but for the last six")
                     (one (into #{} (map (fn [i] [(alike Sv i)])) (range nv)))]
                    [(str "a map of " nm " keys, each a vector of one string of " Sm " letters alike but for the last six, to 1")
                     (one (into {} (map (fn [i] [[(alike Sm i)] 1])) (range nm)))]
                    [(str "17 rows, each a set of 1900 vectors of one string of " Sg " letters alike but for the last six")
                     rows]]
            timed (mapv (fn [[what thing]]
                          (let [[ms runs] (middle #(through-the-door thing))]
                            (shown what "went through the door in" (format "%.1f" ms) "ms, the middle of"
                                   (pr-str (mapv #(Double/parseDouble (format "%.1f" (first %))) runs)) "; the bound" bound-ms "ms")
                            [(word-of (second (first runs))) (< ms bound-ms)]))
                        things)
            record (:thing (through-the-door rows))
            [gate-ms gate-runs] (middle #(declaration/check record))]
        (shown "the gate's check of the record of the 17 rows took" (format "%.1f" gate-ms) "ms, the middle of"
               (pr-str (mapv #(Double/parseDouble (format "%.1f" (first %))) gate-runs)) "; the bound" bound-ms "ms")
        (conj timed [(if (contains? (second (first gate-runs)) :ok) :ok (second (first gate-runs))) (< gate-ms bound-ms)])))
    (conj (vec (repeat 7 [:appended true])) [:ok true])]

   ["The bytes that the ceilings count are never fewer than the bytes of the thing's one text, so a thing within the bytes ceiling has a text within it: with the ceiling set one byte below the text, each of these is over it. A double, written in up to 24 characters, and 64 doubles of 24 characters each, more than the spaces and brackets that the walk counts beside them, so a double counted 23 fails here; a decimal, counted by its digits before its zeros go; a big whole number; a text of quotes and new lines, each written as two; false; a keyword of letters of three bytes; a map, a set and a vector; a ratio and a symbol, which the text writes as #other and the name of their class."
    (fn []
      (let [one (fn [v] (assoc her-act :facts [{:e :n :k :t :v v}]))
            things [(one [-2.2250738585072014E-308 1.0E-300 -1.7976931348623157E308])
                    (one (vec (repeat 64 -2.2250738585072014E-308)))
                    (one [(BigDecimal. (.pow BigInteger/TEN 64)) -1.5E-2147483000M 123456789.987654321M])
                    (one (.negate (.shiftLeft BigInteger/ONE 200)))
                    (one (apply str (repeat 1000 "\"\n")))
                    (one [false false false nil true])
                    (one (keyword (apply str (repeat 100 "任"))))
                    (one {:a {} :b #{} :c [] :d #{1 2 3} :e [[] [] []]})
                    (one [1/3 'a-symbol])]
            over-one-below (fn [x]
                             (let [text-bytes (text/utf8-count (text/text x))]
                               (with-redefs [ceilings/ceilings (assoc ceilings/ceilings :thing-bytes (dec text-bytes))]
                                 (ceilings/over x))))]
        (mapv over-one-below things)))
    (vec (repeat 9 :thing-bytes))]])

;; ---------------------------------------------------------------- standing

(def ^:private standing-cases
  [["[A 20] The door asks nothing about standing: an act from a sender with no permission, within the ceilings, is appended."
    (fn []
      (let [strangers [(assoc her-act :who zed :stands-on [])
                       (assoc her-act :who zed :stands-on [(u 999)])
                       (assoc her-act :who (ids/party :agent (ids/agent-id zed (u 1))) :stands-on [(u 3)])
                       (assoc her-act :who :system :lane ids/base-lane :place [:policy] :stands-on []
                              :facts [{:softland.store/piece {:piece :longest-chain-of-lends :value 9}}])]]
        (mapv (fn [x] (word-of (through-the-door x (given 5 (fn [_] 1) (assoc sign-in :who (:who x)))))) strangers)))
    (vec (repeat 4 :appended))]

   ["the door checks nothing of the act's form either: an act that a gate will refuse for its form, within the ceilings, is appended, and the gate's check refuses it"
    (fn [] (let [bad (assoc her-act :facts [{:e :n :k :t :v 1 :is :hide}])
                 ready (through-the-door bad)]
             [(word-of ready) (:refuse (declaration/check (:thing ready)))]))
    [:appended :row-says-two-states]]

   ["a thing that is no plain map, or that throws, or that holds half of a surrogate pair alone, is not appended: :read-the-act"
    (fn [] (mapv #(word-of (through-the-door %))
                 [nil [] "act" (assoc her-act :facts (lazy-seq (throw (ex-info "x" {}))))
                  (assoc-in her-act [:facts 0 :v] "a\ud834")
                  (assoc her-act :signature {:key (u 71) :bytes "\udd1e"})]))
    (vec (repeat 6 {:could-not :read-the-act}))]

   ["The door appends no keyword whose printed form does not read back as the same keyword, wherever it sits: (keyword nil \"a/b\"), which a depot's serialiser gives back as :a/b, another keyword, and a keyword with a space, in a row's value, a key of :based-on, a set, an entity, her signature; :read-the-act, and the gate's check of such a thing says :malformed. :a/b itself is appended."
    (fn []
      (let [slash (keyword nil "a/b")
            space (keyword "a b")
            stamped (fn [x] (assoc x :act-id (ids/act-id asha lane (u 2)) :door-time 1 :rules-edition 1 :base-point 0 :signed-in sign-in))]
        [(mapv #(word-of (through-the-door %))
               [(assoc-in her-act [:facts 0 :v] slash)
                (assoc-in her-act [:facts 0 :v] space)
                (assoc her-act :based-on {(keyword nil "x/y") 1})
                (assoc-in her-act [:facts 0 :v] {:a #{(keyword "n/s" "y")}})
                (assoc-in her-act [:facts 0 :e] (keyword nil "note.a/b"))
                (assoc her-act :signature {:key (u 71) :bytes "00" :odd space})])
         (:refuse (declaration/check (stamped (assoc-in her-act [:facts 0 :v] slash))))
         (word-of (through-the-door (assoc-in her-act [:facts 0 :v] :a/b)))]))
    [(vec (repeat 6 {:could-not :read-the-act})) :malformed :appended]]

   ["the base starts on the microbatch depot and every other lane on the streaming one, unless its depot setting says one"
    (fn [] [(additions/depot-at-making ids/base-lane) (additions/depot-at-making lane)
            (additions/depot-as-said lane :microbatch) (additions/depot-as-said lane nil) (additions/depot-as-said ids/base-lane :x)])
    [:microbatch :streaming :microbatch :streaming :microbatch]]])

;; ---------------------------------------------------------------- signature

(def ^:private signature-cases
  [["[A 21] A signature over law 54's digest by a key is accepted for that key and that digest and refused for any other key or digest; a key of a scheme edition 1 does not know is refused."
    (fn []
      (let [d (digest/digest her-act)
            sig (signed her-act key-1 (u 71))
            other-digest (digest/digest (assoc her-act :pick (u 9)))
            flipped (let [b (.parseHex (HexFormat/of) ^String (:bytes sig))]
                      (aset-byte b 0 (unchecked-byte (bit-xor 1 (aget b 0))))
                      (assoc sig :bytes (hex b)))]
        [(signature/fault public-1 d sig)
         (signature/fault public-2 d sig)
         (signature/fault public-1 other-digest sig)
         (signature/fault public-1 d flipped)
         (signature/fault public-1 (digest/digest (assoc her-act :signature sig :door-time 9)) sig)
         (signature/fault (assoc public-1 :scheme :rsa) d sig)
         (signature/fault (assoc public-1 :public "00") d sig)
         (signature/fault public-1 (hex d) sig)
         (signature/fault public-1 d {:key (u 71) :bytes "zz"})]))
    [nil :signature-does-not-hold :signature-does-not-hold :signature-does-not-hold nil
     :scheme-not-known :key-malformed :signature-does-not-hold :signature-does-not-hold]]

   ["A key of small order is no key: the fourteen texts of 32 bytes whose y, with the sign bit 0 or 1, is the y of one of Ed25519's eight points of small order, or one of the two such y past the field's prime, are refused by the act's form in a key, and the check of a signature says :key-malformed for each; for the key 01 and 31 zero bytes, one signature no longer holds for every digest. A key of the JDK is taken."
    (fn []
      (let [small ["0000000000000000000000000000000000000000000000000000000000000000"
                   "0100000000000000000000000000000000000000000000000000000000000000"
                   "26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05"
                   "c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a"
                   "ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f"
                   "edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f"
                   "eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f"]
            with-sign (fn [^String h] (str (subs h 0 62) (format "%02x" (bit-or 0x80 (Integer/parseInt (subs h 62) 16)))))
            keys (mapv (fn [h] {:scheme :ed25519 :public h}) (concat small (map with-sign small)))
            in-a-key (fn [k] (:refuse (act/parse (assoc her-act :lane ids/base-lane :place [:person asha]
                                                        :facts [{:softland.store/key k}])) :ok))
            identity-key (first (drop 1 keys))
            zeros-sig {:key (u 71) :bytes (str (:public identity-key) (apply str (repeat 64 "0")))}]
        [(set (map in-a-key keys))
         (set (map #(signature/fault % (digest/digest her-act) zeros-sig) keys))
         (mapv #(signature/fault identity-key (digest/digest %) zeros-sig)
               [her-act (assoc her-act :pick (u 9)) (assoc her-act :facts [{:softland.store/i-am-here {}}] :place [:fixed-path])])
         (in-a-key public-1)]))
    [#{:payload-not-of-its-kind} #{:key-malformed} [:key-malformed :key-malformed :key-malformed] :ok]]

   ["a key's public bytes, as her tool records them, are the 32 bytes of RFC 8032 as hex, and the act's form takes them in a key"
    (fn [] [(count (:public public-1))
            (contains? (act/parse (assoc her-act :lane ids/base-lane :place [:person asha] :facts [{:softland.store/key public-1}])) :ok)])
    [64 true]]])

;; ---------------------------------------------------------------- pacing

(def ^:private pacing-cases
  [["[A 22] The pacing leaves room for an act that only takes away and for an \"I am here\" at every pace of her other acts: each kind has a number of its own in the window, which her other acts do not use up, 64 when the pace leaves it out (B6); and it paces the making of lanes by the number it is given."
    (fn []
      (let [ending (assoc her-act :facts [] :ends [(u 5)] :based-on {})
            here (assoc her-act :place [:fixed-path] :facts [{:softland.store/i-am-here {}}] :based-on {})
            making (assoc her-act :place [:fixed-path] :facts [{:softland.store/open {}}])
            plain her-act
            paces [{:acts 0 :lanes-made 0} {:acts 10 :lanes-made 0} {:acts 10 :lanes-made 2} {:acts 1000000 :lanes-made 1000000}]
            flood {:acts 1000000 :lanes-made 2 :takes-away 0 :i-am-here 0}
            sent {:acts 10 :lanes-made 2}]
        [(mapv pacing/kind-of-act [ending here making plain])
         (mapv #(pacing/room? ending flood %) paces)
         (mapv #(pacing/room? here flood %) paces)
         (mapv #(pacing/room? making sent %) paces)
         (mapv #(pacing/room? making {:acts 0 :lanes-made %} {:acts 100 :lanes-made 2}) [0 1 2 3])
         (mapv #(pacing/room? plain sent %) paces)
         [(pacing/room? ending {:takes-away 63} {:acts 0})
          (pacing/room? ending {:takes-away 64} {:acts 0})
          (pacing/room? ending {:takes-away 64} {:acts 0 :takes-away 100})
          (pacing/room? ending {:takes-away 0} {:takes-away 0})
          (pacing/room? here {:i-am-here 63 :takes-away 64} {:acts 0})
          (pacing/room? here {:i-am-here 64} {:acts 0})
          (pacing/room? here {:i-am-here 64} {:acts 0 :i-am-here 65})]]))
    [[:takes-away :i-am-here :makes-a-lane :other]
     [true true true true]
     [true true true true]
     [false false false true]
     [true true false false]
     [false false false true]
     [true false true false true false true]]]

   ["A thing is of a kind that the pacing gives a number of its own only when it is small and holds nothing else (B6, the review's P1): at a pace of zero, after a million acts in the window, an act that only ends and carries a :based-on, of one entry or of 4,096; an \"I am here\" whose payload holds a megabyte, or anything; a thing that is no act, with :facts [] and :ends [1]; an act that ends 400 ids, more than 8 KiB holds; and an act that ends one with a part that the form does not name, are each paced as any act, and have no room. An act that ends 100 ids, and one with her signature beside it, are takings away."
    (fn []
      (let [zero {:acts 0 :lanes-made 0}
            flood {:acts 1000000 :lanes-made 0}
            mb (apply str (repeat 1000000 "x"))
            ending (assoc her-act :facts [] :ends [(u 5)] :based-on {})
            here (assoc her-act :place [:fixed-path] :based-on {})
            things [(assoc ending :based-on {(u 61) 41})
                    (assoc ending :based-on (into {} (map (fn [i] [(u (+ 1000 i)) i])) (range 4096)))
                    (assoc here :facts [{:softland.store/i-am-here {:note mb}}])
                    (assoc here :facts [{:softland.store/i-am-here {:x 1}}])
                    {:facts [] :ends [1]}
                    (assoc ending :ends (mapv #(u (+ 100 %)) (range 400)))
                    (assoc ending :wish mb)]]
        [(mapv pacing/kind-of-act things)
         (mapv #(pacing/room? % flood zero) things)
         (mapv pacing/kind-of-act [(assoc ending :ends (mapv #(u (+ 100 %)) (range 100)))
                                   (assoc ending :signature {:key (u 71) :bytes (apply str (repeat 128 "a"))})])]))
    [(vec (repeat 7 :other)) (vec (repeat 7 false)) [:takes-away :takes-away]]]

   ["The number of its own is room for the two kinds, not a ceiling on them (law 58; RA2, Break 3): the 65th taking away in a window, and the 65th \"I am here\", have room when her other acts have room, as one of them; at a pace of zero for her other acts they have none; the 64th has room under its own number at any pace. room-under names the counts that an act takes up: its kind's under its own number, :acts when that is used up, :acts and :lanes-made for a making act."
    (fn []
      (let [ending (assoc her-act :facts [] :ends [(u 5)] :based-on {})
            here (assoc her-act :place [:fixed-path] :facts [{:softland.store/i-am-here {}}] :based-on {})]
        [(pacing/room? ending {:acts 3 :takes-away 64 :i-am-here 0} {:acts 1000})
         (pacing/room? here {:acts 3 :takes-away 0 :i-am-here 64} {:acts 1000})
         (pacing/room? ending {:acts 999 :takes-away 64} {:acts 1000})
         (pacing/room? ending {:acts 1000 :takes-away 64} {:acts 1000})
         (pacing/room? ending {:acts 0 :takes-away 64} {:acts 0})
         (pacing/room? here {:acts 0 :i-am-here 64} {:acts 0})
         (pacing/room? ending {:acts 1000000 :takes-away 63} {:acts 0})
         (pacing/room? here {:acts 1000000 :i-am-here 63} {:acts 0})
         [(pacing/room-under ending {:acts 3 :takes-away 63} {:acts 1000})
          (pacing/room-under ending {:acts 3 :takes-away 64} {:acts 1000})
          (pacing/room-under here {:acts 3 :i-am-here 64} {:acts 1000})
          (pacing/room-under (assoc her-act :place [:fixed-path] :facts [{:softland.store/open {}}]) {:acts 0 :lanes-made 0} {:acts 1 :lanes-made 1})
          (pacing/room-under her-act {:acts 0} {:acts 1})
          (pacing/room-under her-act {:acts 1} {:acts 1})]]))
    [true true true false false false true true
     [[:takes-away] [:acts] [:acts] [:acts :lanes-made] [:acts] nil]]]

   ["A pace or a count that cannot be read gives no room, never room (RA2, Break 3): a count of the kind, or of her other acts, that is not there where it is read; a number of the pace, or a count, that is there and is no whole number of fixed width not below zero, 64.0, 64N, a text, -5 or nil; a pace or a sent that is no map. A count or a pace of an Integer is a whole number of fixed width."
    (fn []
      (let [ending (assoc her-act :facts [] :ends [(u 5)] :based-on {})
            zero {:acts 0 :lanes-made 0}
            none {:acts 0 :lanes-made 0 :takes-away 0 :i-am-here 0}]
        [(pacing/room? ending {:acts 1000000} zero)
         (pacing/room? ending {:acts 0 :takes-away 64} {})
         (pacing/room? her-act {:acts 1000000} {})
         (pacing/room? ending {:takes-away 1000000} {:acts 0 :takes-away 64.0})
         (pacing/room? ending {:takes-away 1000000} {:acts 0 :takes-away 64N})
         (pacing/room? ending {:takes-away 1000000} {:acts 0 :takes-away "64"})
         (pacing/room? her-act {:acts 1000000} {:acts 10.0})
         (pacing/room? her-act {:acts 1000000} {:acts 10N})
         (pacing/room? ending (assoc none :takes-away -5) zero)
         (pacing/room? ending (assoc none :takes-away "0") zero)
         (pacing/room? ending (assoc none :takes-away 1.5) zero)
         (pacing/room? her-act {:acts 0} {:acts 10 :takes-away 64.0})
         (pacing/room? ending none (assoc zero :lanes-made nil))
         (pacing/room? ending nil zero)
         (pacing/room? ending none "a pace")
         (pacing/room? ending none nil)
         (pacing/room? ending (assoc none :takes-away (int 63)) zero)
         (pacing/room? her-act {:acts (short 9)} {:acts (int 10)})]))
    [false false false false false false false false false false false false false false false false true true]]

   ["A thing with a :signature of another form than her signature's, an id and hex, is none of the two kinds, so nothing rides beside them (RA2, Break 3): a taking away with 7,600 bytes under :signature, as a map or as a text, and an \"I am here\" with such a text, are paced as any act; a taking away with her signature of 64 bytes is one."
    (fn []
      (let [ending (assoc her-act :facts [] :ends [(u 5)] :based-on {})
            here (assoc her-act :place [:fixed-path] :facts [{:softland.store/i-am-here {}}] :based-on {})
            junk (apply str (repeat 7600 "x"))]
        (mapv pacing/kind-of-act [(assoc ending :signature {:junk junk}) (assoc ending :signature junk)
                                  (assoc here :signature junk) (assoc ending :signature {:key (u 71) :bytes junk})
                                  (assoc ending :signature {:key (u 71) :bytes (apply str (repeat 128 "a"))})])))
    [:other :other :other :other :takes-away]]

   ["an \"I am here\" with another start beside it is paced as any act; so is a thing that is no act"
    (fn [] [(pacing/kind-of-act (update her-act :facts conj {:softland.store/i-am-here {}}))
            (pacing/room? nil {:acts 1} {:acts 0}) (pacing/kind-of-act {:facts "x"})])
    [:other false :other]]])

;; ---------------------------------------------------------------- the words

(def ^:private word-cases
  [["the door's eleven words, each declared, each saying whether nothing was appended"
    (fn [] [(count words/words) (set (map :appended (vals words/words)))])
    [11 #{:nothing :not-known}]]
   ["no word of the door is a gate's reason word or the word of a stray"
    (fn [] (some (set (keys words/words)) (concat declaration/reasons declaration/stray-reasons)))
    nil]
   ["every word that prepared gives is one of the door's, and holds no :answer and no :reason"
    (fn [] (let [said (map #(through-the-door %) [nil (assoc her-act :act-id 1) (assoc her-act :pick 1)
                                                   (assoc her-act :facts (repeat 1))])]
             [(every? #(contains? words/words (:could-not %)) said)
              (not-any? #(or (contains? % :answer) (contains? % :reason)) said)]))
    [true true]]])

;; ------------------------------------------------------------- the checks

(deftest the-digests (holds digest-cases))
(deftest the-stamps (holds stamp-cases))
(deftest what-she-had-seen (holds based-on-cases))
(deftest the-ceilings (holds ceiling-cases))
(deftest standing (holds standing-cases))
(deftest the-signature (holds signature-cases))
(deftest the-pacing (holds pacing-cases))
(deftest the-words (holds word-cases))

(defn test-ns-hook
  []
  (shown "the ceilings" (pr-str ceilings/ceilings))
  (shown "the rules edition that the door stamps" additions/rules-edition)
  (the-digests)
  (the-stamps)
  (what-she-had-seen)
  (the-ceilings)
  (standing)
  (the-signature)
  (the-pacing)
  (the-words))

(defn -main
  [& _]
  (let [{:keys [fail error test pass]} (run-tests 'softland.store.door-proof)]
    (println)
    (println "What was shown:")
    (doseq [line @shown-lines] (println " " line))
    (println (str "Checks: " pass " passed, " fail " failed, " error " errors, in " test " groups."))
    (shutdown-agents)
    (System/exit (if (zero? (+ fail error)) 0 1))))
