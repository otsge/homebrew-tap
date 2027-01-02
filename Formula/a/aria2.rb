class Aria2 < Formula
  desc "Download with resuming and segmented downloading"
  homepage "https://aria2.github.io/"
  url "https://github.com/motrixapp/aria2/archive/refs/tags/v1.37.0-motrix.30.tar.gz"
  version "1.37.0-motrix.30"
  sha256 "e462f91cb88e7f92d9841672c718df4efb6196dda5409487895d73cd620c5c8c"
  license "GPL-2.0-or-later"
  head "https://github.com/motrixapp/aria2.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "353f89498b7507cf849fcff804817f5d7fa552348e42197629be64b3deadabe6"
    sha256 cellar: :any, arm64_golden_gate: "dbde82eaa74ad265f2e4bc4184872b8a86ba0d650e52966a22f1e012a88404f0"
    sha256 cellar: :any, arm64_tahoe:       "c41f9973491271874ae355b29bbe5ab0b81fc533bf9663e196dcdb3bbe14bc45"
    sha256 cellar: :any, arm64_sequoia:     "0b445eb6ec09b7a810fe1e77f0bdd866109556883a27a8108b1acb681a385f14"
    sha256 cellar: :any, arm64_linux:       "98181802fa9a610d46b40c317627abd4e069d2fb07ff221ae5874ad9ecfcb653"
    sha256 cellar: :any, x86_64_linux:      "f31b3a1e9dc603a7aa78214125d2da7edf2d19b0d10b961c1719a91705b511a0"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "c-ares"
  depends_on "libssh2"
  depends_on "openssl@4"
  depends_on "sqlite"

  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "gettext" => :build
    depends_on "zlib-ng-compat"
  end

  patch :DATA

  # Test downloads a file from the network
  allow_network_access! :test

  def install
    ENV.append "LIBS", "-framework Security" if OS.mac?

    inreplace "configure.ac", /(AC_INIT\(\[aria2\],\[)[\d.]+(.*)/, "\\1#{version}\\2"

    args = %w[
      --disable-silent-rules
      --disable-nls
      --with-libssh2
      --without-gnutls
      --without-libgmp
      --without-libnettle
      --without-libgcrypt
      --without-appletls
      --with-openssl
    ]

    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", *args, *std_configure_args
    system "make", "install"

    bash_completion.install "doc/bash_completion/aria2c"
  end

  test do
    system bin/"aria2c", "https://brew.sh/"
    assert_path_exists testpath/"index.html", "Failed to create index.html!"
  end
end

__END__
--- a/src/LibsslTLSSession.cc
+++ b/src/LibsslTLSSession.cc
@@ -279,17 +279,17 @@ int OpenSSLTLSSession::tlsConnect(const std::string& hostname,
           dnsNames.push_back(std::string(name, name + len));
         }
         else if (altName->type == GEN_IPADD) {
-          const unsigned char* ipAddr = altName->d.iPAddress->data;
+          auto ipAddr = ASN1_STRING_get0_data(altName->d.iPAddress);
           if (!ipAddr) {
             continue;
           }
-          size_t len = altName->d.iPAddress->length;
+          size_t len = ASN1_STRING_length(altName->d.iPAddress);
           ipAddrs.push_back(
               std::string(reinterpret_cast<const char*>(ipAddr), len));
         }
       }
     }
-    X509_NAME* subjectName = X509_get_subject_name(peerCert);
+    const X509_NAME* subjectName = X509_get_subject_name(peerCert);
     if (!subjectName) {
       handshakeErr = "could not get X509 name object from the certificate.";
       return TLS_ERR_ERROR;
@@ -301,7 +301,7 @@ int OpenSSLTLSSession::tlsConnect(const std::string& hostname,
       if (lastpos == -1) {
         break;
       }
-      X509_NAME_ENTRY* entry = X509_NAME_get_entry(subjectName, lastpos);
+      const X509_NAME_ENTRY* entry = X509_NAME_get_entry(subjectName, lastpos);
       unsigned char* out;
       int outlen = ASN1_STRING_to_UTF8(&out, X509_NAME_ENTRY_get_data(entry));
       if (outlen < 0) {
