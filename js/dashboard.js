document.addEventListener("DOMContentLoaded", async () => {
  const client = window.ondaVivaClient;
  const $ = (id) => document.getElementById(id);

  const status = $("connection-status");
  const light = $("connection-light");
  const welcome = $("welcome");
  const accountName = $("account-name");
  const accountRole = $("account-role");
  const logout = $("logout");
  const refresh = $("refresh-dashboard");
  const message = $("dashboard-message");

  const metricElements = {
    presenters: $("active-presenters"),
    programs: $("active-programs"),
    pending: $("pending-reliefs"),
    covered: $("covered-reliefs")
  };

  if (!client) {
    setConnection("SIN CONFIGURAR", "error");
    welcome.textContent = "No se pudo iniciar la conexión con Supabase. Revisa js/config.js.";
    return;
  }

  const { data: sessionData, error: sessionError } = await client.auth.getSession();
  if (sessionError || !sessionData.session) {
    window.location.replace("login.html");
    return;
  }

  const userId = sessionData.session.user.id;
  const { data: profile, error: profileError } = await client
    .from("profiles")
    .select("display_name, role, is_active")
    .eq("id", userId)
    .single();

  if (profileError || !profile) {
    setConnection("ERROR DE PERFIL", "error");
    welcome.textContent = "La sesión existe, pero no se pudo verificar el perfil. Contacta a la coordinación.";
    console.error("Onda Viva: no se pudo consultar el perfil.", profileError);
    return;
  }

  if (profile.is_active !== true) {
    await client.auth.signOut();
    window.location.replace("login.html");
    return;
  }

  const displayName = profile.display_name?.trim() || "Usuario";
  const isCoordinator = profile.role === "coordinator";

  accountName.textContent = displayName.toLocaleUpperCase("es");
  accountRole.textContent = isCoordinator ? "COORDINACIÓN" : "PERSONAL OPERATIVO";
  welcome.textContent = `Bienvenido/a, ${displayName}. Estos son los indicadores disponibles en la base de datos.`;

  setConnection("CONECTADO", "online");
  refresh.disabled = false;

  async function countRows(table, configureQuery) {
    let query = client.from(table).select("id", { count: "exact", head: true });
    if (configureQuery) query = configureQuery(query);
    const { count, error } = await query;
    if (error) throw error;
    return count ?? 0;
  }

  function localDateString(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, "0");
    const day = String(date.getDate()).padStart(2, "0");
    return `${year}-${month}-${day}`;
  }

  function currentWeekRange() {
    const today = new Date();
    const monday = new Date(today.getFullYear(), today.getMonth(), today.getDate());
    const weekday = (monday.getDay() + 6) % 7;
    monday.setDate(monday.getDate() - weekday);
    const nextMonday = new Date(monday);
    nextMonday.setDate(nextMonday.getDate() + 7);
    return {
      start: localDateString(monday),
      end: localDateString(nextMonday)
    };
  }

  function setConnection(label, state) {
    status.textContent = label;
    light.dataset.state = state;
  }

  function showMessage(text, isError = false) {
    message.hidden = !text;
    message.textContent = text;
    message.dataset.state = isError ? "error" : "info";
  }

  async function loadMetrics() {
    refresh.disabled = true;
    refresh.classList.add("is-loading");
    showMessage("");

    const week = currentWeekRange();
    const jobs = [
      ["presenters", () => countRows("presenters", q => q.eq("is_active", true))],
      ["programs", () => countRows("programs", q => q.eq("is_active", true))],
      ["pending", () => countRows("relief_records", q => q.eq("status", "pending"))],
      ["covered", () => countRows("relief_records", q =>
        q.eq("status", "covered").gte("relief_date", week.start).lt("relief_date", week.end)
      )]
    ];

    const results = await Promise.allSettled(jobs.map(([, run]) => run()));
    let failed = 0;

    results.forEach((result, index) => {
      const key = jobs[index][0];
      if (result.status === "fulfilled") {
        metricElements[key].textContent = new Intl.NumberFormat("es").format(result.value);
      } else {
        metricElements[key].textContent = "—";
        failed += 1;
        console.error(`Onda Viva: error al cargar indicador "${key}".`, result.reason);
      }
    });

    if (failed > 0) {
      showMessage(
        `No se pudieron cargar ${failed} de ${jobs.length} indicadores. Comprueba las políticas RLS y que existan permisos de lectura para tu cuenta.`,
        true
      );
      setConnection("CONECTADO · DATOS PARCIALES", "warning");
    } else {
      showMessage("");
      setConnection("CONECTADO · DATOS ACTUALIZADOS", "online");
    }

    $("last-updated").textContent = `ACTUALIZADO ${new Date().toLocaleTimeString("es", {
      hour: "2-digit",
      minute: "2-digit"
    })}`;

    refresh.disabled = false;
    refresh.classList.remove("is-loading");
  }

  refresh.addEventListener("click", loadMetrics);

  logout.addEventListener("click", async () => {
    logout.disabled = true;
    const { error } = await client.auth.signOut();
    if (error) {
      console.error("Onda Viva: no se pudo cerrar la sesión.", error);
      logout.disabled = false;
      showMessage("No se pudo cerrar la sesión. Inténtalo nuevamente.", true);
      return;
    }
    window.location.replace("login.html");
  });

  await loadMetrics();
});
