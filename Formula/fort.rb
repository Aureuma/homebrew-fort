class Fort < Formula
  desc "Policy and authentication API for Vault secret operations"
  homepage "https://github.com/Aureuma/fort"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.9.0/fort_1.9.0_darwin_arm64.tar.gz"
      sha256 "70d8bc4a653af260ce6ab334744f6bdf7615e0981b216b58de6cc89f1333a3fc"
    else
      url "https://github.com/Aureuma/fort/releases/download/v1.9.0/fort_1.9.0_darwin_amd64.tar.gz"
      sha256 "0aad76386cc80c932333ac0c331d398e55c707b141911822828344163c2f338a"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.9.0/fort_1.9.0_linux_arm64.tar.gz"
      sha256 "9e84ad57d812ba2e067f5263226eaafc4e6b5226d751ef9c9504d471f2b72ca8"
    elsif Hardware::CPU.intel?
      url "https://github.com/Aureuma/fort/releases/download/v1.9.0/fort_1.9.0_linux_amd64.tar.gz"
      sha256 "029a2090397feddd75f56c00280748158d5057636c7db0f7b016667884340dfa"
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
