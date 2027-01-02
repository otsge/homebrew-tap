class Forgejo < Formula
  desc "Self-hosted lightweight software forge"
  homepage "https://forgejo.org/"
  url "https://codeberg.org/forgejo/forgejo/releases/download/v17.0.5/forgejo-src-17.0.5.tar.gz"
  sha256 "aa6c032454423cd4d462b5e76ad019903ba0c8ef0beee242a1db1fa3df34c7aa"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/forgejo/forgejo.git", branch: "forgejo"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "9703129072b15e80bba014639822c636d33457b1c045d253bcbba4e3a9fe65bf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0a62581ec44fbf314f41336fc477cb455c747cdeb645618d5e4a6fa0742b28d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be5a3f01f4f54b88cb4980f96d9acd5d790b8aaae3e0ad27c9b368c05e94bdc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7a85531653b2fbdf7fba8eb5eb336e3e9151e88cfcc1dc87e54a03eaf8fd6eb6"
    sha256 cellar: :any,                 arm64_linux:       "51f63eb745c02e260207da0b9b49091f7e00cb5cb15928e16fa91897a02f6d77"
    sha256 cellar: :any,                 x86_64_linux:      "de35ad18a14654f09ae77f4144e07980048dbd770f18203f509344ea96623400"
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
