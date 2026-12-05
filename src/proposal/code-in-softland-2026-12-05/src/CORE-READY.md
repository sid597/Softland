# The core is ready (builder 1, 5 December 2026, 19:44 UTC)

Run for the scope "kept" under cut B, arm K, at `26937a0e`, on port 8500: 135
files offered, 112 acts sent, 112 accepted, 28,239 facts; `project!` made 135
files from 16 range reads; `compare` found 135 of 135 the same as git's ids.
(`runs/pass-b/kept-cut-b.edn`.) Then the calls below were run once more on two
files, through two lanes, with a change, a replace and a retract
(`/tmp/claude-0/s/224808294213/scratchpad/b1/probe/p2.clj`).

Everything is in `x1.core` (`src/x1/core.clj`); it requires `x1.line`,
`x1.cut`, `x1.git`. Load it on the classpath of `bin/x1`. Every call is
synchronous and gives data; a refusal comes back in the answer, never as a
throw. A throw means the line itself failed (could not connect, a lane was
not made, a lend not taken, a `:send-all` that stopped).

```clojure
(require '[x1.core :as core] '[x1.cut :as cut] '[x1.git :as git])

;; 1. the line as the agent, and a run of its own. `:home` holds the
;;    credential (x1-credential.edn) after the first sign-in: use your own
;;    folder. Signs the first person in through the stand-in, asks as an
;;    agent and says her yes, all from Clojure (softland.runtime.drive).
(def ctx (core/open! {:url "http://localhost:8600" :home "/your/scratch/home"}))
;; ctx = {:line {...agent connection, :hello} :run {:conn :who :run.<id> :session}}

;;    a lane, what it builds on and the keys that it marks, lent to the run
(def base (core/lane! ctx {:marked-keys (cut/marks :b)}))
(def work (core/lane! ctx {:builds-on [(:lane base)] :marked-keys (cut/marks :b)}))
;; => {:lane #uuid ... :permission #uuid (the run's) :made {...} :opts {...}}
;; (cut/marks :b) = [:file/path :part/of :part/name]

;; 2. a scope at a commit into a lane, under cut B (arm K ids)
(def imp (core/import! ctx {:scope :kept :cut :b}))            ; makes its own lane
(def imp (core/import! ctx {:scope :kept :cut :b :lane base})) ; or into one you made
;; :scope is :all :text :kept :kept-source or a vector of paths; :commit
;; defaults to the subject; :arm :k or :n.
;; => {:lane :files [{:file {:path :blob :bytes :text} :parts [...] :cut-info}]
;;     :ids [{:file uuid :parts [uuid ...]}] (same order as :files)
;;     :path-of {file-uuid path} :logs [...] :checked-not-sent [...] :ms {...}}

;; 3. facts as the run into a lane, as acts. Pack groups of facts into
;;    acts within the limits (256 facts, a value over 64 KiB alone):
(def acts (core/pack [[{:e part-id :k :part/text :v "(def x 1)\n"}]]))
(core/send! ctx work acts)
;; => [{:lane :act-id :facts n :bytes n :sha256 "..." 
;;      :answer {:act-id [lane uuid] :digest :ack :gate-ran
;;               :answer {:answer :accepted|:refused :reason kw :stamp n :time n}}}]
;;    with :replaces, naming a fact of the SAME lane (read it first):
(let [f (get-in (core/read-place ctx [(:lane work)] part-id :part/text) [:place :fact])]
  (core/send! ctx work [[{:e part-id :k :part/text :v "(def x 2)\n" :replaces f}]]))
;;    a retract: a fact with no :v
(core/send! ctx work [[{:e part-id :k :part/text}]])
;;    A fact of a lane below (base) cannot be replaced from work: it is covered.

;; 4. reads, through a list of lanes, nearest first
(core/read-entity ctx [(:lane work) (:lane base)] part-id)   ; => {:places {[e k] place}}
(core/read-place  ctx [(:lane work) (:lane base)] part-id :part/text) ; => {:place place}
(core/read-points-at ctx [(:lane work) (:lane base)] :file/path "deps.edn") ; marked keys only
(core/read-lanes  ctx [(:lane work) (:lane base)])  ; => {:places [[[e k] place] ...] :reads n :words [...]}
(core/entities (:places (core/read-lanes ctx [...]))) ; => {e {k value}}, retracts left out
(core/read-acts ctx (:lane work) 0)                   ; a lane's acts whole, by pages
;; a place: {:holds :value :value v :lane l :fact [[lane uuid] i] :stamp n}
;;       or {:holds :nothing-here ...} for a retract that is nearest

;; 5. a tree out of the store through a list of lanes, from reads alone
(core/project! ctx [(:lane work) (:lane base)] "/your/scratch/tree")
;; => {:made [paths] :not-made [{:path :why}] :reads :places :ms {:read :write}}

;; 6. a folder against git's tree at a commit
(core/compare! "/your/scratch/tree" git/subject :kept)   ; or :text, or [paths]
;; => {:same [paths] :differ [paths] :missing [paths] :extra [paths]}
```

