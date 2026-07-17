# Deploy — ALEXANDRE & JAQUELLYNE MEDICINA PREVENTIVA

Domínio de produção: `https://medicinapreventiva.alexandreejaquellyne.com.br`

## Pré-requisitos no servidor

- Docker Swarm ativo (`docker info` deve mostrar `Swarm: active`).
- Traefik v3 já implantado e operacional, gerenciando `entrypoints`, `certresolver` e a rede compartilhada.
- Rede externa `minha_rede` já criada e utilizada pelo Traefik.
- Portainer, se usado, apenas para visualização — não é necessário para este deploy.

Antes do primeiro deploy, confirme os nomes reais da infraestrutura:

```bash
docker info
docker node ls
docker stack ls
docker service ls
docker network ls
docker network inspect minha_rede
docker service inspect <serviço-do-traefik> --pretty
```

Confirmado em produção (`docker service inspect traefik_traefik --pretty` e comparação com `nr1-almerio_site`, outro site estático na mesma infraestrutura):

| Item | Valor confirmado |
|---|---|
| Rede Traefik | `minha_rede` |
| EntryPoint HTTPS | `websecure` (porta 443; `web`/porta 80 redireciona para `websecure`) |
| Certresolver | `letsencryptresolver` |
| Label de rede | `traefik.swarm.network` (provider é `--providers.swarm=true`, não `traefik.docker.network`) |

Os labels em `docker-stack.yml` já refletem esses valores. Não altere a configuração global do Traefik para se adequar a este projeto.

## Diretório no servidor

```
/opt/dralexandre/
├── repo/       # clone do repositório, branch main
├── backups/    # backups com timestamp, nunca sobrescritos/apagados
├── deploy/     # artefatos de deploy, se necessário
└── logs/       # logs de deploy
```

Se `/opt/dralexandre` já existir com conteúdo desconhecido: liste o conteúdo, identifique o que é, faça backup com timestamp em `backups/` e não sobrescreva nada sem confirmar do que se trata.

## Passo a passo

```bash
cd /opt/dralexandre/repo
git fetch origin
git checkout main
git pull --ff-only origin main

GIT_SHA="$(git rev-parse --short HEAD)"

bash scripts/validate.sh

docker build -t "dralexandre-site:${GIT_SHA}" .

IMAGE_TAG="${GIT_SHA}" docker stack deploy \
  --resolve-image never \
  -c docker-stack.yml \
  dralexandre
```

Não use `latest`. Não implante se a validação ou o build falharem.

Alternativa: executar `bash scripts/deploy.sh`, que encapsula os passos acima (confere branch `main`, árvore limpa, roda `validate.sh`, builda com a tag do commit, implanta e aguarda convergência).

## Validação pós-deploy

```bash
docker stack services dralexandre
docker stack ps dralexandre --no-trunc
docker service inspect dralexandre_web --pretty
docker service logs --tail 100 dralexandre_web
```

Confirme: serviço 1/1, sem loop de reinicialização, imagem e tag corretas, rede `minha_rede`, router `dralexandre` com `Host(medicinapreventiva.alexandreejaquellyne.com.br)`.

## Testes públicos

```bash
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/politica-de-privacidade.html
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/termos-de-uso.html
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/robots.txt
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/sitemap.xml
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/assets/logo.svg
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/assets/dr-alexandre-hero.webp
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/assets/dr-alexandre-og.webp
curl -I https://medicinapreventiva.alexandreejaquellyne.com.br/rota-inexistente-teste
```

A última chamada deve retornar `404`. Verifique também:

```bash
curl -s https://medicinapreventiva.alexandreejaquellyne.com.br/ | grep -F "medicinapreventiva.alexandreejaquellyne.com.br"
curl -s https://medicinapreventiva.alexandreejaquellyne.com.br/ | grep -Ei "jaqueline|jacqueline|jaquelynne"
```

A segunda busca não deve retornar nenhuma linha.

## DNS

Antes do deploy público, valide:

```bash
dig +short medicinapreventiva.alexandreejaquellyne.com.br A
```

O resultado deve ser `185.182.184.175`. Se ainda não apontar:

1. Finalize o código, faça commit e push.
2. **Não** force emissão repetida de certificado.
3. **Não** reinicie o Traefik.
4. **Não** realize o deploy público.
5. Informe **DNS PENDENTE** e o registro necessário:

```
Tipo: A
Host: medicinapreventiva
Destino: 185.182.184.175
```

## Rollback

```bash
bash scripts/rollback.sh <TAG_ANTERIOR>
```

A tag anterior deve ser informada explicitamente (short SHA do commit correspondente à imagem já testada). O script nunca escolhe uma imagem automaticamente.

## Proibições neste deploy

- Não alterar/reiniciar o Traefik ou o Portainer.
- Não executar `docker system prune` ou equivalentes.
- Não publicar portas diretamente (tráfego somente via Traefik).
- Não remover redes, volumes, imagens ou serviços de outras stacks.
- Não usar a tag `latest`.
- Não fazer force push no repositório.
