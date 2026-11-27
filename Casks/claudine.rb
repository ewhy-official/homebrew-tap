# Homebrew cask for Claudine — the menu-bar app.
#
#     brew install --cask ewhy-official/tap/claudine
#
# This folder IS the tap: its content goes, as it is, into the public repository `homebrew-tap`.
# `tools/ship/liefern.sh` writes `version` and both `sha256` below at every delivery — by hand they would be wrong at
# the next one, and a cask with a wrong checksum refuses to install (correctly).
#
# **The Mac gets the Electron app** (21.11.2026), the same app as Windows and Linux; the native one rests. One
# archive per processor — a universal app would carry Chromium twice.
#
# Two choices that are not obvious:
#
#   * **The version carries a stamp, and so does the address.** The app calls itself 1.0.0 at every build; with
#     that alone `brew upgrade` could never see a new release. `1.0.0,<12 hex>` — the stamp is taken from both
#     archives' checksums — changes with every delivery. The address carries the same stamp
#     (`mac/Claudine-<arch>-<stamp>.tar.gz`, laid down by `liefern.sh` beside the stable names): Homebrew demands
#     `sha256 :no_check` for an address without a version, and that would mean nobody checks the download any
#     more. With it, every tap state finds exactly the files its checksums belong to.
#   * **The quarantine mark is taken off after installing.** The app is signed ad hoc, not notarised by Apple
#     (99 $ a year, not spent today). Homebrew downloads with the quarantine mark, and since Homebrew 5 there
#     is no `--no-quarantine` switch any more — Gatekeeper would stop the first start. `curl` (install.sh) never
#     sets the mark at all; this does the same after the fact, and says so in `caveats`. Remove the
#     `postflight` block to keep Gatekeeper's question instead.
cask "claudine" do
  arch arm: "arm64", intel: "x64"

  version "1.0.0,7b8365a3b3cb"
  sha256 arm:   "5df8f115b280e9a9221385d02a25e12209538a4836d3fe18f53a8791ea728e29",
         intel: "e7d3560bf69480f956ca843ba7a99b69a15fd4ba3d050b605bcbcca8213ee4fa"

  url "https://claudine.ewhy.eu/mac/Claudine-#{arch}-#{version.csv.second}.tar.gz"
  name "Claudine"
  desc "Usage and limits of Claude Code, ChatGPT/Codex and Featherless in the menu bar"
  homepage "https://claudine.ewhy.eu/"

  livecheck do
    skip "Versioned by tools/ship/liefern.sh at every delivery"
  end

  depends_on macos: :monterey

  app "Claudine.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/Claudine.app"]
  end

  uninstall quit: "app.claudine.windows"

  zap trash: [
    "~/Library/Application Support/Claudine (Electron)",
    "~/Library/Caches/Claudine",
    "~/Library/Preferences/app.claudine.windows.plist",
    "~/Library/Saved Application State/app.claudine.windows.savedState",
  ]

  caveats <<~EOS
    Claudine is signed, but not notarised by Apple. This cask removed the quarantine
    mark after installing, so macOS does not ask on the first start — the same as
    the one-line installer (curl) on https://claudine.ewhy.eu.

    Taking part in the world statistics? Uninstall from inside Claudine (Settings →
    System) so your reports are withdrawn first; `brew uninstall --zap` cannot.
  EOS
end
