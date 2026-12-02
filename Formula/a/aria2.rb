class Aria2 < Formula
  desc "Download with resuming and segmented downloading"
  homepage "https://aria2.github.io/"
  url "https://github.com/motrixapp/aria2/archive/refs/tags/v1.37.0-motrix.27.tar.gz"
  version "1.37.0-motrix.27"
  sha256 "78a92e117885a7ce3f85e115adbbae1fcb8a602133d2f9c116a6add2605e8167"
  license "GPL-2.0-or-later"
  head "https://github.com/motrixapp/aria2.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/otsge/tap"
    rebuild 2
    sha256 cellar: :any, arm64_golden_gate: "4ae1cad8120ecebf7f08071de060011ca2a8dd85ff4a21877bd49462cd0c2c86"
    sha256 cellar: :any, arm64_tahoe:       "959efa267a520cb1fd8327819bcb86ec9357cb68a4e56e570e42dde4bc1a2cd9"
    sha256 cellar: :any, arm64_sequoia:     "e56413d219bb665cf36b9653882ed0e62ce5dca58ec53b46ae8afff951636e00"
    sha256 cellar: :any, arm64_linux:       "b2822e639ef3aaec91f37597b5f397c586ab68728044efbe0f5aaf486f3dfcd8"
    sha256 cellar: :any, x86_64_linux:      "8b2b6695b94dcc945544d0288737052ce347360c056e602eae69f46850038969"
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
