-- =============================================================================
-- Script   : 03_verificacion_auditoria_externa.sql
-- Proposito: Verificar 01_insert_auditoria_externa.sql y obtener los ids para el MID.
-- =============================================================================

-- 1. Ids para config.<ambiente>.ts del MID (esperado: 2 filas)
--    TIPO_EVALUACION.AUDITORIA_EXTERNA   -> fila "Auditoría Externa"
--    ESTADO_AUDITORIA_EXTERNA.REGISTRADA -> fila "Registrada"
SELECT a.id  AS area_id,  a.codigo_abreviacion  AS area,
       t.id  AS tipo_id,  t.codigo_abreviacion  AS tipo,
       p.id  AS parametro_id, p.nombre, p.codigo_abreviacion, p.activo
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
JOIN parametros.area_tipo      a ON a.id = t.area_tipo_id
WHERE a.codigo_abreviacion = 'A&P'
  AND (   (t.codigo_abreviacion = 'TE'          AND p.nombre = 'Auditoría Externa')
       OR (t.codigo_abreviacion = 'EST_AUD_EXT' AND p.nombre = 'Registrada'))
ORDER BY t.codigo_abreviacion, p.id;

-- 2. El tipo TE debe listar los cuatro tipos de evaluacion (esperado: 4 filas)
SELECT p.id AS parametro_id, p.nombre, p.activo
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
WHERE t.codigo_abreviacion = 'TE'
ORDER BY p.id;

-- 3. Conteo (esperado: 1 / 1 / 1)
SELECT (SELECT COUNT(*) FROM parametros.parametro p
          JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
         WHERE t.codigo_abreviacion = 'TE' AND p.nombre = 'Auditoría Externa')   AS auditoria_externa,
       (SELECT COUNT(*) FROM parametros.tipo_parametro
         WHERE codigo_abreviacion = 'EST_AUD_EXT')                                AS tipo_estados,
       (SELECT COUNT(*) FROM parametros.parametro p
          JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
         WHERE t.codigo_abreviacion = 'EST_AUD_EXT' AND p.nombre = 'Registrada')  AS registrada;

-- 4. Duplicados (esperado: 0 filas)
SELECT t.codigo_abreviacion AS tipo, p.nombre, COUNT(*) AS repeticiones
FROM parametros.parametro p
JOIN parametros.tipo_parametro t ON t.id = p.tipo_parametro_id
WHERE (t.codigo_abreviacion = 'TE' AND p.nombre = 'Auditoría Externa')
   OR (t.codigo_abreviacion = 'EST_AUD_EXT' AND p.nombre = 'Registrada')
GROUP BY t.codigo_abreviacion, p.nombre
HAVING COUNT(*) > 1;
