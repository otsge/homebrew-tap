class Aria2 < Formula
  desc "Download with resuming and segmented downloading"
  homepage "https://aria2.github.io/"
  url "https://github.com/motrixapp/aria2/archive/refs/tags/v1.37.0-motrix.29.tar.gz"
  version "1.37.0-motrix.29"
  sha256 "19ec1417bd0eedaf465defd5d756f11bbf047b442f1657e22a9dd33ddaa9ebbd"
  license "GPL-2.0-or-later"
  head "https://github.com/motrixapp/aria2.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    manifest_sha256 "ab4b0b70244c57c9d009f118794b94e2d564e99d6a6d2b36494f343ed56779b0"
    sha256 cellar: :any, arm64_golden_gate: "4fc71e4f59a958237aa5f4d2a9f2fd3b8b928af06c683a4317c15e996b8bc815"
    sha256 cellar: :any, arm64_tahoe:       "0d4f2f37d811d850289d9f97a850825e19ccd92be1532312f40690a2d0f693b4"
    sha256 cellar: :any, arm64_sequoia:     "baa3c0718f8a7fbb488b9e4b4d623bfadc53a3c0fa3fe49df2659f775252932f"
    sha256 cellar: :any, arm64_linux:       "e860dd84c0c779f7152fcf98e07bf68d74d09b112a9b46aa808c1779c8aad152"
    sha256 cellar: :any, x86_64_linux:      "ddb9bb622649a16d63653a2874ffc43ed3728cb1fce53ac5a9ecdde5473240a4"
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
