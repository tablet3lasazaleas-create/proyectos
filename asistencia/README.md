# Asistencia y pagos

Aplicación compartida para registrar asistencia diaria y calcular el pago semanal del sábado.

## Acceso público

Cualquier persona con el enlace puede abrir la aplicación, consultar los registros de asistencia y pagos, y agregar, editar o eliminar personas. No se necesita iniciar sesión. Los datos se guardan en la misma base de Supabase para todos los dispositivos.

## Base de datos

La configuración usa `attendance_app_state` con políticas RLS que permiten leer y modificar el estado compartido al rol anónimo. Ejecuta `supabase-schema.sql` en el SQL Editor del proyecto Supabase `control-camiones` para instalar o actualizar esos permisos.

## Uso

- **Asistencia:** marca quién asistió cada día.
- **Nómina semanal:** suma la tarifa diaria de cada persona por sus asistencias de lunes a sábado.
- **Configuración:** agrega, edita, desactiva o elimina personas y ajusta el pago diario. La tarifa inicial sugerida por la aplicación es Q125, editable por persona.
