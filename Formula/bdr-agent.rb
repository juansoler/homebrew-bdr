class BdrAgent < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml con los valores de la SHA256SUMS de la
  # release. El resultado se publica en el tap github.com/juansoler/homebrew-bdr
  # (brew install juansoler/bdr/bdr-agent).
  desc "Agente de copias de seguridad y restauración de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.29.0"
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
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdr-agent-darwin-amd64"
      sha256 "e751370e386c92542351bf333905b2ac6eee3597f80811951fca92e186f3150f"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdr-agent-darwin-arm64"
      sha256 "c58f146e432a8b87aa043da0978ad1d2e791f16d76b0d4edb410bbbce4b3064d"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdr-agent-linux-amd64"
      sha256 "8d1325e433d78fe80253ec48d8b0c464171a5805b2068dc2279f3716a83d4256"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdr-agent-linux-arm64"
      sha256 "79a928ab8576b18c1704d00361804a0db10cc7fb3b0fadf570695aa327c8e4e8"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.29.0/bdr-agent-linux-arm"
      sha256 "f541b16c7b03fb18c7f740bfc93ed714f43a3a106c282d856aa91017cd8f2112"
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
