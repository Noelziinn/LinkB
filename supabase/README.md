# Banco de dados (Supabase)

As migrations aqui vieram das queries salvas no **SQL Editor** do projeto Supabase.
O painel do projeto mostra "No migrations", então esses arquivos são a fonte
versionada da estrutura — não reaplique-os em um banco que já está funcionando.

## Ordem de aplicação (banco novo)

1. `migrations/0001_schema.sql` — tabelas, RLS, trigger de perfil, `increment_click`
2. `migrations/0002_social_login.sql` — `username_set`, trigger atualizado, nomes reservados
3. `migrations/0003_limits.sql` — constraints de tamanho e limite de 30 links
4. `migrations/0004_delete_account.sql` — `delete_my_account()`
5. `migrations/0005_storage_avatars.sql` — bucket `avatars` e policies
6. `migrations/0006_security_functions.sql` — revogações de execute
7. `migrations/0007_profile_appearance.sql` — colunas `theme` e `animation`
8. `migrations/0008_plus_appearance.sql` — tabela `subscriptions`, RPC `my_is_plus` e bloqueio de temas/animações Plus
9. `migrations/0009_profile_customization.sql` — colunas `link_style`/`background_url`, novos temas e bucket `backgrounds`

`legacy/reserved_usernames.sql` é a versão antiga da constraint e **não** deve ser aplicada.

## Sincronia obrigatória

- `RESERVED_USERNAMES`, em `assets/js/core/config.js` ↔ constraint
  `username_not_reserved` de `0002_social_login.sql`.
- URL e anon key do Supabase em `assets/js/core/supabase.js` ↔ `lib/server-config.js`.
- Limite de links: `MAX_LINKS` em `assets/js/pages/dashboard.js` ↔ `enforce_link_limit()` em `0003_limits.sql`.
- Ids de tema/animação: `assets/js/core/appearance.js` ↔ constraints de `0007_profile_appearance.sql` ↔ seletores de `assets/css/themes.css`.
- Ids Plus: `LINKB_PLUS_THEMES` / `LINKB_PLUS_ANIMATIONS` em `assets/js/core/appearance.js` ↔ `enforce_plus_appearance()` em `0008_plus_appearance.sql`.
- Estilos de link: `LINKB_LINK_STYLES` em `assets/js/core/appearance.js` ↔ constraint `profiles_link_style_valid` de `0009_profile_customization.sql` ↔ seletores `[data-link-style]` de `assets/css/themes.css`.
- Para ativar o Plus para alguém, insira uma linha em `public.subscriptions` com `plan='plus'`, `status='active'` (via `service_role`, não pelo anon key). Ainda não existe cobrança automática.
