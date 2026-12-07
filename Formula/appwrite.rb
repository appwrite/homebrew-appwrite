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
      url "https://github.com/appwrite/sdk-for-cli/releases/download/29.0.0/appwrite-cli-darwin-arm64"
      sha256 "6fd2bff8d874e2865c3f9fbb6fdd70442870cf2be80931ff8738b9ba07fc3f92"
    else
      url "https://github.com/appwrite/sdk-for-cli/releases/download/29.0.0/appwrite-cli-darwin-x64"
      sha256 "ddd0aa194661a06c145523551c3f2d7202e31aa803f04663a0ce1d14e018a393"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/appwrite/sdk-for-cli/releases/download/29.0.0/appwrite-cli-linux-arm64"
      sha256 "d3b71a8efa79513538a28e029f402f3c5e07505485b3fda16fef0b17a9fac722"
    else
      url "https://github.com/appwrite/sdk-for-cli/releases/download/29.0.0/appwrite-cli-linux-x64"
      sha256 "affb9a2dfb4e95a1c930746a38ddff3eea150d6cbc98aef6af818a2bf2d3ae35"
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
