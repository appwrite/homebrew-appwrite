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
      url "https://github.com/appwrite/sdk-for-cli/releases/download/29.0.1/appwrite-cli-darwin-arm64"
      sha256 "56326b89df6a92b3afd877adc42f956b2de6e7b431a7639a9c112b71897e0a17"
    else
      url "https://github.com/appwrite/sdk-for-cli/releases/download/29.0.1/appwrite-cli-darwin-x64"
      sha256 "98c45d2425d5ac606c73394dee718180c6abb370241439bc413b029563cf9edd"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/appwrite/sdk-for-cli/releases/download/29.0.1/appwrite-cli-linux-arm64"
      sha256 "90790b7b1a02b7b4b46416d08d00af0afcacd2e7e5a82b9e5a4ef42b8b741058"
    else
      url "https://github.com/appwrite/sdk-for-cli/releases/download/29.0.1/appwrite-cli-linux-x64"
      sha256 "007bb01a2fbebceedc627ecc17b92ca1b30d0c409b5b3a9729ec7dfec59dd951"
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
