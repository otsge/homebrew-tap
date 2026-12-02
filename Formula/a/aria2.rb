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
    manifest_sha256 "478fed4601d55f22d1922e52fd6072eef3fe29068a4c1abbb07741d7c6c217a7"
    sha256 cellar: :any, arm64_golden_gate: "9bec5619841b1e1e769a6192e48cddd526522eb6d630d61349e8e624a0103417"
    sha256 cellar: :any, arm64_tahoe:       "c58309782fa827f12609690d634ce8c077c91c3e357855671f111b764b21095c"
    sha256 cellar: :any, arm64_sequoia:     "68f20ddc61f97205789290b61448ba712a5cb60d23843498fc0f5d2cc9c226ca"
    sha256 cellar: :any, arm64_linux:       "19c7e2c7b2c7a66f9954b847e640c8ed36871d4bafb1056e14d39a9ed919ab2c"
    sha256 cellar: :any, x86_64_linux:      "f9acbb0b1eedafbbb450da80f61a1728963f30377b3bda83c53e2e880f00bc48"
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
