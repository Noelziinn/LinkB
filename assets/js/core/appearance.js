// Temas, animações e estilos de link (fonte única para painel e página pública).
// Os ids precisam existir como [data-theme], [data-animation] e
// [data-link-style] em assets/css/themes.css e no SQL.

window.LINKB_THEMES = [
  ["midnight", "Meia-noite"],
  ["aurora", "Aurora"],
  ["ocean", "Oceano"],
  ["sunset", "Pôr do sol", true],
  ["forest", "Floresta", true],
  ["paper", "Papel", true],
  ["sky", "Céu claro"],
  ["nature", "Natureza"],
  ["mono", "Minimalista"],
];

window.LINKB_ANIMATIONS = [
  ["none", "Sem animação"],
  ["fade", "Aparecer"],
  ["rise", "Subir", true],
  ["pop", "Expandir", true],
];

window.LINKB_LINK_STYLES = [
  ["pills", "Pills azul"],
  ["arrow", "Cards com seta"],
  ["minimal", "Minimalista"],
  ["block", "Bloco com ícone"],
];

window.LINKB_PLUS_THEMES = window.LINKB_THEMES.filter(([, , plus]) => plus).map(
  ([id]) => id,
);
window.LINKB_PLUS_ANIMATIONS = window.LINKB_ANIMATIONS.filter(
  ([, , plus]) => plus,
).map(([id]) => id);

// Todos os estilos de link são gratuitos por enquanto.
window.LINKB_PLUS_STYLES = [];
