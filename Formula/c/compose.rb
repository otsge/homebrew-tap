class Compose < Formula
  desc "Docker compose like plugin, for Apple containers"
  homepage "https://compose.andon.dev/"
  url "https://github.com/andrew-waters/compose.git",
      tag:      "0.9.0",
      revision: "0ed6aa4caef2990b329e542fc319d4e3471086cc"
  license "MIT"
  head "https://github.com/andrew-waters/compose.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    rebuild 1
    manifest_sha256 "43729497337544b5f92598f7ab3e07d81c54b3694995dcb79bbf6fd17a02718b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0de36d202a99bc653a497204b7efff750ac9638bec84bca286a09f32d4ef1812"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d95ca6dbb2ce5660ff83f224a56883aecda7f5db1fc3ad8607a5ac2ace34579"
  end

  depends_on xcode: ["26.0", :build]
  depends_on arch: :arm64
  depends_on macos: :tahoe

  uses_from_macos "swift" => :build

  deny_network_access!

  def fetch
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "make", "stamp"
    system "swift", "build", "--product", "compose", *std_swift_args

    plugin_dir = libexec/"container-plugins/compose"

    (plugin_dir/"bin").install buildpath/".build/release/compose"
    plugin_dir.install buildpath/".build/config.toml"
  end

  post_install_steps do
    mkdir_p "libexec/container-plugins", base: :homebrew_prefix
    symlink "libexec/container-plugins/compose", "libexec/container-plugins/compose",
            source_base: :opt_prefix, target_base: :homebrew_prefix,
            overwrite: true, remove_on_uninstall: true
  end

  test do
    assert_predicate libexec/"container-plugins/compose/bin/compose", :executable?
  end
end
