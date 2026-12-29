<img src="img/tsm-icon.png" width="80" align="right" alt="tsm icon">

# homebrew-tsm

Homebrew tap for [tsm](https://github.com/dev0psai/tsm), a terminal session manager for coding agents.

**macOS (Homebrew):**

```
brew install dev0psai/tsm/tsm
```

**Windows (winget):** `winget install tsm` (package `DevOpsAI.tsm`). Until the package is listed in winget,
run `tsm-<version>-setup.exe` from [tsm's releases](https://github.com/dev0psai/tsm/releases) (needs Node.js 22+).

Updates: `tsm update` (or menu → update tsm) runs `brew upgrade tsm` / the new installer
and restarts tsm live; on macOS the panes keep running.

This repo holds only the formula. tsm's release workflow points `Formula/tsm.rb` at each
release's tarball (`url` and `sha256`); source, issues and releases are in
[dev0psai/tsm](https://github.com/dev0psai/tsm).
