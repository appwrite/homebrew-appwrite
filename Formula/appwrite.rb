class Appwrite < Formula
  desc "Command-line tool for interacting with the Appwrite API"
  homepage "https://appwrite.io"
  license "BSD-3-Clause"

  def self.binary_arch
    Hardware::CPU.arm? ? "arm64" : "x64"
  end

  def self.binary_os
    return "darwin" if OS.mac?
    return "linux" if OS.linux?

    raise "Homebrew formula is only supported on macOS and Linux"
  end

  def self.binary_name
    "appwrite-cli-#{binary_os}-#{binary_arch}"
  end

  def self.build_target
    return "mac-#{binary_arch}" if OS.mac?
    return "linux-#{binary_arch}" if OS.linux?

    raise "Homebrew formula is only supported on macOS and Linux"
  end

  head "https://github.com/appwrite/sdk-for-cli.git", branch: "master" do
    depends_on "bun" => :build
  end

  # Release automation injects per-target SHA256 values when publishing binaries.
  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/appwrite/sdk-for-cli/releases/download/28.19.0/appwrite-cli-darwin-arm64"
      sha256 "60bf1eeb422ee2cf3cb0685290d9c24a4f20f445cb6a54ecc061ef62d940c8ca"
    else
      url "https://github.com/appwrite/sdk-for-cli/releases/download/28.19.0/appwrite-cli-darwin-x64"
      sha256 "dba8fe00959fd19e09d9a0052f29da99f383a8b66f80697b67c500d2f32e53ed"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/appwrite/sdk-for-cli/releases/download/28.19.0/appwrite-cli-linux-arm64"
      sha256 "b375be4654041e08a3b0dc726b230069b3cae9246e400a1eb6499495bce56a3a"
    else
      url "https://github.com/appwrite/sdk-for-cli/releases/download/28.19.0/appwrite-cli-linux-x64"
      sha256 "4ce3f67de758166b3a06e66b367c7724b4016d68b3995690f5f8c86ee861b664"
    end
  end

  def install
    if build.head?
      system "bun", "install", "--frozen-lockfile"
      system "bun", "run", self.class.build_target
      bin.install "build/#{self.class.binary_name}" => "appwrite"
    else
      bin.install self.class.binary_name => "appwrite"
    end

    (bin/"appwrite").chmod 0755

    generate_completions_from_executable(bin/"appwrite", "completion")
  end

  test do
    assert_match "USAGE", shell_output("#{bin}/appwrite --help")
    assert_match "compdef", shell_output("#{bin}/appwrite completion zsh")
  end
end
