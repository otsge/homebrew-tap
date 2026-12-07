class Teldrive < Formula
  desc "Organizer for your telegram files"
  homepage "https://github.com/tgdrive/teldrive"
  url "https://github.com/tgdrive/teldrive.git",
        tag:      "2.0.17",
        revision: "241c380af12d73b290254869d4f899675c12c3fc"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "c519f4e6d480e4bb22f633f8941e14357dfa9e5745a5cd2304d32de8c3761550"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f40f5c175829809b9f9c6c9047f1575a51cd7fe2d99bb83f58f5f3e1339ef72d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "00e416220cb5402d78b627e7e841eaf0dab223a5a27615a32c4b14bc3c5240dd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c0271b515900220a0e2269c5c995318cdd87a7756f935291fd3453b28d01dba"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4ca9b84d37b0de7ab7c332748ee7bd536ecab8173a471d547c811f37d11f8185"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f8ef83eda173c30adfa91813d474b829f8438e1b0bb4e122e6920097e8c10744"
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
