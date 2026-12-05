(ns x1.b2.git
  "Builder 2's reads of the subject from git: never the working tree."
  (:require [clojure.java.shell :as sh]
            [clojure.string :as str]))

(def subject "26937a0e45e2f46101955666d952ac00f79e4eb6")

(def repo "/home/user/Softland")

(defn git-bytes
  [& args]
  (let [{:keys [exit out err]} (apply sh/sh "git" "-C" repo (concat args [:out-enc :bytes]))]
    (when-not (zero? exit) (throw (ex-info "git failed" {:args args :err err})))
    out))

(defn git-text [& args] (String. ^bytes (apply git-bytes args) "UTF-8"))

(defn paths
  "Every tracked path at the commit."
  ([] (paths subject))
  ([commit]
   (->> (str/split (git-text "ls-tree" "-r" "-z" "--name-only" commit) #"\x00")
        (remove str/blank?)
        vec)))

(defn file-bytes [commit path] (git-bytes "show" (str commit ":" path)))

(defn file-text [commit path] (String. ^bytes (file-bytes commit path) "UTF-8"))

(def clojure-ext #"\.(clj|cljc|cljs|edn)$")

(def kept-trees ["src-store" "src-auth" "src-wire" "src-runtime" "src-command"
                 "test-store" "test-auth" "test-wire" "test-runtime"])

(def kept-source-trees ["src-store" "src-auth" "src-wire" "src-runtime" "src-command"])

(defn tree-of [path] (first (str/split path #"/")))

(defn kept? [path] (or (= path "deps.edn") (contains? (set kept-trees) (tree-of path))))

(defn kept-source? [path] (contains? (set kept-source-trees) (tree-of path)))
