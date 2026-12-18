(ns softland.store.module.waiting
  "What the lanes' gate does with a record that it cannot judge yet: one
  stamped ahead of this task's copy of the base, or at an edition that the
  module does not hold. It requires Rama.

  The record goes into a run of its lane, and so does every act that comes to
  the lane after it, as long as one is there (`arrive`). Now and then each
  lane that waits is looked at, and its acts are judged from the first on
  until one cannot be (`wake`). So a lane's acts are judged in their order in
  the depot, each at a point that this task holds whole, and the other lanes
  of the task go on.

  An act is judged and taken out of the run in one event, and put in in the
  event that could not judge it. A record that Rama runs again may be put in
  twice; the second is found in the record of ids, as any act that comes
  twice is.

  Nothing may be failed instead, though section 5.1 of `R4/H-design.md` says
  so. Rama 1.6.0 has no way to fail one record and keep the order behind it
  (seen in process on 17 December):
    - a throw ends the worker, and after the third end within a moment Rama
      starts it no more, so the base can never bring the point;
    - a stream's batch that is failed with its worker kept is run again after
      what stood behind it: 28 lanes of 48 were judged out of their order;
    - an event that waits for a future lets the next record of its batch in.

  In a live store nothing waits, as the door stamps what the lane's own task
  holds (`softland.store.module.door-reads`). An act waits while a second run
  follows a store faster than the base does, or after a module was set back
  to one that lacks an edition. An act that no door stamped can name a point
  that never comes: its lane then waits for ever, and no other."
  (:require [com.rpl.rama :refer :all]
            [com.rpl.rama.path :refer :all]
            [softland.store.gate.seam :as seam]
            [softland.store.module.walk :as walk]
            [softland.store.record.keys :as keys]))

(def wake-every-ms 500)

(def ^:private look-for-ms
  "How long one look at a task's waiting lanes goes on. Under
  `wake-every-ms`, and far under the 5 seconds after which Rama fails a
  stream's batch."
  200)

(def ^:private lanes-in-a-look 256)

(deframafn ^:private something-waits?
  [$$waiting *key]
  (local-select> [(keypath *key) (sorted-map-range-from-start 1)] $$waiting :> *first)
  (:> (some? (seq *first))))

(deframafn ^:private put-last
  [$$waiting $$waiting-lanes *key *thing]
  (local-select> [(keypath *key) (sorted-map-range-to-end 1)] $$waiting :> *last)
  (local-transform> [(keypath *key (keys/number-after *last)) (termval *thing)] $$waiting)
  (local-transform> [(keypath "lanes" *key) (termval true)] $$waiting-lanes)
  (:>))

(deframafn arrive
  "One record of the lanes' depot, in one event on its lane's task: judged, or
  put last in its lane's run."
  [$$ids $$line $$things $$entries $$runs $$index $$copy $$waiting $$waiting-lanes *rules *thing]
  (walk/begun *rules false *thing :> *begun)
  (keys/lane-text (seam/lane-of *thing) :> *key)
  (<<if (and> (seam/keeps-its-turn? *begun) (something-waits? $$waiting *key))
    (identity true :> *waits?)
   (else>)
    (walk/decide $$ids $$line $$things $$entries $$runs $$index $$copy *begun :> *settled)
    (walk/not-judged? *settled :> *waits?))
  (<<if *waits?
    (put-last $$waiting $$waiting-lanes *key *thing))
  (:>))

(deframafn ^:private judge-first
  "Judges the first act that waits in a lane, in one event. Emits whether to
  go on with the lane."
  [$$ids $$line $$things $$entries $$runs $$index $$copy $$waiting $$waiting-lanes *rules *key]
  (local-select> [(keypath *key) (sorted-map-range-from-start 1)] $$waiting :> *first)
  (<<if (empty? *first)
    (local-transform> [(keypath *key) NONE>] $$waiting)
    (local-transform> [(keypath "lanes" *key) NONE>] $$waiting-lanes)
    (identity false :> *on?)
   (else>)
    (keys/one-pair *first :> [*n *thing])
    (walk/decide $$ids $$line $$things $$entries $$runs $$index $$copy (walk/begun *rules false *thing) :> *settled)
    (<<if (walk/not-judged? *settled)
      (identity false :> *on?)
     (else>)
      (local-transform> [(keypath *key *n) NONE>] $$waiting)
      (identity true :> *on?)))
  (:> *on?))

(defn- now-ms [] (quot (System/nanoTime) 1000000))
(defn- lanes-of [page] (vec (sort (clojure.core/keys page))))
(defn- time-left? [began] (< (- (long (now-ms)) (long began)) (long look-for-ms)))

(defn- looked-to
  "The lane that the next look begins behind, or the empty text, to begin
  with the first. `left` are the lanes that this look had no time for."
  [after lanes left]
  (cond (empty? lanes) ""
        (= (count lanes) (count left)) after
        (seq left) (nth lanes (- (count lanes) (count left) 1))
        (= lanes-in-a-look (count lanes)) (peek lanes)
        :else ""))

(deframaop wake
  "A look at the lanes that wait on this task. It may let another event in
  between two acts and never within one. What it reads of a clock says when an
  act is judged and nothing of how."
  [$$ids $$line $$things $$entries $$runs $$index $$copy $$waiting $$waiting-lanes *rules]
  (now-ms :> *began)
  (local-select> [(keypath "looked-to" "lane") (nil->val "")] $$waiting-lanes :> *after)
  (local-select> [(keypath "lanes") (sorted-map-range-from *after {:max-amt lanes-in-a-look :inclusive? false})]
                 $$waiting-lanes :> *page)
  (lanes-of *page :> *lanes)
  (loop<- [*left (seq *lanes) :> *not-looked-at]
    (<<if (or> (empty? *left) (not (time-left? *began)))
      (:> *left)
     (else>)
      (loop<- [*on? true :> *lane-done?]
        (<<if (and> *on? (time-left? *began))
          (yield-if-overtime)
          (judge-first $$ids $$line $$things $$entries $$runs $$index $$copy $$waiting $$waiting-lanes *rules (first *left) :> *more?)
          (continue> *more?)
         (else>)
          (:> (not *on?))))
      (<<if *lane-done?
        (continue> (next *left))
       (else>)
        (:> *left))))
  (looked-to *after *lanes *not-looked-at :> *next)
  (<<if (not= *next *after)
    (local-transform> [(keypath "looked-to" "lane") (termval *next)] $$waiting-lanes))
  (:>))
