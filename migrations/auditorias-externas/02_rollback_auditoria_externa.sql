-- =============================================================================
-- Script   : 02_rollback_auditoria_externa.sql
-- Proposito: Revertir 01_insert_auditoria_externa.sql
-- Orden    : inverso al de insercion (parametro -> tipo_parametro)
-- Seguridad: NO borra el area A&P ni el tipo TE (son compartidos con auditorias internas).
-- ADVERTENCIA: no ejecutar si ya hay auditorias externas registradas en SISIFO (colecciones
--            auditoria_externa y plan_mejoramiento guardan estos ids). Si ya se usaron, en
--            lugar de borrar, desactivar:  UPDATE parametros.parametro SET activo = FALSE ...
-- =============================================================================

BEGIN;

-- 1. Parametro "Registrada" y su tipo "Estados auditoria externa" (solo si el tipo queda sin otros parametros)
DELETE FROM parametros.parametro
WHERE nombre = 'Registrada'
  AND tipo_parametro_id IN (
      SELECT tp.id
      FROM parametros.tipo_parametro tp
      JOIN parametros.area_tipo a ON a.id = tp.area_tipo_id
      WHERE tp.codigo_abreviacion = 'EST_AUD_EXT'
        AND a.codigo_abreviacion  = 'A&P'
  );

DELETE FROM parametros.tipo_parametro t
WHERE t.codigo_abreviacion = 'EST_AUD_EXT'
  AND t.area_tipo_id IN (SELECT id FROM parametros.area_tipo WHERE codigo_abreviacion = 'A&P')
  AND NOT EXISTS (
      SELECT 1 FROM parametros.parametro p WHERE p.tipo_parametro_id = t.id
  );

-- 2. Parametro "Auditoria Externa" del tipo TE
DELETE FROM parametros.parametro
WHERE nombre = 'Auditoría Externa'
  AND tipo_parametro_id IN (
      SELECT tp.id
      FROM parametros.tipo_parametro tp
      JOIN parametros.area_tipo a ON a.id = tp.area_tipo_id
      WHERE tp.codigo_abreviacion = 'TE'
        AND a.codigo_abreviacion  = 'A&P'
  );

COMMIT;
