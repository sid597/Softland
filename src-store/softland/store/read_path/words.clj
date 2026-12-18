(ns softland.store.read-path.words
  "Everything that the read path says to a caller in place of an answer,
  declared as data. Pure code.

  A word says what the read path could not do. It is no judgment of a fact
  and no answer: a read that failed has never said \"no fact\". No answer
  holds `:could-not`, and a word is kept in no record.")

(def words
  "Each word reads after \"the read path could not\". `:keep-the-read-live`
  is given to an asker's function, under `:ended`, and by no call."
  {:find-the-module
   {:from #{:open}
    :says "the cluster gave no table or query of the module under that name; no read path is opened"}

   :read-the-query
   {:from #{:read-once :read-live}
    :says "the thing is no query of the form; no call was made to Rama"}

   :reach-the-store
   {:from #{:read-once :read-live}
    :says "a call of Rama's client threw, or the lane's task threw on the question; a read that failed has not said that there is no fact"}

   :get-an-answer-within-its-wait
   {:from #{:read-once :read-live}
    :says "the read path's wait, one bound for the whole call, passed before Rama gave every answer"}

   :read-inside-an-askers-function
   {:from #{:read-once :read-live}
    :says "the call was made on a thread on which the read path is calling an asker's function; no call was made to Rama"}

   :serve-a-read-that-large
   {:from #{:read-live}
    :says "a layer that the asker may see holds more rows, or more text, than one live read begins with; a read asked once gives them by pages"}

   :keep-more-reads-live
   {:from #{:read-live}
    :says "the read path already holds as many pushes on one table as it may; a read asked once opens none and is not held to that number"}

   :keep-that-query-live
   {:from #{:read-live}
    :says "only facts as they are now are kept live: not a layer at a past point, and nothing that one lane alone answers"}

   :keep-the-read-live
   {:from #{:the-askers-function}
    :says "the live read ended; the function is not called again, and the caller asks again"}

   :too-many-permissions
   {:from #{:read-once :read-live}
    :says "the asker, or everyone, holds more permissions on one part than one read looks at, and none of those looked at lets her see; the read does not say that she may not"}})

(def carried
  "What a word can carry. It carries no row, no value and no place of a lane."
  {:module    "the name of the module that the read path was to be opened on"
   :why       "the word with which the check turned a query away, one of `softland.store.read-path.query/reasons`"
   :at        "the part of the query where the check stopped"
   :threw     "the name of the class of what was thrown"
   :said      "the message of what was thrown"
   :waited-ms "how long the call waited, in milliseconds"
   :most      "the greatest number that the read path holds to"
   :lane      "the lane of the layer that the word is of"
   :part      "its part"
   :because   "why a live read ended, one of `because`"})

(def because
  "Why a live read ends. A caller gets one under `:because`, in the word
  `:keep-the-read-live`. Each ends it: a read that cannot be told of an end of
  her right does not stay open."
  {:the-store-ended-a-push "Rama ended a push that the read holds"
   :it-grew-too-large      "a layer of the read came to hold more than one live read may"
   :a-check-failed         "a question of her rights, or a push, that the open read came to need was not answered: it threw, or its wait passed"
   :no-room-for-a-push     "the open read came to need a push where the read path already holds as many as it may"
   :too-many-permissions   "the word `:too-many-permissions` came to hold of a layer of the read"
   :its-function-threw     "the asker's function threw while it was given a change"})

(def left-out-words
  "Why a layer of a read gave nothing. An answer holds one under `:why`."
  {:not-shown                "she may not see the part, or there is none: the two are one word, so that she learns nothing of it"
   :beneath-one-not-shown    "the read stopped at a layer above, at the one that is `:not-shown`"})

(defn word
  "Nil for a word that `words` does not hold, so that no word is made that is
  not declared; and only what is declared is carried."
  [the-word carries]
  (when (contains? words the-word)
    (assoc (select-keys (or carries {}) (keys carried)) :could-not the-word)))
