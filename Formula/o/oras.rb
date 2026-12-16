class Oras < Formula
  desc "OCI Registry As Storage"
  homepage "https://oras.land"
  url "https://github.com/oras-project/oras.git",
        tag:      "v1.5.0",
        revision: "85bcd54c913eacf63fee3fd559252d2f5a3211b6"
  license "Apache-2.0"
  head "https://github.com/oras-project/oras.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "bbd7a3619347168ab6a000d4dd8b3e4d796e55f31b9c7db3e3fe44a899ef0b59"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dc3b2d1f2b7f49b538935a6f566d9c12318e44afdcadd4c85c0eafdf1ad3e4b1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "58264930bcb6176dbd0e05a72deda66c2fc9836f46437db17468f6e1b15b5da3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d28a90db813002b9d1927288fe34fc9d3c14861625d622b8b914b64d6bf6fea3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "442a2c702c5e9a3d44e5735bdc44caaf896d10045a54d7b562b18fdfc460b5dc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5f9248c70a0cc06296b80aca5094a0bdf042ccf8e5bb0b9dd50033400468ee4a"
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
