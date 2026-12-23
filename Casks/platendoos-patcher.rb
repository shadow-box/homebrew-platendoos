cask "platendoos-patcher" do
  version "0.9.8"
  sha256 "3d6cd258a5324110140f6e28852e46438e33358a1e475fc2084aff21eab32b16"

  url "https://github.com/idiidk/platendoos/releases/download/v#{version}/platendoos-patcher-mac-#{version}.zip"
  name "platendoos patcher"
  desc "Installs the platendoos mods for rekordbox 7"
  homepage "https://github.com/idiidk/platendoos"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  # The patcher is only needed to (re)build ~/Applications/platendoos.app, so
  # it stays in the Caskroom instead of being moved into /Applications.
  stage_only true

  # After every install/upgrade, run the patcher headlessly so
  # ~/Applications/platendoos.app is (re)built with the new mods (keeping your
  # mod settings). The patcher is only ad-hoc signed, so Gatekeeper would
  # refuse to run it (the README's "Open Anyway" step); the zip was just
  # checked against the SHA256 published with the release, so the quarantine
  # flag is cleared instead.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{staged_path}}/platendoos patcher.app"],
        must_succeed: false
    run "/bin/bash",
        args:           ["-c", <<~SH, "repatch", "{{staged_path}}/platendoos patcher.app"],
          # Homebrew runs this in a sandbox with HOME pointing elsewhere; the
          # patcher installs into the real ~/Applications.
          HOME=$(eval echo "~$(/usr/bin/id -un)")
          export HOME
          dest="$HOME/Applications/platendoos.app"
          if /usr/bin/pgrep -f "$dest/Contents/MacOS/" >/dev/null; then
            echo "==> platendoos is open, so it was not updated (the patcher would have to quit it)."
            echo "    Close it, then run: brew reinstall --cask platendoos-patcher"
          else
            echo "==> Installing ~/Applications/platendoos.app"
            "$1/Contents/MacOS/platendoos patcher" --install ||
              echo "==> The patcher couldn't install platendoos (see above)."
          fi
        SH
        writable_paths: ["Applications", "Library/Application Support/rekordbox-mods", "Library/Logs"],
        writable_base:  :home,
        print_stdout:   true,
        must_succeed:   false
  end

  # `brew uninstall --zap` also removes platendoos itself, its settings and log.
  zap trash: [
    "~/Applications/platendoos.app",
    "~/Library/Application Support/rekordbox-mods",
    "~/Library/Logs/rekordbox-mods.log",
  ]

  caveats <<~EOS
    Each install/upgrade runs the patcher, so ~/Applications/platendoos.app
    is updated too (skipped while platendoos is open). After a rekordbox
    update, run: brew reinstall --cask platendoos-patcher

    The patcher itself isn't in /Applications. To open its window (portable
    copy, uninstall), run:
      open "$(brew --caskroom)/platendoos-patcher/#{version}/platendoos patcher.app"

    `brew uninstall` keeps platendoos itself; remove it with the patcher's
    Uninstall button, or `brew uninstall --zap --cask platendoos-patcher`.
  EOS
end
