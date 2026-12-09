-- =============================================================================
-- Script   : 01_insert_auditoria_externa.sql
-- Issue    : udistrital/sisifo_documentacion#970 (parte de #953)
-- Proposito: Registrar en la BD de Parametros los datos parametricos del submodulo
--            de Auditorias Externas de SISIFO:
--              1. Parametro "Auditoria Externa" dentro del tipo "Tipo de Evaluacion" (TE).
--              2. Tipo de parametro "Estados auditoria externa" (EST_AUD_EXT).
--              3. Parametro "Registrada" (estado inicial de una auditoria externa).
-- Esquema  : parametros
-- Tablas   : area_tipo -> tipo_parametro -> parametro  (orden obligatorio por FK)
-- Motor    : PostgreSQL
-- Idempotente: SI. Se puede ejecutar varias veces sin duplicar registros.
-- Requiere : que existan el area "A&P" (Auditorias y Plan mejoramiento) y el tipo
--            "TE" (Tipo de Evaluacion), creados por "Parametros requeridos por Sisifo v2.sql".
--            Si no existen, el script se detiene con un error (no crea datos a medias).
-- Despues  : ejecutar 03_verificacion_auditoria_externa.sql y entregar los ids al equipo del
--            MID (plan_anual_auditoria_mid, src/config/config.<ambiente>.ts):
--              TIPO_EVALUACION.AUDITORIA_EXTERNA     = id del parametro "Auditoria Externa"
--              ESTADO_AUDITORIA_EXTERNA.REGISTRADA   = id del parametro "Registrada"
-- Ambiente : desarrollo y pruebas comparten la BD de Parametros; produccion es otra
--            (ejecutar alli en el paso a produccion).
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- 0. Precondiciones: area A&P y tipo TE deben existir
-- -----------------------------------------------------------------------------
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM parametros.area_tipo WHERE codigo_abreviacion = 'A&P') THEN
        RAISE EXCEPTION 'No existe el area_tipo con codigo_abreviacion A&P (Auditorias y Plan mejoramiento)';
    END IF;
    IF NOT EXISTS (
        SELECT 1
        FROM parametros.tipo_parametro tp
        JOIN parametros.area_tipo a ON a.id = tp.area_tipo_id
        WHERE tp.codigo_abreviacion = 'TE' AND a.codigo_abreviacion = 'A&P'
    ) THEN
        RAISE EXCEPTION 'No existe el tipo_parametro TE (Tipo de Evaluacion) en el area A&P';
    END IF;
END $$;

-- -----------------------------------------------------------------------------
-- 1. PARAMETRO "Auditoria Externa" en el tipo TE (junto a Interna, Seguimiento e Informe)
-- -----------------------------------------------------------------------------
INSERT INTO parametros.parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
SELECT 'Auditoría Externa',
       'tipo de auditoría: Auditoría Externa',
       'Auditoría Externa',
       TRUE,
       0,
       LOCALTIMESTAMP,
       LOCALTIMESTAMP,
       tp.id,
       NULL
FROM parametros.tipo_parametro tp
JOIN parametros.area_tipo a ON a.id = tp.area_tipo_id
WHERE tp.codigo_abreviacion = 'TE'
  AND a.codigo_abreviacion  = 'A&P'
  AND NOT EXISTS (
      SELECT 1
      FROM parametros.parametro p
      WHERE p.tipo_parametro_id = tp.id
        AND p.nombre = 'Auditoría Externa'
  );

-- -----------------------------------------------------------------------------
-- 2. TIPO_PARAMETRO "Estados auditoria externa" (area A&P)
-- -----------------------------------------------------------------------------
INSERT INTO parametros.tipo_parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, area_tipo_id)
SELECT 'Estados auditoría externa',
       'Estados de una auditoría externa registrada en Sísifo',
       'EST_AUD_EXT',
       TRUE,
       0,
       LOCALTIMESTAMP,
       LOCALTIMESTAMP,
       a.id
FROM parametros.area_tipo a
WHERE a.codigo_abreviacion = 'A&P'
  AND NOT EXISTS (
      SELECT 1
      FROM parametros.tipo_parametro t
      WHERE t.codigo_abreviacion = 'EST_AUD_EXT'
        AND t.area_tipo_id = a.id
  );

-- -----------------------------------------------------------------------------
-- 3. PARAMETRO "Registrada" (estado inicial de la auditoria externa)
-- -----------------------------------------------------------------------------
INSERT INTO parametros.parametro
    (nombre, descripcion, codigo_abreviacion, activo, numero_orden,
     fecha_creacion, fecha_modificacion, tipo_parametro_id, parametro_padre_id)
SELECT 'Registrada',
       'Auditoría externa registrada con su informe final y sus hallazgos',
       'REG_AUD_EXT',
       TRUE,
       0,
       LOCALTIMESTAMP,
       LOCALTIMESTAMP,
       tp.id,
       NULL
FROM parametros.tipo_parametro tp
JOIN parametros.area_tipo a ON a.id = tp.area_tipo_id
WHERE tp.codigo_abreviacion = 'EST_AUD_EXT'
  AND a.codigo_abreviacion  = 'A&P'
  AND NOT EXISTS (
      SELECT 1
      FROM parametros.parametro p
      WHERE p.tipo_parametro_id = tp.id
        AND p.nombre = 'Registrada'
  );

COMMIT;
