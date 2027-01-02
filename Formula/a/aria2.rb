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
    manifest_sha256 "c2f3c448d6aac03876867d3a6c97acd9f76877582b0180b7de3a2085d725813e"
    sha256 cellar: :any, arm64_golden_gate: "e003ccaca2bffd99d665c7a1652f87b04b9471a1c05ebc3634c83adb4b1b8a4b"
    sha256 cellar: :any, arm64_tahoe:       "2417a085b235d5d3aee932c4e8bd16e7a000336bfb5b3b96e3217a40d763cc0c"
    sha256 cellar: :any, arm64_sequoia:     "f19d7fe6e3553444b2885dbe21b8b04bdcfd1942f042a5dd25c6100fa9f8ffdb"
    sha256 cellar: :any, arm64_linux:       "b1a73330cbd0c4e1ac7cf24fa697b1ef8dd6402160af6d3ab34ced58a691a642"
    sha256 cellar: :any, x86_64_linux:      "fa8fb24e0883b4757edf838938c830db8a97d5ecb796d76c373c3821219f6eaf"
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
