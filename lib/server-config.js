// Configurações públicas usadas pela Function do Vercel (api/u.js).
// Fica fora de /api de propósito: a Vercel publica QUALQUER arquivo da pasta
// /api como Function, então um módulo auxiliar lá dentro viraria um endpoint.
//
// ATENÇÃO: SUPABASE_URL e SUPABASE_ANON_KEY também estão em
// assets/js/core/supabase.js (o navegador não pode fazer require deste arquivo).
// Se trocar um, troque os dois.

const SUPABASE_URL = "https://kkryumgyaeamdfwngmwq.supabase.co";
const SUPABASE_ANON_KEY =
  "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imtrcnl1bWd5YWVhbWRmd25nbXdxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTUxNjA4NDAsImV4cCI6MjExMDczNjg0MH0.DEfVCgI_BDZ8OW-GKInYnGxPEoTk_6LlXOGk26dfH-Y";

const USERNAME_RE = /^[a-z0-9_]{3,30}$/;
const HOST_RE = /^[a-z0-9.-]+(:\d+)?$/i;

// Caminho da imagem usada quando o perfil não tem foto (OG/Twitter).
const LOGO_PATH = "/assets/images/logo.png";

module.exports = {
  SUPABASE_URL,
  SUPABASE_ANON_KEY,
  USERNAME_RE,
  HOST_RE,
  LOGO_PATH,
};
