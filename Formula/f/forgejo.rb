class Forgejo < Formula
  desc "Self-hosted lightweight software forge"
  homepage "https://forgejo.org/"
  url "https://codeberg.org/forgejo/forgejo/releases/download/v17.0.3/forgejo-src-17.0.3.tar.gz"
  sha256 "0d280c62a81afe013526093d5189e343453b983493374f9f6f10d820115ebdda"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/forgejo/forgejo.git", branch: "forgejo"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "2e852f0da130b5bcf3bdeca294f989a2d506e0446e37650ef7e7551d30d05cfd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bbb1d1c5a1323576f6d1b919a3be518c724f4676a708cb85d65b6fa1b9cb60ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "da78735e12af0f98d6f6be089d3179d130e536c1dbcf9a0fb149156ad0ce676b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5482954786c968153df154cdf4ee82893f9e254b2fafe89d1a30fbb669703f89"
    sha256 cellar: :any,                 arm64_linux:       "dc015d201a2c613119938fcb624fc260eccb8883419b6366921ff77cf152710e"
    sha256 cellar: :any,                 x86_64_linux:      "8c149008ba06449c2676d94d3eefce778bccc6f07143dc45bdeb0378c01c6c8c"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  uses_from_macos "sqlite"

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    ENV["TAGS"] = "bindata timetzdata sqlite sqlite_unlock_notify"
    system "make", "build"
    system "go", "build", "contrib/environment-to-ini/environment-to-ini.go"
    bin.install "gitea" => "forgejo"
    bin.install "environment-to-ini"

    generate_completions_from_executable(bin/"forgejo", "completion")
    # powershell completion uses "pwsh" as the shell name
    # instead of the usual "powershell" used by generate_completions_from_executable
    (pwsh_completion/"forgejo").write Utils.safe_popen_read({ "SHELL" => "pwsh" }, bin/"forgejo",
                                                            "completion", "pwsh")
  end

  service do
    run [opt_bin/"forgejo", "web", "--work-path", var/"forgejo"]
    keep_alive true
    log_path var/"log/forgejo.log"
    error_log_path var/"log/forgejo.log"
  end

  test do
    if OS.mac?
      ENV["FORGEJO_WORK_DIR"] = testpath
      port = free_port

      with_test_process(bin/"forgejo", "web", "--port", port.to_s, "--install-port", port.to_s) do
        output = shell_output("curl --silent --retry 5 --retry-connrefused http://localhost:#{port}/api/settings/api")
        assert_match "Go to default page", output

        output = shell_output("curl --silent http://localhost:#{port}/")
        assert_match "Installation - Forgejo: Beyond coding. We Forge.", output

        assert_match version.to_s, shell_output("#{bin}/forgejo -v")
      end
    else
      assert_predicate bin/"forgejo", :executable?
    end
  end
end
