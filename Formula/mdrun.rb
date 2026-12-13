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
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.1/mdrun-v0.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "77376481c25ab008a806283bc76e6a264529f7e425ed0564a2d7cf8903e42459"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.1/mdrun-v0.4.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "dca7bf878d5719e6fa52edbd011f495c7a89c4f08bd7b6006f4d9913ae2e3316"
    end
    on_arm do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.1/mdrun-v0.4.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "dc585f552b51e3e64b55e50c28ed0d17a88baa0cabaca22c7bbe9a4af523e667"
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
