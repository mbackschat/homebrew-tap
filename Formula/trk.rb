# Written by packaging/distribution.py in https://github.com/mbackschat/trk.
class Trk < Formula
  desc "Project task tracker for coding agents"
  homepage "https://github.com/mbackschat/trk"
  license "MIT"
  # No version line: Homebrew reads 0.2.0 from each address and its audit refuses a second statement of it.

  # trk needs git 2.31. macOS has it from Monterey on; a Linux system may be older.
  uses_from_macos "git", since: :monterey

  on_macos do
    url "https://github.com/mbackschat/trk/releases/download/v0.2.0/trk-0.2.0-aarch64-apple-darwin.tar.gz"
    sha256 "f1b012568f63b0b19248696e6ea26c5df66997438e5f04a5e370bd11d22ac988"
    # An Intel Mac is refused with this requirement. Without an address Homebrew would only say that there is none.
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/mbackschat/trk/releases/download/v0.2.0/trk-0.2.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a88b7b4bc57ff3117f692cf11f2b8e267b2ae6b3676a1486fef151d3f5b45165"
      depends_on arch: :x86_64
    end
    on_arm do
      url "https://github.com/mbackschat/trk/releases/download/v0.2.0/trk-0.2.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "04e2f148dff3fee656f72f8efad2ab4f79a88a43379ee327ae54689c5e747e4f"
      depends_on arch: :arm64
    end
  end

  def install
    bin.install "bin/trk"
    man1.install Dir["share/man/man1/*.1"]
    doc.install Dir["share/doc/trk/*"]
  end

  test do
    assert_equal "trk #{version}\n", shell_output("#{bin}/trk --version")
    assert_path_exists man1/"trk.1"
    ENV["XDG_DATA_HOME"] = (testpath/"data").to_s
    ENV["TRK_MEMBER"] = "brew"
    system bin/"trk", "init", "demo", "--key", "PAY", "--backend", "sqlite"
    system bin/"trk", "new", "Refund currency", "--criterion", "Receipt shows EUR", "--state", "todo"
    system bin/"trk", "next", "1"
    system bin/"trk", "finish", "1", "Checked EUR", "--met", "1"
    assert_match "PAY-1 Review", shell_output("#{bin}/trk ls --state review")
  end
end
