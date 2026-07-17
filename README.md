# ALEXANDRE & JAQUELLYNE MEDICINA PREVENTIVA

Site institucional estático da empresa **ALEXANDRE SABOIA & JAQUELLYNE GURGEL MEDICINA PREVENTIVA LTDA** (CNPJ 33.203.172/0001-11), desenvolvido para demonstrar legitimidade empresarial, consistência cadastral e presença digital, com atuação do Dr. Alexandre Saboia (CRM-CE 9703 | RQE 8678) em Urologia, Uro-Oncologia e Cirurgia Robótica.

Este site **não garante** aprovação em processos de verificação empresarial (Meta Business ou qualquer outro). A aprovação depende também da documentação apresentada, do cadastro da empresa junto ao Meta e da consistência das informações configuradas na plataforma.

## Dados do projeto

- **Nome:** ALEXANDRE & JAQUELLYNE MEDICINA PREVENTIVA
- **Domínio:** dralexandresaboia.com.br
- **Tecnologia:** HTML, CSS e JavaScript estáticos — sem framework, sem processo de build.

## Estrutura de arquivos

```
/
├── index.html
├── styles.css
├── script.js
├── politica-de-privacidade.html
├── termos-de-uso.html
├── robots.txt
├── sitemap.xml
├── favicon.svg
├── README.md
├── vercel.json
└── assets/
    ├── logo.svg
    ├── dr-alexandre-hero.webp
    ├── dr-alexandre-institucional.webp
    └── dr-alexandre-og.webp
```

## Correções aplicadas nesta auditoria

| Problema | Correção |
|---|---|
| `logo.svg` estava na raiz | Movido para `assets/logo.svg`; todas as referências (3 páginas) atualizadas |
| JavaScript inline no `index.html`, incompatível com `script-src 'self'` | Extraído para `script.js`, carregado com `<script src="script.js" defer></script>` antes do `</body>` |
| `style="margin-top:40px"` inline em `termos-de-uso.html` | Substituído pela classe `.legal-emergency-notice` em `styles.css` |
| Navegação móvel ausente nas páginas legais | Adicionado botão acessível e carregamento do `script.js` em Política de Privacidade e Termos de Uso |
| JSON-LD inline sob CSP restritiva | Adicionado hash SHA-256 específico do bloco JSON-LD ao `script-src`, sem liberar `unsafe-inline` |
| CSP em `vercel.json` mantinha `'unsafe-inline'` em `style-src` para sustentar o estilo acima | Removido — `style-src` agora é `'self'` puro, junto com `script-src 'self'` |
| Todos os caminhos internos (`href`/`src` de CSS, JS, imagens, favicon, navegação) usavam barra inicial (`/estilo.css`) | Convertidos para caminhos relativos (`styles.css`, `assets/logo.svg`, `index.html#contato` etc.) — o projeto agora abre corretamente também via duplo clique no `index.html` (`file://`), sem precisar de servidor |

URLs absolutas que **devem permanecer absolutas** e foram mantidas assim de propósito: `canonical`, `og:url`, `og:image`, `twitter:image` e as URLs dentro do JSON-LD — são lidas por rastreadores (Meta, Google, Twitter) fora do contexto do navegador e precisam do domínio completo.

## Sobre as fotografias

O pacote final já inclui:

- `assets/dr-alexandre-hero.webp` — imagem do Dr. Alexandre de jaleco, 560 × 700 px.
- `assets/dr-alexandre-institucional.webp` — imagem institucional do Dr. Alexandre de blazer, 480 × 600 px.
- `assets/dr-alexandre-og.webp` — arte Open Graph, 1200 × 630 px.

As imagens foram preparadas a partir das capturas fornecidas nesta conversa, com recorte, redimensionamento e compressão WebP. Para máxima qualidade visual, os arquivos originais em alta resolução podem substituir essas versões posteriormente, mantendo exatamente os mesmos nomes e dimensões.

## Execução local

**Opção 0 — abrir diretamente:**
Com os caminhos agora relativos, basta dar duplo clique em `index.html` — CSS, `script.js` e imagens carregam corretamente sem servidor.

