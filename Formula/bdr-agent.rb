class BdrAgent < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml con los valores de la SHA256SUMS de la
  # release. El resultado se publica en el tap github.com/juansoler/homebrew-bdr
  # (brew install juansoler/bdr/bdr-agent).
  desc "Agente de copias de seguridad y restauración de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.33.0"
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
      url "https://github.com/juansoler/bdr/releases/download/v0.33.0/bdr-agent-darwin-amd64"
      sha256 "6bb5d7778db87f6e020423caef57bf0389ce062ca38d5772d2cea10c11f0afe8"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.33.0/bdr-agent-darwin-arm64"
      sha256 "e3503915a62a907a5c33782a936de63c0f8eb7f9d85a3f5729e4e2b650bb6c4b"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.33.0/bdr-agent-linux-amd64"
      sha256 "48c8b8b00a7eea8adb2c3bae009d3b3cbf18f9d96650743bd01b72cf42768042"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.33.0/bdr-agent-linux-arm64"
      sha256 "fdec480d1f9f7668107b1e64f24f681dea03bd835c52f3bf48e2d73dafc8c417"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.33.0/bdr-agent-linux-arm"
      sha256 "abf26e399ccf9427cda6b3f06eda1ebb27d92bd2185be431087fca521e598f81"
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
