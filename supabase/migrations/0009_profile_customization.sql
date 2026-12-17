-- =========================================
-- PERSONALIZAÇÃO AVANÇADA
-- Foto de fundo (Storage + URL) e estilo dos links.
-- Aplique depois de 0008_plus_appearance.sql.
-- =========================================

alter table public.profiles
  add column if not exists link_style text not null default 'pills',
  add column if not exists background_url text;

-- Temas novos (mantém os antigos) — ids iguais a assets/js/core/appearance.js
alter table public.profiles drop constraint if exists profiles_theme_valid;
alter table public.profiles
  add constraint profiles_theme_valid
  check (theme in (
    'midnight', 'aurora', 'ocean', 'sunset', 'forest', 'paper',
    'sky', 'nature', 'mono'
  ));

alter table public.profiles drop constraint if exists profiles_link_style_valid;
alter table public.profiles
  add constraint profiles_link_style_valid
  check (link_style in ('pills', 'arrow', 'minimal', 'block'));

alter table public.profiles drop constraint if exists profiles_background_format;
alter table public.profiles
  add constraint profiles_background_format
  check (
    background_url is null
    or (char_length(background_url) <= 2000 and background_url ~* '^https?://')
  );

-- Bucket das fotos de fundo (público para leitura, dono edita a própria pasta)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'backgrounds',
  'backgrounds',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "backgrounds: dono envia na propria pasta" on storage.objects;
create policy "backgrounds: dono envia na propria pasta"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'backgrounds'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "backgrounds: dono ve os proprios" on storage.objects;
create policy "backgrounds: dono ve os proprios"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'backgrounds'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "backgrounds: dono apaga os proprios" on storage.objects;
create policy "backgrounds: dono apaga os proprios"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'backgrounds'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
