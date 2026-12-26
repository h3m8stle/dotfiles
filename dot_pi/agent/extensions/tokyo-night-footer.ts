import { homedir } from "node:os";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

// Match the Dark Tokyo Night palette used by the Claude/Codex/agy status lines.
const color = (rgb: string, text: string) => `\x1b[38;2;${rgb}m${text}\x1b[39m`;
const separator = color("65;72;104", " | ");
function cleanLabel(text: string): string {
	return Array.from(text, (char) => {
		const code = char.charCodeAt(0);
		return code < 32 || (code >= 127 && code <= 159) ? " " : char;
	}).join("").trim();
}

function shortPath(cwd: string): string {
	const home = homedir();
	const path = cwd === home || cwd.startsWith(`${home}/`) ? `~${cwd.slice(home.length)}` : cwd;
	const prefix = path.startsWith("~/") ? "~/" : "/";
	const parts = path.slice(prefix.length).split("/");
	return cleanLabel(parts.length > 2 ? `${prefix}…/${parts.slice(-2).join("/")}` : path);
}

function tokens(n: number): string {
	if (n >= 999_500) return `${Math.round(n / 100_000) / 10}M`;
	if (n >= 1_000) return `${Math.round(n / 1_000)}K`;
	return `${Math.round(n)}`;
}

function contextLine(usage: ReturnType<ExtensionContext["getContextUsage"]>, width: number): string {
	const label = color("122;162;247", "Context:");
	if (usage?.percent == null || usage.tokens == null) {
		return `${label} ${usage?.contextWindow ? `—/${tokens(usage.contextWindow)}` : "—"}`;
	}

	const percent = Math.max(0, Math.min(100, usage.percent));
	const fill = Math.round(percent * 12 / 100);
	let rgb = "158;206;106";
	if (percent >= 85) rgb = "247;118;142";
	else if (percent >= 60) rgb = "224;175;104";
	const bar = color(rgb, "▰".repeat(fill)) + color("65;72;104", "▱".repeat(12 - fill));
	const pct = color(rgb, `${Math.round(percent)}%`);
	const counts = color("169;177;214", `${tokens(usage.tokens)}/${tokens(usage.contextWindow)}`);
	const full = `${label} ${bar} ${counts} (${pct})`;
	const compact = `${label} ${counts} (${pct})`;
	if (visibleWidth(full) <= width) return full;
	return visibleWidth(compact) <= width ? compact : `${label} ${pct}`;
}

export default function (pi: ExtensionAPI) {
	pi.on("session_start", (_event, ctx) => {
		if (ctx.mode !== "tui") return;
		ctx.ui.setFooter((tui, _theme, data) => ({
			dispose: data.onBranchChange(() => tui.requestRender()),
			invalidate() {},
			render(width) {
				if (width <= 0) return [];
				const model = ctx.model;
				const effort = model?.reasoning ? ` (${pi.getThinkingLevel()})` : "";
				const branch = data.getGitBranch();
				const workspace = [
					color("187;154;247", cleanLabel(model?.name || model?.id || "No model") + effort),
					color("169;177;214", shortPath(ctx.cwd)),
					branch ? color("115;218;202", cleanLabel(branch)) : "",
				].filter(Boolean).join(separator);
				const context = contextLine(ctx.getContextUsage(), width);
				const statuses = [...data.getExtensionStatuses()]
					.sort(([a], [b]) => a.localeCompare(b))
					.map(([, text]) => text.replace(/[\r\n\t]/g, " ").trim())
					.filter(Boolean)
					.join(separator);
				return [workspace, statuses ? context + separator + statuses : context]
					.map((line) => truncateToWidth(line, width, "…"));
			},
		}));
	});
}
