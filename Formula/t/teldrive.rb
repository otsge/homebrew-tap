class Teldrive < Formula
  desc "Organizer for your telegram files"
  homepage "https://github.com/tgdrive/teldrive"
  url "https://github.com/tgdrive/teldrive.git",
        tag:      "2.0.16",
        revision: "83d7c942a52ea3dc65f98ed79869d6d0c1af40ce"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "7b0b485c0a38ff64c191458b009217d00526df961de324fdcc740815cf9211f7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d7326800cf468880efb03fca92d9133607565fcbf590e8a117725e3d59198b9b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cba60ce056816e584597cc0589475f50ca862453640a64f43e776f1145743ee2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "385a2705a4ecc93d35f4690f93ca954c99742284e211c3c6944f1395fbabe600"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "800977079da9ddde9954caabb1fb9eff7fe06a9ee6bec0c86cd05cdd3d280ac0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f8c835c7feb5331888226045e0538ae949c5a458a0dc9553425461e2c333a07d"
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
