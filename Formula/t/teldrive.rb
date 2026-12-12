class Teldrive < Formula
  desc "Organizer for your telegram files"
  homepage "https://github.com/tgdrive/teldrive"
  url "https://github.com/tgdrive/teldrive.git",
        tag:      "2.0.18",
        revision: "bc927ab27d39ce97a11462b5d36a4ede272e8ba8"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "d3c2bbc86c93e060c1748eb171c48af26ba0d5d3b492d1d141274a13af3f0a1c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6373ef880ed317cf42903bac4e3361ef0380ae47281c646f20f002f22b5f8dc5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e0d4d6080912a305e1c5214693fcb5287b8f0d88586a2cd7e64e7852fb7e4773"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7745cc6fb3c80095d8175dd92bd9e5a9b0550e4522d27b49cbcda1a7f5f4c84a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7a68fb0c337eccda6c70d1a858135580bcacd9570221c28e702b3b2abf7afd9c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "54a7d6146be10a37077bc30ebb94e9dbb705cd814327b43ad8afb1afc84bb460"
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
