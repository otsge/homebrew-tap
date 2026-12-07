class Teldrive < Formula
  desc "Organizer for your telegram files"
  homepage "https://github.com/tgdrive/teldrive"
  url "https://github.com/tgdrive/teldrive.git",
        tag:      "2.0.17",
        revision: "241c380af12d73b290254869d4f899675c12c3fc"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "b058da7a1683d055e9de0f8484409341ca5c4ab9eaf3d355e7725964911e65ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b1ecf993b2c3fa2a282d674a60bea170e1d96ba40216c25726e3d54f6ad2e74"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea72765b14ffac4a278a89e48f7cb8803ce55c5e52b1811d0b00220f44f63236"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2c93accb626ce0b4aef9ab224075746ca61bd30717a1b07bfbda26160accd53e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cccbec510280080fd12b2742ee4c22a5f066201f8811c725c8160097ed0182db"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5cd6d5526cc3c85c18dfc2a690e6f71a79ade6a55cc327057b3c94825826c4b1"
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
