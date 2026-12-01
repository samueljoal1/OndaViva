document.addEventListener("DOMContentLoaded", async () => {
  const client = window.ondaVivaClient;
  const themeButton = document.getElementById("theme-toggle");
  const applyTheme = () => {
    const dark = localStorage.getItem("onda-viva-theme") !== "light";
    document.body.classList.toggle("dark-mode", dark);
    if (themeButton) {
      themeButton.innerHTML = dark ? "☀ <span>Modo claro</span>" : "☾ <span>Modo oscuro</span>";
      themeButton.setAttribute("aria-pressed", String(dark));
    }
  };
  applyTheme();
  themeButton?.addEventListener("click", () => {
    localStorage.setItem("onda-viva-theme", document.body.classList.contains("dark-mode") ? "light" : "dark");
    applyTheme();
  });
  const $ = (id) => document.getElementById(id);
  const body = $("presenters-body");
  const dialog = $("presenter-dialog");
  const form = $("presenter-form");
  const message = $("page-message");
  const formMessage = $("form-message");
  const search = $("presenter-search");
  const newButton = $("new-presenter");
  const saveButton = $("save-presenter");
  let isCoordinator = false;
  let records = [];

  const setConnection = (label, state) => {
    $("connection-status").textContent = label;
    $("connection-light").dataset.state = state;
  };
  const showMessage = (text, error = false) => {
    message.hidden = !text;
    message.textContent = text;
    message.dataset.state = error ? "error" : "info";
  };
  const showFormMessage = (text, error = false) => {
    formMessage.textContent = text;
    formMessage.dataset.state = error ? "error" : "info";
  };
  const escapeText = (value) => String(value ?? "").replace(/[&<>"']/g, char => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
  })[char]);

  if (!client) {
    setConnection("SIN CONFIGURAR", "error");
    showMessage("No se pudo iniciar la conexión con Supabase. Revisa js/config.js.", true);
    return;
  }

  const { data: sessionData, error: sessionError } = await client.auth.getSession();
  if (sessionError || !sessionData.session) {
    window.location.replace("login.html");
    return;
  }

  const { data: profile, error: profileError } = await client
    .from("profiles")
    .select("display_name, role, is_active")
    .eq("id", sessionData.session.user.id)
    .single();

  if (profileError || !profile || profile.is_active !== true) {
    setConnection("ERROR DE PERFIL", "error");
    showMessage("No se pudo validar el perfil activo. Contacta a la coordinación.", true);
    return;
  }

  isCoordinator = profile.role === "coordinator";
  $("account-name").textContent = (profile.display_name || "USUARIO").toLocaleUpperCase("es");
  $("account-role").textContent = isCoordinator ? "COORDINACIÓN" : "PERSONAL OPERATIVO";
  if (isCoordinator) {
    newButton.hidden = false;
    $("actions-heading").hidden = false;
  }

  async function loadPresenters() {
    setConnection("CONSULTANDO DIRECTORIO", "warning");
    showMessage("");
    const { data, error } = await client
      .from("presenters")
      .select("id, code, full_name, is_active, can_cover_reliefs, notes")
      .order("full_name", { ascending: true });

    if (error) {
      console.error("Onda Viva: error al consultar presentadores.", error);
      setConnection("ERROR DE CONSULTA", "error");
      showMessage("No se pudo cargar el directorio. Comprueba las políticas RLS de presenters.", true);
      body.innerHTML = `<tr><td colspan="${isCoordinator ? 5 : 4}" class="empty-cell">No fue posible cargar los registros.</td></tr>`;
      return;
    }

    records = (data || []).sort((a, b) => String(a.full_name || "").localeCompare(String(b.full_name || ""), "es", { sensitivity: "base" }));
    $("presenter-count").textContent = `${records.length} REGISTROS`;
    renderRows();
    setConnection("DIRECTORIO ACTUALIZADO", "online");
  }

  function renderRows() {
    const term = search.value.trim().toLocaleLowerCase("es");
    const filtered = records.filter(item =>
      `${item.full_name || ""} ${item.code || ""}`.toLocaleLowerCase("es").includes(term)
    );

    if (!filtered.length) {
      body.innerHTML = `<tr><td colspan="${isCoordinator ? 5 : 4}" class="empty-cell">${records.length ? "No hay coincidencias con la búsqueda." : "Todavía no hay presentadores registrados."}</td></tr>`;
      return;
    }

    body.innerHTML = filtered.map(item => `
      <tr>
        <td class="code-cell">${escapeText(item.code || "—")}</td>
        <td><strong>${escapeText(item.full_name)}</strong></td>
        <td><span class="state-pill ${item.is_active ? "is-active" : "is-inactive"}">${item.is_active ? "ACTIVO" : "INACTIVO"}</span></td>
        <td>${item.can_cover_reliefs ? "SÍ" : "NO"}</td>
        ${isCoordinator ? `<td class="row-actions">
          <button type="button" class="table-action" data-action="edit" data-id="${escapeText(item.id)}">EDITAR</button>
          <button type="button" class="table-action ${item.is_active ? "danger-action" : ""}" data-action="toggle-active" data-id="${escapeText(item.id)}">${item.is_active ? "DESACTIVAR" : "ACTIVAR"}</button>
        </td>` : ""}
      </tr>
    `).join("");
  }

  function openCreateDialog() {
    form.reset();
    $("presenter-id").value = "";
    $("dialog-title").textContent = "Nuevo presentador";
    $("presenter-active").checked = true;
    $("presenter-reliefs").checked = true;
    showFormMessage("");
    dialog.showModal();
  }

  function openEditDialog(item) {
    form.reset();
    $("presenter-id").value = item.id;
    $("presenter-code").value = item.code || "";
    $("presenter-name").value = item.full_name || "";
    $("presenter-notes").value = item.notes || "";
    $("presenter-active").checked = item.is_active;
    $("presenter-reliefs").checked = item.can_cover_reliefs;
    $("dialog-title").textContent = "Editar presentador";
    showFormMessage("");
    dialog.showModal();
  }

  newButton.addEventListener("click", openCreateDialog);
  search.addEventListener("input", renderRows);
  $("close-dialog").addEventListener("click", () => dialog.close());
  $("cancel-dialog").addEventListener("click", () => dialog.close());

  body.addEventListener("click", async (event) => {
    const button = event.target.closest("button[data-action]");
    if (!button || !isCoordinator) return;
    const item = records.find(record => record.id === button.dataset.id);
    if (!item) return;

    if (button.dataset.action === "edit") {
      openEditDialog(item);
      return;
    }

    if (button.dataset.action === "toggle-active") {
      const nextState = !item.is_active;
      const verb = nextState ? "activar" : "desactivar";
      const confirmed = window.confirm(`¿Deseas ${verb} a ${item.full_name}? El historial y sus asignaciones se conservarán.`);
      if (!confirmed) return;
      button.disabled = true;
      const { error } = await client.from("presenters").update({ is_active: nextState }).eq("id", item.id);
      if (error) {
        console.error("Onda Viva: error al cambiar el estado del presentador.", error);
        showMessage(`No se pudo ${verb} el presentador: ${error.message}`, true);
        button.disabled = false;
        return;
      }
      showMessage(nextState ? "Presentador activado correctamente." : "Presentador desactivado. Se conservó su historial.");
      await loadPresenters();
    }
  });

  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    if (!isCoordinator) return;

    const id = $("presenter-id").value;
    const fullName = $("presenter-name").value.trim();
    if (!fullName) {
      showFormMessage("El nombre completo es obligatorio.", true);
      return;
    }

    const payload = {
      code: $("presenter-code").value.trim() || null,
      full_name: fullName,
      notes: $("presenter-notes").value.trim() || null,
      is_active: $("presenter-active").checked,
      can_cover_reliefs: $("presenter-reliefs").checked
    };

    saveButton.disabled = true;
    saveButton.textContent = "GUARDANDO…";
    showFormMessage("");

    const result = id
      ? await client.from("presenters").update(payload).eq("id", id)
      : await client.from("presenters").insert(payload);

    if (result.error) {
      console.error("Onda Viva: error al guardar presentador.", result.error);
      const friendly = result.error.code === "23505"
        ? "Ese código ya está asignado a otro presentador."
        : `No se pudo guardar: ${result.error.message}`;
      showFormMessage(friendly, true);
      saveButton.disabled = false;
      saveButton.textContent = "GUARDAR PRESENTADOR";
      return;
    }

    dialog.close();
    saveButton.disabled = false;
    saveButton.textContent = "GUARDAR PRESENTADOR";
    showMessage(id ? "Presentador actualizado correctamente." : "Presentador creado correctamente.");
    await loadPresenters();
  });

  $("logout").addEventListener("click", async () => {
    $("logout").disabled = true;
    const { error } = await client.auth.signOut();
    if (error) {
      console.error("Onda Viva: no se pudo cerrar sesión.", error);
      $("logout").disabled = false;
      showMessage("No se pudo cerrar la sesión. Inténtalo nuevamente.", true);
      return;
    }
    window.location.replace("login.html");
  });

  dialog.addEventListener("click", (event) => {
    if (event.target === dialog) dialog.close();
  });

  await loadPresenters();
});
