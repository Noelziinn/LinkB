-- VERSÃO ANTIGA — NÃO APLICAR
-- Fonte: query salva "reserved-usernames" no SQL Editor do Supabase.
-- Mantida só como histórico: a versão atual da constraint está em
-- migrations/0002_social_login.sql (lista mais completa) e deve espelhar
-- RESERVED_USERNAMES em assets/js/core/config.js.

-- Bloqueia nomes de usuário que conflitam com páginas do site (ex.: seusite.com/login).
alter table public.profiles
  add constraint username_not_reserved
  check (username not in (
    'login', 'dashboard', 'u', 'index', 'admin', 'api', 'js', 'css', 'assets',
    'style', 'auth', 'signup', 'cadastro', 'settings', 'privacy', 'terms',
    'about', 'sobre', 'suporte', 'support', 'www', 'app', 'public', 'site'
  ));
