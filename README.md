# baixar-cenas

Baixa vídeo e áudio do YouTube para as cenas do canal **@antesdedormir.fe**.

## No Termux (recomendado: usa a sua internet)

1. No Termux: `termux-setup-storage` (toque em Permitir).
2. Rode o instalador: `bash ~/storage/downloads/instalar-baixar-termux.sh` (o arquivo `termux/instalar.sh` deste repositório).
3. No app do YouTube: **Compartilhar › Termux**. Aparece o menu: vídeo e/ou áudio, qualidade, formato do áudio, H.264 e trecho.
4. Os arquivos vão para **Downloads/Cenas**. Se parar de funcionar: `baixar atualizar`.

## Pelo GitHub Actions (costuma ser bloqueado pelo YouTube)

1. Abra **Actions** › **Baixar do YouTube** › **Run workflow**.
2. Cole o link e escolha:
   - **O que baixar:** vídeo e áudio, só vídeo ou só áudio
   - **Qualidade:** 480p, 720p, 1080p (padrão), 1440p, 4K ou a melhor disponível
   - **Formato do áudio:** mp3, m4a, wav, opus ou flac
   - **H.264:** converte o vídeo para H.264 se ele vier em VP9/AV1 (melhor para editar)
   - **Início/fim (opcional):** baixa só um trecho, ex.: `1:20` a `2:45`
3. Quando terminar (bolinha verde), abra a execução e baixe **baixado** em *Artifacts*. Os arquivos ficam lá por 3 dias.

## Pelo Claude

Mande o link no chat. O Claude dispara o download com as mesmas opções e pega o arquivo direto para a produção do vídeo.

## Observações

- O YouTube às vezes bloqueia downloads vindos dos servidores do GitHub ("confirme que você não é um robô"). Quando isso acontece, o download falha; não há contorno aqui.
- Cenas de filmes têm direitos autorais. Use só trechos curtos, para comentário e reflexão.
