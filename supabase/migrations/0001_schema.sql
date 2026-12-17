-- =========================================
-- ESTRUTURA INICIAL
-- Fonte: query salva "Untitled query" no SQL Editor do Supabase.
-- Aplica tabelas, RLS, criação automática de perfil e contador de cliques.
-- =========================================

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null check (username ~ '^[a-z0-9_]{3,30}$'),
  display_name text,
  bio text,
  avatar_url text,
  accent_color text default '#6366f1',
  created_at timestamptz default now()
);

create table public.links (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  subtitle text,
  url text not null check (url ~* '^https?://'),
  icon text default 'ph-link',
  position int default 0,
  featured boolean default false,
  active boolean default true,
  clicks int default 0,
  created_at timestamptz default now()
);

create index links_profile_idx on public.links(profile_id, position);

-- =========================================
-- SEGURANÇA (RLS)
-- =========================================

alter table public.profiles enable row level security;
alter table public.links enable row level security;

-- Perfis: qualquer um lê, só o dono edita
create policy "perfis visiveis a todos"
  on public.profiles for select using (true);

create policy "dono insere perfil"
  on public.profiles for insert with check (auth.uid() = id);

create policy "dono edita perfil"
  on public.profiles for update using (auth.uid() = id);

-- Links: público vê só os ativos, dono vê e gerencia todos
create policy "links ativos visiveis"
  on public.links for select
  using (active = true or auth.uid() = profile_id);

create policy "dono insere link"
  on public.links for insert with check (auth.uid() = profile_id);

create policy "dono edita link"
  on public.links for update using (auth.uid() = profile_id);

create policy "dono apaga link"
  on public.links for delete using (auth.uid() = profile_id);

-- =========================================
-- CRIA O PERFIL AUTOMATICAMENTE NO CADASTRO
-- (o username vem de options.data.username no signUp)
-- Versão original; 0002_social_login.sql substitui esta função.
-- =========================================

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, username, display_name)
  values (
    new.id,
    coalesce(
      lower(new.raw_user_meta_data->>'username'),
      'user' || substr(replace(new.id::text, '-', ''), 1, 8)
    ),
    coalesce(new.raw_user_meta_data->>'username', 'Novo usuário')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- =========================================
-- CONTADOR DE CLIQUES (visitantes não logados podem chamar)
-- =========================================

create or replace function public.increment_click(link_id uuid)
returns void
language sql
security definer set search_path = public
as $$
  update public.links set clicks = clicks + 1
    where id = link_id and active = true;
$$;

grant execute on function public.increment_click(uuid) to anon, authenticated;
