class Baml < Formula
  desc "Toolchain manager and launcher for the BAML language"
  homepage "https://github.com/BoundaryML/baml"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/BoundaryML/baml/releases/download/baml-wrapper-0.4.2/baml-wrapper-no-self-update-0.4.2-aarch64-apple-darwin.tar.gz"
      sha256 "1f9c8bda063f78c98814c6c691a6d20c01dc17a81cdac60f468069ce287d9fa6"
    end

    on_intel do
      url "https://github.com/BoundaryML/baml/releases/download/baml-wrapper-0.4.2/baml-wrapper-no-self-update-0.4.2-x86_64-apple-darwin.tar.gz"
      sha256 "db7ba55b6e34a94c0a3a3a0b84ca05655be050e6c518908dcee8a81fce20c49e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/BoundaryML/baml/releases/download/baml-wrapper-0.4.2/baml-wrapper-no-self-update-0.4.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "187515948e58ebbe0cd1951b77016cebc9c416960a0d729bbda62e76ea5f06b8"
    end

    on_intel do
      url "https://github.com/BoundaryML/baml/releases/download/baml-wrapper-0.4.2/baml-wrapper-no-self-update-0.4.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "8929a09af73f3f7bdc9acdeee756de2103552adbabaecaf75a2fad991e86616e"
    end
  end

  def install
    if (buildpath/"bin/baml").exist?
      bin.install "bin/baml"
    else
      bin.install "baml"
    end
  end

  def caveats
    <<~EOS
      BAML wrapper installed.

      To install and select the current canary language toolchain:
        baml toolchain use --global canary

      To use nightly:
        baml toolchain use --global nightly

      IDE extension setup is explicit:
        baml ide install --cursor
    EOS
  end

  test do
    ENV["DO_NOT_TRACK"] = "1"
    ENV["BAML_TELEMETRY"] = "off"
    ENV["BAML_WRAPPER_BCS_TELEMETRY"] = "off"
    ENV["BOUNDARY_API_KEY"] = "local"
    ENV["BAML_HOME"] = (testpath/"baml-home").to_s
    ENV["HOME"] = testpath.to_s
    # Version reporting delegates to the selected CLI. Keep this wrapper-only
    # test independent of published language toolchains and network access.
    (testpath/"baml-cli").write <<~SH
      #!/bin/sh
      echo "Homebrew CLI fixture"
    SH
    (testpath/"baml-cli").chmod 0755
    ENV["BAML_TOOLCHAIN"] = (testpath/"baml-cli").to_s

    version_output = shell_output("#{bin}/baml --version")
    assert_match "baml wrapper 0.4.2", version_output
    assert_match "Homebrew CLI fixture", version_output
    assert_match "installed toolchains: (none)",
                 shell_output("#{bin}/baml toolchain list")
    assert_match "baml self update is disabled in this build",
                 shell_output("#{bin}/baml self update 2>&1", 1)
  end
end
