#!/usr/bin/env bash
#
# script.sh — cron diario (06:17): atualiza os datasets da home e do /debase,
# prova que o site constroi, commita e da push. O push dispara o GitHub Pages
# (.github/workflows/deploy.yml), entao os numeros publicados acompanham o dado.
#
#   17 6 * * * /caminho/para/script.sh >> /caminho/para/cron-update.log 2>&1
#
# Exit: 0 ok (inclusive "nada mudou") · 1 alguma etapa falhou, nada foi publicado.
#
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
# Cron nasce com PATH minimo: bun mora no homebrew.
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

fail() {
  echo "[cron] $*" >&2
  exit 1
}

command -v bun >/dev/null 2>&1 || fail "bun nao encontrado em $PATH"
cd "$REPO_ROOT" || fail "nao deu para entrar em $REPO_ROOT"

# Lock em /tmp: rodar duas vezes em paralelo duplica fetch e brigam no git.
LOCK="/tmp/btc-hub-cron.lock"
mkdir "$LOCK" 2>/dev/null || fail "outra execucao em andamento ($LOCK)"
trap 'rmdir "$LOCK" 2>/dev/null' EXIT

[ "$(git rev-parse --abbrev-ref HEAD)" = "main" ] \
  || fail "branch nao e main; nada e publicado de outra branch"

echo "=== $(date -u '+%Y-%m-%d %H:%M:%S') UTC: atualizando datasets ==="

# 0 = tudo fresco · 2 = busca rodou mas o upstream ainda nao publicou novo dado
# (CPI mensal, Big Mac semestral). 1/3 = um updater falhou de verdade: sem dado
# confiavel, entao aborta antes de tocar no git.
# Uma repeticao: o SGS do BC responde 502 de vez em quando e um 502 unico nao
# pode congelar a publicacao para sempre.
bash scripts/update.sh
upd=$?
if [ $((upd & 1)) -ne 0 ]; then
  echo "[cron] update.sh exit $upd; repetindo em 60s"
  sleep 60
  bash scripts/update.sh
  upd=$?
  [ $((upd & 1)) -eq 0 ] || fail "update.sh saiu com $upd na repeticao; commit cancelado"
fi
echo "[cron] update.sh ok (exit $upd)"

# So o build: o diff e de CSV/JSON, entao lint/typecheck nao tem o que dizer
# sobre ele, e rodar o check completo falharia por WIP alheio a este script.
bun run build || fail "build falhou; commit cancelado"

git add -A -- public/datasets
if git diff --cached --quiet; then
  echo "[cron] datasets sem mudanca; nada a publicar"
  exit 0
fi

git commit -m "Refresh datasets behind the homepage and /debase" \
  || fail "commit falhou"
# Branch compartilhada: rebase do nosso commit em cima do que chegou.
git pull --rebase origin main || fail "rebase falhou"
git push origin main || fail "push falhou"

echo "[cron] publicado: $(git rev-parse --short HEAD)"
