-- =========================================
-- LIMITES NO BANCO (valem mesmo se alguém burlar o front-end)
-- Fonte: query salva "Limits" no SQL Editor do Supabase.
-- Se der erro de "constraint already exists", é porque já rodou.
-- =========================================

-- ----- Tamanho e formato dos campos do perfil -----
alter table public.profiles
  add constraint profiles_display_name_len check (display_name is null or char_length(display_name) <= 60),
  add constraint profiles_bio_len          check (bio is null or char_length(bio) <= 160),
  add constraint profiles_avatar_format    check (avatar_url is null or (char_length(avatar_url) <= 2000 and avatar_url ~* '^https?://')),
  add constraint profiles_color_format     check (accent_color is null or accent_color ~ '^#[0-9a-fA-F]{6}$');

-- ----- Tamanho e formato dos campos dos links -----
alter table public.links
  add constraint links_title_len    check (char_length(title) between 1 and 60),
  add constraint links_subtitle_len check (subtitle is null or char_length(subtitle) <= 80),
  add constraint links_url_len      check (char_length(url) <= 2000),
  add constraint links_icon_format  check (icon is null or icon ~ '^ph-[a-z0-9-]+$');

-- ----- Máximo de links por conta (troque o 30 se quiser outro limite) -----
create or replace function public.enforce_link_limit()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  if (select count(*) from public.links where profile_id = new.profile_id) >= 30 then
    raise exception 'LINK_LIMIT_REACHED';
  end if;
  return new;
end;
$$;

create trigger links_limit
  before insert on public.links
  for each row execute function public.enforce_link_limit();
