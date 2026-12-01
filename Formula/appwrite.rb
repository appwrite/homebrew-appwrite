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
      url "https://github.com/appwrite/sdk-for-cli/releases/download/28.18.1/appwrite-cli-darwin-arm64"
      sha256 "ee21a301857c086e9cee97444314327a0c638ce57eeec635ead248711d18254c"
    else
      url "https://github.com/appwrite/sdk-for-cli/releases/download/28.18.1/appwrite-cli-darwin-x64"
      sha256 "67fbd0b20481f02c82087049dba221ac69d7a897421453112ff3f2660b33e541"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/appwrite/sdk-for-cli/releases/download/28.18.1/appwrite-cli-linux-arm64"
      sha256 "a1e4c5f37e054f0af36e8fbae72f994c1de4dae981b4b66fbb05fd8f4693d542"
    else
      url "https://github.com/appwrite/sdk-for-cli/releases/download/28.18.1/appwrite-cli-linux-x64"
      sha256 "e3f71eaa9d92453ae38e7c860859cac5cf8f88b7d362e3c68c87013c93427c7a"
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
