class Bdrctl < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml. Publicado en el tap
  # github.com/juansoler/homebrew-bdr (brew install juansoler/bdr/bdrctl).
  desc "CLI de operación del plano de control de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.29.1"
  license "Apache-2.0"

  livecheck do
    url "https://github.com/juansoler/bdr/releases/latest"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.1/bdrctl-darwin-amd64"
      sha256 "4b47567d1ec28142f13dff94f677409aacaf1edaaa7546f4ac0f044049552688"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.1/bdrctl-darwin-arm64"
      sha256 "20cccc0a33395e6595fd6efc4e6ec6289883df4eddb1576f9cb3bde47d472bee"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.1/bdrctl-linux-amd64"
      sha256 "c24fb7bae091972408fe30884c71b401f3856067463fe327f659312164e1fec7"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.1/bdrctl-linux-arm64"
      sha256 "1e48eabbdcd922c156e359e82fb64466819c3531c9fa5c4842efd5b1848ca20e"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.1/bdrctl-linux-arm"
      sha256 "84c209fa3603f826a3763c0879d96da5aed58fbff3cdd81ec33ed30a9fa9afb4"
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
