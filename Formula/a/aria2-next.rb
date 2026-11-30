class Aria2Next < Formula
  desc "Redefining the next generation of aria2"
  homepage "https://github.com/AnInsomniacy/aria2-next"
  url "https://github.com/AnInsomniacy/aria2-next.git",
      tag:      "v3.1.3",
      revision: "8b05105a94f713b1668752dba1c80ee0861777ec"
  license "GPL-2.0-or-later"
  head "https://github.com/AnInsomniacy/aria2-next.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "9db7625a78d771e86205328c10205f780479cefb5a8de752c78f9e1bc879dd50"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb2804a4f3bcdc1565c74192bd94b5a36085590cdad20ff49edd426c42a2ccdc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ba24bb874db7ad08fb42ac2aa207981fcf72316f940ee90cc6a252f1fc40a48"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "13a5c4c534088bcf2c8034db1b7f2048e8cddca1eb9d38a128ffb3ac090d22db"
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on :macos

  uses_from_macos "perl" => :build

  allow_network_access! :build

  def install
    target_processor = Hardware::CPU.intel? ? "x86_64" : "arm64"
    ENV["TARGET_PROCESSOR"] = target_processor.to_s

    system "./packaging/scripts/build-release", "macos"
    bin.install "build/release/aria2-next"
  end

  test do
    system bin/"aria2-next", "-v"
  end
end
