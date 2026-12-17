-- =========================================
-- LOGIN SOCIAL (Google / GitHub)
-- Fonte: query salva "social-login" no SQL Editor do Supabase.
-- Substitui a versão de handle_new_user() de 0001_schema.sql.
-- A constraint username_not_reserved aqui é a mais recente (a antiga está
-- em supabase/legacy/reserved_usernames.sql apenas como histórico).
-- =========================================

-- 1) Marca se a pessoa já escolheu o nome de usuário.
--    Contas antigas ficam como "já escolheu" (true).
alter table public.profiles
  add column if not exists username_set boolean not null default true;

-- 2) Cria o perfil no cadastro, agora também para contas sociais:
--    - sem username nos metadados -> gera um temporário e marca username_set = false
--    - aproveita nome e foto que vêm do Google/GitHub
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  chosen text := nullif(lower(trim(coalesce(meta->>'username', ''))), '');
  full_name text := nullif(trim(coalesce(meta->>'full_name', meta->>'name', '')), '');
  avatar text := coalesce(meta->>'avatar_url', meta->>'picture');
begin
  insert into public.profiles (id, username, display_name, avatar_url, username_set)
  values (
    new.id,
    coalesce(chosen, 'user' || substr(replace(new.id::text, '-', ''), 1, 8)),
    left(coalesce(full_name, chosen, 'Novo usuário'), 60),
    case
      when avatar ~* '^https?://' and char_length(avatar) <= 2000 then avatar
      else null
    end,
    chosen is not null
  );
  return new;
end;
$$;

-- 3) Atualiza a lista de nomes reservados (inclui as páginas novas).
--    Mantenha igual à RESERVED_USERNAMES de assets/js/core/config.js.
alter table public.profiles drop constraint if exists username_not_reserved;

alter table public.profiles
  add constraint username_not_reserved
  check (username not in (
    'login', 'dashboard', 'u', 'index', 'admin', 'api', 'js', 'css', 'assets',
    'style', 'auth', 'signup', 'cadastro', 'settings', 'privacy', 'terms',
    'about', 'sobre', 'suporte', 'support', 'www', 'app', 'public', 'site',
    'termos', 'privacidade', 'landing', 'reset', 'config', 'escolher'
  ));
