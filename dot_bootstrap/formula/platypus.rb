class Platypus < Formula
  desc "Create macOS application bundles from scripts"
  homepage "https://sveinbjorn.org/platypus"
  url "https://codeload.github.com/sveinbjornt/Platypus/tar.gz/refs/tags/v5.5.0"
  sha256 "4a12806aef43d13f67a6d55c765da6209b42543b421fadacaf3a2462c3e6221c"
  license "BSD-3-Clause"

  depends_on :macos
  depends_on xcode: ["13.0", :build]

  def install
    inreplace "Common.h", "/usr/local/share/platypus", pkgshare.to_s
    # Current Xcode no longer accepts the upstream 10.13 and 11.5 targets.
    inreplace "Platypus.xcodeproj/project.pbxproj",
              /MACOSX_DEPLOYMENT_TARGET = [^;]+;/,
              "MACOSX_DEPLOYMENT_TARGET = 12.0;"
    system "make", "build_unsigned"
    system "make", "scriptexec", "cli"
    bin.install "products/platypus_clt" => "platypus"
    pkgshare.install "products/ScriptExec.app/Contents/MacOS/ScriptExec"
    pkgshare.install "products/ScriptExec.app/Contents/Resources/MainMenu.nib"
    pkgshare.install "Icons/PlatypusDefault.icns"
    prefix.install "products/Platypus.app"
    man1.install "CLT/man/platypus.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/platypus --version")
  end
end
