-- =========================================
-- LINKB PLUS (estrutura, sem cobrança ainda)
-- Temas/animações exclusivos ficam bloqueados no front e no banco.
-- Aplique depois de 0007_profile_appearance.sql.
-- =========================================

-- 1) Assinaturas. Nenhuma política de insert/update/delete para authenticated:
--    só service_role (painel administrativo/future checkout) pode escrever.
create table if not exists public.subscriptions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  plan text not null default 'free' check (plan in ('free', 'plus')),
  status text not null default 'active' check (status in ('active', 'canceled', 'expired')),
  current_period_end timestamptz,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.subscriptions enable row level security;

drop policy if exists "usuario ve sua assinatura" on public.subscriptions;
create policy "usuario ve sua assinatura"
  on public.subscriptions for select
  to authenticated
  using (auth.uid() = user_id);

-- 2) Verificação de Plus. A versão com parâmetro é interna (trigger).
create or replace function public.user_is_plus(p_user uuid)
returns boolean
language sql
stable
security definer set search_path = public, auth
as $$
  select exists (
    select 1 from public.subscriptions
    where user_id = p_user
      and plan = 'plus'
      and status = 'active'
      and (current_period_end is null or current_period_end > now())
  );
$$;

revoke execute on function public.user_is_plus(uuid) from public, anon, authenticated;
grant execute on function public.user_is_plus(uuid) to service_role;

-- Versão que o navegador pode chamar: sempre a conta logada.
create or replace function public.my_is_plus()
returns boolean
language sql
stable
security definer set search_path = public, auth
as $$
  select public.user_is_plus(auth.uid());
$$;

revoke execute on function public.my_is_plus() from public, anon;
grant execute on function public.my_is_plus() to authenticated;

-- 3) Ids exclusivos precisam coincidir com assets/js/core/appearance.js.
--    Contas que já haviam escolhido um tema Plus antes desta migration voltam
--    ao padrão (não existe assinatura ativa ainda).
update public.profiles
  set theme = 'midnight'
  where theme in ('sunset', 'forest', 'paper');

update public.profiles
  set animation = 'none'
  where animation in ('rise', 'pop');

create or replace function public.enforce_plus_appearance()
returns trigger
language plpgsql
security definer set search_path = public, auth
as $$
begin
  if new.theme in ('sunset', 'forest', 'paper')
     or new.animation in ('rise', 'pop') then
    if not public.user_is_plus(new.id) then
      raise exception 'PLUS_REQUIRED';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_plus_appearance on public.profiles;
create trigger profiles_plus_appearance
  before insert or update of theme, animation on public.profiles
  for each row execute function public.enforce_plus_appearance();

revoke execute on function public.enforce_plus_appearance() from public, anon, authenticated;
grant execute on function public.enforce_plus_appearance() to supabase_auth_admin;
