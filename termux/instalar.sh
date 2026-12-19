#!/data/data/com.termux/files/usr/bin/bash
# Instalador do "baixar" no Termux: baixa video/audio do YouTube com menu.
set -e
echo "== Instalando (pode levar alguns minutos) =="
pkg update -y
pkg install -y python ffmpeg nodejs
pip install -U yt-dlp yt-dlp-ejs || pip install -U yt-dlp

echo "== Permissao de armazenamento: toque em PERMITIR =="
[ -d "$HOME/storage" ] || termux-setup-storage
sleep 4
mkdir -p /sdcard/Download/Cenas || true

mkdir -p "$HOME/bin"
cat > "$HOME/bin/baixar" <<'FIMDOSCRIPT'
#!/data/data/com.termux/files/usr/bin/bash
# baixar: menu para baixar video e/ou audio do YouTube no Termux.
# uso: baixar [link]   (ou compartilhe o video do app do YouTube para o Termux)

PASTA="/sdcard/Download/Cenas"
mkdir -p "$PASTA" 2>/dev/null || { echo "Sem acesso ao armazenamento. Rode: termux-setup-storage"; exit 1; }

c(){ printf '\033[1;35m%s\033[0m\n' "$1"; }
escolher(){ # escolher "pergunta" padrao opcao1 opcao2 ...
  local p="$1" pad="$2"; shift 2; local i=1
  echo >&2; c "$p" >&2
  for o in "$@"; do echo "  $i) $o" >&2; i=$((i+1)); done
  read -r -p "Numero [${pad}]: " r </dev/tty; r=${r:-$pad}
  [[ "$r" =~ ^[0-9]+$ ]] && [ "$r" -ge 1 ] && [ "$r" -le $# ] || r=$pad
  eval "echo \"\${$r}\""
}

if [ "$1" = "atualizar" ]; then pip install -U yt-dlp yt-dlp-ejs; exit; fi

URL="$1"
[ -z "$URL" ] && read -r -p "Cole o link do YouTube: " URL </dev/tty
case "$URL" in
  *youtube.com/*|*youtu.be/*) ;;
  *) echo "Isso nao parece um link do YouTube."; exit 1 ;;
esac

TIPO=$(escolher "O que baixar?" 1 "Video e audio" "So video" "So audio")
if [ "$TIPO" != "So audio" ]; then
  QUAL=$(escolher "Qualidade do video?" 1 "1080p" "720p" "480p" "1440p" "2160p (4K)" "Melhor disponivel")
  case "$QUAL" in 480p) ALT=480;; 720p) ALT=720;; 1080p) ALT=1080;; 1440p) ALT=1440;; 2160p*) ALT=2160;; *) ALT=99999;; esac
  H264=$(escolher "Converter para H.264 se vier em outro formato? (melhor para editar; 4K demora)" 1 "Sim" "Nao")
fi
if [ "$TIPO" != "So video" ]; then
  FMT=$(escolher "Formato do audio?" 1 "mp3" "m4a" "wav" "opus" "flac")
fi

echo; c "Trecho (opcional). Deixe em branco para baixar tudo."
read -r -p "Inicio (ex.: 1:20): " INI </dev/tty
read -r -p "Fim (ex.: 2:45): " FIM </dev/tty
TRECHO=()
if [ -n "$INI" ] || [ -n "$FIM" ]; then TRECHO=(--download-sections "*${INI:-0}-${FIM:-inf}" --force-keyframes-at-cuts); fi

COMUM=(--no-playlist --restrict-filenames --js-runtimes node --retries 5 --fragment-retries 10 -P "$PASTA" -o "%(title).80B [%(id)s].%(ext)s")
python -c "import yt_dlp_ejs" 2>/dev/null || COMUM+=(--remote-components ejs:github)

ok=0
if [ "$TIPO" != "So audio" ]; then
  c "Baixando video..."
  rm -f "$HOME/.baixou"
  yt-dlp "${COMUM[@]}" "${TRECHO[@]}" \
    -f "bv*[height<=${ALT}][vcodec^=avc1]+ba[ext=m4a]/bv*[height<=${ALT}]+ba/b[height<=${ALT}]/b" \
    --merge-output-format mp4 --exec "echo {} > $HOME/.baixou" "$URL" || ok=1
  F=$(tail -n1 "$HOME/.baixou" 2>/dev/null)
  if [ -f "$F" ] && [ "$H264" = "Sim" ]; then
    COD=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 "$F")
    if [ "$COD" != "h264" ]; then
      c "Convertendo de $COD para H.264 (pode demorar)..."
      ffmpeg -v error -stats -y -i "$F" -c:v libx264 -preset veryfast -crf 16 -pix_fmt yuv420p \
        -c:a aac -b:a 192k -movflags +faststart "${F%.mp4}.tmp.mp4" && mv "${F%.mp4}.tmp.mp4" "$F"
    fi
  fi
  [ -f "$F" ] && echo "Video: $F ($(ffprobe -v error -select_streams v:0 -show_entries stream=width,height,codec_name -of csv=p=0 "$F"))"
fi
if [ "$TIPO" != "So video" ]; then
  c "Baixando audio..."
  yt-dlp "${COMUM[@]}" "${TRECHO[@]}" -f "ba/b" -x --audio-format "$FMT" --audio-quality 0 "$URL" || ok=1
fi

echo
if [ $ok = 0 ]; then c "Pronto! Arquivos em Downloads/Cenas"; else c "Algo falhou. Tente: baixar atualizar  (e depois baixe de novo)"; fi
command -v termux-media-scan >/dev/null && termux-media-scan -r "$PASTA" >/dev/null 2>&1
read -r -p "Enter para fechar" _ </dev/tty
FIMDOSCRIPT
chmod +x "$HOME/bin/baixar"

# compartilhar um video do YouTube para o Termux abre o menu
cat > "$HOME/bin/termux-url-opener" <<'FIMDOSCRIPT'
#!/data/data/com.termux/files/usr/bin/bash
"$HOME/bin/baixar" "$1"
FIMDOSCRIPT
chmod +x "$HOME/bin/termux-url-opener"

grep -q 'HOME/bin' "$HOME/.bashrc" 2>/dev/null || echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc"

echo
echo "== Pronto! =="
echo "No app do YouTube: Compartilhar > Termux. Ou digite: baixar"
echo "Os arquivos vao para Downloads/Cenas."
