#!/usr/bin/env bash
# Baixa video e/ou audio de um link do YouTube.
# Entradas por variaveis de ambiente: URL, TIPO, QUALIDADE, FORMATO_AUDIO, H264, INICIO, FIM
set -euo pipefail

case "$URL" in
  https://www.youtube.com/*|https://youtube.com/*|https://m.youtube.com/*|https://youtu.be/*|https://music.youtube.com/*) ;;
  *) echo "Link invalido: use um link do YouTube (https://...)."; exit 1 ;;
esac

mkdir -p saida
NOME='saida/%(title).80B [%(id)s]'

# altura maxima pela qualidade escolhida
case "$QUALIDADE" in
  480p) ALT=480 ;; 720p) ALT=720 ;; 1080p) ALT=1080 ;; 1440p) ALT=1440 ;;
  2160p*) ALT=2160 ;; *) ALT=99999 ;;
esac

# trecho opcional (ex.: 1:20 a 2:45)
TRECHO=()
if [ -n "${INICIO:-}" ] || [ -n "${FIM:-}" ]; then
  TRECHO=(--download-sections "*${INICIO:-0}-${FIM:-inf}" --force-keyframes-at-cuts)
fi

COMUM=(--no-playlist --restrict-filenames --no-progress --retries 5 --fragment-retries 10)

baixar_video () {
  # prefere H.264 (avc1) + AAC para abrir em qualquer editor; senao, o melhor na altura pedida
  local F="bv*[height<=${ALT}][vcodec^=avc1]+ba[ext=m4a]/bv*[height<=${ALT}]+ba/b[height<=${ALT}]/b"
  yt-dlp "${COMUM[@]}" "${TRECHO[@]}" -f "$F" --merge-output-format mp4 -o "${NOME}.%(ext)s" "$URL"

  if [ "${H264}" = "true" ]; then
    for f in saida/*.mp4; do
      c=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of csv=p=0 "$f")
      if [ "$c" != "h264" ]; then
        echo "Convertendo $f de $c para H.264..."
        ffmpeg -v error -y -i "$f" -c:v libx264 -preset veryfast -crf 16 -pix_fmt yuv420p \
          -c:a aac -b:a 192k -movflags +faststart "${f%.mp4}.h264.mp4"
        mv "${f%.mp4}.h264.mp4" "$f"
      fi
    done
  fi
}

baixar_audio () {
  local Q=0
  yt-dlp "${COMUM[@]}" "${TRECHO[@]}" -f "ba/b" -x --audio-format "$FORMATO_AUDIO" --audio-quality "$Q" \
    -o "${NOME}.%(ext)s" "$URL"
}

case "$TIPO" in
  "so video")  baixar_video ;;
  "so audio")  baixar_audio ;;
  *)           baixar_video; baixar_audio ;;
esac

# ficha de cada arquivo
for f in saida/*; do
  [ -f "$f" ] || continue
  case "$f" in *.txt) continue ;; esac
  {
    echo "$(basename "$f")"
    ffprobe -v error -show_entries format=duration:stream=codec_name,width,height -of compact=p=0 "$f" | sed 's/^/  /'
    echo "  tamanho: $(du -h "$f" | cut -f1)"
  } >> saida/info.txt
done
cat saida/info.txt
