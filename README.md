# Asistencia y pagos

Aplicación compartida para registrar asistencia diaria y calcular el pago semanal del sábado.

## Acceso público

Cualquier persona con el enlace puede abrir la aplicación, consultar los registros de asistencia y pagos, y agregar, editar o eliminar personas. No se necesita iniciar sesión. Los datos se guardan en la misma base de Supabase para todos los dispositivos.

## Base de datos

La configuración usa `attendance_app_state` con políticas RLS que permiten leer y modificar el estado compartido al rol anónimo. Ejecuta `supabase-schema.sql` en el SQL Editor del proyecto Supabase `control-camiones` para instalar o actualizar esos permisos.

## Uso

- **Asistencia:** marca quién asistió cada día. Junto a la asistencia, activa la casilla **Tiempo extra** cuando corresponda. No se registran horas de entrada ni de salida.
- **Tiempo extra:** cada casilla marcada suma Q25 fijos a la persona por ese día asistido. La casilla solo se puede marcar cuando la asistencia está registrada.
- **Nómina semanal:** suma los días asistidos de lunes a sábado, cuenta los días con tiempo extra y añade Q25 por cada uno. El pago extra y el total aparecen por persona y para todo el personal.
- **Configuración:** agrega, edita, desactiva o elimina personas; el sueldo diario sugerido es Q125 y puede editarse por persona.
