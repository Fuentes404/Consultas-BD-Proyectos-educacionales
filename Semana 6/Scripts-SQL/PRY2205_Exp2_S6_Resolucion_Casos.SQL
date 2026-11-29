
-- Resolucion de casos actividad Sumativa 2 : Sentencias de manipulacion de Datos

-- CASO 1: REPORTE DE CLIENTES

-- Muestra las tarjetas con mayor actividad del año anterior calculado con SYSDATE
-- Se incluyen solo las tarjetas que cumplen dos condiciones a la vez:
-- tener la cantidad mínima de transacciones (se ingresa al ejecutar)
-- y haber hecho al menos un avance o súper avance
-- Se muestra la zona del cliente, el cupo y el % de cupo disponible

SELECT
    -- nombre con inicial mayúscula
    INITCAP(TRIM(c.pnombre)) || ' ' || INITCAP(TRIM(c.appaterno))
        || NVL2(c.apmaterno, ' ' || INITCAP(TRIM(c.apmaterno)), '') AS "Nombre Cliente",
    -- RUN con puntos y guion
    TO_CHAR(c.numrun, 'FM999G999G999', 'NLS_NUMERIC_CHARACTERS=''.,''')
        || '-' || UPPER(c.dvrun) AS "RUT Cliente",
    -- fecha de inscripción en formato MES-AÑO
    TO_CHAR(c.fecha_inscripcion, 'MON-YYYY', 'NLS_DATE_LANGUAGE=SPANISH') AS "Fecha Inscripción",
    -- zona según la región
    CASE
        WHEN c.cod_region IN (1, 2, 3, 4, 15) THEN 'Zona Norte'
        WHEN c.cod_region IN (5, 6, 7, 8, 13, 16) THEN 'Zona Centro'
        WHEN c.cod_region IN (9, 10, 11, 12, 14) THEN 'Zona Sur'
        ELSE 'Sin Clasificar'
    END AS "Zona Cliente",
    tcl.nombre_tipo_cliente AS "Tipo Cliente",
    -- cantidad de transacciones del año anterior
    COUNT(t.nro_transaccion) AS "Transacciones",
    tc.nro_tarjeta AS "Número tarjeta",
    -- cupos con formato de dinero
    TO_CHAR(tc.cupo_compra, 'FM$999G999G999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS "Cupo compra",
    TO_CHAR(tc.cupo_disp_compra, 'FM$999G999G999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS "Cupo disponible",
    -- % de cupo disponible (si el cupo es 0 se muestra 0)
    NVL(ROUND(tc.cupo_disp_compra / NULLIF(tc.cupo_compra, 0) * 100), 0) AS "Disponibilidad %"
FROM cliente c
     JOIN tarjeta_cliente tc
          ON tc.numrun = c.numrun
     JOIN tipo_cliente tcl
          ON tcl.cod_tipo_cliente = c.cod_tipo_cliente
     JOIN transaccion_tarjeta_cliente t
          ON t.nro_tarjeta = tc.nro_tarjeta
-- solo transacciones del año anterior
WHERE t.fecha_transaccion >= ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)
  AND t.fecha_transaccion <  TRUNC(SYSDATE, 'YYYY')
  -- tarjetas que cumplen las dos condiciones (INTERSECT)
  AND tc.nro_tarjeta IN (
        -- tarjetas con la cantidad mínima de transacciones
        SELECT t1.nro_tarjeta
        FROM transaccion_tarjeta_cliente t1
        WHERE t1.fecha_transaccion >= ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)
          AND t1.fecha_transaccion < TRUNC(SYSDATE, 'YYYY')
        GROUP BY t1.nro_tarjeta
        HAVING COUNT(*) >= &CANT_MIN_TRANSACCIONES

        INTERSECT

        -- tarjetas con al menos un avance o súper avance
        SELECT t2.nro_tarjeta
        FROM transaccion_tarjeta_cliente t2
             JOIN tipo_transaccion_tarjeta tt
                  ON tt.cod_tptran_tarjeta = t2.cod_tptran_tarjeta
        WHERE tt.nombre_tptran_tarjeta LIKE '%Avance en Efectivo%'
          AND t2.fecha_transaccion >= ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)
          AND t2.fecha_transaccion <  TRUNC(SYSDATE, 'YYYY')
      )
GROUP BY c.numrun, c.dvrun, c.pnombre, c.appaterno, c.apmaterno,
         c.fecha_inscripcion, c.cod_region, tcl.nombre_tipo_cliente,
         tc.nro_tarjeta, tc.cupo_compra, tc.cupo_disp_compra
ORDER BY "Transacciones" DESC, "Zona Cliente" ASC, "Nombre Cliente" ASC;


-- CASO 2: RESUMEN DE COMPRA

-- Llena la tabla RESUMEN_COMPRA_AVANCE_PUNTOS con los clientes inscritos
-- en los últimos 10 años (sin contar el año actual) que tengan tarjeta.
-- Se suma lo transado en el año anterior y se asigna una categoría según
-- el monto  categorisado en : SIN CATEGORIA, BRONCE, PLATA, SILVER, GOLD o PLATINUM
-- Los puntos parten en 0.

-- se borra el resumen para poder ejecutar el proceso de nuevo sin duplicar
DELETE FROM resumen_compra_avance_puntos;

