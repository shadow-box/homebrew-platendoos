# homebrew-platendoos

Personal Homebrew tap for [platendoos](https://github.com/idiidk/platendoos), the rekordbox 7 mods.

```sh
brew tap shadow-box/platendoos
brew install --cask platendoos-patcher
```

After that, a normal `brew update && brew upgrade` keeps it current:

- `.github/workflows/bump.yml` runs `bin/bump.sh` every 6 hours. It reads the latest (non-prerelease)
  platendoos release, takes the zip's SHA256 from the release's `SHA256SUMS.txt`, and commits the new
  version to the cask.
- On install or upgrade, the cask runs `platendoos patcher --install`, which (re)builds
  `~/Applications/platendoos.app` with your existing mod settings. This is skipped while platendoos is
  open (the patcher would quit it). After a rekordbox update, run `brew reinstall --cask platendoos-patcher`.
- The patcher stays in the Caskroom (`stage_only`) rather than `/Applications`. To open its window, for a
  portable copy or to uninstall: `open "$(brew --caskroom)/platendoos-patcher/<version>/platendoos patcher.app"`.
- The patcher is only ad-hoc signed, so the cask clears its quarantine flag after Homebrew has checked
  the checksum. That replaces the manual "Open Anyway" step.

Check for an update by hand: `bin/bump.sh` (add `--commit` to commit it), or use *Run workflow* on
the bump action.
