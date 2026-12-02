class Oras < Formula
  desc "OCI Registry As Storage"
  homepage "https://oras.land"
  url "https://github.com/oras-project/oras.git",
        tag:      "v1.4.0",
        revision: "fdeb304ddeeb29f6cc9200457b8775908471c3ad"
  license "Apache-2.0"
  head "https://github.com/oras-project/oras.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "f543f8cf3a64063d3184ccd9aa2d70d40901c4ba3c9a89aae089558d198d2e43"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2798c8f95fd35a7851a4d3e6a1c14b1a6c2ffaefbcee232dcee112b76dc6b574"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89639a7f3216221d9fa2156a056dde8884560543cdeaa16f6f4e68814317e657"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0317bfb527705f620a2e92bcf41cd9297297a77cd026e8ed0f85c652c6440250"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "49ac6fb36151919be22ac13eea9028b173d7a5b9002ba6a9bcbc047891d8c157"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "29571e672ebbb163b816807f23ba42e01a6550b637858c16afb2e7703b3d550d"
  end

  depends_on "go" => :build

  # `test do` block binds a local port
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X oras.land/oras/internal/version.BuildMetadata=
      -X oras.land/oras/internal/version.GitCommit=#{Utils.git_head}
      -X oras.land/oras/internal/version.GitTreeState=clean
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/oras"

    generate_completions_from_executable(bin/"oras", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    contents = <<~JSON
      {
        "key": "value",
        "this is": "a test"
      }
    JSON
    (testpath/"test.json").write(contents)

    # Although it might not make much sense passing the JSON as both manifest and payload,
    # it helps make the test consistent as the error can randomly switch between either hash
    output = shell_output("#{bin}/oras push localhost:#{port}/test-artifact:v1 " \
                          "--config test.json:application/vnd.homebrew.test.config.v1+json " \
                          "./test.json 2>&1", 1)
    assert_match "#{port}: connect: connection refused", output
  end
end
