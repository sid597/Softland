(ns softland.runtime.make-lane-proof
  "The proof of the word `:make-lane`: who may say it, how often, what one
  UUID makes, and what the agent that said it and its person then hold in
  the lane. One command, from the repository root:

    clojure -M:runtime -m softland.runtime.make-lane-proof

  On Rama's in-process cluster, with one copy of the runtime at the seam's
  default numbers. Her programs are agents that her yes made; one of them
  makes an agent of its own, which signs in with its own credential. What
  only she may say, she says at her browser.

  State. A cluster that is thrown away at the end."
  (:require [softland.command.client :as client]
            [softland.runtime.attacks.harness :as h]
            [softland.runtime.drive :as drive]
            [softland.runtime.permissions :as perm]
            [softland.runtime.seam :as seam]
            [softland.store.door.declaration :as declaration]
            [softland.store.gate.first-act :as first-act]
            [softland.wire.credential :as credential]
            [softland.wire.proof :refer [check finish]])
  (:import [java.util UUID]))

(defn- program
  "A program that she signs in at her yes, as a new agent of hers. Gives
  {:line :hello} of a connection that it opened."
  [url cookie asks]
  (let [signed (drive/program url asks (fn [code] (drive/yes url cookie code {})))]
    (h/line url (:credential signed) nil)))

(defn- held-by
  "What one party holds in a lane, read on a line as that party."
  [opened party lane]
  (h/say opened {:word :read :query {:asks [:held party] :asker party :lanes [lane]}}))

(defn- by-an-agent-that-an-agent-made
  [{:keys [url cookie her]}]
  (let [maker (program url cookie "a program that makes an agent")
        secret (credential/make-secret)
        made (h/say maker {:word :make-agent :uuid (UUID/randomUUID) :label "an agent's agent"
                           :hash (credential/hash-of secret)})
        beneath (h/line url (credential/text (:root made) (:sign-in made) secret) nil)
        said (h/say beneath {:word :make-lane :uuid (UUID/randomUUID)})
        listed (:actors (h/say her {:word :under}))
        made-by (some (fn [actor] (when (= (:made made) (:actor actor)) (:made-by actor))) listed)]
    (check ":make-lane by an agent that an agent made is refused."
           (and (uuid? (:made made))
                (= (perm/agent (:made made)) (:who (:hello beneath)))
                (= (:who (:hello maker)) (perm/agent made-by))
                (= {:could-not :make-a-lane :why :made-by-an-agent} said))
           {:made made :made-by made-by :said said})
    (h/close-line! beneath)
    (h/close-line! maker)))

(defn- by-herself
  [{:keys [her]}]
  (let [said (h/say her {:word :make-lane :uuid (UUID/randomUUID)})]
    (check "Said by the person herself, at her browser, `:make-lane` is refused `:not-an-agent`: the word is a program's, said for her."
           (= {:could-not :make-a-lane :why :not-an-agent} said)
           said)))

(defn- the-eleventh-in-a-minute
  [{:keys [url cookie]}]
  (let [most (long (:max-lanes-made-per-sign-in seam/default-numbers))
        window (long (:lane-window-ms seam/default-numbers))
        busy (program url cookie "a program that makes many lanes")
        began (System/currentTimeMillis)
        made (vec (repeatedly most (fn [] (h/say busy {:word :make-lane :uuid (UUID/randomUUID)}))))
        eleventh (h/say busy {:word :make-lane :uuid (UUID/randomUUID)})
        took (- (System/currentTimeMillis) began)]
    (check "The eleventh in a minute is :take-more."
           (and (= [10 60000] [most window])
                (< took window)
                (every? (fn [got] (uuid? (:made got))) made)
                (= most (count (set (map :made made))))
                (= {:could-not :take-more :why :lanes-paced :most most} eleventh))
           {:made made :eleventh eleventh :took took})
    (h/close-line! busy)))

(defn- one-uuid-one-lane
  [{:keys [url cookie her]}]
  (let [agent (program url cookie "a program that makes a lane twice")
        {:keys [who own-lane]} (:hello agent)
        her-who (:who (:hello her))
        uuid (UUID/randomUUID)
        word {:word :make-lane :uuid uuid :builds-on [own-lane] :marked-keys #{:tag}}
        first-time (h/say agent word)
        second-time (h/say agent word)
        lane (:made first-time)
        lend (:permission first-time)
        decisions (h/say her {:word :read :query {:asks [:acts 0 10] :asker her-who :lanes [lane]}})
        setting (fn [k] (:value (:place (h/say her {:word :read :query {:asks [:place lane k] :asker her-who :lanes [lane]
                                                                          :stores-own-facts true}}))))
        settings [(setting :softland.store/builds-on) (setting :softland.store/marked-keys)]]
    (check "Said twice under one :uuid it makes one lane."
           (and (uuid? lane) (not= uuid lane) (uuid? lend) (not= lane lend)
                (= first-time second-time)
                (= 1 (count (:acts decisions)))
                (= first-act/system (:who (:thing (first (:acts decisions)))))
                (= lane (first (:act-id (first (:acts decisions))))))
           {:first first-time :second second-time :decisions decisions})
    (check "The one act that makes the lane is the system's, and holds the settings that the word named: the lane builds on the agent's own lane and marks `:tag`."
           (= [[own-lane] #{:tag}] settings)
           settings)
    (let [wrote (h/say agent {:word :send
                              :act {:version 1 :who who :lane lane :permission lend
                                    :facts [{:e :lamp-1 :k :tag :v :amber}]}
                              :act-id (UUID/randomUUID)})
          written (:place (h/say her {:word :read :query {:asks [:place :lamp-1 :tag] :asker her-who :lanes [lane]
                                                          :with #{:writer :permission}}}))
          agent-holds (held-by agent who lane)
          she-holds (held-by her her-who lane)
          first-id (first-act/first-permission-id lane)]
      (check "The agent that made the lane writes in it under the permission that the word gave it, which it holds there, to see and to write; and its person holds the lane's owner permission there, the lane's first."
             (and (= :accepted (get-in wrote [:answer :answer]))
                  (= [:amber who lend] ((juxt :value :writer :permission) written))
                  (= [[lend {:see true :write :all}]] (mapv (juxt :permission :allows) (:held agent-holds)))
                  (= [[first-id declaration/owner-allows]] (mapv (juxt :permission :allows) (:held she-holds))))
             {:wrote wrote :written written :agent-holds agent-holds :she-holds she-holds}))
    (h/close-line! agent)))

(defn -main
  "Runs the proof, prints the counts, and ends the process with a status."
  [& _]
  (h/with-cluster
    (fn [{:keys [cluster stand-in]}]
      (let [copy (h/start-copy! {:cluster cluster :stand-in stand-in})
            url (:url copy)]
        (try
          (h/setup-first-person! copy)
          (let [cookie (:cookie (drive/sign-in url (assoc h/first-person :call-her "Sid")))
                her (drive/browser-line url cookie)
                with {:url url :cookie cookie :her her}]
            (by-an-agent-that-an-agent-made with)
            (the-eleventh-in-a-minute with)
            (one-uuid-one-lane with)
            (by-herself with)
            (client/close! (:line her)))
          (check "The proof ran to its end without a throw." true)
          (catch Throwable t
            (check "The proof ran to its end without a throw." false (str t))
            (.printStackTrace t))
          (finally
            (h/stop-copy! copy))))))
  (finish))
