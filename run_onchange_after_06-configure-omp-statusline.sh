#!/bin/sh
set -eu

# Use OMP's config writer rather than replacing ~/.omp/agent/config.yml.
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
command -v omp >/dev/null 2>&1 || exit 0

omp config set statusLine.leftSegments '["model","mode","path","git","pr","subagents","vim"]'
# Keep the composer and both status rows in view while the transcript scrolls.
omp config set tui.screen fullscreen
# Place the native summary below the input, then render context in the widget.
omp config set composer.shape pi
omp config set statusLine.rightSegments '["usage"]'
omp config set statusLine.contextLine off
omp config set statusLine.segmentOptions '{"model":{"showThinkingLevel":true,"maxLength":30},"path":{"abbreviate":true,"maxLength":24},"git":{"showBranch":true,"showStaged":true,"showUnstaged":true,"showUntracked":false}}'
omp config set statusLine.compactThinkingLevel false
omp config set statusLine.separator pipe
omp config set statusLine.transparent true
omp config set statusLine.preset custom
