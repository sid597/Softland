(ns x1.keeplog
  "The night's acts as files (additions-3): each lane's acts read back from
  the store, in pages of 100, in the order of the stamps, as the agent that
  made the lane. A bulk import is kept as an index (one line per act, no
  facts); any other lane whole. Files are gzipped EDN, one map a line, cut
  into numbered files below 2 MB."
  (:require [clojure.java.io :as io]
            [clojure.string :as str]
            [x1.line :as line])
  (:import [java.io File FileOutputStream]
           [java.util.zip GZIPOutputStream]))

(def page 100)
(def roll-at (* 1800 1024))

(defn read-all
  "Every act of the lane, as the agent. Gives {:acts [...] :words [...]}."
  [l lane]
  (let [who (:who (:hello l))]
    (loop [from 0 acts [] words []]
      (let [got (line/say! (:agent l) {:word :read :query {:asks [:acts from page] :asker who :lanes [lane]}})]
        (cond
          (:could-not got) {:acts acts :words (conj words (assoc got :at-stamp from))}
          (empty? (:acts got)) {:acts acts :words words}
          :else (let [nxt (:next got)]
                  (if (and nxt (> nxt from))
                    (recur nxt (into acts (:acts got)) words)
                    {:acts (into acts (:acts got)) :words words})))))))

(defn- writer-at [dir base n]
  (let [f (io/file dir (if (zero? n) (str base ".edn.gz") (str base "." n ".edn.gz")))
        fo (FileOutputStream. f)]
    {:file f :fo fo :w (io/writer (GZIPOutputStream. fo 8192) :encoding "UTF-8")}))

(defn write-lines
  "Writes maps as EDN lines into base.edn.gz, base.1.edn.gz, ... each under
  2 MB. Gives the file names."
  [dir base xs]
  (loop [xs xs n 0 cur (writer-at dir base 0) names [(str base ".edn.gz")]]
    (if-let [[x & more] (seq xs)]
      (do (.write ^java.io.Writer (:w cur) (str (pr-str x) "\n"))
          (if (> (.length ^File (:file cur)) roll-at)
            (do (.close ^java.io.Writer (:w cur))
                (let [nxt (writer-at dir base (inc n))]
                  (recur more (inc n) nxt (conj names (.getName ^File (:file nxt))))))
            (recur more n cur names)))
      (do (.close ^java.io.Writer (:w cur)) names))))

(defn index-line [a]
  (cond-> {:stamp (:stamp a) :act-id (:act-id a) :answer (:answer a)}
    (:thing a) (assoc :facts (count (get-in a [:thing :facts]))
                      :facts-sha256 (line/sha256-hex (line/text-of (get-in a [:thing :facts])))
                      :who (get-in a [:thing :who]))
    (not (:thing a)) (assoc :thing-not-given (dissoc a :stamp :act-id :answer))))

(defn setting [acts k]
  (some (fn [a] (some #(when (= k (:k %)) (:v %)) (get-in a [:thing :facts]))) acts))

(defn keep-lane!
  [l dir {:keys [name lane form] :as spec}]
  (let [{:keys [acts words]} (read-all l lane)
        base (str name (if (= form :index) ".acts-index" ".acts"))
        secretish (count (filter #(re-find #"(?i)credential|secret|token|password" (pr-str (:thing %))) acts))
        files (when (seq acts) (write-lines dir base (if (= form :index) (map index-line acts) acts)))]
    (merge spec
           {:acts (count acts)
            :refused (count (filter #(= :refused (get-in % [:answer :verdict])) acts))
            :refused-by (frequencies (keep #(get-in % [:answer :reason]) acts))
            :without-thing (count (remove :thing acts))
            :builds-on (setting acts :softland.store/builds-on)
            :marks (setting acts :softland.store/marked-keys)
            :writers (frequencies (keep #(get-in % [:thing :who]) acts))
            :words words :files files :acts-holding-a-secret-like-word secretish})))
