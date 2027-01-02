class VdfCli < Formula
  desc "Command-line interface for Video Duplicate Finder"
  homepage "https://github.com/0x90d/videoduplicatefinder"
  url "https://github.com/0x90d/videoduplicatefinder.git",
      tag:      "v4.2.1",
      revision: "8e41d583c3c664f042bd9a36d41931909677465b"
  license "CPL-1.0"
  head "https://github.com/0x90d/videoduplicatefinder.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "dcab5d9dfec4416206e92cddff6a9ceba3794c5acbcff658443178ae31257e9f"
    sha256 cellar: :any, arm64_golden_gate: "7883a63562ca8bc0a6c6e31b0e898430026babb21c2f59eca4cfdfa7a7084c00"
    sha256 cellar: :any, arm64_tahoe:       "3719452075a7717820535d56e9ca09144facc2037587d6928c8bed475521d89d"
    sha256 cellar: :any, arm64_sequoia:     "92bb48a452097aeb04db7fdeebca6222405056c6afe9b70d628d37e0f85ef600"
  end

  depends_on "dotnet" => :build
  depends_on "brotli"
  depends_on "ffmpeg"
  depends_on :macos
  depends_on "openssl@4"
  depends_on "zstd"

  def install
    dotnet = Formula["dotnet"]
    ENV["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1"

    inreplace "VDF.Core/Utils/Coreutils.cs", "if (!I", "// if (!I"
    inreplace "VDF.Core/Utils/CoreUtils.cs", /return CurrentFolder/, "// return CurrentFolder"
    inreplace "VDF.Core/Utils/CoreUtils.cs", /"Library", "Application Support"/, "\".local\", \"state\""
    inreplace "VDF.Core/Utils/Logger.cs", /CoreUtils.CurrentFolder/, "\"/tmp\""
    inreplace "VDF.Core/Utils/Logger.cs", "log.txt", "vdf-log.txt"

    args = %W[
      -c Release
      -r osx-arm64
      -o outputCLI
      -p:PublishAot=true
      -p:DebugType=None
      -p:VersionPrefix=#{version}
      -f net#{dotnet.version.major_minor}
      --use-current-runtime
    ]
    system "dotnet", "publish", "VDF.CLI/VDF.CLI.csproj", *args
    system "codesign", "-fs", "-", "--entitlements", "VDF.GUI/Assets/macOS/entitlements.plist", "outputCLI/vdf-cli"
    bin.install buildpath/"outputCLI/vdf-cli"
  end

  test do
    system bin/"vdf-cli", "--version"
  end
end
