(ns rh3-attack-ipc
  "Runnable Rama InProcessCluster adversarial attacks against H3 (b19682b1).
  Run with cluster lock from /mnt/data/projects/research/softland/reviews/rh3:
    flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock \\
      clojure -M:store-module -e '(load-file \"rh3_attack_ipc.clj\")'"
  (:require [com.rpl.rama :as rama]
            [com.rpl.rama.test :as rtest]
            [softland.store.cluster-hand :as cluster :refer [until with-vars]]
            [softland.store.door :as door]
            [softland.store.hand :as hand]
            [softland.store.module :as module]
            [softland.store.read-path :as read-path]))

(defn banner [title]
  (println "\n======================================================================")
  (println title)
  (println "======================================================================")
  (flush))

(def A hand/part-a)
(def B hand/part-b)
(def pa (second A))
(def pb (second B))
(def see-only (hand/right A true false false))
(defn p [n] (hand/person n))
(defn ag [n] (:agent (hand/agent-of n)))

(defn answer-of [d [act signed-in]]
  (let [sent (door/send-act d act signed-in)]
    (if (:could-not sent)
      sent
      (or (until 30000 #(let [a (door/answer-of d (:lane act) (hand/id-of act) (:digest sent) 1000)]
                          (when (and (:answer a) (not= :nothing-yet (:answer a))) a)))
          {:could-not :no-answer}))))

(defn taken! [d & acts]
  (doseq [act acts :let [a (answer-of d (hand/sent act hand/way))]]
    (when-not (= :accepted (:answer a))
      (throw (ex-info "act not taken" {:answer a :pick (:pick act)})))))

(defn gives [{:keys [lane who own]} pick to right]
  (hand/act who lane pick [:part (second (:covers right))]
            {:stands-on [own] :facts [(hand/given to own right)]}))

