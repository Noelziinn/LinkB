-- =========================================
-- LIMPEZA DE PERMISSÕES (Security Advisor)
-- Fonte: query salva "security-functions" no SQL Editor do Supabase.
-- Aplica depois das funções dos arquivos anteriores.
-- =========================================

-- Estas duas funções só existem para rodar como gatilho (trigger).
-- Ninguém precisa chamá-las pela API, então tiramos a permissão de executar.
-- Os gatilhos continuam funcionando normalmente.
revoke execute on function public.enforce_link_limit() from public, anon, authenticated;
revoke execute on function public.handle_new_user() from public, anon, authenticated;

-- Garantia extra: o serviço de autenticação do Supabase mantém acesso
-- à função que cria o perfil no cadastro.
grant execute on function public.handle_new_user() to supabase_auth_admin;

-- NÃO mexa nestas duas (o aviso delas é esperado):
--   public.increment_click(uuid)   -> precisa ser chamada por visitantes sem login
--   public.delete_my_account()     -> só apaga a conta de quem está logado (auth.uid())
