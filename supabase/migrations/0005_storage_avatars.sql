-- =========================================
-- FOTOS DE PERFIL (Supabase Storage)
-- Fonte: query salva "storage-avatars" no SQL Editor do Supabase.
-- Se algum "create policy" der erro de permissão, crie as 3 regras
-- em Storage > Policies com o mesmo conteúdo.
-- =========================================

-- 1) Bucket público "avatars": qualquer pessoa vê a foto pelo link,
--    mas só imagens e no máximo 2 MB por arquivo.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  2097152,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- 2) Cada pessoa só mexe na própria pasta (avatars/<id-do-usuario>/...)

-- Enviar
create policy "avatars: dono envia na propria pasta"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- Ver/listar os próprios arquivos (necessário para o delete funcionar)
create policy "avatars: dono ve os proprios"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- Apagar
create policy "avatars: dono apaga os proprios"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
