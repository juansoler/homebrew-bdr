class BdrAgent < Formula
  # Plantilla: los marcadores de versión y de SHA-256 (delimitados con doble
  # guion bajo a cada lado) los sustituye el job packaging-brew de
  # .github/workflows/release.yml con los valores de la SHA256SUMS de la
  # release. El resultado se publica en el tap github.com/juansoler/homebrew-bdr
  # (brew install juansoler/bdr/bdr-agent).
  desc "Agente de copias de seguridad y restauración de BDR Self-Hosted"
  homepage "https://github.com/juansoler/bdr"
  version "0.30.1"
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
      url "https://github.com/juansoler/bdr/releases/download/v0.30.1/bdr-agent-darwin-amd64"
      sha256 "782f93ea754738019935a3ea0c23205d51c7d47c18ea96ca89a4bb88a0c4ef55"
    end
    if Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.1/bdr-agent-darwin-arm64"
      sha256 "d643b3b34b83defbe9bba9446423bbeb3ba3df9fe51c3f493d7786e775356980"
    end
  end

  on_linux do
    if Hardware::CPU.intel? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.1/bdr-agent-linux-amd64"
      sha256 "4e41301f5356e57fe7db6f8d4d331d7d9c7441422dc5ab6ddb6fd059cab908ec"
    elsif Hardware::CPU.arm? && Hardware::CPU.is_64_bit?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.1/bdr-agent-linux-arm64"
      sha256 "63233e3f3e6bb24350943cbfc8879063cfbcd5527c223cb99d844c125036d681"
    elsif Hardware::CPU.arm?
      url "https://github.com/juansoler/bdr/releases/download/v0.30.1/bdr-agent-linux-arm"
      sha256 "a7efd07de491d78cc5dc88b4d1956421172c7733a2d1794d25fa378be3d48636"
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
