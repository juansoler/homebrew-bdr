class BdrAgent < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml con los valores de la SHA256SUMS de la
  # release. El resultado se publica en el tap github.com/juansoler/homebrew-bdr
  # (brew install juansoler/bdr/bdr-agent).
  desc "Agente de copias de seguridad y restauración de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.30.2"
  license "Apache-2.0"

  livecheck do
    url "https://github.com/juansoler/bdr/releases/latest"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  # Las URLs van sin extensión (binarios sueltos de la release); Homebrew
  # descarga el activo con su nombre y `install` lo renombra a bdr-agent.
  on_macos do
    if Hardware::CPU.intel?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdr-agent-darwin-amd64"
      sha256 "533598ba85b38c41d15e0bba79465321061cb6d1194660ae1ab505d1c914bf8d"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdr-agent-darwin-arm64"
      sha256 "a328194d47391d481d57f41d968cbae2d4af6cbd15ec0ab47d28c32f8775f3a8"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdr-agent-linux-amd64"
      sha256 "9ac13e69ee9bb3a594a96d00afe7f563f5009e129c78cc7666a526c5475f9f8b"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdr-agent-linux-arm64"
      sha256 "fb2a495ee3c9d15b1850d135999ad03d03afe7d21f8a542e0c21d79bd0019bb5"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.2/bdr-agent-linux-arm"
      sha256 "8c737ab42a68f37188941e1fc9a0108aeb81035359ae39365b230285293663d2"
    end
  end

  def install
    case
    when OS.mac? && Hardware::CPU.intel?
      bin.install "bdr-agent-darwin-amd64" => "bdr-agent"
    when OS.mac? && Hardware::CPU.arm?
      bin.install "bdr-agent-darwin-arm64" => "bdr-agent"
    when OS.linux? && Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      bin.install "bdr-agent-linux-amd64" => "bdr-agent"
    when OS.linux? && Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      bin.install "bdr-agent-linux-arm64" => "bdr-agent"
    when OS.linux? && Hardware::CPU.arm?
      bin.install "bdr-agent-linux-arm" => "bdr-agent"
    else
      odie "bdr-agent: arquitectura no soportada"
    end
  end

  # En instalaciones gestionadas por Homebrew la autoactualización queda
  # deshabilitada (BDR_NO_SELFUPDATE=1): la versión la actualiza
  # `brew upgrade`, nunca el binario por su cuenta.
  service do
    run [opt_bin/"bdr-agent", "run", "--data-dir", var/"bdr"]
    run_type :immediate
    keep_alive true
    environment_variables "BDR_NO_SELFUPDATE" => "1"
    log_path var/"log/bdr-agent.log"
    error_log_path var/"log/bdr-agent.log"
  end

  def caveats
    <<~EOS
      El agente necesita enrolarse contra tu servidor BDR antes de arrancar:

        bdr-agent register --server http://SERVIDOR:8080 --token TOKEN --data-dir #{var}/bdr

      (El token de un solo uso se genera en el panel: «Añadir equipo».)

      Después, arranque como servicio (launchd en macOS, systemd en Linux):

        brew services start juansoler/bdr/bdr-agent

      Estado y logs: bdr-agent status --data-dir #{var}/bdr · #{var}/log/bdr-agent.log
      La autoactualización está deshabilitada: actualiza con `brew upgrade bdr-agent`.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bdr-agent version")
  end
end
