class Fort < Formula
  desc "Policy and authentication API for Vault secret operations"
  homepage "https://github.com/Aureuma/fort"
  license "AGPL-3.0-only"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.12.0/fort_1.12.0_darwin_arm64.tar.gz"
      sha256 "126c76db9b7457940addaef50134064c7822c8eb949c690ea1d06f67f5f52714"
    else
      url "https://github.com/Aureuma/fort/releases/download/v1.12.0/fort_1.12.0_darwin_amd64.tar.gz"
      sha256 "2184db42e50fe3be3c4ea9a8efd4475646ce82bb77d36a19a7a4acb84ca210b2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/Aureuma/fort/releases/download/v1.12.0/fort_1.12.0_linux_arm64.tar.gz"
      sha256 "822651436493963edadfdbb730357178395ec9bbdd93e560ae32a42bcb11143b"
    elsif Hardware::CPU.intel?
      url "https://github.com/Aureuma/fort/releases/download/v1.12.0/fort_1.12.0_linux_amd64.tar.gz"
      sha256 "6a5555fb7322ea5af4314cb8fca6a9ffa3bc75526feac2f83536813029068457"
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
