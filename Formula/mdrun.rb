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
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.0/mdrun-v0.4.0-aarch64-apple-darwin.tar.gz"
      sha256 "c9e108a610b4c853bbc6ad9393d211ac7b0061584515ca5ebbb0503a2df39739"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.0/mdrun-v0.4.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "a33a66c70fbaedb4b41d05becb9f6855293ea21231b441513776809ed36e2f2d"
    end
    on_arm do
      url "https://github.com/mbackschat/mdrun/releases/download/v0.4.0/mdrun-v0.4.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "086dee4cfec6958347f864059bff58b2986b9988edb00fc0566f8e4abc233ac6"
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