**Opção 1 — VS Code Live Server:**
Abra a pasta do projeto no VS Code, instale a extensão "Live Server" e clique em "Go Live" na barra inferior.

**Opção 2 — servidor HTTP simples do Python:**

```bash
python -m http.server 8080
```

Acesse em: `http://localhost:8080`

## Deploy com Vercel CLI

```bash
npm install -g vercel
vercel login
vercel
vercel --prod
```

Ao rodar `vercel` pela primeira vez, escolha o nome do projeto:

```
dr-alexandre-saboia
```

## Configuração do domínio na Vercel

1. No painel do projeto na Vercel, acesse **Settings → Domains**.
2. Adicione `dralexandresaboia.com.br` e defina-o como domínio principal.
3. Adicione também `www.dralexandresaboia.com.br` e configure-o para redirecionar para `dralexandresaboia.com.br`.
4. Os registros DNS exatos (A, CNAME ou ALIAS) devem ser copiados diretamente do painel da Vercel no momento da configuração — eles variam conforme o provedor de DNS e não devem ser presumidos previamente.
5. Aguarde a propagação e a emissão automática do certificado HTTPS pela Vercel.

## Deploy com Netlify

1. Acesse [app.netlify.com](https://app.netlify.com) e faça login.
2. Na tela de "Sites", arraste a pasta do projeto para a área de deploy manual (drag-and-drop) ou conecte um repositório Git.
3. Após o deploy, acesse **Site settings → Domain management → Add custom domain** e adicione `dralexandresaboia.com.br`.
4. Copie os registros DNS indicados pelo próprio painel da Netlify no momento da configuração.

## E-mails institucionais

É necessário criar caixas de e-mail ou redirecionamentos para:

- `contato@dralexandresaboia.com.br`
- `privacidade@dralexandresaboia.com.br`

Os registros **MX, SPF, DKIM e DMARC** devem ser configurados conforme as instruções específicas do provedor de e-mail escolhido (Google Workspace, Zoho Mail, etc.) — cada provedor fornece seus próprios valores exatos, que não devem ser presumidos previamente.

## Verificação do domínio no Meta Business

1. Acesse **Configurações da Empresa** no Meta Business Manager.
2. Abra a área de **Domínios**.
3. Adicione `dralexandresaboia.com.br`.
4. Selecione o método de verificação por **registro DNS (TXT)**.
5. Copie o registro TXT exato fornecido pelo Meta no momento da verificação (o valor é único por conta e não deve ser presumido).
6. Crie o registro TXT no painel de DNS do domínio.
7. Aguarde a propagação do DNS (pode levar de minutos a algumas horas, variando por provedor).
8. Retorne ao painel do Meta Business e solicite a verificação.

O tempo de análise e o resultado da verificação são definidos exclusivamente pelo Meta e não podem ser previstos ou garantidos por este projeto.

## Testes antes de solicitar a verificação

- [x] Fotografias de jaleco e blazer adicionadas; imagem Open Graph gerada.
- [x] Menu móvel aplicado à home e às páginas legais; validar novamente após o deploy em produção.
- [ ] Confirmar que o HTTPS está ativo e válido.
- [ ] Testar a página inicial (`/`).
- [ ] Testar a Política de Privacidade (`/politica-de-privacidade.html`).
- [ ] Testar os Termos de Uso (`/termos-de-uso.html`).
- [ ] Testar `robots.txt`.
- [ ] Testar `sitemap.xml`.
- [ ] Verificar a tag `canonical` em cada página.
- [ ] Verificar as tags Open Graph e Twitter Card.
- [ ] Verificar a validade do JSON-LD (Organization, MedicalBusiness, Physician, WebSite, WebPage).
- [ ] Conferir o CNPJ exibido no site.
- [ ] Conferir a razão social exibida no site.
- [ ] Conferir o endereço cadastral exibido no site.
- [ ] Conferir os telefones exibidos no site.
- [ ] Conferir os e-mails exibidos no site.
- [ ] Conferir o domínio configurado no Meta Business.
- [ ] Conferir se os mesmos dados aparecem nos documentos enviados ao Meta.
