# Control de facturas

Aplicación web responsive para registrar y cuadrar comprobantes. Permite tomar o adjuntar una foto desde el celular, registrar fecha, monto, categoría, proveedor, número, persona responsable y notas, filtrar registros, ver totales y descargar el resultado filtrado como CSV.

## Preparar la base compartida

1. Abre el proyecto Supabase que ya usa Nexo.
2. Entra a **SQL Editor** y crea una consulta nueva.
3. Copia y ejecuta [`supabase/setup.sql`](supabase/setup.sql).
4. Publica la carpeta `facturas/` junto con la actualización de Nexo.

La página usa `../control-camiones/supabase-config.js`. Cualquier persona con acceso al enlace puede consultar, agregar, modificar y eliminar registros y ver las imágenes. La foto se reduce en el navegador antes de subirla. La lista se actualiza automáticamente cada 15 segundos.

Las facturas no se publican por OCR ni se extraen automáticamente: se fotografía el comprobante y los campos se llenan manualmente para evitar errores de lectura.