(defn act-of-owners [{:keys [who lane]} pick facts state owners ends]
  (let [bare (hand/act who lane pick [:fixed-path] {:ends ends})
        a (assoc bare :facts (facts bare))
        voices (mapv (fn [[party own]] (hand/voice party [:voice pick party] a own state)) owners)]
    (conj voices (apply hand/stands a state (map #(hand/item % 0) voices)))))

(def callback-as-built @#'read-path/on-callback)
(defn rights-late [rp source said new diff]
  (when (= :rights (first source)) (Thread/sleep 25))
  (callback-as-built rp source said new diff))

(defn rows-told [told]
  (into #{} (mapcat (fn [{:keys [anew changed]}]
                      (mapcat (fn [x] (cons (:fact x) (map :fact (:conflict x))))
                              (concat (when-let [pl (:place anew)] [pl])
                                      (vals (:places anew))
                                      (vals changed))))
                    told)))

(defn run-attacks! [ipc]
  (let [m (cluster/launch! ipc module/Store {:tasks 4 :threads 4 :workers 1})
        d (cluster/open-door m)
        d2 (cluster/open-door m)
        _ (doseq [s (concat hand/first-acts
                            (hand/her (hand/came-in 2) (hand/came-in 3) (hand/came-in 4)
                                      (hand/came-in 5) (hand/came-in 6)
                                      (:record (hand/agent-of 2)) (:record (hand/agent-of 3))))]
            (when-not (= :accepted (:answer (answer-of d s)))
              (throw (ex-info "first act failed" {}))))
        _ (until 20000 #(every? (fn [t] (= (count (cluster/table-on m "$$copy" :copy t))
                                           (count (cluster/table-on m "$$copy" :copy 0))))
                                (range 4)))
        rp (read-path/open ipc (:name m))
        ask-q (rama/foreign-query ipc (:name m) "ask-a-lane")
        by-pos (fn [lane ids]
                 (let [tbl (cluster/table-on m "$$streaming-ids" :ids (cluster/task-of 4 lane))]
                   (into {} (for [id ids] [id (:position (get tbl (str lane " " id)))]))))]

    ;; ========================================================================
    ;; IPC-1: Multi-layer :beneath-one-not-shown leaks in read-once & read-live
    ;; ========================================================================
    (banner "IPC-1: Multi-layer :beneath-one-not-shown leaks (read-once & read-live)")
    (let [l1 (hand/lane 2 :ipc1-l1)
          l2 (hand/lane 2 :ipc1-l2)
          g256 (hand/act (:who l2) (:lane l2) :g256 A {:stands-on [(:own l2)] :facts (vec (repeat 256 (hand/given :anyone (:own l2) see-only)))})
          n256 (hand/act (:who l2) (:lane l2) :n256 A {:stands-on [(:own l2)]
                                                       :facts (mapv #(hash-map :softland.store/narrowing
                                                                               {:of (hand/item g256 %) :to (hand/right A false false false)})
                                                                    (range 256))})
          _ (apply taken! d (concat [(:make l1) (:make l2)
                                     (hand/write l1 :s1 A 1 :k "secret")
                                     g256 n256
                                     (gives l2 :gp4-b (p 4) (hand/right B true false false))]
                                    (for [i (range 7)] (hand/write l2 [:b i] B i :k i))))
          ;; 1a: read-once with :past-what-is-not-shown false -> layer 0 [l1 pa] is :not-shown,
          ;;     layer 1 [l2 pa] has 256 narrowed :everyone perms.
          ;;     Should stop at layer 0 (:left-out [l1 :not-shown, l2 :beneath-one-not-shown]), NOT leak l2!
          q-leak-once {:asks [:range :first :last] :asker (p 5) :through [[(:lane l1) pa] [(:lane l2) pa]] :past-what-is-not-shown false}
          ans-once (read-path/read-once rp q-leak-once)
          ;; Compare against non-existent part :ghost on layer 1:
          q-ghost-once {:asks [:range :first :last] :asker (p 5) :through [[(:lane l1) pa] [(:lane l2) :ghost]] :past-what-is-not-shown false}
          ans-ghost (read-path/read-once rp q-ghost-once)
          ;; 1b: read-live with :past-what-is-not-shown false -> layer 0 [l1 pa] is :not-shown, layer 1 [l2 pa] is :too-many-permissions
          ans-live-tm (read-path/read-live rp q-leak-once (fn [_]))
          ;; 1c: read-live with :past-what-is-not-shown false -> layer 0 [l1 pa] is :not-shown,
          ;;     layer 1 [l2 pb] IS readable by p4 and has 7 rows (> :rows-of-one-live-read 5)!
          rp5 (read-path/open ipc (:name m) {:rows-of-one-live-read 5})
          q-big-beneath {:asks [:range :first :last] :asker (p 4) :through [[(:lane l1) pa] [(:lane l2) pb]] :past-what-is-not-shown false}
          ans-live-big (read-path/read-live rp5 q-big-beneath (fn [_]))]
      (println "1a. read-once beneath unseen layer (target exists w/ 256 narrowed):" ans-once)
      (println "    read-once beneath unseen layer (target :ghost):               " ans-ghost)
      (println "1b. read-live beneath unseen layer (target :too-many-permissions):" ans-live-tm)
      (println "1c. read-live beneath unseen layer (layer 1 > :rows-of-one-live-read 5):" ans-live-big)
      (println "    open-count rp:" (read-path/open-count rp) "rp5:" (read-path/open-count rp5)))

    ;; ========================================================================
    ;; IPC-2: Multi-tenant live-read kill switch END-TO-END on Rama IPC!
    ;; ========================================================================
    (banner "IPC-2: Multi-tenant live-read kill switch (owner's live read killed by 25 co-readers)")
    (let [l (hand/lane 2 :ipc2-kill)
          lid (:lane l)
          own (:own l)
          victims (mapv #(p (+ 200 %)) (range 25))
          _ (taken! d (:make l) (hand/write l :w0 A 1 :k "v0"))
          ;; Give 25 readers depth-6 lend chains (16 chains each -> 26 askers > 8192 reads!)
          _ (doseq [[vi victim] (map-indexed vector victims)]
              (let [g-act (hand/act (:who l) lid [:k-g vi] A {:stands-on [own] :facts (vec (repeat 16 (hand/given (p 3) own (hand/right A true false true))))})
                    g-ids (mapv #(hand/item g-act %) (range 16))
                    _ (taken! d g-act)
                    cur-ids (reduce (fn [ids lvl]
                                      (let [la (hand/act (p 3) lid [:k-l vi lvl] A {:stands-on ids :facts (mapv #(hand/lent (p 3) % (hand/right A true false true)) ids)})]
                                        (taken! d la)
                                        (mapv #(hand/item la %) (range 16))))
                                    g-ids (range 5))
                    fin (hand/act (p 3) lid [:k-f vi] A {:stands-on cur-ids :facts (mapv #(hand/lent victim % (hand/right A true false false)) cur-ids)})]
                (taken! d fin)))
          ;; Open live reads for owner + all 25 readers on [lid pa]
          owner-told (atom [])
          owner-res (read-path/read-live rp {:asks [:range :first :last] :asker (:who l) :through [[lid pa]]} #(swap! owner-told conj %))
          v-tolds (mapv (fn [v]
                          (let [t (atom [])
                                r (read-path/read-live rp {:asks [:range :first :last] :asker v :through [[lid pa]]} #(swap! t conj %))]
                            [r t]))
                        victims)
          _ (println "Opened owner + 25 live reads -> open-count:" (read-path/open-count rp) "owner opened?:" (some? (:leave-with owner-res)))
          ;; Now ONE harmless permission change moves rights-point on [lid pa]!
          _ (taken! d (gives l :harmless (p 6) see-only))
          killed (until 10000 #(:ended (last @owner-told)))
          v-killed (count (filter #(:ended (last @(second %))) v-tolds))]
      (println "After 1 harmless permission grant on part A:")
      (println "  OWNER live read ended? ->" killed)
      (println "  Victims ended:" v-killed "of" (count victims))
      (println "  open-count after kill:" (read-path/open-count rp))
      (when (:leave-with owner-res) (read-path/leave rp (:leave-with owner-res)))
      (doseq [[r _] v-tolds] (when (:leave-with r) (read-path/leave rp (:leave-with r)))))

    ;; ========================================================================
    ;; IPC-3: fits? false positive downloads 18.7 MiB through Rama proxy before killing read
    ;; ========================================================================
    (banner "IPC-3: fits? false positive (>16 MiB) opens proxy & transfers 18.7 MiB before aborting")
    (let [l (hand/lane 2 :ipc3-fits)
          lid (:lane l)
          big55k (apply str (repeat 55000 "b"))
          _ (taken! d (:make l)
                    (hand/act (:who l) lid :w1 A {:stands-on [(:own l)] :facts (mapv #(hand/row % :k big55k) (range 170))})
                    (hand/act (:who l) lid :w2 A {:stands-on [(:own l)] :facts (mapv #(hand/row (+ 170 %) :k big55k) (range 170))}))
          proxy-opened? (atom false)
          orig-new-push @#'read-path/new-push
          res (with-vars [#'read-path/new-push
                          (fn [rp source]
                            (when (= :rows (first source)) (reset! proxy-opened? true))
                            (orig-new-push rp source))]
                (read-path/read-live rp {:asks [:range :first :last] :asker (:who l) :through [[lid pa]]} (fn [_])))]
      (println "Part has 340 x 55k = 18.7 MiB (> 16 MiB limit):")
      (println "  read-live opened :rows proxy (bypassing fits?)? ->" @proxy-opened?)
      (println "  read-live result:" res)
      (println "  open-count:" (read-path/open-count rp)))

    ;; ========================================================================
    ;; IPC-4: Initial callback throw in read-live returns DEAD handle & calls f twice
    ;; ========================================================================
    (banner "IPC-4: read-live initial callback throw -> double call + returns dead handle")
    (let [l (hand/lane 2 :ipc4-throw)
          _ (taken! d (:make l) (hand/write l :w1 A 1 :k "hi"))
          calls (atom [])
          res (read-path/read-live rp {:asks [:range :first :last] :asker (:who l) :through [[(:lane l) pa]]}
                                   (fn [ev]
                                     (swap! calls conj (keys ev))
                                     (when (:anew ev) (throw (ex-info "boom on initial" {})))))
          leave-res (when (:leave-with res) (read-path/leave rp (:leave-with res)))]
      (println "Callback invocations BEFORE read-live returned:" @calls)
      (println "read-live returned keys:" (keys res) "(has :leave-with?:" (some? (:leave-with res)) "has :could-not?:" (some? (:could-not res)) ")")
      (println "Immediate (leave rp (:leave-with res)) ->" leave-res)
      (println "open-count:" (read-path/open-count rp)))

    ;; ========================================================================
    ;; IPC-5: Direct ask-a-lane poison query throws uncaught inside look-at
    ;; ========================================================================
    (banner "IPC-5: Direct ask-a-lane poison query throws uncaught in look-at (falsifies H-report #14)")
    (let [l (hand/lane 2 :ipc5-poison)
          _ (taken! d (:make l) (hand/write l :w1 A 1 :k "hi"))
          r-neg (try {:returned (rama/foreign-invoke-query ask-q (:lane l) {:ask :held :asker (:who l) :holder (:who l) :most -5})}
                     (catch Throwable t {:threw (.getName (class t)) :msg (.getMessage t)}))
          r-nil-from (try {:returned (rama/foreign-invoke-query ask-q (:lane l) {:ask :rows :asker (:who l) :part pa :from nil :to "\\" :most 10 :chars 1000})}
                          (catch Throwable t {:threw (.getName (class t)) :msg (.getMessage t)}))
          r-big (try {:returned (rama/foreign-invoke-query ask-q (:lane l) {:ask :held :asker (:who l) :holder (:who l) :most 100000000})}
                     (catch Throwable t {:threw (.getName (class t)) :msg (.getMessage t)}))
          r-bad-from (try {:returned (rama/foreign-invoke-query ask-q (:lane l) {:ask :rows :asker (:who l) :part pa :from 12345 :to "\\" :most 10 :chars 1000})}
                          (catch Throwable t {:threw (.getName (class t)) :msg (.getMessage t)}))]
      (println "ask-a-lane {:ask :held :most -5} ->" r-neg)
      (println "ask-a-lane {:ask :rows :from nil} ->" r-nil-from)
      (println "ask-a-lane {:ask :held :most 100M} ->" (if (:returned r-big) (update (:returned r-big) :held count) r-big))
      (println "ask-a-lane {:ask :rows :from 12345} ->" r-bad-from))

    ;; ========================================================================
    ;; IPC-6: Hard live-read tests (:place, :apart, ancestor narrow, ownership-lend drop, multi-layer revoke)
    ;; ========================================================================
    (banner "IPC-6: :place live read, :apart discrepancy, and 3 extra fence races")
    (let [l (hand/lane 2 :ipc6-place)
          e1 (hand/uuid-of [:entity 1])
          big100k (apply str (repeat 100000 "z"))
          _ (taken! d (:make l) (hand/write l :w1 A 1 :title "v1") (hand/write l :wbig A 1 :big big100k))
          ;; 6a: :place live read on normal row + update
          t-pl (atom [])
          r-pl (read-path/read-live rp {:asks [:place e1 :title] :asker (:who l) :through [[(:lane l) pa]]} #(swap! t-pl conj %))
          _ (taken! d (hand/write l :w2 A 1 :title "v2"))
          updated? (until 5000 #(= "v2" (get-in (last @t-pl) [:changed [e1 :title] :value])))
          _ (read-path/leave rp (:leave-with r-pl))
          ;; 6b: :place read-once vs read-live on 100k :apart value
          once-big (read-path/read-once rp {:asks [:place e1 :big] :asker (:who l) :through [[(:lane l) pa]]})
          live-big (read-path/read-live rp {:asks [:place e1 :big] :asker (:who l) :through [[(:lane l) pa]]} (fn [_]))
          _ (when (:leave-with live-big) (read-path/leave rp (:leave-with live-big)))]
      (println "6a. :place live read initial:" (get-in r-pl [:now :place :value]) "updated to v2?:" updated?)
      (println "6b. :place 100k value -> read-once has :value?:" (string? (get-in once-big [:place :value]))
               "| read-live has :value?:" (string? (get-in live-big [:now :place :value]))
               ":apart=" (get-in live-big [:now :place :apart])))

    ;; 6c: Hard fence races (with 25ms rights-late delay!)
    ;; Race A: multi-hop lend from second owner's ownership (owner2 own -> p4 -> p5 -> ag3), drop owner2 via owner act
    ;; Race B: 3-hop ancestor narrowing (g1 -> l1 -> l2 to p4), narrow g1 to {:see false}
    ;; Race C: multi-layer live read [[L1 A] [L2 A]] (:past-what-is-not-shown false & true), revoke L1 A while writing L1 A
    (with-vars [#'read-path/on-callback rights-late]
      (let [race-own-lend
            (fn [i]
              (let [l (hand/lane 2 [:r-own-lend i])
                    seat (act-of-owners l :seat (fn [a] [{:softland.store/ownership {:person (p 3)}}
                                                         (hand/owner-state [[(:own l) (:who l) 1] [(hand/item a 0) (p 3) 1]] 2)])
                                        (:state l) [[(:who l) (:own l)]] [])
                    p3-own (hand/item (peek seat) 0)
                    st2 (hand/item (peek seat) 1)
                    ;; p3 lends from her ownership to p4, p4 lends to p5
                    l1 (hand/act (p 3) (:lane l) :l1 A {:stands-on [p3-own] :facts [(hand/lent (p 4) p3-own (hand/right A true false true))]})
                    l1-id (hand/item l1 0)
                    l2 (hand/act (p 4) (:lane l) :l2 A {:stands-on [l1-id] :facts [(hand/lent (p 5) l1-id see-only)]})
                    drop-p3 (act-of-owners l :drop (fn [_] [(hand/owner-state [[(:own l) (:who l) 1]] 1)])
                                           st2 [[(:who l) (:own l)] [(p 3) p3-own]] [p3-own])
                    before (hand/write l :b A 1 :t "before")
                    writes (for [n (range 3)] (hand/write l [:d n] A (+ 2 n) :t "during"))
                    _ (apply taken! d (concat [(:make l)] seat [l1 l2 before]))
                    told (atom [])
                    got (read-path/read-live rp {:asks [:range :first :last] :asker (p 5) :through [[(:lane l) pa]]} #(swap! told conj %))
                    ended (future (Thread/sleep (long (rem (* 5 i) 10))) (apply taken! d2 drop-p3))]
                (apply taken! d writes)
                @ended
                (let [after (hand/write l :after A 9 :t "after")
                      _ (taken! d after)
                      rest? (until 15000 #(= :not-shown (get-in (last (keep :anew @told)) [:left-out 0 :why])))
                      at (by-pos (:lane l) (map hand/id-of (concat writes [(peek drop-p3) after])))
                      end-at (at (hand/id-of (peek drop-p3)))
                      late (set (for [w (concat writes [after]) :when (< end-at (at (hand/id-of w)))] (hand/item w 0)))
                      leaked (count (filter late (rows-told @told)))]
                  (when (:leave-with got) (read-path/leave rp (:leave-with got)))
                  {:rest? (boolean rest?) :late (count late) :leaked leaked})))
            race-anc-narrow
            (fn [i]
              (let [l (hand/lane 2 [:r-anc-n i])
                    g1 (gives l :g1 (p 3) (hand/right A true false true))
                    g1-id (hand/item g1 0)
                    l1 (hand/act (p 3) (:lane l) :l1 A {:stands-on [g1-id] :facts [(hand/lent (p 4) g1-id (hand/right A true false true))]})
                    l1-id (hand/item l1 0)
                    l2 (hand/act (p 4) (:lane l) :l2 A {:stands-on [l1-id] :facts [(hand/lent (p 5) l1-id see-only)]})
                    narrow (hand/act (:who l) (:lane l) :nar A {:stands-on [(:own l)] :facts [{:softland.store/narrowing {:of g1-id :to (hand/right A false false false)}}]})
                    before (hand/write l :b A 1 :t "before")
                    writes (for [n (range 3)] (hand/write l [:d n] A (+ 2 n) :t "during"))
                    _ (apply taken! d [(:make l) g1 l1 l2 before])
                    told (atom [])
                    got (read-path/read-live rp {:asks [:range :first :last] :asker (p 5) :through [[(:lane l) pa]]} #(swap! told conj %))
                    ended (future (Thread/sleep (long (rem (* 5 i) 10))) (taken! d2 narrow))]
                (apply taken! d writes)
                @ended
                (let [after (hand/write l :after A 9 :t "after")
                      _ (taken! d after)
                      rest? (until 15000 #(= :not-shown (get-in (last (keep :anew @told)) [:left-out 0 :why])))
                      at (by-pos (:lane l) (map hand/id-of (concat writes [narrow after])))
                      end-at (at (hand/id-of narrow))
                      late (set (for [w (concat writes [after]) :when (< end-at (at (hand/id-of w)))] (hand/item w 0)))
                      leaked (count (filter late (rows-told @told)))]
                  (when (:leave-with got) (read-path/leave rp (:leave-with got)))
                  {:rest? (boolean rest?) :late (count late) :leaked leaked})))
            res-a (mapv race-own-lend (range 10))
            res-b (mapv race-anc-narrow (range 10))
            ;; Race C: multi-layer live read [[L1 A] [L2 A]] (:past-what-is-not-shown false & true), revoke L1 A while writing L1 A
            race-multi
            (fn [past? i]
              (let [l1 (hand/lane 2 [:r-ml1 past? i])
                    l2 (hand/lane 2 [:r-ml2 past? i])
                    g1 (gives l1 :g1 (p 5) see-only)
                    g2 (gives l2 :g2 (p 5) see-only)
                    end1 (hand/act (:who l1) (:lane l1) :end1 A {:stands-on [(:own l1)] :ends [(hand/item g1 0)]})
                    before1 (hand/write l1 :b1 A 1 :t "top-before")
                    before2 (hand/write l2 :b2 A 1 :t "bot-before")
                    writes1 (for [n (range 3)] (hand/write l1 [:d n] A (+ 2 n) :t "top-during"))
                    _ (apply taken! d [(:make l1) (:make l2) g1 g2 before1 before2])
                    told (atom [])
                    got (read-path/read-live rp {:asks [:range :first :last] :asker (p 5) :through [[(:lane l1) pa] [(:lane l2) pa]] :past-what-is-not-shown past?} #(swap! told conj %))
                    ended (future (Thread/sleep (long (rem (* 5 i) 10))) (taken! d2 end1))]
                (apply taken! d writes1)
                @ended
                (let [after1 (hand/write l1 :after1 A 9 :t "top-after")
                      _ (taken! d after1)
                      rest? (until 15000 #(= :not-shown (get-in (last (keep :anew @told)) [:left-out 0 :why])))
                      at (by-pos (:lane l1) (map hand/id-of (concat writes1 [end1 after1])))
                      end-at (at (hand/id-of end1))
                      late (set (for [w (concat writes1 [after1]) :when (< end-at (at (hand/id-of w)))] (hand/item w 0)))
                      leaked (count (filter late (rows-told @told)))
                      last-anew (last (keep :anew @told))
                      clean-after? (if past?
                                     (and (= 1 (count (:places last-anew))) (= (hand/item before2 0) (get-in last-anew [:places [(hand/uuid-of [:entity 1]) :t] :fact])))
                                     (and (empty? (:places last-anew)) (= :beneath-one-not-shown (get-in last-anew [:left-out 1 :why]))))]
                  (when (:leave-with got) (read-path/leave rp (:leave-with got)))
                  {:rest? (boolean rest?) :late (count late) :leaked leaked :clean? (boolean clean-after?)})))
            res-c-stop (mapv #(race-multi false %) (range 6))
            res-c-past (mapv #(race-multi true %) (range 6))]
        (println "6c-A. 10 races (drop 2nd owner whose ownership roots 2-hop lend chain):"
                 "rest=" (count (filter :rest? res-a)) "late-writes=" (reduce + (map :late res-a)) "leaked=" (reduce + (map :leaked res-a)))
        (println "6c-B. 10 races (narrow root g1 of 2-hop lend chain to :see false):   "
                 "rest=" (count (filter :rest? res-b)) "late-writes=" (reduce + (map :late res-b)) "leaked=" (reduce + (map :leaked res-b)))
        (println "6c-C. 6 races multi-layer revoke (:past-what-is-not-shown false):   "
                 "rest=" (count (filter :rest? res-c-stop)) "clean=" (count (filter :clean? res-c-stop)) "late=" (reduce + (map :late res-c-stop)) "leaked=" (reduce + (map :leaked res-c-stop)))
        (println "6c-D. 6 races multi-layer revoke (:past-what-is-not-shown true):    "
                 "rest=" (count (filter :rest? res-c-past)) "clean=" (count (filter :clean? res-c-past)) "late=" (reduce + (map :late res-c-past)) "leaked=" (reduce + (map :leaked res-c-past)))))

    ;; ========================================================================
    ;; IPC-7: Task-stall timing for worst-case [:held] and 65-layer read-once
    ;; ========================================================================
    (banner "IPC-7: Task-stall measurement ([:held] 255 depth-6 lends & 65-layer read-once)")
    (let [l (hand/lane 2 :ipc7-stall)
          lid (:lane l)
          own (:own l)
          _ (taken! d (:make l))
          ;; Give p4 255 depth-6 lends (in batches of 85 -> 3 batches)
          _ (doseq [b (range 3)]
              (let [g-act (hand/act (:who l) lid [:s-g b] A {:stands-on [own] :facts (vec (repeat 85 (hand/given (p 3) own (hand/right A true false true))))})
                    g-ids (mapv #(hand/item g-act %) (range 85))
                    _ (taken! d g-act)
                    cur-ids (reduce (fn [ids lvl]
                                      (let [la (hand/act (p 3) lid [:s-l b lvl] A {:stands-on ids :facts (mapv #(hand/lent (p 3) % (hand/right A true false true)) ids)})]
                                        (taken! d la)
                                        (mapv #(hand/item la %) (range 85))))
                                    g-ids (range 5))
                    fin (hand/act (p 3) lid [:s-f b] A {:stands-on cur-ids :facts (mapv #(hand/lent (p 4) % (hand/right A true false false)) cur-ids)})]
                (taken! d fin)))
          rp255 (read-path/open ipc (:name m) {:held-of-one-read 255})
          times (for [_ (range 5)]
                  (let [t0 (System/nanoTime)
                        ans (read-path/read-once rp255 {:asks [:held (p 4)] :asker (p 4) :lane lid :most 255})]
                    [(/ (- (System/nanoTime) t0) 1e6) (count (:held ans)) (:could-not ans)]))]
      (println "[:held p4 :most 255] with 255 depth-6 lends (5 runs, warm in-memory): [ms count could-not] ->"
               (mapv (fn [[ms c w]] [(format "%.1fms" ms) c w]) times))
      ;; 7b: Multi-layer read-once blowing past 16 MiB texts-of-one-answer via page-of-cells (< (count some) n) bug!
      (let [big55k (apply str (repeat 55000 "m"))
            parts (mapv #(keyword (str "mp" %)) (range 8))
            _ (doseq [[pi pt] (map-indexed vector parts)]
                (taken! d (hand/act (:who l) lid [:ml-w pi] [:part pt]
                                    {:stands-on [own] :facts (mapv #(hand/row (+ (* 200 pi) %) :k big55k) (range 120))})))
            t0 (System/nanoTime)
            ans (read-path/read-once rp {:asks [:range :first :last] :asker (:who l) :through (mapv (fn [pt] [lid pt]) parts)})
            ms (/ (- (System/nanoTime) t0) 1e6)
            total-chars (reduce + (map #(count (str (:value %))) (vals (:places ans))))]
        (println (format "8-layer read-once (8 x 120 x 55k = 52.8 MiB > 16 MiB cap!): %.1f ms, places=%d, total-chars=%d, :next=%s"
                         ms (count (:places ans)) total-chars (pr-str (:next ans))))))

    (println "\nFinal open-count rp:" (read-path/open-count rp))))

(let [ipc (rtest/create-ipc)]
  (try (run-attacks! ipc)
       (catch Throwable t
         (println "UNCAUGHT:" t)
         (.printStackTrace t))
       (finally
         (try (.close ^java.io.Closeable ipc) (catch Throwable _ nil))
         (shutdown-agents))))
