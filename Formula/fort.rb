class Fort < Formula
  desc "Policy and authentication API for Vault secret operations"
  homepage "https://github.com/Aureuma/fort"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.11.0/fort_1.11.0_darwin_arm64.tar.gz"
      sha256 "717b53f2a8cf56ad5bf47dbaf80101651d202e758dfdbd9250bb30da724d0edf"
    else
      url "https://github.com/Aureuma/fort/releases/download/v1.11.0/fort_1.11.0_darwin_amd64.tar.gz"
      sha256 "ea6a1b3976c9d565ef1e4daba9490fcfa1b380a181dd9a8b62101e3af58747b3"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.11.0/fort_1.11.0_linux_arm64.tar.gz"
      sha256 "e8c81527c572d56af388c90d1712f891fdefb289f6531deae0775183652e2246"
    elsif Hardware::CPU.intel?
      url "https://github.com/Aureuma/fort/releases/download/v1.11.0/fort_1.11.0_linux_amd64.tar.gz"
      sha256 "08f13df9e0a206493d1e6222c67a7635a1a7f546b75b96f70d99466b8b91559b"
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
