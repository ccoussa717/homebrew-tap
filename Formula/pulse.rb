class Pulse < Formula
  desc "Rewindable terminal monitor for processes and local agent runtimes"
  homepage "https://github.com/ccoussa717/pulse"
  version "0.2.2"

  depends_on "ncurses"
  depends_on "python@3.13"
  depends_on "sqlite"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sequoia
    url "https://github.com/ccoussa717/pulse/releases/download/v0.2.2/pulse-0.2.2-macos-arm64.tar.gz"
    sha256 "22b2999ca17b316bd79f4249c2d34b529c29f4158c8bdc4bfe34df6d59b36c8d"
    resource "psutil" do
      url "https://files.pythonhosted.org/packages/38/61/f76959fba841bf5b61123fbf4b650886dc4094c6858008b5bf73d9057216/psutil-7.1.0-cp36-abi3-macosx_11_0_arm64.whl", using: :nounzip
      sha256 "5d007560c8c372efdff9e4579c2846d71de737e4605f611437255e81efcca2c5"
    end
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/ccoussa717/pulse/releases/download/v0.2.2/pulse-0.2.2-linux-x86_64.tar.gz"
    sha256 "e9be77301a2b30615d1dec7ad5ae07fd1a20b0ca9bd136ddf904a69bee5600ca"
    resource "psutil" do
      url "https://files.pythonhosted.org/packages/9d/de/04c8c61232f7244aa0a4b9a9fbd63a89d5aeaf94b2fc9d1d16e2faa5cbb0/psutil-7.1.0-cp36-abi3-manylinux_2_12_x86_64.manylinux2010_x86_64.manylinux_2_17_x86_64.manylinux2014_x86_64.whl", using: :nounzip
      sha256 "8c70e113920d51e89f212dd7be06219a9b88014e63a4cec69b684c327bc474e3"
    end
  end

  def install
    python = Formula["python@3.13"].opt_bin/"python3.13"
    inreplace "mac-launch", "#!/usr/bin/env python3", "#!#{python}"
    libexec.install "pulse", "recorder", "mac-launch", "temperatures.py", "VERSION"
    resource("psutil").stage do
      system python, "-m", "zipfile", "-e", Dir["*.whl"].fetch(0), libexec
    end
    bin.install_symlink libexec/"mac-launch" => "pulse"
    system bin/"pulse", "--help"
  end

  service do
    run [opt_bin/"pulse", "record"]
    keep_alive true
    throttle_interval 10
  end

  test do
    assert_equal "Pulse v#{version}", shell_output("#{bin}/pulse --version").strip
    ENV["PULSE_DIR"] = (testpath/"state").to_s
    pid = spawn (bin/"pulse").to_s, "record"
    begin
      sleep 5
      data = JSON.parse(shell_output("#{bin}/pulse snapshot"))
      assert_equal OS.mac? ? 1 : 0, data.fetch("mac")
      assert_equal data.fetch("cores"), data.fetch("core_pct").length
      assert_operator data.fetch("total"), :>, 0
      assert_match "terminal", shell_output("#{libexec}/pulse 2>&1 </dev/null")
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
