(ns softland.store.second-run
  "The Rama module `SecondRun`: the two gates once more over the depots of a
  `Store` that runs, with tables of their own (law 4; `src-store/MODEL.md`,
  \"Starting a second run\"). It requires Rama. Launch it with the store's
  number of tasks. It writes nothing into the store, and while it runs Rama
  refuses to destroy `Store`."
  (:require [com.rpl.rama :refer :all]
            [softland.store.module :as module]))

(defmodule SecondRun [setup topologies]
  (mirror-depot setup *streaming-depot (get-module-name module/Store) "*streaming-depot")
  (mirror-depot setup *microbatch-depot (get-module-name module/Store) "*microbatch-depot")
  (module/add-gates-and-reads setup topologies))
