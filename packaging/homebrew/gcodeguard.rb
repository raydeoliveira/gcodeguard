class Gcodeguard < Formula
  desc "Preflight check for 3D-printer G-code files, with an MCP server"
  homepage "https://github.com/raydeoliveira/gcodeguard"
  version "0.1.1"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.1/gcodeguard-0.1.1-macos-arm64.tar.gz"
      sha256 "ae9d84945a52af3e69b0e8afcfc8c5fbd52eed0f99889e90463512cfe129fb21"
    end
    on_intel do
      url "https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.1/gcodeguard-0.1.1-macos-x86_64.tar.gz"
      sha256 "a0e152100ef4175050f561c4234c597643d89c8843e367cc2983108e29a2fbdc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.1/gcodeguard-0.1.1-linux-arm64.tar.gz"
      sha256 "6df8bc8c5d26143c0c97a684a7ce2c7221026722b09772dd8f1b0f9cac1c9a9b"
    end
    on_intel do
      url "https://github.com/raydeoliveira/gcodeguard/releases/download/v0.1.1/gcodeguard-0.1.1-linux-x86_64.tar.gz"
      sha256 "bc83c4b2f5b1a0cfdc103567fbe9cf95a175b2fbbb2de38cd456254fffd215ca"
    end
  end

  def install
    bin.install "gcodeguard"
    doc.install "README.md", "LICENSE", "COMMERCIAL_LICENSE.md", "SECURITY.md", "SKILL.md", "CHANGELOG.md"
    pkgshare.install "examples", "mcp-configs.json"
  end

  test do
    assert_match "gcodeguard 0.1.1", shell_output("#{bin}/gcodeguard --version")
    assert_match "\"rule_count\":51", shell_output("#{bin}/gcodeguard --describe")
    example = pkgshare/"examples/wrong-printer.gcode"
    assert_match "\"verdict\":\"warn\"", shell_output("#{bin}/gcodeguard check #{example} --json")
    failing = shell_output("#{bin}/gcodeguard check #{example} --machine ender3 --json", 1)
    assert_match "MOVE_OUTSIDE_TRAVEL", failing
  end
end
