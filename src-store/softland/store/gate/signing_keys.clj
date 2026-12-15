(ns softland.store.gate.signing-keys
  "A person's signing keys in the base (laws 32, 33, 56): who may add one
  and who may revoke one. Pure code over the in-memory forms of
  `softland.store.gate.voices`, which judges with it.

  \"Signing key\" and not \"key\": in this tree a key is the key of a fact.
  Several keys of one person are one voice (law 33): a voice is counted by
  the ownership it speaks for and never by a key, so nothing here counts
  keys. The check of a signature itself is not here: `:signed?` on an act is
  taken as given.

  Every act on a person's signing keys sits at her keys' place in the base,
  `(keys-place person)` (K181, Q2), and is signed by a key its sender holds
  now, whoever sends it, her own first key apart (law 32, K290)."
  (:require [softland.store.act :as act]))

(defn keys-of
  "Every signing key that `person` was ever given in `started`, revoked or
  not."
  [started person]
  (filter #(and (= :signing-key (:kind %)) (= person (:holder %))) started))

(defn live-keys
  "The signing keys that `person` holds now."
  [started ended person]
  (remove #(contains? ended (:id %)) (keys-of started person)))

(defn keys-place
  "The place of `person`'s signing keys in the base: an act that adds or
  revokes one of her keys sits there, and only there (K181, Q2)."
  [person]
  [:keys person])

(defn signed-by-a-key-of-hers?
  "Whether the act is signed by a key its sender holds now (law 32): one
  who holds none cannot sign, whatever `:signed?` says."
  [act started ended]
  (and (true? (:signed? act))
       (boolean (seq (live-keys started ended (:sender act))))))

(defn may-add-a-first-key?
  "Whether signing in gives `person` a first key, by the input
  `:first-key-means`: `:first-ever` (she never held one) or
  `:whenever-she-holds-none` (she holds none now). `PASS-3.md`, P15."
  [opts started ended person]
  (case (:first-key-means opts)
    :first-ever (empty? (keys-of started person))
    :whenever-she-holds-none (empty? (live-keys started ended person))))

(defn- the-key [act] (first (:starts act)))

(defn- signed-by [act] (get-in (the-key act) [:holds :signed-by]))

(def adding-checks
  "The checks of an act that adds a signing key, each with the word of its
  refusal, over the context of `softland.store.gate.voices/judge`. Only a
  person adds a key, and only for herself: her first by signing in, any
  further one signed by a key she holds now (law 56's default until stored
  rules run)."
  [[:not-one-key
    (fn [{:keys [act]}] (and (= [:signing-key] (map :kind (:starts act))) (empty? (:ends act))))]
   [:not-at-her-keys
    (fn [{:keys [act]}] (= (:place act) (keys-place (:holder (the-key act)))))]
   [:not-a-person
    (fn [{:keys [act]}] (= :person (act/party-kind (:sender act))))]
   [:not-her-key
    (fn [{:keys [act]}] (= (:sender act) (:holder (the-key act))))]
   [:not-signed-in
    (fn [{:keys [opts act]}] (or (some? (signed-by act)) (boolean ((:signed-in? opts) (:sender act)))))]
   [:not-a-first-key
    (fn [{:keys [opts act judged]}]
      (or (some? (signed-by act))
          (may-add-a-first-key? opts (:started judged) (:ended judged) (:sender act))))]
   [:not-signed-by-her-key
    (fn [{:keys [act judged]}]
      (or (nil? (signed-by act))
          (and (true? (:signed? act))
               (boolean (some #(= (signed-by act) (:id %))
                              (live-keys (:started judged) (:ended judged) (:sender act)))))))]])

(def revoking-checks
  "The checks of an act that revokes signing keys: every key it ends sits
  at the one place the act sits at, her keys' place (K181); the act is
  signed by a key its sender holds now, whoever sends it (law 32, K290);
  and each key is its sender's own, or the act takes T, and then the voices
  of the base's owners must reach it (the judge's own check of an act that
  takes T). With law 52's default list, revoking another's key takes T."
  [[:not-at-her-keys
    (fn [{:keys [act judged]}]
      (every? (fn [id] (some #(and (= id (:id %)) (= (:place act) (keys-place (:holder %))))
                             (:started judged)))
              (:ends act)))]
   [:not-signed-by-a-key-of-hers
    (fn [{:keys [act judged]}] (signed-by-a-key-of-hers? act (:started judged) (:ended judged)))]
   [:not-her-key
    (fn [{:keys [act judged takes-T?]}]
      (or takes-T?
          (every? (fn [id] (some #(and (= id (:id %)) (= (:sender act) (:holder %)))
                                 (:started judged)))
                  (:ends act))))]])
