(ns waist-probe.w27-proxy-probe
  "Public entry namespace for W2.7 subindexed Rama `foreign-proxy` + `rev-seq` push-gate
  verification (`$rama-pitfalls` #8, #9, #15 namespace step-zero & proxy seam)."
  (:require [waist-probe.w27-proxy-gate :as gate]))

(def diff-bucket-items gate/diff-bucket-items)
(def open-bucket-subscription! gate/open-bucket-subscription!)
