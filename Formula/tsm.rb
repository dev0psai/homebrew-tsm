# tsm: terminal session manager for tim-agent / pi (a herdr replacement).
# The release tarball is installed with npm into this formula's prefix; node-pty's prebuilt
# macOS binary comes with it. The fast native CLI (`tsm ls`, `send`, … in ~3 ms instead of
# Node's ~70 ms) is built from its Rust source here; everything else runs on Node.
class Tsm < Formula
  desc "Terminal session manager for tim-agent and pi agents (herdr replacement)"
  homepage "https://github.com/bikboy/homebrew-tsm"
  url "https://raw.githubusercontent.com/bikboy/homebrew-tsm/main/tsm-0.5.47.tgz"
  sha256 "5c177e8b66a2827b6bc7258cabe9660bcb172a50f7761c70dbfc94520f7bd033"
  license "MIT"

  depends_on "rust" => :build
  depends_on "node"

  def install
    # Homebrew unpacks the tarball; npm installs from the unpacked package dir. Install scripts
    # run (node-pty: picks its prebuilt binary and makes spawn-helper executable).
    # --global: the npm layout libexec/lib/node_modules/tsm, which tsm recognises as an install.
    system "npm", "install", "--global", "--prefix=#{libexec}", "--no-fund", "--no-audit", "--omit=dev", buildpath.to_s
    pkg = libexec/"lib/node_modules/tsm"
    # Fast native CLI, from the Rust source in the tarball. It finds node next to itself or
    # through TSM_NODE, set by the launcher below.
    system "cargo", "build", "--release", "--locked", "--manifest-path", pkg/"native/Cargo.toml"
    native = pkg/"native/target/release/tsm"
    (bin/"tsm").write <<~SH
      #!/bin/bash
      export TSM_NODE="#{Formula["node"].opt_bin}/node"
      exec "#{native}" "$@"
    SH
    chmod 0755, bin/"tsm"
    # The Node CLI directly, for anything that wants it (and as a fallback).
    (bin/"tsm-node").write <<~SH
      #!/bin/bash
      exec "#{Formula["node"].opt_bin}/node" "#{pkg}/bin/tsm.mjs" "$@"
    SH
    chmod 0755, bin/"tsm-node"
    # Build leftovers: only the binary is needed.
    rm_r Dir[pkg/"native/target/release/{build,deps,incremental,.fingerprint}"]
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
