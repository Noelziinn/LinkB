-- =========================================
-- APARÊNCIA DO PERFIL (temas de fundo e animações)
-- Fase 1: todos os temas/animações são gratuitos.
-- Aplique depois de 0006_security_functions.sql.
-- =========================================

alter table public.profiles
  add column if not exists theme text not null default 'midnight',
  add column if not exists animation text not null default 'none';

-- Ids precisam coincidir com assets/js/core/appearance.js e
-- assets/css/themes.css ([data-theme] / [data-animation]).
alter table public.profiles drop constraint if exists profiles_theme_valid;
alter table public.profiles
  add constraint profiles_theme_valid
  check (theme in ('midnight', 'aurora', 'sunset', 'ocean', 'forest', 'paper'));

alter table public.profiles drop constraint if exists profiles_animation_valid;
alter table public.profiles
  add constraint profiles_animation_valid
  check (animation in ('none', 'fade', 'rise', 'pop'));
