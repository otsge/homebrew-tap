class Aria2Next < Formula
  desc "Redefining the next generation of aria2"
  homepage "https://github.com/AnInsomniacy/aria2-next"
  url "https://github.com/AnInsomniacy/aria2-next.git",
      tag:      "v3.1.4",
      revision: "05652c40f23fc0f26457e027ec7edbf04274aaf7"
  license "GPL-2.0-or-later"
  head "https://github.com/AnInsomniacy/aria2-next.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "6a69c925f8d81175c26ee2ae0c33937ccbea942f6594b386a541503e691a55dc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f7463a034ef1c150ec48914e7c1bc11890c625b718449d9e5f365796876077dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44c78159c303bd1b5ec89fd9b3a2b42e83ff7daab7084b4ed9b0baf853a132b4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59edf6b3c31c68e9d22ca9c127fb44c3bcc593f99fa2eac2ec8251ad97084da6"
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
