(ns softland.runtime.permissions
  "Party ids, permission ids and act builders for the runtime's proofs, in
  the store's forms (`softland.wire.acts`, `softland.store.door.ids`)."
  (:refer-clojure :exclude [agent])
  (:require [clojure.string :as str]
            [softland.runtime.sign-in :as sign-in]
            [softland.store.act :as act]
            [softland.store.door.ids :as ids]
            [softland.wire.acts :as acts])
  (:import [java.util UUID]))

;; ----------------------------------------------------------------- party ids

(defn- party
  [prefix id]
  (let [s (if (and (keyword? id) (nil? (namespace id)))
            (name id)
            (str id))]
    (if (str/starts-with? s (str prefix "."))
      (keyword s)
      (keyword (str prefix "." s)))))

(defn person
  "A person party id in the store (`:person.<id>`)."
  [id]
  (party "person" id))

(defn agent
  "An agent party id in the store (`:agent.<id>`)."
  [id]
  (party "agent" id))

(defn run
  "A run party id in the store (`:run.<id>`)."
  [id]
  (party "run" id))

;; ------------------------------------------------------- permissions and acts

(defn permission-id
  "The UUID of a permission, whether handed as an id or as a `:held` entry."
  [permission]
  (if (and (map? permission) (contains? permission :id))
    (:id permission)
    permission))

(defn item-id-of
  "The id of item 0 (or item `n`) started by `act`."
  ([act] (item-id-of act 0))
  ([act n]
   (ids/item-id (ids/act-id (:who act) (:lane act) (:pick act)) n)))

(defn lent-at-yes
  "The UUID of the permission that her yes lends a program in her own lane
  (`softland.runtime.sign-in/lend!`). Takes a hello or what `drive/program`
  gives (`:root`, `:sign-in`) and her own lane."
  [{:keys [root sign-in]} lane]
  (let [pick (sign-in/pick-of-a-yes root sign-in)]
    (ids/item-id (ids/act-id (person root) lane pick) 0)))

(defn ownership-of-held
  "The id of the first live ownership in a `:held` read answer, or nil."
  [held-answer]
  (some (fn [{:keys [id kind]}] (when (= :ownership kind) id))
        (:held held-answer)))

(defn rows-act
  "Builds a rows act in the store's form (`softland.wire.acts/rows`).
  `:stands-on` may be one permission/ownership id or a vector of ids;
  `:pick` defaults to a fresh UUID."
  [{:keys [who lane pick part stands-on facts based-on]}]
  (acts/rows {:who who
              :lane lane
              :pick (or pick (UUID/randomUUID))
              :part part
              :stands-on (if (sequential? stands-on) (mapv permission-id stands-on) [(permission-id stands-on)])
              :facts facts
              :based-on based-on}))

(defn permission-act
  "Builds a permission give/lend act (`softland.wire.acts/permission`).
  `:rights` is a set of `:see`, `:write`, `:give` (or `:see` / `:see-and-act`
  / `:see-write-give`); `:lent?` defaults to true when giver or holder is a
  borrower."
  [{:keys [who lane pick part holder from rights lent?]}]
  (let [rset (cond
               (set? rights) rights
               (= :see rights) #{:see}
               (= :see-write-give rights) #{:see :write :give}
               :else (if (act/borrower? holder) #{:see :write} #{:see :write :give}))]
    (acts/permission {:who who
                      :lane lane
                      :pick (or pick (UUID/randomUUID))
                      :part part
                      :holder holder
                      :from (permission-id from)
                      :rights rset
                      :lent? (if (some? lent?) (boolean lent?) (or (act/borrower? who) (act/borrower? holder)))})))

(defn end-act
  "Builds an act that ends `ends` on `part` (the lane's default part when
  left out), standing on `from` (`softland.wire.acts/ending`)."
  [{:keys [who lane pick part from ends]}]
  (acts/ending {:who who
                :lane lane
                :pick (or pick (UUID/randomUUID))
                :part (if (some? part) part (acts/default-part lane))
                :stands-on (if (sequential? from) (mapv permission-id from) [(permission-id from)])
                :ends (mapv permission-id (if (sequential? ends) ends [ends]))}))

(defn making-act
  "Builds a lane's making act (`softland.wire.acts/making`)."
  [{:keys [maker person pick settings stands-on signatures?]}]
  (acts/making {:maker maker
                :person (or person maker)
                :pick (or pick (UUID/randomUUID))
                :settings settings
                :stands-on (or stands-on [])
                :signatures? signatures?}))
