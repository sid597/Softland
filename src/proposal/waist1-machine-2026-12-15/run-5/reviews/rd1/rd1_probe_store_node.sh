#!/usr/bin/env bash
# RD1 adversarial probe of bin/store-node (commit 3c5710ca on path2/deploy).
# Runs with stubbed rama CLI and temporary loopback listeners only; starts no Rama cluster.
set -uo pipefail

STORE_NODE="${1:-bin/store-node}"
WORK="$(mktemp -d)"
PIDS=()
cleanup() {
  for p in "${PIDS[@]:-}"; do kill "$p" 2>/dev/null || true; done
  rm -rf "$WORK"
}
trap cleanup EXIT

make_dummy_zip() {
  local zip="$1"
  python3 - "$zip" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w") as z:
    z.writestr("rama", "#!/usr/bin/env bash\necho \"STUB_RAMA:$*\" >&2\nexit 0\n")
PY
}

DUMMY_ZIP="$WORK/rama-1.6.0.zip"
make_dummy_zip "$DUMMY_ZIP"
touch "$WORK/dummy.jar"

echo "=== PROBE 1: Cross-cluster loopback reach (up/launch/update/destroy hit foreign cluster on localhost:2000/1973) ==="
python3 - <<'PY' &
import socket, time
s1 = socket.socket(); s1.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s1.bind(("127.0.0.1", 2000)); s1.listen(5)
s2 = socket.socket(); s2.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1); s2.bind(("127.0.0.1", 1973)); s2.listen(5)
time.sleep(15)
PY
PIDS+=($!)
sleep 0.5

ROOT1="$WORK/node-other"
"$STORE_NODE" "$ROOT1" install "$DUMMY_ZIP"
cat > "$ROOT1/release/rama" <<'EOF'
#!/usr/bin/env bash
echo "RAMA_CALLED_FROM_$(pwd): $*" >> "$RAMA_CALL_LOG"
case "$1" in
  conductorReady) echo "true" ;;
  numSupervisors) echo "1" ;;
  conductor|supervisor) sleep 5 ;;
  destroy) cat >/dev/null; echo "DESTROYED_ON_LOCALHOST_1973: $2" ;;
esac
exit 0
EOF
chmod +x "$ROOT1/release/rama"
export RAMA_CALL_LOG="$WORK/probe1.log"

# Run 'up' while foreign listeners hold ports 2000 and 1973.
# Notice: ZK command fails immediately (no real jar), yet port_open 2000 & 1973 return 0 against the foreign cluster!
if "$STORE_NODE" "$ROOT1" up; then
  echo "RESULT_1A: 'store-node up' SUCCEEDED (exit 0) despite foreign cluster holding localhost:2000 & 1973 and ZK/conductor not belonging to $ROOT1"
else
  echo "RESULT_1A: 'store-node up' failed (exit $?)"
fi
echo "Stub rama calls during 'up':"
cat "$RAMA_CALL_LOG"

# Now run 'destroy' on a freshly installed root whose own conductor NEVER ran:
ROOT1B="$WORK/node-never-up"
"$STORE_NODE" "$ROOT1B" install "$DUMMY_ZIP" >/dev/null
cp "$ROOT1/release/rama" "$ROOT1B/release/rama"
chmod +x "$ROOT1B/release/rama"
RAMA_CALL_LOG="$WORK/probe1b.log" "$STORE_NODE" "$ROOT1B" destroy softland.store.module/Store
echo "RESULT_1B: 'destroy' exit=$? (no conductor of $ROOT1B ever ran, yet it invoked rama destroy against localhost:1973):"
cat "$WORK/probe1b.log"

# Clean up probe 1 background processes
for p in "${PIDS[@]}"; do kill "$p" 2>/dev/null || true; done
PIDS=()
pkill -f "$ROOT1/release" 2>/dev/null || true

echo ""
echo "=== PROBE 2: deploy() false-success (exit 0) when pre-update readTargetId probe returns empty ==="
ROOT2="$WORK/node-false-ok"
"$STORE_NODE" "$ROOT2" install "$DUMMY_ZIP" >/dev/null
cat > "$WORK/good.yaml" <<'EOF'
worker.child.opts: "-Xmx2048m"
worker.max.direct.memory.size: "1536m"
EOF
cat > "$ROOT2/release/rama" <<EOF
#!/usr/bin/env bash
COUNT_FILE="$WORK/ms_count"
case "\$1" in
  moduleStatus)
    n=\$(cat "\$COUNT_FILE" 2>/dev/null || echo 0)
    n=\$((n + 1)); echo "\$n" > "\$COUNT_FILE"
    if [[ \$n -eq 1 ]]; then
      # Transient failure on 'before' check: returns empty, status_field swallows error!
      exit 1
    fi
    # Update hasn't switched yet (or failed before switching): still OLD instance!
    echo '{"moduleState":"RUNNING","readTargetId":"old-instance-aaa"}'
    ;;
  deploy)
    echo "deploy submitted"
    ;;
esac
EOF
chmod +x "$ROOT2/release/rama"
if "$STORE_NODE" "$ROOT2" update "$WORK/dummy.jar" softland.store.module/Store "$WORK/good.yaml"; then
  echo "RESULT_2: 'update' EXITED 0 (false success!) reporting old-instance-aaa without waiting for update"
else
  echo "RESULT_2: 'update' failed (exit $?)"
fi

