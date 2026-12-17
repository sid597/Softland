(ns softland.wire.acts
  "The acts that a tool sends most, each built whole in its one form
  (`softland.store.act`): the making of a lane, rows written into a part,
  and a permission given or lent. Pure code. The runtime and the command
  line build each act of these kinds here and nowhere else, so that the two
  send one form and cannot drift apart.

  Each takes the act's `:pick`, which its sender chose and keeps, and makes
  no act id: the door makes the act id from who, lane and pick
  (`softland.store.door.ids/act-id`), and the same pick sent again is the
  same act. What the act stands on (`:stands-on`, law 59) is named by its
  sender; whether it stands is a gate's.

  A lane's making act (law 55). Its maker sends it, a person or an agent of
  hers, and the lane's id is made from the maker and the act's pick
  (`R4/shapes.md`, line 7). It starts the lane's open, her ownership and
  the lane's first owner state, with her seat in it, and the settings that
  it names. It lends nothing. A lane that an agent makes is a draft: the
  agent stands in it on its lend in the base, which it names in
  `:stands-on`, and the gate judges that.

  The owner state of a lane born with one owner is written with the values
  of `owner-state-of-one`: T 1, her weight 1, voices counted by weight, no
  silence timer, and law 53's three voice defaults. Signatures are off but
  where the caller turns them on (law 32: the base, and a lane that opted
  in). Each value is the first state's, and the lane's owners change it by
  T with an owner act.

  The tools' default part. A tool that names no part writes into the part
  whose id is the lane's own id (`default-part`). It is a default of the
  tools, not of the store: a part is any id (law 34), and a tool that names
  another writes there."
  (:require [softland.store.door.ids :as ids]))

(def voice-defaults
  "Law 53's three defaults, as the owner state holds them: a voice is dead
  once the owner state it was given under is replaced; its owner can take
  it back before the act lands; it cannot be lent."
  {:dies-with-state true :taken-back true :lent false})

(defn owner-state-of-one
  "The owner state of a lane, or of the base, with one owner: her seat
  under `ownership`, the id of her ownership item, with weight 1, and T 1.
  `signatures?` says whether acts on the fixed path are signed."
  [ownership person signatures?]
  {:seats [{:ownership ownership :person person :weight 1}]
   :T 1
   :counting :weights
   :signatures (boolean signatures?)
   :voice voice-defaults
   :stops-clock :any-taken-act-on-the-fixed-path})

(defn default-part
  "The part that a tool writes into when it names none: the one whose id
  is the lane's own id."
  [lane]
  lane)

(defn- settings-facts
  "A setting for each entry of `settings`, by its name, in the order of the
  names, so that one map of settings gives one act."
  [settings]
  (mapv (fn [[setting-name value]] {:softland.store/setting {:name setting-name :value value}})
        (sort-by key settings)))

(defn making
  "A lane's making act. `maker` is its sender: `person` herself, or an
  agent of hers. `pick` is the act's pick, from which the lane's id is
  made with the maker. `settings` is a map of the lane's settings by name
  (`softland.store.act/setting-values`), or nil. `stands-on` is what the
  maker stands on: nothing for a person, the agent's lend of a right to
  make lanes for an agent. Gives the act; its lane is `(:lane act)`."
  [{:keys [maker person pick settings stands-on signatures?]}]
  (let [lane (ids/lane-id maker pick)
        act-id (ids/act-id maker lane pick)
        ownership (ids/item-id act-id 1)]
    {:version 1
     :who maker
     :lane lane
     :pick pick
     :place [:fixed-path]
     :stands-on (vec stands-on)
     :facts (into [{:softland.store/open {}}
                   {:softland.store/ownership {:person person}}
                   {:softland.store/owner-state (owner-state-of-one ownership person signatures?)}]
                  (settings-facts settings))}))

(defn ownership-of
  "The id of the ownership that a making act built by `making` starts: the
  item at its index 1."
  [making-act]
  (ids/item-id (ids/act-id (:who making-act) (:lane making-act) (:pick making-act)) 1))

(defn rows
  "An act that writes rows into one part of a lane. Each row is
  `{:e :k :v}`, or `{:e :k :is :hide|:inherit}`, with `:replaces` when it
  replaces a row by its id. `part` is the part's id; nil is the tools'
  default part."
  [{:keys [who lane pick part stands-on facts based-on]}]
  (cond-> {:version 1
           :who who
           :lane lane
           :pick pick
           :place [:part (if (some? part) part (default-part lane))]
           :stands-on (vec stands-on)
           :facts (vec facts)}
    (seq based-on) (assoc :based-on based-on)))

(defn whose-agent
  "Her record that an agent is hers (law 60): her own act in her record in
  the base, `[:person who]`, standing on nothing, whose one fact names the
  agent's party and the pick from which its id is made with her. The act's
  pick is the agent's, so the same agent makes the same act. The gate takes
  it only for an agent whose id is made from her and the pick."
  [{:keys [who agent pick]}]
  {:version 1
   :who who
   :lane ids/base-lane
   :pick pick
   :place [:person who]
   :stands-on []
   :facts [{:softland.store/whose-agent {:agent agent :pick pick}}]
   :ends []})

(defn ending
  "An act that ends what it names, with no fact, on the part of what it
  ends, standing on `stands-on`: what lets her name each, as the store
  reads it (law 59), such as what she gave or lent a permission from. The
  gate judges whether she may end each (laws 25, 26)."
  [{:keys [who lane pick part stands-on ends]}]
  {:version 1
   :who who
   :lane lane
   :pick pick
   :place [:part part]
   :stands-on (vec stands-on)
   :facts []
   :ends (vec ends)})

(def ^:private right-names
  "A permission's three rights, in the order the form declares them."
  [:see :write :give])

(defn permission
  "An act that gives or lends a permission on one part of a lane to
  `holder`, from `from`: the permission, or the ownership, that the giver
  holds there and stands on. `rights` is a set of `:see`, `:write` and
  `:give`. A lend falls with what it was lent from (law 26); a give to a
  person stands on its own. `lent?` says which. `part` nil is the tools'
  default part."
  [{:keys [who lane pick part holder from rights lent?]}]
  (let [part (if (some? part) part (default-part lane))]
    {:version 1
     :who who
     :lane lane
     :pick pick
     :place [:part part]
     :stands-on [from]
     :facts [{(if lent? :softland.store/lent :softland.store/given)
              (into {:holder holder :covers [:part part] :from from}
                    (comp (filter (set rights)) (map (fn [right] [right true])))
                    right-names)}]}))
