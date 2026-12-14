class Teldrive < Formula
  desc "Organizer for your telegram files"
  homepage "https://github.com/tgdrive/teldrive"
  url "https://github.com/tgdrive/teldrive.git",
        tag:      "2.0.19",
        revision: "642125107616fd6a18a0caa45bebcaf1ae6aec3a"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "1cd9978f221b6cef87d69bfe70232d63b78606a1c8edc288690b0684ce85c134"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d3ed492ebbb4bda28ac596ed0b127b7122fb6a494036b17df020ec7e4bd4a062"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5121bf0f762533211cf06400d01537a39b88746816164176fee653d028ac9905"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eca5c8abf96da0f2e2a7cfa1423ee299b9acd54f7db1af9245da73ce023492b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cf7c3fba3614c57e7fab12eb4c6150c64681e1d73be4cca809e3569216bf20fb"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "209e7accaa2f60ba5919ecdcc261b04ccc199903f711447593ff4d347082f3b9"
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
