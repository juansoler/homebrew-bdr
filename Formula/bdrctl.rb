class Bdrctl < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml. Publicado en el tap
  # github.com/juansoler/homebrew-bdr (brew install juansoler/bdr/bdrctl).
  desc "CLI de operación del plano de control de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.30.3"
  license "Apache-2.0"

  livecheck do
    url "https://github.com/juansoler/bdr/releases/latest"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.3/bdrctl-darwin-amd64"
      sha256 "b2904bbd23c44e11a979f9367d8e4d9fabe9899a0047bc118f9a9061791f92f7"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.3/bdrctl-darwin-arm64"
      sha256 "14b7e1c3b4d472f8e750ecea7ea7ba12bc94c4f4b96a6401c8bbc60c8cd65fa7"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.3/bdrctl-linux-amd64"
      sha256 "661618e6e499179f13a8f2f3c555214309f24546e3f470f7d4392c74d8ffff4d"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.3/bdrctl-linux-arm64"
      sha256 "d18e9ff8a41150788e534ee7392c0b731c38bb09e44fec9fb10051287a1c441c"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.3/bdrctl-linux-arm"
      sha256 "4bf3f0fcf71a476c11dd3a184bce5431c159af2fdab8575db3777e7bbf3bdc67"
    end
  end

  def install
    case
    when OS.mac? && Hardware::CPU.intel?
      bin.install "bdrctl-darwin-amd64" => "bdrctl"
    when OS.mac? && Hardware::CPU.arm?
      bin.install "bdrctl-darwin-arm64" => "bdrctl"
    when OS.linux? && Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      bin.install "bdrctl-linux-amd64" => "bdrctl"
    when OS.linux? && Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      bin.install "bdrctl-linux-arm64" => "bdrctl"
    when OS.linux? && Hardware::CPU.arm?
      bin.install "bdrctl-linux-arm" => "bdrctl"
    else
      odie "bdrctl: arquitectura no soportada"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bdrctl version")
  end
end
