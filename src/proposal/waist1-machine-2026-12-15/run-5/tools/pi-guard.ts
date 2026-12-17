/**
 * run-5/launch loads this when it opens a session in pi (`-e`).
 *
 * pi asks nothing before a tool runs. Claude Code, as the launcher starts
 * it, refuses what Sid's settings deny or would ask about. This holds the
 * same few lines for a pi session, and no more: it matches the text of a
 * command, so it stops a slip, not a session that means to get round it.
 *
 * Refused, with the reason given to the model:
 *   - any tool on `src/app/server/env.clj` or a `.env` file;
 *   - `git push`, `git merge` (not `merge-base`, `merge-tree`, `merge-file`);
 *   - `rm`, `rmdir`, `unlink` as a command, `find … -delete`;
 *   - `git checkout`, `restore`, `reset`, `clean`, `branch -d|-D`,
 *     `stash drop|clear`;
 *   - `/mnt/data/rama` in any way but naming its `rama-1.6.0.zip`, and
 *     `bin/land`, which takes that folder as its root;
 *   - a commit message with an attribution line.
 *
 * The rules are one pure function, so that they can be run without pi,
 * with the loader pi itself uses for an extension:
 *   node ~/.pi/agent/install/releases/<version>/node_modules/jiti/lib/jiti-cli.mjs pi-guard.test.ts
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const SECRET_PATH = /(^|\/)src\/app\/server\/env\.clj$|(^|\/)\.env(\.[\w-]+)?$/;
const SECRET_IN_COMMAND = /server\/env\.clj|(^|[\s\/'"=(<])\.env(\.[\w-]+)?(?=$|[\s'");|&>])/;

// where a command can begin inside a shell line
// (after a separator or a word such as `sudo`, and after any `NAME=value` before it)
const AT = String.raw`(?:^|[;&|(){}\n]\s*|\b(?:then|do|else|sudo|exec|xargs|time|nohup)\s+(?:-\S+\s+)*)(?:\w+=\S*\s+)*`;
const GIT = String.raw`\bgit\b(?:\s+-[cC]\s+\S+)*\s+`;

const BASH_RULES: Array<[RegExp, string]> = [
	[new RegExp(GIT + String.raw`push\b`), "git push: Sid pushes"],
	[new RegExp(GIT + String.raw`merge(?![-\w])`), "git merge: Sid merges"],
	[new RegExp(AT + String.raw`(?:rm|rmdir|unlink)\b`), "rm, rmdir, unlink: nothing is deleted; leave the file or write over it"],
	[/\bfind\b[^;&|\n]*\s-delete\b/, "find -delete: nothing is deleted"],
	[/-exec(?:dir)?\s+(?:rm|rmdir|unlink)\b/, "find -exec rm: nothing is deleted"],
	[new RegExp(GIT + String.raw`(?:checkout|restore|reset|clean)\b`), "git checkout, restore, reset, clean: they discard work"],
	[new RegExp(GIT + String.raw`branch\b[^;&|\n]*\s-[dD]\b`), "git branch -d: no branch is deleted"],
	[new RegExp(GIT + String.raw`stash\s+(?:drop|clear)\b`), "git stash drop or clear: they discard work"],
	[new RegExp(AT + String.raw`(?:\S*\/)?bin\/land\b`), "bin/land: it takes /mnt/data/rama as its root"],
	[/co-authored-by|generated with \[?claude/i, "an attribution line in a commit or a pull request"],
];

const RAMA_ROOT = /\/mnt\/data\/rama(?![\w.-])/g;
const RAMA_ZIP = /\/mnt\/data\/rama\/rama-1\.6\.0\.zip(?![\w.-])/g;

function touchesRamaRoot(text: string): boolean {
	return (text.match(RAMA_ROOT) ?? []).length > (text.match(RAMA_ZIP) ?? []).length;
}

/** The reason a tool call is refused, or undefined when it may run. */
export function refusal(toolName: string, input: Record<string, unknown>): string | undefined {
	if (toolName === "bash") {
		const command = String(input.command ?? "");
		if (SECRET_IN_COMMAND.test(command)) return "src/app/server/env.clj and .env files are never read: name an environment symbol, never its value";
		if (touchesRamaRoot(command)) return "/mnt/data/rama is not a scratch folder: only its rama-1.6.0.zip is copied out";
		for (const [pattern, reason] of BASH_RULES) if (pattern.test(command)) return reason;
		return undefined;
	}
	const path = String(input.path ?? "");
	if (SECRET_PATH.test(path)) return "src/app/server/env.clj and .env files are never read or written";
	if ((toolName === "write" || toolName === "edit") && touchesRamaRoot(path)) return "/mnt/data/rama is not a scratch folder";
	return undefined;
}

export default function (pi: ExtensionAPI) {
	pi.on("tool_call", async (event, ctx) => {
		const reason = refusal(event.toolName, (event.input ?? {}) as Record<string, unknown>);
		if (!reason) return undefined;
		if (ctx.hasUI) ctx.ui.notify(`Refused by run-5's guard: ${reason}`, "warning");
		return {
			block: true,
			reason: `Refused by run-5's guard: ${reason}. Leave this step, say so in your report, and do not reach it another way.`,
		};
	});
}
