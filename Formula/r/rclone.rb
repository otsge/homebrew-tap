class Rclone < Formula
  desc "Rsync for cloud storage"
  homepage "https://rclone.org/"
  url "https://github.com/rclone/rclone/archive/refs/tags/v1.76.1.tar.gz"
  sha256 "5fc4291ed3323bf39ea073b030b02afecf0b016d9e465b66d59f03781877cdaf"
  license "MIT"
  head "https://github.com/rclone/rclone.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "756eebb042df8e526570b2cd867b2a56a087d89255edbd8fa93455f4fa6b09b3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2d7c4ec6b12bd0239cdd0f4b954e6cd793bf2c3a1ef777bae50580eb0e18282c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "924d84062165992432432012edf8a241d2e11e9debe5fac63797fe36e3bfdc52"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4369226a85bd996506bf0b8be9f1c00e29cea8b59b025bed7b5f204da101c59d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6a78be02840da5f49ce2010743a43e2f6f48f0ffed43d3e461bc61bd8138712a"
    sha256 cellar: :any,                 x86_64_linux:      "e690eb76bd0acddbb5381fa1fbdc7b9884f56a07ab249899eaff6173b5d326df"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "libfuse@2"
  end

  def install
    ENV["GOPATH"] = prefix.to_s
    ENV["GOBIN"] = bin.to_s
    ENV["GOMODCACHE"] = buildpath/".brew_home/go_mod_cache/pkg/mod"

    if OS.mac?
      fuse_prefix = Pathname("/usr/local/lib")
      fuse_pc = fuse_prefix/"pkgconfig/fuse.pc"

      unless fuse_pc.exist?
        odie <<~EOS
          FUSE was not found.

          Install FUSE first with either:
            fuse-t:  brew install --cask 'otsge/keg/fuse-t'
            macfuse: brew install --cask 'macfuse'
          Expected pkg-config file:
            #{fuse_pc}
        EOS
      end
    end

    cd "cmd/genautocomplete" do
      inreplace "genautocomplete_bash.go", "if len(args) > 0 ", "if len(args) >= 0 "
      inreplace "genautocomplete_bash.go", 'if args[0] == "-" ', 'if len(args) == 0 || args[0] == "-" '
      inreplace "genautocomplete_fish.go", "if len(args) > 0 ", "if len(args) >= 0 "
      inreplace "genautocomplete_fish.go", 'if args[0] == "-" ', 'if len(args) == 0 || args[0] == "-" '
      inreplace "genautocomplete_zsh.go", "if len(args) > 0 ", "if len(args) >= 0 "
      inreplace "genautocomplete_zsh.go", 'if args[0] == "-" ', 'if len(args) == 0 || args[0] == "-" '
    end

    system "make", "GOTAGS=cmount"
    man1.install "rclone.1"

    generate_completions_from_executable(bin/"rclone", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"file1.txt").write "Test!"
    system bin/"rclone", "copy", testpath/"file1.txt", testpath/"dist"
    assert_match File.read(testpath/"file1.txt"), File.read(testpath/"dist/file1.txt")
  end
end
