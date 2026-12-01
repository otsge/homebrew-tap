class PiaWgConfig < Formula
  desc "Wireguard config generator for Private Internet Access"
  homepage "https://github.com/kylegrantlucas/pia-wg-config"
  url "https://github.com/kylegrantlucas/pia-wg-config.git",
      branch:   "modernize/go-1.27",
      revision: "6de035bc52945ba17d10c71955b1c234988d651d"
  version "1.1.1-4-g6de035b"
  license "MIT"
  head "https://github.com/kylegrantlucas/pia-wg-config.git", branch: "main"

  depends_on "go" => :build
  depends_on :macos

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    piawgconfig_version = Utils.safe_popen_read("git", "describe", "--tags", "--dirty").chomp
    ldflags = %W[
      -s -w
      -X main.version=#{piawgconfig_version}
    ]
    system "go", "build", "-trimpath", *std_go_args(ldflags:), "-o", bin/"pia-wg-config", "."
  end

  test do
    assert_predicate bin/"pia-wg-config", :executable?
  end
end
