(ns softland.store.gate.kinds
  "The table of kinds (`proofs/MACHINE.md` §11): for each kind of thing a
  line holds, where it sits, who starts it, who ends it, how long it lasts
  and its level. It is the one place where the kinds are told apart, and it
  is data. Pure code; nothing here is wired into the module.

  The table was taken from `run-2/shapes.md` section 7, with the words of
  `Starter`, `Ender`, `Lasts`, `Naming`, `Sits` and `Lvl` of
  `proofs/Machine/Core.lean` in plain form, because the core was mid-change
  when this was written (15 December 2026). Law 52's list is the values of
  `:started-by` and `:ended-by`; a number for each power stays open
  (`LAWS.md`, section L), and only the owner act and the close are held to
  T by the code (`problems`).")

(def words
  "The declared words of each field of an entry. `:ended-by` is a set of
  them."
  {:sits       #{:part :fixed-path :the-policy :a-persons-record}
   :started-by #{:write :give :lend :upload :one-owner :owners-by-T
                 :owners-by-T-or-handed :owner-act :herself :her-own-key
                 :the-making :the-door :her-own-record :one-who-may-end}
   :level      #{0 1 2 3}
   :lasts      #{:once :while-its-source :until-replaced :a-mark}
   :naming     #{:must :may :never}
   :ended-by   #{:holder :giver :lender-above :one-owner :owners-by-T :handed :owner-act
                :the-record-owner}
   :end-level  #{0 1}})

(def base-only
  "Where only the base's kinds sit (law 56)."
  #{:the-policy :a-persons-record})

(def table
  "The table of the third pass. A kind with an empty `:ended-by` is never
  ended by name: a slot item is replaced (§7), a mark stays, and a challenge
  is answered (§9). Its end level is 0, as in `Table.v3`: an end of it is
  refused in Backed before any level is asked (F086)."
  {;; a fact row; a write that names another with `:replaces` supersedes the
   ;; cell's earlier rows (law 39)
   :row         {:sits :part :started-by :write :level 3 :lasts :until-replaced
                 :naming :may :ended-by #{} :end-level 0 :counted true}
   ;; a permission given to a person (laws 24, 26, 28)
   :given       {:sits :part :started-by :give :level 2 :lasts :once
                 :naming :never :ended-by #{:holder :giver :one-owner} :end-level 0
                 :owner-gives :one-owner :counted true}
   ;; a permission lent to an agent, a run or a stored reaction (law 25)
   :lent        {:sits :part :started-by :lend :level 2 :lasts :while-its-source
                 :naming :never :ended-by #{:holder :lender-above :one-owner} :end-level 0
                 :owner-gives :one-owner :counted true}
   ;; a release (law 45): lent, from the see of a person on the source
   :release     {:sits :part :started-by :lend :level 2 :lasts :while-its-source
                 :naming :never :ended-by #{:holder :lender-above :one-owner} :end-level 0
                 :counted true}
   ;; a hold on bytes, started only by uploading them with their row (law 46);
   ;; its holder is its writer, the person at the root (law 47)
   :hold        {:sits :part :started-by :upload :level 3 :lasts :once
                 :naming :never :ended-by #{:holder :owners-by-T} :end-level 0}
   ;; controls of a part: a new value replaces the old (laws 13, 50, 52)
   :rule        {:sits :part :started-by :one-owner :level 1 :lasts :until-replaced
                 :naming :never :ended-by #{} :end-level 0}
   :limit       {:sits :part :started-by :one-owner :level 1 :lasts :until-replaced
                 :naming :never :ended-by #{} :end-level 0}
   :setting     {:sits :part :started-by :one-owner :level 1 :lasts :until-replaced
                 :naming :never :ended-by #{} :end-level 0}
   ;; the fixed path (law 17)
   :ownership   {:sits :fixed-path :started-by :owner-act :level 1 :lasts :once
                 :naming :never :ended-by #{:owner-act} :end-level 1}
   ;; the owner act: it must name the owner state it replaces
   :owner-state {:sits :fixed-path :started-by :owners-by-T :level 1 :lasts :until-replaced
                 :naming :must :ended-by #{} :end-level 0}
   ;; the lane's "open": started by the making (law 55), ended by the close
   ;; (law 20); the base has none
   :lane        {:sits :fixed-path :started-by :the-making :level 1 :lasts :once
                 :naming :never :ended-by #{:owners-by-T} :end-level 1}
   ;; at level 0: "a closed lane takes any voice: a voice by itself changes
   ;; nothing, and the act it is for is what is judged when it lands" (law
   ;; 20; edition 4's `Table.v3`/`.v5`, D4, where `Lvl.named` is gone)
   :voice       {:sits :fixed-path :started-by :herself :level 0
                 :lasts :while-its-source :naming :never :ended-by #{:holder} :end-level 0}
   ;; at level 0, so that a closed lane takes one (law 20; `Table.v3`)
   :challenge   {:sits :fixed-path :started-by :one-owner :level 0 :lasts :a-mark
                 :naming :never :ended-by #{} :end-level 0}
   :here        {:sits :fixed-path :started-by :herself :level 0 :lasts :a-mark
                 :naming :never :ended-by #{} :end-level 0}
   ;; the base's policy (laws 9, 22, 44, 55, 56)
   :global-rule {:sits :the-policy :started-by :owners-by-T-or-handed :level 1
                 :lasts :until-replaced :naming :never :ended-by #{} :end-level 0}
   :sign-in-way {:sits :the-policy :started-by :owners-by-T-or-handed :level 1 :lasts :once
                 :naming :never :ended-by #{:owners-by-T :handed} :end-level 1}
   :cap         {:sits :the-policy :started-by :owners-by-T-or-handed :level 1
                 :lasts :until-replaced :naming :never :ended-by #{} :end-level 0}
   :lend-max    {:sits :the-policy :started-by :owners-by-T-or-handed :level 1
                 :lasts :until-replaced :naming :never :ended-by #{} :end-level 0}
   :lanes-by    {:sits :the-policy :started-by :owners-by-T-or-handed :level 1
                 :lasts :until-replaced :naming :never :ended-by #{} :end-level 0}
   ;; a hand of a piece of the policy (law 22; L24 not answered)
   :hand        {:sits :the-policy :started-by :owners-by-T :level 1 :lasts :once
                 :naming :never :ended-by #{:holder :one-owner} :end-level 0}
   ;; a person's own record in the base (law 56)
   :key         {:sits :a-persons-record :started-by :her-own-key :level 1 :lasts :once
                 :naming :never :ended-by #{:holder :owners-by-T} :end-level 0}
   ;; a right to make lanes (law 55): who gives it is not said; one owner, as
   ;; the Lean takes it
   :maker       {:sits :a-persons-record :started-by :one-owner :level 1 :lasts :once
                 :naming :never :ended-by #{:holder :one-owner} :end-level 0}
   ;; the email vault, beside the lines (law 48)
   :vault       {:sits :a-persons-record :started-by :the-door :level 0 :lasts :once
                 :naming :never :ended-by #{:holder :owners-by-T} :end-level 0}
   ;; "agent n is hers", in her own record (law 60); its holder is the agent.
   ;; The names are `Table.v3`'s as the harness reads them
   :agentof     {:sits :a-persons-record :started-by :her-own-record :level 1 :lasts :once
                 :naming :never :ended-by #{:the-record-owner} :end-level 0}
   ;; the owners' leave for one person to add a new first key (law 56)
   :keyleave    {:sits :a-persons-record :started-by :owners-by-T :level 1 :lasts :once
                 :naming :never :ended-by #{:owners-by-T} :end-level 0}
   ;; names a permission by its source and says the right left of it (law 26);
   ;; started by one who may end that permission (law 28). Level 0, as in
   ;; edition 4's `Table.v3`/`.v5` (D4): it only takes away, so no limit
   ;; reaches it (law 19, K293), and a closed lane takes "the ending or the
   ;; narrowing of a permission" (law 20)
   :narrowing   {:sits :part :started-by :one-who-may-end :level 0 :lasts :once
                 :naming :never :ended-by #{} :end-level 0}
   ;; two numbers of the base's policy (K217). The door paces the making of
   ;; lanes "by a number in the base's policy" (law 55); the door's set
   ;; distances, of the time and of the base point it stamps, "are data"
   ;; (law 58). `Table.v3` has no kind for either yet
   :lanes-pace     {:sits :the-policy :started-by :owners-by-T-or-handed :level 1
                    :lasts :until-replaced :naming :never :ended-by #{} :end-level 0}
   :door-distances {:sits :the-policy :started-by :owners-by-T-or-handed :level 1
                    :lasts :until-replaced :naming :never :ended-by #{} :end-level 0}})

(def optional-words
  "Columns that only some entries carry, each with its words. `:owner-gives`:
  how an owner gives a permission of this kind from her ownership, apart
  from the holder's right to give that `:give` and `:lend` ask (laws 22, 28,
  52, 56; K210). `:one-owner` is law 52's default, Core.lean's `ownerGive`;
  a lane may raise it to `:owners-by-T` (Q3). `:counted`: a limit counts
  the items of this kind started (law 19: ordinary writes into parts and the
  giving of permissions; a release among them, K273), Core.lean's
  `Kind.counted` (C13); a kind without it is never counted."
  {:owner-gives #{:one-owner :owners-by-T}
   :counted #{true}})

(defn problems
  "Takes a table. Gives what is wrong with it, empty when nothing is: a field
  missing or not one of its words, and the two powers that the code holds to
  T whatever the data says (law 52): the owner act, which starts an owner
  state, and the close, which ends the lane's \"open\"."
  [table]
  (vec
   (concat
    (for [[kind entry] table
          [field allowed] words
          :let [v (get entry field ::missing)]
          :when (if (= :ended-by field)
                  (not (and (set? v) (every? allowed v)))
                  (not (contains? allowed v)))]
      [:not-a-word kind field v])
    (for [[kind entry] table
          [field allowed] optional-words
          :let [v (get entry field ::absent)]
          :when (not (or (= ::absent v) (contains? allowed v)))]
      [:not-a-word kind field v])
    (when-not (= :owners-by-T (get-in table [:owner-state :started-by]))
      [[:the-owner-act-takes-T (get-in table [:owner-state :started-by])]])
    (when-not (= #{:owners-by-T} (get-in table [:lane :ended-by]))
      [[:the-close-takes-T (get-in table [:lane :ended-by])]]))))

(defn checked
  "Gives the table when it has no problems, and throws with them when it
  has."
  [table]
  (let [ps (problems table)]
    (if (empty? ps)
      table
      (throw (ex-info "the table of kinds is refused" {:problems ps})))))
