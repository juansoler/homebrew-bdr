class Bdrctl < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml. Publicado en el tap
  # github.com/juansoler/homebrew-bdr (brew install juansoler/bdr/bdrctl).
  desc "CLI de operación del plano de control de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.30.2"
  license "Apache-2.0"

  livecheck do
    url "https://github.com/juansoler/bdr/releases/latest"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdrctl-darwin-amd64"
      sha256 "8c01f8c2f9e5091529d4b9e743505ac762e653cfa31b11b697c1acaa43a70f37"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdrctl-darwin-arm64"
      sha256 "b29cf98221ea79fb10f22717d8f0c2913a78d8c81cd5705087c84d8eec50a20b"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdrctl-linux-amd64"
      sha256 "7b2379710b1b535489c053db230cffba7f2365be26a19ad74631b2652ea20ebe"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdrctl-linux-arm64"
      sha256 "02e671d86d2253711aa328bd5d2d87024325d43336facc4d8086f5c5b6efa280"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdrctl-linux-arm"
      sha256 "c7c4b8c854349dde9f35e70129b97a8ea97c59eb6227062136f3123a7eccf1d5"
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