echo ""
echo "=== PROBE 3: need_memory guard bypasses ==="
ROOT3="$WORK/node-mem"
"$STORE_NODE" "$ROOT3" install "$DUMMY_ZIP" >/dev/null
cat > "$ROOT3/release/rama" <<'EOF'
#!/usr/bin/env bash
[[ "$1" == "deploy" ]] && { echo "DEPLOY_REACHED"; exit 99; }
exit 0
EOF
chmod +x "$ROOT3/release/rama"

for case_name in empty_val low_500m comment_null regex_dot; do
  case "$case_name" in
    empty_val)    printf 'worker.max.direct.memory.size: ""\n' > "$WORK/$case_name.yaml" ;;
    low_500m)     printf 'worker.max.direct.memory.size: "500m"\n' > "$WORK/$case_name.yaml" ;;
    comment_null) printf 'worker.max.direct.memory.size: # unset\n' > "$WORK/$case_name.yaml" ;;
    regex_dot)    printf 'workerXmaxXdirectXmemoryXsize: "1536m"\n' > "$WORK/$case_name.yaml" ;;
  esac
  out=$("$STORE_NODE" "$ROOT3" launch "$WORK/dummy.jar" softland.store.module/Store "$WORK/$case_name.yaml" 32 2 1 2>&1)
  if grep -q "DEPLOY_REACHED" <<< "$out"; then
    echo "RESULT_3 [$case_name]: BYPASSED need_memory -> reached rama deploy!"
  else
    echo "RESULT_3 [$case_name]: blocked ($out)"
  fi
done

echo ""
echo "=== PROBE 4: stop() misses CLUSTER-SHUTDOWN-COMPLETE across log rotation ==="
ROOT4="$WORK/node-logrot"
"$STORE_NODE" "$ROOT4" install "$DUMMY_ZIP" >/dev/null
# Write 50 lines into conductor.log
for i in $(seq 1 50); do echo "old log line $i" >> "$ROOT4/release/logs/conductor.log"; done
# Spawn a dummy process whose cmdline matches pids daemon.conductor
python3 -c "import time; time.sleep(10)" "-Drama.home=$ROOT4/release" "daemon.conductor" &
FAKE_COND=$!
PIDS+=($FAKE_COND)
cat > "$ROOT4/release/rama" <<EOF
#!/usr/bin/env bash
if [[ "\$1" == "shutdownCluster" ]]; then
  # Simulate log4j2 rolling conductor.log and writing CLUSTER-SHUTDOWN-COMPLETE on line 1 of new file
  mv "$ROOT4/release/logs/conductor.log" "$ROOT4/release/logs/conductor.log.1"
  echo "12-17 10:00:00 INFO CLUSTER-SHUTDOWN-COMPLETE" > "$ROOT4/release/logs/conductor.log"
fi
EOF
chmod +x "$ROOT4/release/rama"
if STORE_NODE_STOP_WAIT_SECS=3 "$STORE_NODE" "$ROOT4" stop 2>&1; then
  echo "RESULT_4: stop succeeded"
else
  echo "RESULT_4: stop FAILED (exit $?) despite CLUSTER-SHUTDOWN-COMPLETE in rotated conductor.log!"
fi
kill "$FAKE_COND" 2>/dev/null || true

echo ""
echo "=== PROBE 4B: stop() refuses to clean up orphaned worker/ZK if conductor already exited ==="
python3 -c "import time; time.sleep(10)" "-Drama.home=$ROOT4/release" "daemon.worker" &
FAKE_W4B=$!
PIDS+=($FAKE_W4B)
out_4b=$("$STORE_NODE" "$ROOT4" stop 2>&1 || true)
if kill -0 "$FAKE_W4B" 2>/dev/null; then
  echo "RESULT_4B: stop refused ('$out_4b') while orphaned worker pid $FAKE_W4B is STILL ALIVE!"
fi
kill "$FAKE_W4B" 2>/dev/null || true

echo ""
echo "=== PROBE 5: backup leaves node STOPPED if cp fails (e.g. disk full / read-only dest) ==="
ROOT5="$WORK/node-bkp"
"$STORE_NODE" "$ROOT5" install "$DUMMY_ZIP" >/dev/null
echo "line1" > "$ROOT5/release/logs/conductor.log"
python3 -c "import time; time.sleep(15)" "-Drama.home=$ROOT5/release" "daemon.conductor" &
FAKE_COND5=$!
PIDS+=($FAKE_COND5)
cat > "$ROOT5/release/rama" <<EOF
#!/usr/bin/env bash
if [[ "\$1" == "shutdownCluster" ]]; then
  echo "CLUSTER-SHUTDOWN-COMPLETE" >> "$ROOT5/release/logs/conductor.log"
fi
EOF
chmod +x "$ROOT5/release/rama"
RO_DIR="$WORK/ro-dest"
mkdir -p "$RO_DIR"
chmod 555 "$RO_DIR"
"$STORE_NODE" "$ROOT5" backup "$RO_DIR/cold" 2>&1 || echo "backup exited $?"
if kill -0 "$FAKE_COND5" 2>/dev/null; then
  echo "RESULT_5: conductor still running"
else
  echo "RESULT_5: conductor was STOPPED by backup, cp/mkdir failed, and 'up' NEVER RAN -> node left DOWN!"
fi
chmod 755 "$RO_DIR"

echo ""
echo "=== PROBE 6: interrupted install wedges root ==="
ROOT6="$WORK/node-partial"
mkdir -p "$ROOT6/release"
touch "$ROOT6/release/partial-file"
out_install=$("$STORE_NODE" "$ROOT6" install "$DUMMY_ZIP" 2>&1 || true)
out_up=$("$STORE_NODE" "$ROOT6" up 2>&1 || true)
echo "RESULT_6 install: $out_install"
echo "RESULT_6 up:      $out_up"
