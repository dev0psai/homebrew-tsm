# tsm: terminal session manager for tim-agent / pi (a herdr replacement).
# The release tarball is installed with npm into this formula's prefix. It carries the fast
# native CLI prebuilt for macOS (native/bin/tsm-darwin-{arm64,x64}: `tsm ls`, `send`, … in
# ~3 ms instead of Node's ~70 ms); everything else runs on Homebrew's node.
class Tsm < Formula
  desc "Terminal session manager for tim-agent and pi agents (herdr replacement)"
  homepage "https://github.com/dev0psai/homebrew-tsm"
  url "https://raw.githubusercontent.com/dev0psai/homebrew-tsm/main/tsm-0.5.57.tgz"
  sha256 "83217998e86a6ddc0923d3f2579005f98b0bf6af78763d3d67023395b082a63c"
  license "MIT"

  depends_on "node"

  def install
    # Homebrew's npm helper packs the unpacked package back into a tarball (a directory would
    # only be symlinked, and the build dir is deleted) and installs it globally into libexec.
    # Install scripts off: no dependency runs code at install time.
    system "npm", "install", *std_npm_args
    pkg = libexec/"lib/node_modules/tsm"
    cd pkg do
      # The dependency tree the release checked (npm-shrinkwrap.json, from 0.5.53): npm resolves
      # version ranges afresh for a tarball, npm ci in the package follows the shrinkwrap.
      if (pkg/"npm-shrinkwrap.json").exist?
        system "npm", "ci", "--omit=dev", "--ignore-scripts", "--no-fund", "--no-audit"
      end
      # The one dependency script tsm needs: node-pty's (prebuilt binary, spawn-helper).
      system "npm", "rebuild", "node-pty", "--no-fund", "--no-audit"
      # tsm's own postinstall (spawn-helper +x; never fails).
      system formula_opt_bin("node")/"node", "scripts/postinstall.mjs"
    end
    # node-pty ships prebuilt binaries for every platform; Windows' alone are 58 MB.
    (pkg/"node_modules/node-pty/prebuilds").glob("*").each do |d|
      rm_r d unless d.basename.to_s.start_with?("darwin-")
    end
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
