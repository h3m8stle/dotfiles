import type { ContextUsage, ExtensionAPI, ExtensionContext } from "@oh-my-pi/pi-coding-agent";

// Match the context row in the Pi/Claude/Codex Tokyo Night status lines.
const color = (rgb: string, text: string) => `\x1b[38;2;${rgb}m${text}\x1b[39m`;

function tokens(n: number): string {
	if (n >= 999_500) return `${Math.round(n / 100_000) / 10}M`;
	if (n >= 1_000) return `${Math.round(n / 1_000)}K`;
	return `${Math.round(n)}`;
}

function contextRow(usage: ContextUsage | undefined, width: number): string {
	const label = color("122;162;247", "Context:");
	if (!usage) return `${label} —`;

	const percent = Math.max(0, Math.min(100, usage.percent));
	const fill = Math.round(percent * 12 / 100);
	let rgb = "158;206;106";
	if (percent >= 85) rgb = "247;118;142";
	else if (percent >= 60) rgb = "224;175;104";
	const bar = color(rgb, "▰".repeat(fill)) + color("65;72;104", "▱".repeat(12 - fill));
	const pct = color(rgb, `${Math.round(percent)}%`);
	const counts = color("169;177;214", `${tokens(usage.tokens)}/${tokens(usage.contextWindow)}`);
	const full = `${label} ${bar} ${counts} (${pct})`;
	if (Bun.stringWidth(full) <= width) return full;
	const compact = `${label} ${counts} (${pct})`;
	// OMP's rows host clips the final fallback on very narrow terminals.
	return Bun.stringWidth(compact) <= width ? compact : `${label} ${pct}`;
}

export default function (omp: ExtensionAPI) {
	let requestRender: (() => void) | undefined;

	function install(ctx: ExtensionContext) {
		if (ctx.mode !== "tui") return;
		ctx.ui.setWidget("tokyo-night-context", (ui) => {
			requestRender = () => ui.requestRender();
			return { render: (width) => width > 0 ? [contextRow(ctx.getContextUsage(), width)] : [] };
		}, { placement: "belowEditor" });
	}

	omp.on("session_start", (_event, ctx) => install(ctx));
	omp.on("session_switch", (_event, ctx) => install(ctx));
	omp.on("turn_end", () => requestRender?.());
	omp.on("session_compact", () => requestRender?.());
	omp.on("session_clear", () => requestRender?.());
}
