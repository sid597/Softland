(ns softland.runtime.line
  "The line: one connection that carries many words and many watches. It is
  the face for everything that speaks the words of the wire
  (`softland.wire.words`): the command line, an agent's harness, and the
  browser's client when it is built. It knows no socket: whatever carries
  the connection hands it two functions, one that sends a text and one that
  closes (`softland.runtime.jetty` does, for a WebSocket).

  One connection is one caller, in one session. The caller is made before
  the connection opens and stays the caller for the connection's life. So a
  sign-in that ends has to end the connection: the line holds the seam's
  `standing` beside everything that is open, and when that says an end, it
  tells the system why, leaves every watch, and closes.

  What crosses, each as one EDN form in one text frame
  (`softland.wire.frame`):

    from the runtime, first        {:hello about}
    from the system                a word with a number: {:id n :word ...}
    from the runtime, for a word   {:id n :gives result}
    for a watch, under the number  {:id n :anew answer}
    of the word that opened it     {:id n :changed {place place-answer}}
                                   {:id n :ended word}
    from the runtime, last         {:bye word}

  The number is the system's own, an integer of 0 or more. A watch keeps
  the number of its `:watch` until it ends or is left with
  `{:word :leave :watch n}`.

  A word that the line does not take gets its \"could not\" as a result,
  `{:id n :gives word}`, a `:watch` like any other word. `{:id n :ended
  word}` is only the last message of a watch that the line opened under n:
  a result under n says nothing of a live watch under n. A text that holds
  no word with a number gets the \"could not\" bare, with no number.

  A word that ends its own connection. `:sign-out`, `:close-session` and
  an `:end-sign-in` of the caller's own sign-in end what the connection
  stands on, and the standing can say so before the word's work has
  returned. The system that said the word is owed its result all the same:
  without it, a sign-out that worked reads as a connection that was lost.
  So while the connection's thread does such a word
  (`softland.wire.words/words`, `:can-end-its-connection`, and for
  `:end-sign-in` when it names the caller's own sign-in), an end that the
  standing says waits for the word's result, and when the word itself
  succeeds it ends the connection without waiting for the standing: the
  watches are left, no further word is done, the result is written, and
  then the last word and the close. An end for any other reason, and an end
  during any other word, is not held.

  One word at a time. The words of one connection are done in the order in
  which they arrived, on one thread of the connection's own: two acts that
  a maker sends one after the other reach their depot in that order. A send
  waits for its answer by default, and the next word waits behind it; a
  maker that wants to send on at once names `:wait-ms 0`, or sends a series
  with `:send-all`, and reads answers with `:answer`. A watch does not hold
  the line: its messages are written between the results of words.

  What is bounded. A frame's bytes, by what carries the connection, before
  the frame is in memory. A frame's longest token, before it is read as
  EDN. The words that wait on one connection, at `max-waiting`: a system
  that sends faster than its words are done is closed. The watches of one
  connection, at `softland.runtime.seam/watches-per-connection`. How long
  one write of a frame may take, by what carries the connection: a system
  that does not read is ended, so one that is told its end and does not
  read is ended all the same."
  (:require [missionary.core :as m]
            [softland.runtime.seam :as seam]
            [softland.wire.frame :as frame]
            [softland.wire.words :as words])
  (:import [java.io Writer]
           [java.util.concurrent LinkedBlockingQueue]
           [java.util.concurrent.locks ReentrantLock]))

(def max-waiting
  "How many words can wait on one connection."
  256)

(deftype Connection [the-seam caller send! close! queue state send-lock]
  Object
  (toString [_] "#<connection>"))

(defmethod print-method Connection [^Connection connection ^Writer w]
  (.write w (.toString connection)))

(alter-meta! #'->Connection assoc
             :private true
             :doc "`send!` takes a text and `close!` a status and a reason; both come
  from what carries the connection. `send-lock` is a `ReentrantLock`: it
  serializes outbound frames without pinning virtual-thread carriers on
  JDK 21.")

(declare end!)

(defn- say!
  "One write at a time for a connection: a result and a watch's message
  never mix. A write that throws means that the system went away, and ends
  the connection."
  [^Connection connection thing]
  (let [^ReentrantLock lock (.-send-lock connection)
        failed?
        (do (.lock lock)
            (try
              (when-not (:closed? @(.-state connection))
                (try ((.-send! connection) (frame/write thing))
                     false
                     (catch Throwable _ true)))
              (finally (.unlock lock))))]
    (when failed?
      (end! connection 1006 "send failed"))))

(defn- end!
  "`status` and `reason` are for the carrier. It does its work once."
  [^Connection connection status reason]
  (let [[before _] (swap-vals! (.-state connection) assoc :closed? true :watches {} :standing nil)]
    (when-not (:closed? before)
      (doseq [{:keys [leave]} (vals (:watches before))]
        (try (when leave (leave)) (catch Throwable _ nil)))
      (when-let [leave (:standing before)]
        (try (leave) (catch Throwable _ nil)))
      (let [^LinkedBlockingQueue q (.-queue connection)]
        (.clear q)
        (.offer q ::closed))
      (when-let [^Thread worker (:worker before)]
        (when-not (identical? worker (Thread/currentThread))
          (.interrupt worker)))
      (try ((.-close! connection) status reason) (catch Throwable _ nil))))
  nil)

(defn- say-bye-and-end!
  "Writes `{:bye word}` once at most, and ends the connection."
  [^Connection connection word status reason]
  (let [[before _] (swap-vals! (.-state connection) assoc :bye-sent? true)]
    (when-not (or (:closed? before) (:bye-sent? before))
      (say! connection {:bye word}))
    (end! connection status reason)))

(defn- end-with!
  "Says the last word and ends the connection. While the connection's
  thread does a word that can end its own connection, the end is kept for
  that thread, which says it after the word's result (`word!`); the watches
  are left now, since what they rest on has ended. Of two ends that come
  during one such word, the first is kept."
  [^Connection connection word status reason]
  (let [[before _] (swap-vals! (.-state connection)
                               (fn [s]
                                 (if (and (:own-end? s) (not (:closed? s)) (not (:end-waits s)))
                                   (assoc s :end-waits {:word word :status status :reason reason} :watches {})
                                   s)))]
    (cond
      (or (:closed? before) (not (:own-end? before)))
      (say-bye-and-end! connection word status reason)

      (not (:end-waits before))
      (doseq [{:keys [leave]} (vals (:watches before))]
        (try (when leave (leave)) (catch Throwable _ nil)))))
  nil)

(defn- watch!
  "The watch is under the number of its word. When the flow ends, the
  number is free again."
  [^Connection connection id word]
  (let [state (.-state connection)
        most (seam/watches-per-connection (.-the-seam connection) (.-caller connection))]
    (cond
      (contains? (:watches @state) id)
      (say! connection {:id id :gives (words/could-not :read-the-word {:why :number-in-use :at :id})})

      (<= most (count (:watches @state)))
      (say! connection {:id id :gives (words/could-not :take-more
                                                       {:why :too-many-watches-on-a-connection :most most})})

      :else
      (let [token (Object.)
            done (fn [_]
                   (swap! state (fn [s]
                                  (if (identical? token (get-in s [:watches id :token]))
                                    (update s :watches dissoc id)
                                    s))))
            ;; The flow can end before its cancel is kept, so the place is
            ;; taken first with a unique token and filled after.
            _ (swap! state assoc-in [:watches id] {:token token :leave (fn [] nil)})
            leave ((m/reduce (fn [_ message] (say! connection (assoc message :id id)) nil)
                             nil
                             (seam/watch (.-the-seam connection) (.-caller connection) (:query word)))
                   done done)]
        (swap! state (fn [s]
                       (if (identical? token (get-in s [:watches id :token]))
                         (assoc-in s [:watches id :leave] leave)
                         s)))
        (when (:closed? @state) (leave))))))

(defn- word!
  [^Connection connection text]
  (let [[outcome form] (frame/read-one text)]
    (if (= :no outcome)
      (say! connection (words/could-not :read-the-frame {:why form}))
      (let [id (when (and (map? form) (not (record? form))) (get form :id))]
        (if-not (and (integer? id) (<= 0 id))
          (say! connection (words/could-not :read-the-word {:why :no-number :at :id}))
          (let [{word :ok why :refuse at :at} (words/check (dissoc form :id))
                ;; The line does these two words itself, so it asks the seam
                ;; who may say them, as the seam asks for each word of its own.
                fault (when (contains? #{:watch :leave} (:word word))
                        (seam/word-fault (.-caller connection) (:word word)))]
            (cond
              why
              (say! connection {:id id :gives (words/could-not :read-the-word {:why why :at at})})

              fault
              (say! connection {:id id :gives fault})

              (= :watch (:word word))
              (watch! connection id word)

              (= :leave (:word word))
              (let [{:keys [leave]} (get (:watches @(.-state connection)) (:watch word))]
                (if leave
                  (do (swap! (.-state connection) update :watches dissoc (:watch word))
                      (leave)
                      (say! connection {:id id :gives {:left (:watch word)}}))
                  (say! connection {:id id :gives (words/could-not :find-the-watch {:why :not-known})})))

              :else
              (let [state (.-state connection)
                    caller (.-caller connection)
                    own-end? (and (boolean (get-in words/words [(:word word) :can-end-its-connection]))
                                  (or (not= :end-sign-in (:word word))
                                      (= (:sign-in word) (:sign-in (seam/about caller)))))
                    own-bye (fn [result]
                              (when (and own-end? (not (:could-not result)))
                                {:word (if (= :close-session (:word word))
                                         (words/could-not :find-her-session {:why :closed})
                                         (words/could-not :find-her-sign-in {:why :ended}))
                                 :status 1008
                                 :reason "the sign-in or the session ended"}))
                    outcome (atom nil)]
                (when own-end? (swap! state assoc :own-end? true))
                (try
                  (let [result (try (m/? (seam/call (.-the-seam connection) caller word))
                                    (catch Throwable t
                                      (words/could-not :do-the-word {:threw (.getName (class t))})))]
                    (reset! outcome (own-bye result))
                    (say! connection {:id id :gives result}))
                  (finally
                    (when own-end?
                      (let [[before _] (swap-vals! state dissoc :own-end? :end-waits)]
                        (when-let [{:keys [word status reason]} (or (:end-waits before) @outcome)]
                          (say-bye-and-end! connection word status reason))))))))))))))

(defn open
  "`:send!` takes a text and writes it as one frame; `:close!` takes a
  status and a reason. The caller can be the seam's `visitor`."
  [the-seam caller {:keys [send! close!]}]
  (let [connection (->Connection the-seam caller send! close!
                                 (LinkedBlockingQueue. (int max-waiting))
                                 (atom {:closed? false :watches {} :standing nil})
                                 (ReentrantLock.))]
    (say! connection {:hello (seam/about caller)})
    (let [worker (.start (Thread/ofVirtual)
                         (fn []
                           (try
                             (loop []
                               (let [text (.take ^LinkedBlockingQueue (.-queue connection))]
                                 (when-not (or (= ::closed text) (:closed? @(.-state connection)))
                                   (try (word! connection text) (catch Throwable _ nil))
                                   (recur))))
                             (catch InterruptedException _ nil))))]
      (swap! (.-state connection) assoc :worker worker)
      (when (:closed? @(.-state connection)) (.interrupt worker)))
    (let [end-unwatched! (fn [reason word]
                           (when-not (:closed? @(.-state connection))
                             (end-with! connection word 1011 reason)))
          leave ((m/reduce (fn [_ word]
                             (end-with! connection word 1008 "the sign-in or the session ended")
                             nil)
                           nil
                           (seam/standing the-seam caller))
                 (fn [_]
                   (end-unwatched! "standing ended"
                                   (words/could-not :reach-auth {:why :standing-ended})))
                 (fn [err]
                   (end-unwatched! "standing failed"
                                   (words/could-not :reach-auth {:why :standing-failed
                                                                 :threw (.getName (class err))}))))]
      (swap! (.-state connection) assoc :standing leave)
      (when (:closed? @(.-state connection)) (leave)))
    connection))

(defn text!
  "Returns at once: the thread of what carries the connection does none of
  the word's work. A connection on which `max-waiting` words wait already
  is ended."
  [^Connection connection text]
  (when-not (.offer ^LinkedBlockingQueue (.-queue connection) text)
    (say-bye-and-end! connection
                      (words/could-not :take-more {:why :too-many-waiting :most max-waiting})
                      1008 "too many words wait"))
  nil)

(defn closed!
  "For the carrier, when it says that the connection is gone."
  [connection]
  (end! connection 1000 "closed"))

(defn open?
  [^Connection connection]
  (not (:closed? @(.-state connection))))
