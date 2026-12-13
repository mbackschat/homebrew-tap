class Mdrun < Formula
  desc "Create, run, and verify executable Markdown documents"
  homepage "https://github.com/mbackschat/mdrun"
  license "MIT"

  head do
    url "https://github.com/mbackschat/mdrun.git", branch: "main"
    depends_on "rust" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.3.0/mdrun-v0.3.0-aarch64-apple-darwin.tar.gz"
      sha256 "91fb38f5a094e7b1cfc5fd5caa8e70f801e1bfbf0a24902ebc35494b1f593bc9"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.3.0/mdrun-v0.3.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a56f00b57096558a2d5421a0990866d01a0b2382358e7bd75642b1635c9d625b"
    end
    on_arm do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.3.0/mdrun-v0.3.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "7b2d8dc8aaf17e75a47c9b7824e29f876ad97d03ea799a76f7f117f14fe4a5f2"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
      man1.install Dir["docs/man/*.1"]
    else
      prefix.install "TOOLCHAIN_NOTICES.txt"
      bin.install "mdrun"
      man1.install Dir["share/man/man1/*.1"]
    end
    prefix.install "LICENSE", "THIRD_PARTY_NOTICES.txt"
  end

  test do
    output = with_env(PATH: "") { shell_output("#{bin}/mdrun --version") }
    assert_match(/^mdrun \d+\.\d+\.\d+\n$/, output)
    assert_match "executable Markdown", shell_output("#{bin}/mdrun --help")
    (testpath/"input.txt").write "package smoke\n"
    with_env(PATH: "") do
      system bin/"mdrun", "init", "demo.md", "Package qualification"
      system bin/"mdrun", "note", "demo.md", "Recorded by the installed executable."
      system bin/"mdrun", "exec", "demo.md", "/bin/sh", "/bin/cat input.txt"
      recorded = (testpath/"demo.md").read
      assert_match "Recorded by the installed executable.", recorded
      assert_match "\npackage smoke\n", recorded
      system bin/"mdrun", "verify", "demo.md"
      File.write(testpath/"input.txt", "changed input\n")
      assert_match "changed input", shell_output("#{bin}/mdrun verify demo.md", 1)
      assert_equal recorded, (testpath/"demo.md").read
    end
  end
end
