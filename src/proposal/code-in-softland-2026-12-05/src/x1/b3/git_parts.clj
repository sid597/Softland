(ns x1.b3.git-parts
  "Builder 3, addition A: git over the file laid out as a file for each
  part (cut B), in two layouts, each writer's edit a commit on a branch of
  its own, then `git merge`.

    :names  each part a file `parts/<order, 7 digits>-<kind>[-<name>].clj`;
            the order is in the names; a name change renames the file.
    :order  each part a file `parts/<id>.clj` (id: p<order>, a new part a
            UUID); one file `ORDER` lists the ids, a line each.

  The order numbers are the store's: (i+1)*1024, a new part last+1024."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [x1.b3.two-writers :as tw]
            [x1.cut :as cut]
            [x1.git :as git])
  (:import [java.util UUID]))

(defn- base-parts []
  (let [text (git/sh "show" (str git/subject ":" tw/the-file))]
    (vec (map-indexed (fn [i p] (assoc p :order (cut/order-of i))) (:parts (cut/parts tw/the-file text))))))

(defn- kind-text [k] (subs (str k) 1))

(defn- names-file [{:keys [order kind name]}]
  (str (format "%07d" order) "-" (kind-text kind) (when name (str "-" name)) ".clj"))

(defn- write-layout!
  "Writes `parts` (each {:order :kind :name :text :id}) in the layout into
  dir; removes what was there under parts/."
  [dir layout parts]
  (let [pd (io/file dir "parts")]
    (when (.exists pd) (doseq [f (.listFiles pd)] (.delete f)))
    (.mkdirs pd)
    (doseq [p parts]
      (spit (io/file pd (case layout :names (names-file p) :order (str (:id p) ".clj"))) (:text p)))
    (when (= layout :order)
      (spit (io/file dir "ORDER") (apply str (map #(str (:id %) "\n") parts))))))

(defn- apply-changes
  "A writer's changes on the parts (the same changes as the store's)."
  [parts changes]
  (reduce (fn [ps {:keys [part from to name new]}]
            (cond
              new (conj ps (assoc new :order (+ 1024 (:order (peek ps))) :id (str (UUID/randomUUID))))
              :else (mapv (fn [p] (if (= part (:name p))
                                    (cond-> p
                                      from (update :text #(#'tw/edit % from to))
                                      name (assoc :name name :renamed-from (:name p)))
                                    p))
                          ps)))
          parts changes))

(defn assemble
  "The merged tree, put back together into one file. Nil when a part file
  or ORDER still holds conflict markers."
  [dir layout]
  (let [pd (io/file dir "parts")]
    (case layout
      :names (let [fs (sort (map #(.getName %) (.listFiles pd)))]
               (apply str (map #(slurp (io/file pd %)) fs)))
      :order (let [ids (str/split-lines (slurp (io/file dir "ORDER")))]
               (apply str (map #(slurp (io/file pd (str % ".clj"))) ids))))))

(defn case!
  [n layout]
  (let [dir (io/file tw/scratch "git-parts" (str "case-" n "-" (name layout)))
        d (str dir)
        _ (tw/sh! tw/scratch "rm" "-rf" d)
        _ (.mkdirs dir)
        g (fn [& a] (apply tw/sh! d "git" "-c" "user.name=x1" "-c" "user.email=x1@example.com" a))
        ps0 (mapv #(assoc % :id (str "p" (format "%07d" (:order %)))) (base-parts))
        {:keys [r1 r2]} (tw/cases n)]
    (g "init" "-q" "-b" "main")
    (write-layout! dir layout ps0) (g "add" "-A") (g "commit" "-q" "-m" "the file at the subject, a file for each part")
    (g "checkout" "-q" "-b" "r1") (write-layout! dir layout (apply-changes ps0 r1)) (g "add" "-A") (g "commit" "-q" "-m" "R1")
    (g "checkout" "-q" "main") (g "checkout" "-q" "-b" "r2") (write-layout! dir layout (apply-changes ps0 r2)) (g "add" "-A") (g "commit" "-q" "-m" "R2")
    (g "checkout" "-q" "r1")
    (let [m (g "merge" "--no-edit" "r2")
          clean? (= 0 (:exit m))
          text (when clean? (assemble dir layout))
          store-s (slurp (io/file tw/scratch "trees" (str "case-" n "-s-fresh") tw/the-file))
          store-git-lines (let [f (io/file tw/scratch "git" (str "case-" n "-merged.clj"))] (when (.exists f) (slurp f)))]
      {:case n :layout layout :merge-exit (:exit m) :merge-said (str/trim (:out m))
       :clean? clean?
       :equals-store-s-fresh? (when clean? (= text store-s))
       :equals-git-lines-merge? (when clean? (= text store-git-lines))
       :reads-as-clojure (when clean? (tw/reads-as-clojure? text))
       :r1-added-before-r2-added? (when (and clean? (= n 3)) (< (str/index-of text "r1-added") (str/index-of text "r2-added")))})))
