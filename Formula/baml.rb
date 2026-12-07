class Baml < Formula
  desc "Toolchain manager and launcher for the BAML language"
  homepage "https://github.com/BoundaryML/baml"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/BoundaryML/baml/releases/download/baml-wrapper-0.4.1/baml-wrapper-no-self-update-0.4.1-aarch64-apple-darwin.tar.gz"
      sha256 "397f3d82f5f6e854f0d33ad7a9197789946caa28b05e2b88ed25e5099eeba013"
    end

    on_intel do
      url "https://github.com/BoundaryML/baml/releases/download/baml-wrapper-0.4.1/baml-wrapper-no-self-update-0.4.1-x86_64-apple-darwin.tar.gz"
      sha256 "606690a15decfb34892cbdf335a9ada146a7bbbe4aab41e7310173984e858c9e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/BoundaryML/baml/releases/download/baml-wrapper-0.4.1/baml-wrapper-no-self-update-0.4.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "bd67461416598a4e3d9530bf249f651191dbefd03644b9b15dfccbed6329a7dc"
    end

    on_intel do
      url "https://github.com/BoundaryML/baml/releases/download/baml-wrapper-0.4.1/baml-wrapper-no-self-update-0.4.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9797273129aa6524680b7d18cf5b71d173ea997ca6d39c01409d9937a63d17d7"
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
    assert_match "baml wrapper 0.4.1", version_output
    assert_match "Homebrew CLI fixture", version_output
    assert_match "installed toolchains: (none)",
                 shell_output("#{bin}/baml toolchain list")
    assert_match "baml self update is disabled in this build",
                 shell_output("#{bin}/baml self update 2>&1", 1)
  end
end
