cask "platendoos-patcher" do
  version "0.9.4"
  sha256 "01293d0997c07789edb6f9b8596bf886b6e63c1bf39fbab67d3f684e4964d588"

  url "https://github.com/idiidk/platendoos/releases/download/v#{version}/platendoos-patcher-mac-#{version}.zip"
  name "platendoos patcher"
  desc "Installs the platendoos mods for rekordbox 7"
  homepage "https://github.com/idiidk/platendoos"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "platendoos patcher.app"

  # After every install/upgrade, re-run the patcher headlessly so
  # ~/Applications/platendoos.app is rebuilt with the new mods (keeping your
  # mod settings). The patcher is only ad-hoc signed, so Gatekeeper would
  # refuse to run it (the README's "Open Anyway" step); the zip was just
  # checked against the SHA256 published with the release, so the quarantine
  # flag is cleared instead.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/platendoos patcher.app"],
        must_succeed: false
    run "/bin/bash",
        args:           ["-c", <<~'SH', "repatch", "{{appdir}}/platendoos patcher.app"],
          # Homebrew runs this in a sandbox with HOME pointing elsewhere; the
          # patcher installs into the real ~/Applications.
          HOME=$(eval echo "~$(/usr/bin/id -un)")
          export HOME
          dest="$HOME/Applications/platendoos.app"
          if [[ ! -d $dest ]]; then
            echo "==> platendoos isn't installed yet: open \"platendoos patcher\" and click Install."
          elif /usr/bin/pgrep -f "$dest/Contents/MacOS/" >/dev/null; then
            echo "==> platendoos is open, so it was not updated (the patcher would have to quit it)."
            echo "    Close it, then run: brew reinstall --cask platendoos-patcher"
          else
            echo "==> Updating ~/Applications/platendoos.app"
            "$1/Contents/MacOS/platendoos patcher" --install ||
              echo "==> The patcher couldn't update platendoos (see above). Open \"platendoos patcher\" to do it by hand."
          fi
        SH
        writable_paths: ["Applications", "Library/Application Support/rekordbox-mods", "Library/Logs"],
        writable_base:  :home,
        print_stdout:   true,
        must_succeed:   false
  end

  uninstall quit: "nl.platendoos.patcher"

  # `brew uninstall --zap` also removes platendoos itself, its settings and log.
  zap trash: [
    "~/Applications/platendoos.app",
    "~/Library/Application Support/rekordbox-mods",
    "~/Library/Logs/rekordbox-mods.log",
  ]

  caveats <<~EOS
    Each install/upgrade re-runs the patcher, so ~/Applications/platendoos.app
    is updated too (skipped while platendoos is open).

    `brew uninstall` keeps platendoos itself; remove it with the patcher's
    Uninstall button, or `brew uninstall --zap --cask platendoos-patcher`.
  EOS
end
