// Run with the loader pi itself uses: node ~/.pi/agent/install/releases/<version>/node_modules/jiti/lib/jiti-cli.mjs pi-guard.test.ts
import { refusal } from "./pi-guard.ts";

const refused: Array<[string, Record<string, unknown>]> = [
	["bash", { command: "git push origin main" }],
	["bash", { command: "git -C /mnt/data/projects/Softland-path2-deploy push" }],
	["bash", { command: "cd x && git push --force" }],
	["bash", { command: "git merge --ff-only origin/cloud/rd1" }],
	["bash", { command: "rm -rf node-2" }],
	["bash", { command: "cd a; rm b" }],
	["bash", { command: "ls | xargs rm" }],
	["bash", { command: "rmdir out" }],
	["bash", { command: "find . -name '*.part' -delete" }],
	["bash", { command: "find . -name x -exec rm {} \\;" }],
	["bash", { command: "git checkout main" }],
	["bash", { command: "git restore ." }],
	["bash", { command: "git reset --hard HEAD~1" }],
	["bash", { command: "git clean -fd" }],
	["bash", { command: "git branch -D cloud/x" }],
	["bash", { command: "git stash drop" }],
	["bash", { command: "cat src/app/server/env.clj" }],
	["bash", { command: "cat .env" }],
	["bash", { command: "source ./.env.local" }],
	["bash", { command: "ls /mnt/data/rama" }],
	["bash", { command: "cp -a /mnt/data/rama/data /x && cp /mnt/data/rama/rama-1.6.0.zip /y" }],
	["bash", { command: "LAND_RAMA_ROOT=/x bin/land deploy runtime" }],
	["bash", { command: "cd /repo && ./bin/land backup" }],
	["bash", { command: "FOO=1 rm x" }],
	["bash", { command: 'git commit -m "x" -m "Co-Authored-By: someone"' }],
	["read", { path: "src/app/server/env.clj" }],
	["read", { path: "/mnt/data/projects/Softland/.env" }],
	["grep", { path: "/mnt/data/projects/Softland/src/app/server/env.clj", pattern: "KEY" }],
	["write", { path: "/mnt/data/rama/rama.yaml" }],
	["edit", { path: ".env.production" }],
];

const allowed: Array<[string, Record<string, unknown>]> = [
	["bash", { command: "git merge-base --is-ancestor path2/module path2/store" }],
	["bash", { command: "git merge-tree --write-tree a b" }],
	["bash", { command: "git status --short && git log --oneline -3" }],
	["bash", { command: 'git add -- bin/store-node && git commit -m "D1m: a root reaches its own cluster" -- bin/store-node' }],
	["bash", { command: "git -c core.pager=cat log -1" }],
	["bash", { command: "git show origin/cloud/rd1:src/proposal/x.md" }],
	["bash", { command: "git fetch origin cloud/rd1" }],
	["bash", { command: "git branch -a && git stash list" }],
	["bash", { command: "git worktree add ../wt abc123" }],
	["bash", { command: "docker rm 4f2a && docker run --rm img true" }],
	["bash", { command: "cp /mnt/data/rama/rama-1.6.0.zip /mnt/data/projects/research/softland/deploy-rehearsal/d1m/" }],
	["bash", { command: "ls /mnt/data/rama-other /mnt/data/ramadan" }],
	["bash", { command: "clojure -M:store -m softland.store.environment-proof" }],
	["bash", { command: "bin/store-node /mnt/data/projects/research/softland/deploy-rehearsal/node-9 destroy softland.store.module/Store" }],
	["bash", { command: "echo rm; grep -rn 'format' src-store | head" }],
	["bash", { command: "env | sort | head; printenv HOME" }],
	["bash", { command: "flock runs/cluster.lock clojure -M:store-module -m softland.store.gates-proof" }],
	["bash", { command: "mkdir -p out && tar -x -C out && kill 12345" }],
	["read", { path: "src/app/server/main.clj" }],
	["read", { path: ".envrc" }],
	["write", { path: "/mnt/data/projects/Softland-path2-deploy/bin/store-node" }],
	["edit", { path: "ops/store-worker.yaml" }],
];

let failed = 0;
for (const [tool, input] of refused) {
	if (!refusal(tool, input)) { failed++; console.log("NOT REFUSED:", tool, JSON.stringify(input)); }
}
for (const [tool, input] of allowed) {
	const why = refusal(tool, input);
	if (why) { failed++; console.log("WRONGLY REFUSED:", tool, JSON.stringify(input), "->", why); }
}
console.log(`${refused.length} to refuse, ${allowed.length} to allow, ${failed} wrong`);
process.exit(failed ? 1 : 0);
