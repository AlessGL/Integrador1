
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%!
    private String esc(String s) {
        if (s == null) return "";

        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Crear cuenta | ServiciosHogar</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/estilos.css">
</head>

<body class="auth-page">

    <main class="auth-card">

        <!-- LOGO -->
        <div class="centered">
            <a class="logo"
               href="${pageContext.request.contextPath}/panel">

                <span class="logo-icon">S</span>
                <span>ServiciosHogar</span>

            </a>
        </div>

        <!-- ENCABEZADO -->
        <h1>Crear una cuenta</h1>

        <p class="muted">
            Únete como comprador o proveedor.
        </p>

        <!-- MENSAJE DE ERROR -->
        <%
            String error = request.getParameter("error");

            if (error != null) {
        %>
            <div class="alert" role="alert">
                <%= esc(error) %>
            </div>
        <%
            }
        %>

        <!-- FORMULARIO -->
        <form action="${pageContext.request.contextPath}/registro"
              method="post">

            <label for="nombre">Nombre completo</label>
            <input
                class="field"
                id="nombre"
                type="text"
                name="nombre"
                maxlength="100"
                required
            >

            <label for="correo">Correo electrónico</label>
            <input
                class="field"
                id="correo"
                type="email"
                name="correo"
                maxlength="150"
                required
            >

            <label for="telefono">Teléfono</label>
            <input
                class="field"
                id="telefono"
                type="tel"
                name="telefono"
                maxlength="25"
            >

            <label for="rol">Tipo de cuenta</label>
            <select class="field" id="rol" name="rol" required>
                <option value="COMPRADOR">
                    Quiero contratar servicios
                </option>

                <option value="PROVEEDOR">
                    Quiero ofrecer servicios
                </option>
            </select>

            <label for="password">Contraseña</label>
            <input
                class="field"
                id="password"
                type="password"
                name="password"
                minlength="8"
                required
            >

            <label for="confirmar">Confirmar contraseña</label>
            <input
                class="field"
                id="confirmar"
                type="password"
                name="confirmar"
                minlength="8"
                required
            >

            <button class="btn btn-primary full" type="submit">
                Crear cuenta
            </button>

        </form>

        <!-- ENLACE AL LOGIN -->
        <p class="center muted">
            ¿Ya tienes cuenta?

            <a class="green"
               href="${pageContext.request.contextPath}/login">
                Inicia sesión
            </a>
        </p>

    </main>

</body>
</html>

