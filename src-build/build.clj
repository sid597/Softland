(ns build
  (:require [build.slug-font :as slug-font]
            [clojure.edn :as edn]
            [clojure.java.io :as io]
            [clojure.tools.build.api :as b]
            [clojure.tools.logging :as log])
  (:import [java.io BufferedInputStream BufferedOutputStream DataInputStream DataOutputStream]
           [java.util.zip ZipFile]))

(def build-version
  (b/git-process {:git-args "describe --tags --long --always --dirty"}))

(def class-dir "target/classes")

(defn uberjar
  [{:keys [::jar-name] :as args}]
  (log/info `uberjar (pr-str args))
  (b/delete {:path "target"})
  (b/copy-dir {:target-dir class-dir :src-dirs ["src" "src-prod" "resources"]})
  (let [jar-name (or (some-> jar-name str)
                     (format "target/softland-%s.jar" build-version))
        aliases [:prod]]
    (log/info `uberjar "included aliases:" aliases)
    (b/uber {:class-dir class-dir
             :uber-file jar-name
             :basis (b/create-basis {:project "deps.edn" :aliases aliases})})
    (log/info jar-name)))

(defn module-jar
  "Slim source jar for Rama deployment; excludes the cluster-provided Rama
   implementation and the server environment namespace."
  [_argmap]
  (b/delete {:path "target/land-modules"})
  (b/delete {:path "target/land-modules.jar"})
  (b/copy-dir {:target-dir "target/land-modules/classes" :src-dirs ["src"]
               :ignores [#"env\.clj"]})
  (let [deps (-> (slurp "deps.edn")
                 edn/read-string
                 (update :deps dissoc 'com.rpl/rama)
                 (update-in [:deps 'com.rpl/rama-helpers]
                            assoc :exclusions ['com.rpl/rama]))]
    (b/uber {:class-dir "target/land-modules/classes"
             :uber-file "target/land-modules.jar"
             :basis (b/create-basis {:project deps})})
    (log/info "module jar: target/land-modules.jar")))

(def ^:private log4j2-plugins-path
  "META-INF/org/apache/logging/log4j/core/config/plugins/Log4j2Plugins.dat")

(defn- merge-log4j2-plugins!
  "Merges every `Log4j2Plugins.dat` across the basis jars into `class-dir` so
  both Log4j2's built-in plugins and Rama's custom plugins survive uberjarring."
  [basis class-dir]
  (let [merged (atom {})]
    (doseq [cp-entry (:classpath-roots basis)
            :let [f (io/file cp-entry)]
            :when (and (.isFile f) (.endsWith (.getName f) ".jar"))]
      (with-open [zf (ZipFile. f)]
        (when-let [entry (.getEntry zf log4j2-plugins-path)]
          (with-open [dis (DataInputStream. (BufferedInputStream. (.getInputStream zf entry)))]
            (dotimes [_ (.readInt dis)]
              (let [cat (.readUTF dis)
                    n (.readInt dis)]
                (dotimes [_ n]
                  (let [k (.readUTF dis)
                        cls (.readUTF dis)
                        nm (.readUTF dis)
                        printable (.readBoolean dis)
                        defer (.readBoolean dis)]
                    (swap! merged assoc-in [cat k]
                           {:key k :class cls :name nm :printable printable :defer defer})))))))))
    (when (seq @merged)
      (let [out-file (io/file class-dir log4j2-plugins-path)]
        (.mkdirs (.getParentFile out-file))
        (with-open [dos (DataOutputStream. (BufferedOutputStream. (io/output-stream out-file)))]
          (.writeInt dos (count @merged))
          (doseq [[cat entries] (sort-by key @merged)]
            (.writeUTF dos cat)
            (.writeInt dos (count entries))
            (doseq [[_ {:keys [key class name printable defer]}] (sort-by key entries)]
              (.writeUTF dos key)
              (.writeUTF dos class)
              (.writeUTF dos name)
              (.writeBoolean dos (boolean printable))
              (.writeBoolean dos (boolean defer)))))))))

(defn softland-modules-jar
  "The jar that Rama deploys: the source of the store (`src-store`), Auth
  (`src-auth`), and the compiled SoftlandRocksDBOptionsBuilder, with no
  library bundled, since the cluster's unpacked release supplies Clojure,
  Rama, RocksDB and Nippy."
  [_argmap]
  (let [dir "target/softland-modules/classes"
        jar-file "target/softland-modules.jar"
        basis (b/create-basis {:project "deps.edn" :aliases [:store-module]})]
    (b/delete {:path "target/softland-modules"})
    (b/delete {:path jar-file})
    (b/javac {:src-dirs ["ops/rocksdb"]
              :class-dir dir
              :basis basis
              :javac-opts ["--release" "21" "-proc:none"]})
    (b/copy-dir {:target-dir dir
                 :src-dirs ["src-store" "src-auth"]
                 :include "**.clj"
                 :ignores [#"env\.clj"]})
    (b/jar {:class-dir dir
            :jar-file jar-file})
    (log/info "module jar:" jar-file)))

(defn runtime-jar
  "Self-contained uberjar for a bare server with no `.m2` and no `clojure` CLI:
  runs `setup`, `serve` (`softland.runtime.main`), and the Clojure CLI
  (`softland.command.main`). Bundles the exact `:runtime` dependency graph
  (excluding test trees and any `env.clj`) so Jetty 11 supersedes Rama's
  transitive Jetty 9.4 cleanly with no classpath collision against
  `<root>/release/lib/*`."
  [_argmap]
  (let [dir "target/softland-runtime/classes"
        jar-file "target/softland-runtime.jar"
        src-dirs ["src-store" "src-auth" "src-wire" "src-runtime" "src-command"]
        deps-edn (-> (slurp "deps.edn") edn/read-string)
        rt-deps (get-in deps-edn [:aliases :runtime :replace-deps])
        basis (b/create-basis {:project {:paths []
                                         :mvn/repos (:mvn/repos deps-edn)
                                         :deps rt-deps}})]
    (b/delete {:path "target/softland-runtime"})
    (b/delete {:path jar-file})
    (b/copy-dir {:target-dir dir
                 :src-dirs src-dirs
                 :include "**.clj"
                 :ignores [#"env\.clj"]})
    (merge-log4j2-plugins! basis dir)
    (b/uber {:class-dir dir
             :uber-file jar-file
             :basis basis
             :conflict-handlers {log4j2-plugins-path :ignore}
             :exclude [#"(?i)^META-INF/[^/]+\.(SF|DSA|RSA)$"
                       #"(?i)^META-INF/LICENSE.*$"
                       #"(?i)^META-INF/NOTICE.*$"
                       #"^module-info\.class$"]})
    (log/info "runtime jar:" jar-file)))

(defn build-slug-font
  "Generate Slug assets for the default DejaVu Sans Mono font bundle."
  [_argmap]
  (let [result (slug-font/write-font-assets! (slug-font/default-config))]
    (log/info "Slug font assets generated:" (pr-str result))
    result))

;; clj -X:build:prod uberjar :build/jar-name "app.jar"
;; java -cp app.jar clojure.main -m prod
