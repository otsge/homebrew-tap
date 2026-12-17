class SpeedtestGo < Formula
  desc "CLI and Go API to Test Internet Speed using speedtest.net"
  homepage "https://github.com/showwin/speedtest-go"
  url "https://github.com/showwin/speedtest-go.git",
        tag:      "v1.8.3",
        revision: "df849caf7af00477d70f8b2978308474b7f68093"
  license "MIT"
  head "https://github.com/showwin/speedtest-go.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "30609ba59022df0670b1c12209e4333a3f754f0e71f29d25ec84f9eb0360ffaf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8a417595d5df3e079a2b5f3a6c5e27879d6053d4aa0139678f4df4b8cbea2a74"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ce8ed8318c8a520cfcb10c5c02ce0bf6fe31c6d147fc57932baabb48de21714e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c41260170906890fca903196de8f2265b4e02a9156bb9747710e05bc428edb83"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "55b03831bd7ac203d55797043f1eb0ab966e2fc67deeae2f49e20ea39880496a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f9d0a0a420ada00f52e6af0b315b54a84fcc1668d91ac567aef01488db106acd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X main.commit=#{Utils.git_short_head}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"speedtest-go")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/speedtest-go --version 2>&1")

    assert_match "Available city labels", shell_output("#{bin}/speedtest-go --city-list").to_s
  end
end
