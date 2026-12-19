class Bdrctl < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml. Publicado en el tap
  # github.com/juansoler/homebrew-bdr (brew install juansoler/bdr/bdrctl).
  desc "CLI de operación del plano de control de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.32.0"
  license "Apache-2.0"

  livecheck do
    url "https://github.com/juansoler/bdr/releases/latest"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/juansoler/bdr/releases/download/v0.32.0/bdrctl-darwin-amd64"
      sha256 "dd31d6eed129a151652554a799ba8dd2355e0f6f868e39d68890a031dbaa702a"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.32.0/bdrctl-darwin-arm64"
      sha256 "af924234f45c46072543d4bee17d669d3695cad597e970884ad25dc5599b2c1e"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.32.0/bdrctl-linux-amd64"
      sha256 "44d5d53a03f34027f3d9d3c1756e4f97099cb8ea43f3f42cdb3a3d9eba576878"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.32.0/bdrctl-linux-arm64"
      sha256 "f3c3d534af1d2c5e7a23cf7a363dead0b6e798937761d81227c7d727f4a29686"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.32.0/bdrctl-linux-arm"
      sha256 "5a905fbb4d36eb2df5638ab8de79be13514aa4cca579d88dfefc84297e635641"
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
