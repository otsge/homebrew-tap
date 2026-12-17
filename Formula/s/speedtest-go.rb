class SpeedtestGo < Formula
  desc "CLI and Go API to Test Internet Speed using speedtest.net"
  homepage "https://github.com/showwin/speedtest-go"
  url "https://github.com/showwin/speedtest-go.git",
        tag:      "v1.8.3",
        revision: "df849caf7af00477d70f8b2978308474b7f68093"
  license "MIT"
  head "https://github.com/showwin/speedtest-go.git", branch: "master"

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
