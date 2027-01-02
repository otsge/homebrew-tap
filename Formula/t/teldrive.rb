class Teldrive < Formula
  desc "Organizer for your telegram files"
  homepage "https://github.com/tgdrive/teldrive"
  url "https://github.com/tgdrive/teldrive.git",
        tag:      "2.0.22",
        revision: "a30e8bba7c5e15ecfe03bb2b6673d9a0a4253700"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "10b99df7456c024f15276f9454b65c1fd446fd12c6327b745b1929cf34557198"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f5ae8706150892c24945cb4e1bb252675d3630a96778cc3847756f71be20d4db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6a2944c1c1db74abfdf9fb1ca20801b58b4e2af6e4ca34cf4a6b4853606b844"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5032570e3d833d5120259fca81f5f8cd045b263c0954df3623bc4699b403c081"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9d69b18b79a2ace948492c2a8395747f8fb5c89a1c0e74aa475accd5946ccbd1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3afb60960f61a5d7fa206ae6cd90d12137e1de9f372d5646940cbfca23800b0f"
  end

  depends_on "bun" => :build
  depends_on "go" => :build

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -s -w
      -X main.version=#{version}
      -X main.commit=#{Utils.git_head}
      -X main.date=#{time.iso8601}
    ]
    system "bun", "ci", "--cwd", "ui"
    system "bun", "run", "--cwd", "ui", "build"
    system "go", "build", "-trimpath", *std_go_args(ldflags:), "./cmd/teldrive"

    generate_completions_from_executable(bin/"teldrive", shell_parameter_format: :cobra)
  end

  test do
    system bin/"teldrive", "version"
  end
end
