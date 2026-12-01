class Fort < Formula
  desc "Policy and authentication API for Vault secret operations"
  homepage "https://github.com/Aureuma/fort"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.8.0/fort_1.8.0_darwin_arm64.tar.gz"
      sha256 "e8067e76085b68a3588b6a9e1a973f951f2e0b4f49a312d9eb8fb829d711eeaf"
    else
      url "https://github.com/Aureuma/fort/releases/download/v1.8.0/fort_1.8.0_darwin_amd64.tar.gz"
      sha256 "ea67d1dbdc1657f5d28db3ebb7cd6c675f39e87167dba34e6395ece71b399cc0"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.8.0/fort_1.8.0_linux_arm64.tar.gz"
      sha256 "5caad5caaf0a3e2a3ae27b5b3b7a80e93439799806ab9504a8e31baca2845166"
    elsif Hardware::CPU.intel?
      url "https://github.com/Aureuma/fort/releases/download/v1.8.0/fort_1.8.0_linux_amd64.tar.gz"
      sha256 "5c02de416aab083326e79236479a3ff06fcf1c92905ab555b2141ffbba1f0eb0"
    end
  end

  def install
    stage = buildpath/"fort-stage"
    stage.mkpath
    system "tar", "-xzf", cached_download, "-C", stage

    ["fort", "fortd", "fort-agent"].each do |name|
      binary = Dir["#{stage}/fort_*/#{name}"].first
      binary = (stage/name).to_s if binary.nil? && (stage/name).exist?
      raise "#{name} binary not found in release archive" if binary.blank?

      bin.install binary => name
      chmod 0755, bin/name
    end
  end

  test do
    output = shell_output("#{bin}/fort version")
    assert_match version.to_s, output
    assert_predicate bin/"fortd", :executable?, "fortd was not installed"
    assert_predicate bin/"fort-agent", :executable?, "fort-agent was not installed"
  end
end
