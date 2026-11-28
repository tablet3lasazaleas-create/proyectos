# Control de camiones

Aplicación para registrar distribuidores, camiones por placa y movimientos de ingreso y egreso. Cada tarjeta muestra el conteo independiente de camionadas: se cuenta cada ingreso asociado a ese camión una sola vez. La pestaña **Asistencia de camiones** registra por fecha si cada camión vino y cuántas camionadas hizo; estos datos también se comparten entre dispositivos.

Los registros se comparten entre dispositivos mediante el proyecto Supabase `control-camiones`. La app conserva una copia local y sincroniza los movimientos nuevos al espacio compartido.

En la pestaña **Administrar** puedes cambiar el distribuidor, la placa y la tarifa por camionada de cada camión, quitar camiones conservando su historial y eliminar movimientos incorrectos. Las eliminaciones y tarifas se sincronizan entre dispositivos.

Al agregar o editar un camión, define su tarifa habitual por camionada en quetzales. Al registrar cada ingreso o egreso, el monto se propone con esa tarifa y puedes ajustarlo para ese movimiento. El historial conserva el monto registrado; cada tarjeta suma los movimientos del camión y el dashboard muestra la suma acumulada de todos los montos registrados (ingresos más egresos).

## Acceso público por enlace

La app abre sin iniciar sesión y sincroniza mediante el proyecto Supabase `control-camiones` (`edakzkemdlgsbirikems`). Si la tabla compartida no existe, créala con [`supabase/schema.sql`](supabase/schema.sql). La política de acceso público está documentada en [`supabase/public-link-access.sql`](supabase/public-link-access.sql).

**Al habilitarlo, cualquier persona puede leer, agregar y modificar el registro compartido completo**, incluidos distribuidores, placas, fotos, camionadas y movimientos con montos. El enlace no funciona como contraseña: quien obtenga acceso al sitio también puede usar la API pública de Supabase. La aplicación no identifica quién realizó cada cambio.

`supabase-config.js` contiene únicamente la URL del proyecto y su publishable key. Estas pueden estar en el frontend porque Row Level Security está activo. No publicar contraseñas de base de datos ni claves `secret` o `service_role`.
