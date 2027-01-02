class Teldrive < Formula
  desc "Organizer for your telegram files"
  homepage "https://github.com/tgdrive/teldrive"
  url "https://github.com/tgdrive/teldrive.git",
        tag:      "2.0.22",
        revision: "a30e8bba7c5e15ecfe03bb2b6673d9a0a4253700"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "b3989d3306829d413cfce8c6cab062f2999b2587ba6dbdab04857e6d61a1c09f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3d076fe20a5f621bfae1de92b8aef821a32afa678e90cb9a45217fcf8a559a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e286e4d13bc63f8c0bdf1b6ded33d282c3d7495bcbc3969cbe08eb5cd3e5b5b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "08511731b68a30d677cad9540284c8cd858c957df30d9d2828c22e595deaf5df"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "db6d34e940f040febac2a43e27e6119e0f2bb2dbe3e44ae774f12542d9cc9d85"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e7fdafd69ff04da94df35e30ecbc516eea860cfef78dd2384d591d7a55550699"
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
