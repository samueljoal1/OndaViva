(function () {
  const cfg = window.ONDAVIVA_CONFIG;
  if (!cfg || !cfg.SUPABASE_URL || !cfg.SUPABASE_ANON_KEY ||
      cfg.SUPABASE_URL.includes("TU-PROYECTO") || cfg.SUPABASE_ANON_KEY.includes("TU_CLAVE")) {
    console.warn("Onda Viva: configura js/config.js para conectar Supabase.");
    return;
  }
  if (!window.supabase || !window.supabase.createClient) {
    console.error("No se pudo cargar Supabase JS.");
    return;
  }
  window.ondaVivaClient = window.supabase.createClient(cfg.SUPABASE_URL, cfg.SUPABASE_ANON_KEY, {
    auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
  });
})();
