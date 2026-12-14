class CleanNodeModules < Formula
  desc "Find and remove stale node_modules folders (dry-run by default)"
  homepage "https://github.com/Nexion-Labs/clean-node-modules"
  url "https://github.com/Nexion-Labs/clean-node-modules/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "0019dfc4b32d63c1392aa264aed2253c1e0c2fb09216f8e2cc269bbfb8bb49b5"
  license "MIT"

  def install
    bin.install "clean-node-modules.sh" => "clean-node-modules"
  end

  test do
    system "#{bin}/clean-node-modules", Dir.pwd, "60"
  end
end