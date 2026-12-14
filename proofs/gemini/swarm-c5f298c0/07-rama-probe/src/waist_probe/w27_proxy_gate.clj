(ns waist-probe.w27-proxy-gate
  "W2.7 Zero-Middle-Tier-Cache Reactive Seam:
  Rama `$$index-buckets` (`{:subindex? true}`, top-level key `lkey`, subindexed key
  `part-idx-bucket-subkey`, <= 64 items per BucketPage — natural partition alignment `[R6]`)
    -> `foreign-proxy-async` on `[(keypath lkey part-idx-bucket-subkey)]` with ZERO `{:pkey}` hack!
    -> `rev-seq` atomic revocation epoch gate (eliminating main's A3, A4, A4-bis leaks)
    -> keyed `{EntryKey -> [:upsert val] | [:remove]}` patches for Electric v3 / WebGPU."
  (:require [com.rpl.rama :as rama]
            [com.rpl.rama.path :as path]
            [waist-probe.waist1-module :as wm])
  (:import [java.util.concurrent CompletableFuture TimeUnit]
           [java.util.concurrent.atomic AtomicBoolean]))

(defn diff-bucket-items
  [old-items new-items]
  (let [old-m (or old-items {})
        new-m (or new-items {})
        upserts (reduce-kv
                 (fn [acc k v]
                   (if (and (contains? old-m k) (= (get old-m k) v))
                     acc
                     (assoc acc k [:upsert v])))
                 {}
                 new-m)]
    (reduce-kv
     (fn [acc k _]
       (if (contains? new-m k)
         acc
         (assoc acc k [:remove])))
     upserts
     old-m)))

(defn- floor-satisfied?
  "Verifies every `[origin-lane origin-part]` in `floor` via `lane-rights-query` (`[R5]`)."
  [lane-rights-query check-floor-fn floor asker]
  (cond
    (empty? floor) true
    (some? check-floor-fn) (boolean (check-floor-fn floor asker))
    :else
    (every? (fn [[ol op]]
              (let [r (rama/foreign-invoke-query lane-rights-query ol op asker)]
                (and (:allowed? r) (empty? (:clearance-floor r #{})))))
            floor)))

(defn open-bucket-subscription!
  "Opens an isolated, clearance-gated Rama `foreign-proxy` subscription to a single
  subindexed W2.7 `BucketPage` (`<= 64` items) using natural top-level `lkey` alignment
  (`[(path/keypath lkey bsub)]` with ZERO `{:pkey}` override, `[R6]`)."
  [{:keys [index-buckets-pstate lane-rights-query check-floor-fn]}
   {:keys [lane part index-id bucket-key asker on-patch on-revoked]}]
  (let [initial-rights (rama/foreign-invoke-query lane-rights-query lane part asker)
        floor (:clearance-floor initial-rights #{})
        floor-ok? (floor-satisfied? lane-rights-query check-floor-fn floor asker)]
    (if-not (and (:allowed? initial-rights) floor-ok?)
      {:ok? false :reason (if-not (:allowed? initial-rights)
                            :no-see-standing
                            :clearance-floor-unsatisfied)}
      (let [gate-lock (Object.)
            proxy-box (promise)
            proxy-closed? (AtomicBoolean. false)
            state (atom {:closed? false
                         :verified-rev-seq (long (:verified-rev-seq initial-rights 0))
                         :last-part-seq 0
                         :delivered-items {}})
            lkey (wm/lane-routing-key lane)
            bsub (wm/part-idx-bucket-subkey part index-id bucket-key)
            close-once! (fn [px]
                          (when (and px (.compareAndSet proxy-closed? false true))
                            (try
                              (rama/close! px)
                              (catch Throwable _ nil))))
            close-async! (fn []
                           (future
                             (when-let [px (deref proxy-box 2000 nil)]
                               (close-once! px))))
            handle-page!
            (fn [new-page]
              (locking gate-lock
                (when (and (not (:closed? @state)) (map? new-page))
                  (let [page-rev (long (:rev-seq new-page 0))
                        page-seq (long (:at-part-seq new-page 0))
                        cur-ver  (long (:verified-rev-seq @state 0))
                        cur-seq  (long (:last-part-seq @state 0))]
                    (when (>= page-seq cur-seq)
                      (if (<= page-rev cur-ver)
                        (let [patches (diff-bucket-items (:delivered-items @state) (:items new-page))]
                          (swap! state assoc
                                 :last-part-seq page-seq
                                 :delivered-items (or (:items new-page) {}))
                          (when (and (seq patches) on-patch)
                            (on-patch patches {:at-part-seq page-seq :rev-seq page-rev})))
                        (let [recheck (rama/foreign-invoke-query lane-rights-query lane part asker)
                              re-floor (:clearance-floor recheck #{})
                              re-floor-ok? (floor-satisfied? lane-rights-query check-floor-fn re-floor asker)]
                          (if (and (:allowed? recheck)
                                   re-floor-ok?
                                   (>= (long (:verified-rev-seq recheck 0)) page-rev))
                            (let [new-ver (long (:verified-rev-seq recheck))
                                  patches (diff-bucket-items (:delivered-items @state) (:items new-page))]
                              (swap! state assoc
                                     :verified-rev-seq new-ver
                                     :last-part-seq page-seq
                                     :delivered-items (or (:items new-page) {}))
                              (when (and (seq patches) on-patch)
                                (on-patch patches {:at-part-seq page-seq :rev-seq page-rev})))
                            (do
                              (swap! state assoc :closed? true)
                              (close-async!)
                              (when on-revoked
                                (on-revoked {:revoked-at-rev-seq page-rev})))))))))) )
            ;; `[R6]`: Natural top-level `lkey` alignment — NO `{:pkey}` needed!
            ^CompletableFuture cf
            (rama/foreign-proxy-async
             [(path/keypath lkey bsub)]
             index-buckets-pstate
             {:callback-fn (fn [new-val _diff _old-val]
                             (handle-page! new-val))})
            proxy-inst (.get cf 10000 TimeUnit/MILLISECONDS)]
        (deliver proxy-box proxy-inst)
        (handle-page! @proxy-inst)
        {:ok? true
         :state state
         :close! (fn []
                   (locking gate-lock
                     (swap! state assoc :closed? true))
                   (close-once! proxy-inst))}))))
