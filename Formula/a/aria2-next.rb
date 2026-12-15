class Aria2Next < Formula
  desc "Redefining the next generation of aria2"
  homepage "https://github.com/AnInsomniacy/aria2-next"
  url "https://github.com/AnInsomniacy/aria2-next.git",
      tag:      "v3.1.5",
      revision: "86d0a1b18eb0637bf299ac45b37952b34ddff038"
  license "GPL-2.0-or-later"
  head "https://github.com/AnInsomniacy/aria2-next.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "528e61cb41b99756e26b6888fb9da30ab12973a55290e993e21c4fd4b52649d4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "73f70a206bbe58af2322dee0607efb0a99c22afa1ca0b5a6e95f289339c3587f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a6cafd1890d887845c78c2e67dcb4502c7907fb3a454cba79fe2121cf06f305"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c09f0085f475cca9b6dfaa709ef8aa8e07b782bccffd29f3d7566d29513dcd05"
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
