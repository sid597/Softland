(ns softland.store.read-path.fence
  "A live read kept true by pushes. A live read of a part is a pair: `c`,
  whether the reader may see the part now (0 or 1), and `v`, all the rows of
  the part. From `c`, `v` to `c′`, `v′` the push is

    c′·(v′ − v) + (c′ − c)·v

  over rows weighted +1 (now shown) and −1 (taken back): `gated_change` of
  `archive-2026-12-20:proofs/sketch-2026-12-13/Math.lean`. A new right to see pushes the whole
  view, an end of it pushes the taking back of the old view and nothing
  written with or after the end, and while `c′` is 0 nothing is pushed. A read
  through a stack is fenced at each layer, and the read through the stack is
  worked out from what each layer pushed. Pure, and wired into no read path;
  brief E of run 2 on the machine."
  (:require [softland.store.read-path.cover :as cover]))

;; ## Rows with weights

(defn add
  "Two maps from a row to a weight, added; a row whose weight comes to 0 is left
  out."
  [a b]
  (reduce-kv (fn [m row w]
               (let [sum (+ (get m row 0) w)]
                 (if (zero? sum) (dissoc m row) (assoc m row sum))))
             a b))

(defn scale [n m] (if (zero? n) {} (update-vals m #(* n %))))

(defn minus [a b] (add a (scale -1 b)))

;; ## One part

(defn push
  "The push from a live read `{:c c :v v}` to `{:c c′ :v v′}`. The third term
  `(c′ − c)·(v′ − v)` does not belong here: with the new `c′` in front it would
  count a row written with a new right twice (`new_in_front_with_third_term_is_wrong`)."
  [{:keys [c v]} {c' :c v' :v}]
  (add (scale c' (minus v' v))
       (scale (- c' c) v)))

(defn observe
  "A live read of one layer at one point. `c` and `v` are both read from the one
  `layer` value and the one `:may-see?`, so they are read at the same point."
  [opts reader {:keys [lane part] :as layer}]
  {:c (if ((:may-see? opts) reader lane part) 1 0)
   :v (into {} (map (fn [row] [row 1])) (cover/rows layer))})

(def unseen
  "A live read before its first point: no right and no row."
  {:c 0 :v {}})

;; ## A stack

(defn- held-layer
  "A layer rebuilt from the rows its live read was pushed, and nothing else."
  [{:keys [lane part]} held]
  {:lane lane
   :part part
   :cells (update-vals (group-by (juxt :e :k) (sort-by :at (keys held))) vec)})

(defn read-held
  "The read through a stack, from what each layer's live read holds: the rows
  pushed to her and her `c` at the same point. It reads no row that was not
  pushed to her."
  [opts reader stack observed held]
  (let [c-of (zipmap (map (juxt :lane :part) stack) (map :c observed))]
    (cover/read-stack (assoc opts :may-see? (fn [_ lane part] (= 1 (c-of [lane part]))))
                      reader
                      (mapv held-layer stack held))))

(defn start
  "A live read of a stack before its first point."
  [stack]
  {:observed (mapv (constantly unseen) stack)
   :held (mapv (constantly {}) stack)
   :view {}})

(defn move
  "One move of a live read of a stack to the stack as it is at one point (the
  same layers, in the same order). Each layer is fenced on its own: `:pushes`
  holds the push of each. `:push` is the change of the read through the stack,
  and `:view` the read after it."
  [opts reader live stack]
  (let [now (mapv #(observe opts reader %) stack)
        pushes (mapv push (:observed live) now)
        held (mapv add (:held live) pushes)
        view (cover/view (read-held opts reader stack now held))]
    {:observed now
     :held held
     :pushes pushes
     :view view
     :push (minus view (:view live))}))
