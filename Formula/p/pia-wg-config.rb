class PiaWgConfig < Formula
  desc "Wireguard config generator for Private Internet Access"
  homepage "https://github.com/kylegrantlucas/pia-wg-config"
  url "https://github.com/kylegrantlucas/pia-wg-config.git",
      branch:   "modernize/go-1.27",
      revision: "6de035bc52945ba17d10c71955b1c234988d651d"
  version "1.1.1-4-g6de035b"
  license "MIT"
  head "https://github.com/kylegrantlucas/pia-wg-config.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "baeb593e22c882f81ba09765e5300cd87ca23904a000514b6a2642e807ed20fd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "630304540ec0ac1d15a09e1932dcec8115b71a3ad74d198101ad2d54c8576b63"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "090a0858921891b9465a08498d0e1c8ddbf9e7eff93fc8b9b8141751d3a5d074"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "263fcc3042c8e943d4359cc7154ce7d766d5388f82f729db75989dbc20d04649"
  end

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