INSERT INTO resumen_compra_avance_puntos
       (run_cliente, nombre_cliente, monto_compras_avances,
        categorizacion_cliente, puntos)
SELECT
    -- RUN con ceros a la izquierda, puntos, guion y dígito en minúscula
    TO_CHAR(r.numrun, 'FM00G000G000', 'NLS_NUMERIC_CHARACTERS=''.,''')
        || '-' || LOWER(r.dvrun) AS run_cliente,
    -- nombre completo con inicial mayúscula
    INITCAP(TRIM(r.pnombre))
        || NVL2(r.snombre,   ' ' || INITCAP(TRIM(r.snombre)),   '')
        || ' ' || INITCAP(TRIM(r.appaterno))
        || NVL2(r.apmaterno, ' ' || INITCAP(TRIM(r.apmaterno)), '') AS nombre_cliente,
    -- monto con formato de dinero
    TO_CHAR(r.monto_total, 'FM$999G999G999', 'NLS_NUMERIC_CHARACTERS=''.,''') AS monto_compras_avances,
    -- categoría según el monto
    CASE
        WHEN r.monto_total <= 99999 THEN 'SIN CATEGORIA'
        WHEN r.monto_total <= 1000000 THEN 'BRONCE'
        WHEN r.monto_total <= 4000000 THEN 'PLATA'
        WHEN r.monto_total <= 8000000 THEN 'SILVER'
        WHEN r.monto_total <= 15000000 THEN 'GOLD'
        ELSE 'PLATINUM'
    END AS categorizacion_cliente,
    0 AS puntos
FROM (
        -- total transado por cliente (suma todas sus tarjetas)
        SELECT c.numrun, c.dvrun, c.pnombre, c.snombre,
               c.appaterno, c.apmaterno,
               NVL(SUM(t.monto_total_transaccion), 0) AS monto_total
        FROM cliente c
             JOIN tarjeta_cliente tc
                  ON tc.numrun = c.numrun
             -- LEFT JOIN para no perder clientes sin transacciones
             LEFT JOIN transaccion_tarjeta_cliente t
                  ON  t.nro_tarjeta = tc.nro_tarjeta
                  AND t.fecha_transaccion >= ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)
                  AND t.fecha_transaccion <  TRUNC(SYSDATE, 'YYYY')
        -- inscritos en los últimos 10 años, sin el año actual
        WHERE c.fecha_inscripcion >= ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -120)
          AND c.fecha_inscripcion <  TRUNC(SYSDATE, 'YYYY')
        GROUP BY c.numrun, c.dvrun, c.pnombre, c.snombre,
                 c.appaterno, c.apmaterno
     ) r;




-- Guardar los Cambios , importante: ejecutar tras estar seguro de los cambios sino aplicar rolback a la brevedad
COMMIT;



-- revisar el resultado
SELECT run_cliente, nombre_cliente, monto_compras_avances,
       categorizacion_cliente, puntos
FROM resumen_compra_avance_puntos
ORDER BY nombre_cliente ASC;




-- CASO 3: CÁLCULO DE PUNTOS

-- Actualiza la columna PUNTOS de RESUMEN_COMPRA_AVANCE_PUNTOS.
-- Reciben puntos los clientes con categoría distinta de SIN CATEGORIA
-- que tengan al menos una tarjeta con cupo de compra de $1.000.000 o más
-- Se dan 250 puntos por cada $10.000 transados el año anterior, redondeado

UPDATE resumen_compra_avance_puntos r
SET r.puntos = NVL(
        -- puntos calculados con lo transado por el cliente en el año anterior
        (SELECT ROUND(SUM(t.monto_total_transaccion) / 10000 * 250)
         FROM cliente c
              JOIN tarjeta_cliente tc
                   ON tc.numrun = c.numrun
              JOIN transaccion_tarjeta_cliente t
                   ON t.nro_tarjeta = tc.nro_tarjeta
         -- el RUN del resumen es texto (09.558.062-8), se convierte a número
         WHERE c.numrun = TO_NUMBER(REPLACE(
                              SUBSTR(r.run_cliente, 1, INSTR(r.run_cliente, '-') - 1),
                              '.'))
           AND t.fecha_transaccion >= ADD_MONTHS(TRUNC(SYSDATE, 'YYYY'), -12)
           AND t.fecha_transaccion < TRUNC(SYSDATE, 'YYYY')
         GROUP BY c.numrun),
        0)
-- solo clientes con categoría y con una tarjeta de cupo alto
WHERE r.categorizacion_cliente <> 'SIN CATEGORIA'
  AND TO_NUMBER(REPLACE(SUBSTR(r.run_cliente, 1, INSTR(r.run_cliente, '-') - 1), '.'))
      IN (SELECT tc2.numrun
          FROM tarjeta_cliente tc2
          WHERE tc2.cupo_compra >= 1000000);




-- Guardar los Cambios , importante: ejecutar tras estar seguro de los cambios sino aplicar rolback a la brevedad
COMMIT;




-- revisar el resultado
SELECT run_cliente, nombre_cliente, monto_compras_avances,
       categorizacion_cliente, puntos
FROM resumen_compra_avance_puntos
ORDER BY nombre_cliente ASC;