# `zeroai-app` Configuration Format (`app-ui.toml`)

- **Path:** `$XDG_CONFIG_HOME/zeroai/app-ui.toml` (defaults to `~/.config/zeroai/app-ui.toml`)
- **Format:** TOML, UTF-8
- **Permissions:** `0600` (owner read/write only), written atomically via temp file + `fsync` + `rename`
- **Size cap:** `16 KiB` (files larger than `16384` bytes are ignored and defaults are used)
- **Privacy rule:** Holds UI layout state only; never stores conversation transcripts, prompts, or secrets (`AG-262`, `AG-291`)

## Keys

| Key | Type | Default | Allowed values / range | Effect on invalid value |
|---|---|---|---|---|
| `sidebar_open` | `bool` | `true` | `true`, `false` | Whole-file parse failure falls back to defaults |
| `inspector_open` | `bool` | `true` | `true`, `false` | Falls back to defaults |
| `mini_visible` | `bool` | `true` | `true`, `false` | Falls back to defaults |
| `mini_x` | `f64` | `0.92` | `0.0 ..= 1.0` | Clamped to `0.0..=1.0`; non-finite resets to `0.92` |
| `mini_y` | `f64` | `0.84` | `0.0 ..= 1.0` | Clamped to `0.0..=1.0`; non-finite resets to `0.84` |
| `last_mode` | `string` | `"chat"` | `"chat"`, `"code"`, `"studio"`, `"browser"`, `"talk"` | Resets to `"chat"` |
| `studio_submode` | `string` | `"artifact"` | `"artifact"`, `"image"`, `"video"`, `"sound"`, `"apps"` | Resets to `"artifact"` |
| `theme` | `string` | `"carbon"` | `"carbon"`, `"light"`, `"nord"`, `"violet"` | Resets to `"carbon"` |
| `transcript_density` | `string` | `"normal"` | `"summary"`, `"normal"`, `"verbose"` | Resets to `"normal"` |
| `routing_policy` | `string` | `"auto"` | `"auto"`, `"local"`, `"cloud_fallback"` | Resets to `"auto"` |
