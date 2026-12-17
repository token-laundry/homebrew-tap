cask "fluff" do
  version "0.8.0"
  sha256 "bc4a4ad38552987a799eec01b3351f564305c16c92026be7a04f29611a90ea9e"

  url "https://github.com/token-laundry/fluff/releases/download/v#{version}/Fluff-#{version}.dmg"
  name "Fluff"
  desc "Shows disk health, what uses the space and what is safe to remove"
  homepage "https://github.com/token-laundry/fluff"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :sonoma

  app "Fluff.app"

  # Fluff is signed ad hoc and not notarized, so Gatekeeper blocks a
  # quarantined copy on first launch. See the caveats.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/Fluff.app"],
        must_succeed: false
  end

  uninstall quit: "dev.tokenlaundry.fluff"

  zap trash: [
    "~/Library/Application Support/Fluff",
    "~/Library/Logs/Fluff",
    "~/Library/Preferences/dev.tokenlaundry.fluff.plist",
  ]

  caveats <<~EOS
    Fluff is signed ad hoc and is not notarized by Apple. To let it start,
    this cask removes the com.apple.quarantine attribute from the installed
    app, which skips the Gatekeeper check on first launch. If the app is still
    blocked, run:
      xattr -dr com.apple.quarantine "#{appdir}/Fluff.app"

    To check where the download came from:
      gh attestation verify "$(brew --cache --cask token-laundry/tap/fluff)" --repo token-laundry/fluff

    An ad hoc signature has no stable identity, so macOS forgets the Full Disk
    Access grant after every update. Turn it on again in
    System Settings > Privacy & Security > Full Disk Access.
  EOS
end
