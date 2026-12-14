# Changelog

All notable changes to **Agy Lens HUD** are documented in this file.

## [0.2.2] - 2026-12-14

### Security
- **Private `0700`/`0600` cache directory**: moved the Node discovery cache (`node-path-v1`), runtime cache (`cache-v1.json`), and opt-in debug log (`debug.jsonl`) out of shared `/tmp` into `~/.gemini/antigravity-cli/agy-lens-hud/.cache/` (respecting `ANTIGRAVITY_CLI_DATA_DIR`), automatically removed on `uninstall`.
- **Owner & symlink hardening**: `hooks/status-line.sh`, `loadCache()`, `saveCache()`, and debug logging now verify ownership and reject symlinks, using `umask 077` / `set -C` / `flag: 'wx'` atomic temp-file writes with `0700` directory and `0600` file modes on POSIX systems.

## [0.2.1] - 2026-12-14

### Fixed
- **Antigravity CLI turn latency & `tok/s` fallback (`showPerf`)**: compute turn latency and output `tok/s` from `transcript.jsonl` (`PLANNER_RESPONSE` → latest trailing `GENERIC` timestamp for tool steps, or file `mtimeMs` for final answers) when `payload.cost.total_api_duration_ms` is absent — zero SQLite reads, with sanity bounds (`2s–600s`, `≥50` tokens, `≤5000 t/s`) and full `cost.total_api_duration_ms` precedence when present. Thanks to [@lunetics](https://github.com/lunetics) ([#1](https://github.com/shixiaoding/agy-lens-hud/pull/1))!

### Documentation
- Added the Agy Lens HUD session demo preview across all five READMEs (`README.md` and `docs/README.*.md`).

## [0.2.0] - 2026-12-10

### Added
- **5 customizable zero-Nerd-Font progress bar styles**: `blocks` (`■▪`, default), `dots` (`●○`), `pill` (`◖■◗`), `solid` (75% uniform `▆▆` with recessed track), and `line` (`━─`).
- **Orthogonal bar sizing & spacing**: `barSize` (`sm` | `md` | `lg`) and `barGap` (`0` connected | `1` spaced for discrete styles).
- **5-language UI with `auto` system locale detection**: `en` (fallback), `zh-CN`, `zh-Hant`, `ja`, and `ko` — plus multi-language READMEs under `docs/` (`docs/README.zh-CN.md`, `docs/README.zh-Hant.md`, `docs/README.ja.md`, `docs/README.ko.md`).
- **Zero-SQLite optional telemetry (`showPerf`, default off)**: session `in / cached% / out` token breakdown from `transcript.jsonl` + per-turn API latency and effective `tok/s` with slow-turn alert (`slowTurnSec`).
- **Optional `Idle` badge (`showIdle`, default off)**: toggle via `idle on|off`.
- **Zero-dependency interactive TUI configurator**: run `agy-lens config` (or `agy-lens-hud config`) to live-preview and save settings with arrow keys.
- **Short CLI alias**: `agy-lens` alongside `agy-lens-hud`.
- **GitHub Actions CI**: automated tests across Ubuntu and macOS on Node 20 & 22.

### Changed
- **Modular `src/` architecture**: split core logic cleanly into `src/config.mjs`, `src/i18n.mjs`, `src/themes.mjs`, `src/meters.mjs`, `src/collectors.mjs`, `src/render.mjs`, and `src/configure.mjs` with zero runtime dependencies.
- **High-contrast warm/cool alternating themes**: upgraded `slate`, `amber`, `mint`, and `light` palettes for effortless visual separation without heavy background blocks.
- **Natural compact spacing**: defaulted `rowGap` to `0`, tightened inline separators to ` │ `, and upgraded the default model glyph to `✦`.
- **Performance & concurrency hardening**:
  - Cached verified Node.js path in `hooks/status-line.sh` (eliminates extra Node spawn per tick).
  - Switched `transcript.jsonl` scanning to incremental byte-offset reading.
  - Isolated `turnPerf` cache per session ID with atomic temp-file cache writes.
- **Visual assets**: redesigned `assets/logo.svg` and updated `assets/preview.svg` with clean generic examples.

## [0.1.0] - 2026-12-09

- Initial release of Agy Lens HUD for Google Antigravity CLI (`agy`).
