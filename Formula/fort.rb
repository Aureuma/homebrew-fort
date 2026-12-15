class Fort < Formula
  desc "Policy and authentication API for Vault secret operations"
  homepage "https://github.com/Aureuma/fort"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.10.0/fort_1.10.0_darwin_arm64.tar.gz"
      sha256 "3a4191f5c2a87031254027edd209a5f70035630a17cab471d05c916d1e3c5198"
    else
      url "https://github.com/Aureuma/fort/releases/download/v1.10.0/fort_1.10.0_darwin_amd64.tar.gz"
      sha256 "173175755fc60246579287006bb404b82b5984b6b92e944eaed65ca95804de91"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.10.0/fort_1.10.0_linux_arm64.tar.gz"
      sha256 "9b1893ad8ed0a39690c7421d776b923ec33b0ef69663cc0fc47cabe9c7b9a289"
    elsif Hardware::CPU.intel?
      url "https://github.com/Aureuma/fort/releases/download/v1.10.0/fort_1.10.0_linux_amd64.tar.gz"
      sha256 "8a246d8c796e5bea59e315f2f813ebd9f0e2e2ddaf6df5d86be5a83c2099597e"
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
