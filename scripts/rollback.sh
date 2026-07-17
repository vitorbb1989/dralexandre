#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

STACK_NAME="dralexandre"
SERVICE_NAME="web"
STACK_FILE="docker-stack.yml"

if [ "$#" -ne 1 ] || [ -z "${1:-}" ]; then
  echo "Uso: $0 <TAG_DA_IMAGEM_ANTERIOR>" >&2
  echo "Exemplo: $0 a1b2c3d" >&2
  exit 1
fi

PREVIOUS_TAG="$1"

echo "==> Verificando se a imagem dralexandre-site:${PREVIOUS_TAG} existe localmente"
if ! docker image inspect "dralexandre-site:${PREVIOUS_TAG}" >/dev/null 2>&1; then
  echo "ERRO: imagem dralexandre-site:${PREVIOUS_TAG} não encontrada localmente." >&2
  echo "Reconstrua a partir do commit correspondente antes de fazer rollback:" >&2
  echo "  git checkout ${PREVIOUS_TAG} -- . && docker build -t dralexandre-site:${PREVIOUS_TAG} ." >&2
  exit 1
fi

echo "==> Aplicando rollback para dralexandre-site:${PREVIOUS_TAG}"
IMAGE_TAG="${PREVIOUS_TAG}" docker stack deploy --resolve-image never -c "${STACK_FILE}" "${STACK_NAME}"

echo "==> Aguardando convergência"
sleep 5
docker stack ps "${STACK_NAME}" --no-trunc
docker service inspect "${STACK_NAME}_${SERVICE_NAME}" --pretty

echo "==> Rollback concluído para a tag ${PREVIOUS_TAG}"
