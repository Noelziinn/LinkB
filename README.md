# LinkB

Página de "link na bio": cada usuário cria um perfil em `/seunome` com seus
links, foto, bio, cor de destaque, tema de fundo, **foto de fundo**, quatro
estilos de link, animação e ordem dos links. Alguns temas/animações são
marcados como **Plus**: o bloqueio existe no painel e no banco, mas ainda não
há cobrança (ver `supabase/README.md`).

O visual das páginas segue a identidade do portfólio do Noel: base clara
azulada, tipografia serifada, botões em pílula e cartões arredondados.

- **Site:** https://linkb-bio.vercel.app
- **Repositório:** https://github.com/Noelziinn/LinkB
- **Hospedagem:** Vercel (site estático + a Function `api/u.js`)
- **Banco/autenticação:** Supabase (Postgres, Auth, Storage e RPC)
- **Anti-robô:** Cloudflare Turnstile (chave pública em `assets/js/core/config.js`)

## Estrutura

```
*.html                 páginas (mantidas na raiz para preservar as URLs)
api/u.js               Function que entrega u.html com meta tags OG/Twitter
lib/server-config.js   chaves públicas usadas pela Function
assets/css/            estilos (base, layout, auth, login, landing, dashboard, public, legal,
                       identity = identidade visual clara, themes = temas/estilos da página pública)
assets/js/core/        config.js, supabase.js e appearance.js (temas/animações)
assets/js/ui/          menu.js
assets/js/pages/       lógica de cada página
assets/images/         logo e favicons
supabase/migrations/   SQL versionado (ver supabase/README.md)
vercel.json            rewrite /:username e cabeçalhos de segurança
```

## Rodando local

Qualquer servidor estático na raiz serve bem:

```bash
npx serve .
# ou
python -m http.server 3000
```

- Página pública de teste: `http://localhost:3000/u.html?user=noel`
- Painel: `http://localhost:3000/dashboard.html`

No localhost o endereço público gerado no painel usa `u.html?user=...`;
no site publicado usa a URL curta `/seunome` (rewrite do `vercel.json`).

## Deploy

O deploy é feito pela Vercel a partir do repositório. A Function `api/u.js`
lê `u.html` do diretório do projeto (declarado em `includeFiles` no `vercel.json`)
e consulta o Supabase para gerar as tags de preview usadas por WhatsApp,
Telegram etc. A página em si continua carregando os dados via JavaScript.

`vercel.json` aplica uma CSP restritiva. Domínios adicionais (novo CDN, nova
fonte, novo provedor de login) precisam ser adicionados lá, senão o navegador
bloqueia o recurso em produção.

## Banco

Histórico e ordem de aplicação das migrations: `supabase/README.md`.
O banco em produção já está configurado — não reaplique as migrations nele.

## Atenção ao alterar

- Chaves do Supabase existem em `assets/js/core/supabase.js` e
  `lib/server-config.js`; mude as duas juntas (a anon key é pública, a
  segurança vem das policies RLS).
- `RESERVED_USERNAMES` em `assets/js/core/config.js` deve coincidir com o SQL.
- Limite de links em `assets/js/pages/dashboard.js` deve coincidir com o SQL.
