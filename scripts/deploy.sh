#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

STACK_NAME="dralexandre"
SERVICE_NAME="web"
IMAGE_NAME="dralexandre-site"
STACK_FILE="docker-stack.yml"
PUBLIC_URL="https://medicinapreventiva.alexandreejaquellyne.com.br/"

echo "==> Confirmando branch atual"
current_branch="$(git rev-parse --abbrev-ref HEAD)"
if [ "$current_branch" != "main" ]; then
  echo "ERRO: branch atual é '$current_branch', esperado 'main'." >&2
  exit 1
fi

echo "==> Confirmando árvore de trabalho limpa"
if [ -n "$(git status --porcelain)" ]; then
  echo "ERRO: árvore de trabalho possui alterações não commitadas." >&2
  git status --short
  exit 1
fi

echo "==> Executando validate.sh"
bash scripts/validate.sh

GIT_SHA="$(git rev-parse --short HEAD)"
echo "==> SHA curto do commit: $GIT_SHA"

echo "==> Construindo imagem ${IMAGE_NAME}:${GIT_SHA}"
docker build -t "${IMAGE_NAME}:${GIT_SHA}" .

echo "==> Implantando stack ${STACK_NAME}"
IMAGE_TAG="${GIT_SHA}" docker stack deploy --resolve-image never -c "${STACK_FILE}" "${STACK_NAME}"

echo "==> Aguardando convergência do serviço ${STACK_NAME}_${SERVICE_NAME}"
attempts=0
max_attempts=30
until [ "$attempts" -ge "$max_attempts" ]; do
  replicas="$(docker service ls --filter "name=${STACK_NAME}_${SERVICE_NAME}" --format '{{.Replicas}}')"
  echo "    réplicas: ${replicas:-desconhecido} (tentativa $((attempts+1))/${max_attempts})"
  if [ "$replicas" = "1/1" ]; then
    echo "==> Serviço convergiu: ${replicas}"
    break
  fi
  attempts=$((attempts+1))
  sleep 5
done

if [ "$replicas" != "1/1" ]; then
  echo "ERRO: serviço não convergiu para 1/1 após ${max_attempts} tentativas." >&2
  docker stack ps "${STACK_NAME}" --no-trunc
  exit 1
fi

echo "==> Validando serviço"
docker service inspect "${STACK_NAME}_${SERVICE_NAME}" --pretty

echo "==> Validando URL pública"
if command -v curl >/dev/null 2>&1; then
  http_status="$(curl -s -o /dev/null -w '%{http_code}' "$PUBLIC_URL" || echo "000")"
  echo "    HTTP status: ${http_status}"
  if [ "$http_status" != "200" ]; then
    echo "AVISO: URL pública não retornou 200 (status ${http_status}). Verifique DNS/certificado antes de considerar o deploy concluído." >&2
  fi
else
  echo "AVISO: curl não disponível, pulando checagem da URL pública."
fi

echo "==> Deploy concluído: imagem ${IMAGE_NAME}:${GIT_SHA} implantada na stack ${STACK_NAME}"
echo "${GIT_SHA}" > "/tmp/dralexandre-last-deployed-tag" 2>/dev/null || true