Notes that bite:

- The wire refuses a frame whose longest token (a run with no whitespace or
  delimiter, even inside a string) is over 65,536 characters:
  `{:could-not :read-the-frame :why :a-token-too-long}`, and nothing is sent
  (`softland.wire.frame/max-token-chars`). `send!` throws on that.
- `read-lanes` reads by ranges over the UUID text, 16 ranges, cut again when
  the read path calls one too large (20,000 places). Entities must be UUIDs.
- Ten lanes per sign-in in sixty seconds: `lane!` throws the runtime's word
  past that; wait and call again.
- Arm K ids depend on the scope: the same file in two scopes gets two ids.
  Use `(:ids imp)` from the import, never recompute them.

## Added at 19:45 UTC: a second run, one part, a new part, one file

Run on port 8500 (scratch `b1/probe/p3.clj`): a second run lent in `work` and
the base, two replaces of one part's text (accepted, stamps 3 and 4), a new
part after the last (accepted), and the file brought out through
`[work base]` with the change and the new part in it.

```clojure
(def lanes [(:lane work) (:lane base)])

;; a second run of the same agent, and a lend to it. A run must be lent
;; EVERY lane of a read's list: a lane it was not lent is left out of the
;; read (`:left-out`), and a file of the base is then not found.
(def ctx2  (core/another-run! ctx "second"))
(def work2 (core/lend! ctx2 work))   ; the lane map with ctx2's permission
(core/lend! ctx2 base)               ; so that ctx2 can read the base

;; one file, its parts in order, from reads alone
(def fid (core/file-id ctx2 lanes "src-store/softland/store/gate/stamp.clj")) ; :points-at :file/path
(def ps  (core/file-parts ctx2 lanes fid)) ; [{:id :order :kind :name :text :places}]

;; one part's text, with :replaces when work already holds a fact there
;; (the first write in work covers the base's fact; the next replaces work's)
(core/send! ctx2 work2 [(core/replace-text-facts ctx2 work2 (:id (nth ps 2)) "(def a 2)\n")])

;; a new part after the last part of the file (order = last + 1024)
(let [[pid facts] (core/new-part-facts ctx2 lanes fid {:kind :defn :name "added" :text "\n(defn added [] 1)\n"})]
  (core/send! ctx2 work2 [facts]))

;; one file out through the list of lanes, into dir/<path>
(core/project-file! ctx2 lanes "src-store/softland/store/gate/stamp.clj" "/your/scratch/tree")
;; => {:path :file :parts 5 :written? true}
```

`replace-text-facts` reads, then you send: two writers who both read the
same fact and both send a replace: the second is refused (the fact is no
longer current). It does not retry.

## Added at 20:35 UTC

- `(core/adopt-lane! ctx lane-uuid)`: a lane made earlier by this agent (in
  an earlier JVM), lent to the run of `ctx`; reads the agent's permission
  there with `:held` on that lane. Write every lane's id down when you make
  it: no read lists the lanes that a party holds.
- `core/read-acts` now reads 100 acts a page: a page of 1,000 was refused
  for one lane with `{:could-not :reach-the-store :threw CallbackException}`.
