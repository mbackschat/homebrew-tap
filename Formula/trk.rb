# Written by packaging/distribution.py in https://github.com/mbackschat/trk.
class Trk < Formula
  desc "Project task tracker for coding agents"
  homepage "https://github.com/mbackschat/trk"
  license "MIT"
  # No version line: Homebrew reads 0.1.0 from each address and its audit refuses a second statement of it.

  # trk needs git 2.31. macOS has it from Monterey on; a Linux system may be older.
  uses_from_macos "git", since: :monterey

  on_macos do
    url "https://github.com/mbackschat/trk/releases/download/v0.1.0/trk-0.1.0-aarch64-apple-darwin.tar.gz"
    sha256 "a304d38f5b6823bb99f1cf9760c3d6f13e00ac130a18e0f93ee06e8737e210a1"
    # An Intel Mac is refused with this requirement. Without an address Homebrew would only say that there is none.
    depends_on arch: :arm64
  end

  on_linux do
    on_intel do
      url "https://github.com/mbackschat/trk/releases/download/v0.1.0/trk-0.1.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "eb65bc4a0c404853ad2fd8763009aedaf551ce926ab9daa2400204c0581b3464"
      depends_on arch: :x86_64
    end
    on_arm do
      url "https://github.com/mbackschat/trk/releases/download/v0.1.0/trk-0.1.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "1794626ed8ffbaccc122d4bf00b55988f9278115cf9ad659ede221bd31be5fc2"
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
