# Entrega de tablets

Control compartido de cinco tablets. Registra qué asesor recibió cada tablet, quién marcó la entrega y quién recibió la devolución. El orden de los asesores se registra al pulsar **Entregar** conforme van llegando; se asigna la tablet libre con el número menor. Una devolución libera esa tablet para el siguiente asesor.

## Activar los registros compartidos

La app utiliza el proyecto Supabase configurado para Control de camiones. Para permitir que las personas abran el enlace sin iniciar sesión:

1. En Supabase, abre el proyecto `control-camiones` y entra a **SQL Editor**.
2. Ejecuta todo el contenido de [`supabase-schema.sql`](supabase-schema.sql).
3. Para administrar la lista de asesores, ejecuta también [`advisors-settings-schema.sql`](advisors-settings-schema.sql).
4. Abre el enlace de Tablets desde Nexo. En la parte superior, cada persona escribe su propio nombre en **Quién registra** antes de marcar una entrega o devolución.

El SQL solo crea la tabla de tablets y dos funciones de registro. El acceso anónimo permite ver los movimientos y llamar a esas funciones; no da acceso a las tablas de camiones ni de nómina. Cualquiera que tenga el enlace puede ver quién tiene las tablets y registrar movimientos. Los nombres de quien marca se ingresan manualmente y no se verifican con cuentas.

## Uso diario

- Selecciona la fecha de hoy y escribe quién está registrando.
- Al llegar un asesor, pulsa **Entregar** junto a su nombre. Se guarda la hora y se asigna automáticamente una de las cinco tablets disponibles.
- Al regresar, pulsa **Recibir** en su fila. Se registra quién recibió la tablet y la hora.
- Las filas históricas quedan disponibles para consulta usando el selector de fecha.
- En **Ajustes**, puedes agregar asesores, editar sus nombres y quitarlos de la lista activa. El historial conserva los nombres guardados en cada entrega; no se borra al quitar un asesor.

La aplicación y el esquema se guardan en el repositorio público. La tabla muestra nombres y movimientos del personal a cualquier visitante que llegue al enlace.
