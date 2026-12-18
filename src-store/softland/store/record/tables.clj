(ns softland.store.record.tables
  "The tables of the store's record, as Rama declares them (`R4/H-design.md`,
  sections 2.2 and 2.3). Each gate declares its own six and is their one
  writer; the base's gate also the copy, which it writes on every task.
  `softland.store.record.keys` says where each read and put lands.

  A run is a map whose entries Rama stores one by one, in the order of a
  Long, so a read of its end or of the entry at or below a number is one seek
  however long the run is. No run keeps its size: a size is one more write
  for each entry, and nothing here counts a run.

  All of them are made again by a second run of the gates over the depots
  (law 4). None is a form kept for good."
  (:require [com.rpl.rama :refer :all])
  (:import [clojure.lang IPersistentMap]))

(defn- run-of [value] (map-schema Long value {:subindex-options {:track-size? false}}))

(def ids
  "lane, act id -> the act's entry in the record of ids (law 54): the digest
  of what was sent, the verdict, the position, the place, the point judged
  at, the door's time."
  {String IPersistentMap})

(def line "lane -> position -> one row for each act judged." {String (run-of IPersistentMap)})

(def things
  "lane -> position -> the thing as it arrived: a taken act whole, a refused
  act up to a bound (`softland.store.gate.seam/kept-weight`)."
  {String (run-of Object)})

(def entries "lane, the judge's key -> the judge's value." {String Object})

(def runs "lane, the judge's key -> number -> the judge's value." {String (run-of Object)})

(def index
  "lane, a run of the index -> a text -> what stands there. No gate reads it:
  it is what a reader is served from and what a push watches (law 14). Its
  runs are the two of each part (`softland.store.record.rows`), in the order of
  the cells' texts, so that a read takes one place, one entity or a page of a
  part; the acts that the lane refused, all of them and by sender, in the
  order of the line (law 40); and a mark for a part whose fold threw."
  {String (map-schema String Object {:subindex-options {:track-size? false}})})

(def copy
  "The base's policy and people, by piece -> base point -> the value from
  that point on; and the run of the points themselves."
  {String (run-of Object)})

;; What waits at the lanes' gate (`softland.store.module.waiting`): empty in a
;; store whose door stamps right. No row of the record is in them.

(def waiting
  "lane -> number -> a thing that came to the lane and is not judged yet, in
  the order they came."
  {String (run-of Object)})

(def waiting-lanes
  "`lanes` -> each lane of this task in which something waits; and `looked-to`
  -> `lane` -> the lane behind which the next look begins, or the empty text."
  {String (map-schema String Object {:subindex-options {:track-size? false}})})
