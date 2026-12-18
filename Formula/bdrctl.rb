class Bdrctl < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml. Publicado en el tap
  # github.com/juansoler/homebrew-bdr (brew install juansoler/bdr/bdrctl).
  desc "CLI de operación del plano de control de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.29.0"
  license "Apache-2.0"

  livecheck do
    url "https://github.com/juansoler/bdr/releases/latest"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdrctl-darwin-amd64"
      sha256 "d6af612fd082b24b6a884dbda1fc43f60489e2c20a72e79465f1eee2e5584157"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdrctl-darwin-arm64"
      sha256 "640a1053f38fb0dd2c7a2a41d2e8b116897f1d8d9916745cf06cba005d702074"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdrctl-linux-amd64"
      sha256 "087830329dfdfec6e8b5f284d0c8567cb6551718fbed4b4d43f2734a1a2687f4"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdrctl-linux-arm64"
      sha256 "b78cc9927ec74ab405af781d0ec4f4973cb0e6a9129b08b15b7f374b5d93b2f2"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdrctl-linux-arm"
      sha256 "6dfaa2910efb6a6387b5794810afef880e959f6582ccdf356a9a0ec6512f6172"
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
