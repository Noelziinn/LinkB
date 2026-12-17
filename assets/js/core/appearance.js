// Temas e animações disponíveis (fonte única para o painel e a página pública).
// Os ids precisam existir como [data-theme="..."] / [data-animation="..."]
// em assets/css/themes.css e no constraint do SQL.
//
// Os ids em PLUS_* são exclusivos do LinkB Plus. A lista deve coincidir com
// a função enforce_plus_appearance() em supabase/migrations/0008_plus_appearance.sql.

window.LINKB_THEMES = [
  ["midnight", "Meia-noite"],
  ["aurora", "Aurora"],
  ["ocean", "Oceano"],
  ["sunset", "Pôr do sol", true],
  ["forest", "Floresta", true],
  ["paper", "Papel", true],
];

window.LINKB_ANIMATIONS = [
  ["none", "Sem animação"],
  ["fade", "Aparecer"],
  ["rise", "Subir", true],
  ["pop", "Expandir", true],
];

window.LINKB_PLUS_THEMES = window.LINKB_THEMES.filter(([, , plus]) => plus).map(
  ([id]) => id,
);
window.LINKB_PLUS_ANIMATIONS = window.LINKB_ANIMATIONS.filter(
  ([, , plus]) => plus,
).map(([id]) => id);
