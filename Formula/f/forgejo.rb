class Forgejo < Formula
  desc "Self-hosted lightweight software forge"
  homepage "https://forgejo.org/"
  url "https://codeberg.org/forgejo/forgejo/releases/download/v17.0.4/forgejo-src-17.0.4.tar.gz"
  sha256 "b9161e550ac0e361e318f76381d98c53cc42a051e88d64a5a3e11be805eee78c"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/forgejo/forgejo.git", branch: "forgejo"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "05b7b73f1710fe30f1a8bcc636459a886ee4498ddcdfd6388d53057b003a6939"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d68b27a2ef800fbcb0666e6cdc580aa462293e0315d0626effe9626ed22a1bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5c4d3273b90bc39cb262384a1f24e7406a0862a1bc913ed806d0422741a4c9f6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0852316f28c5cdb0989645f81bccd26602e0a4ff80d2a729541c331d67602e92"
    sha256 cellar: :any,                 arm64_linux:       "6c50b8a61774168bd3b536345d96e9b44df899a58c395f09fe66fa0af0701c5b"
    sha256 cellar: :any,                 x86_64_linux:      "43edc370a1ece9988572c1f68921730002031240270f0660e03f5d015a6251bc"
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
