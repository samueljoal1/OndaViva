document.addEventListener("DOMContentLoaded", () => {
  const form = document.getElementById("login-form");
  if (!form) return;
  const message = document.getElementById("login-message");
  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    const client = window.ondaVivaClient;
    if (!client) {
      message.textContent = "La conexión aún no está configurada. Revisa js/config.js.";
      return;
    }
    const email = form.elements.email.value.trim();
    const password = form.elements.password.value;
    message.textContent = "Verificando acceso…";
    const { error } = await client.auth.signInWithPassword({ email, password });
    if (error) {
  console.error("ERROR DE AUTENTICACIÓN ONDA VIVA:", {
    message: error.message,
    status: error.status,
    code: error.code,
    name: error.name
  });

  message.textContent = `Error de acceso: ${error.message}`;
  return;
}
    window.location.href = "app.html";
  });
});
