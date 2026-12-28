# tsm: terminal session manager for tim-agent / pi (a herdr replacement).
# The release tarball is installed with npm into this formula's prefix. It carries the fast
# native CLI prebuilt for macOS (native/bin/tsm-darwin-{arm64,x64}: `tsm ls`, `send`, … in
# ~3 ms instead of Node's ~70 ms); everything else runs on Homebrew's node.
class Tsm < Formula
  desc "Terminal session manager for tim-agent and pi agents (herdr replacement)"
  homepage "https://github.com/dev0psai/homebrew-tsm"
  url "https://raw.githubusercontent.com/dev0psai/homebrew-tsm/main/tsm-0.5.51.tgz"
  sha256 "e59d3c2fe1792e4557361b52b68d9c1636f255a77e86286f351376bf37ee5a6a"
  license "MIT"

  depends_on "node"

  def install
    # Homebrew's npm helper packs the unpacked package back into a tarball (a directory would
    # only be symlinked, and the build dir is deleted) and installs it globally into libexec.
    # Install scripts stay on: node-pty picks its prebuilt binary, spawn-helper gets +x.
    system "npm", "install", *std_npm_args(ignore_scripts: false)
    pkg = libexec/"lib/node_modules/tsm"
    native = pkg/"native/bin/tsm-darwin-#{Hardware::CPU.arm? ? "arm64" : "x64"}"
    odie "no prebuilt native CLI in the release: #{native}" unless native.exist?
    chmod 0755, native
    (bin/"tsm").write <<~SH
      #!/bin/bash
      export TSM_NODE="#{formula_opt_bin("node")}/node"
      exec "#{native}" "$@"
    SH
    chmod 0755, bin/"tsm"
    # The Node CLI directly, for anything that wants it (and as a fallback).
    (bin/"tsm-node").write <<~SH
      #!/bin/bash
      exec "#{formula_opt_bin("node")}/node" "#{pkg}/bin/tsm.mjs" "$@"
    SH
    chmod 0755, bin/"tsm-node"
    # Other platforms' binaries are not needed here.
    (pkg/"native/bin").glob("tsm-*").each { |f| f.delete if f != native }
  end

  def caveats
    <<~EOS
      Start it with: tsm
      tsm updates itself through brew (menu → update tsm, or tsm update): it runs
      brew upgrade tsm and restarts live, so your panes keep running.
    EOS
  end

  test do
    assert_match "tsm #{version}", shell_output("#{bin}/tsm --version")
    assert_match "tsm #{version}", shell_output("#{bin}/tsm-node --version")
  end
end
