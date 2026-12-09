# Migraciones

Carpeta destinada a reunir los scripts, instrucciones y recursos necesarios para realizar y documentar migraciones de datos o cambios de estructura del proyecto.

## Contenido

| Carpeta | Descripción |
|---|---|
| [auditorias-externas/](auditorias-externas/) | Datos paramétricos del submódulo de Auditorías Externas (#970): parámetro «Auditoría Externa» en el tipo de evaluación y estado «Registrada». Tres scripts para la BD `parametros` (PostgreSQL): `01_insert` (idempotente, transaccional), `02_rollback` y `03_verificacion` (entrega los ids para `config.<ambiente>.ts` del MID). Formato tomado de `agora_documentacion/docs/cajas-compensacion`. |
