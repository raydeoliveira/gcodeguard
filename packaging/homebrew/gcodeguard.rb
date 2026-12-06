class Gcodeguard < Formula
  desc "Preflight check for 3D-printer G-code files, with an MCP server"
  homepage "https://github.com/raydeoliveira/gcodeguard"
  version "0.1.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.0/gcodeguard-0.1.0-macos-arm64.tar.gz"
      sha256 "c25df065df52a95ac791ea9053d0c72616c10c97760dc8ab05693a8a8a392484"
    end
    on_intel do
      url "https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.0/gcodeguard-0.1.0-macos-x86_64.tar.gz"
      sha256 "a7e8c46934f106df1a3be9a5974ffc8475f28ee418c9cb0e711395bb18c22053"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.0/gcodeguard-0.1.0-linux-arm64.tar.gz"
      sha256 "37c1d9a61601072651dedbdd588c1f20712b6808fe3163e2fe69567295631986"
    end
    on_intel do
      url "https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.0/gcodeguard-0.1.0-linux-x86_64.tar.gz"
      sha256 "93df915b74882bc93e1e63484f071685d58209b144db4b6e8cd0150496f0bc30"
    end
  end

  def install
    bin.install "gcodeguard"
    doc.install "README.md", "LICENSE", "COMMERCIAL_LICENSE.md", "SECURITY.md", "SKILL.md", "CHANGELOG.md"
    pkgshare.install "examples", "mcp-configs.json"
  end

  test do
    assert_match "gcodeguard 0.1.0", shell_output("#{bin}/gcodeguard --version")
    assert_match "\"rule_count\":51", shell_output("#{bin}/gcodeguard --describe")
    example = pkgshare/"examples/wrong-printer.gcode"
    assert_match "\"verdict\":\"warn\"", shell_output("#{bin}/gcodeguard check #{example} --json")
    failing = shell_output("#{bin}/gcodeguard check #{example} --machine ender3 --json", 1)
    assert_match "MOVE_OUTSIDE_TRAVEL", failing
  end
end
