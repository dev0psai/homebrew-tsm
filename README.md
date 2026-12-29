<img src="img/tsm-icon.png" width="80" align="right" alt="tsm icon">

# homebrew-tsm

tsm, the terminal session manager for tim-agent and pi (a herdr replacement).

**macOS (Homebrew):**

```
brew install dev0psai/tsm/tsm
```

**Windows (winget):** `winget install tsm` (package `DevOpsAI.tsm`). Until the package is listed in winget,
run the installer from this repo, `tsm-<version>-setup.exe` (needs Node.js 22+).

Updates: `tsm update` (or menu → update tsm) runs `brew upgrade tsm` / the new installer
and restarts tsm live; on macOS the panes keep running.

Releases are published here by tsm's release workflow: the npm tarball, its sha256, the
formula (`Formula/tsm.rb`), and the Windows installer.
