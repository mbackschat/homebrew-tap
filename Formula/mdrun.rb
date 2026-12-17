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
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.2/mdrun-v0.4.2-aarch64-apple-darwin.tar.gz"
      sha256 "6995da124b7e218f3d0d7edfd9e3b08812d676b765e9ec21527fff7b4f8959ba"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.2/mdrun-v0.4.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0dd689183e20a7a60fe5038726e3c00eae0b404b374e2dd85e7cd70ab5ca2c25"
    end
    on_arm do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.2/mdrun-v0.4.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "bfe76afefa93de80a3ce5ee2ed7b1b5046527a1d5287d45659db444d83bccfd8"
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
