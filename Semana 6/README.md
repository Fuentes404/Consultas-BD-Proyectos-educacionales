# Insertando, eliminando y manipulando datos usando Oracle — Semana 6

Este proyecto corresponde a la actividad sumativa **"Insertando, eliminando y manipulando datos"**, de la asignatura Consulta de Bases de Datos. Se trabaja en **Oracle Database** con **Oracle SQL Developer**, usando sentencias DML (`INSERT`, `UPDATE`, `DELETE`), operadores SET, subconsultas, `JOIN`, funciones de una fila y de grupo.

## 📋 Descripción

Se trabaja sobre la base de datos de **BANK OF BONK**, empresa de retail fundada en 2002 con sucursales en todo el país. Sus clientes realizan compras, avances en efectivo y súper avances con la tarjeta **BCARD**. A partir del modelo se resuelven tres casos:

- **Caso 1 – Reportería de clientes:** tarjetas con mayor actividad durante el año calendario anterior. Solo se incluyen las que tienen la cantidad mínima de transacciones (ingresada por el usuario) y al menos un avance o súper avance, lo que se resuelve con una subconsulta y el operador `INTERSECT`. Incluye la zona del cliente (Norte, Centro, Sur), cupos y porcentaje de disponibilidad. Orden: transacciones descendente, zona ascendente y nombre ascendente.
- **Caso 2 – Resumen de compra:** carga de la tabla `RESUMEN_COMPRA_AVANCE_PUNTOS` con los clientes con tarjeta inscritos en los últimos 10 años (sin contar el año actual). Se acumulan las transacciones del año anterior y se asigna una categoría: `SIN CATEGORIA`, `BRONCE`, `PLATA`, `SILVER`, `GOLD` o `PLATINUM`. Los puntos parten en 0.
- **Caso 3 – Cálculo de puntos:** actualización de la columna `PUNTOS`. Reciben puntos los clientes con categoría distinta de `SIN CATEGORIA` que tengan al menos una tarjeta con cupo de compra de $1.000.000 o más. Se asignan 250 puntos por cada $10.000 transados el año anterior, redondeado.

## 🧩 Tablas del modelo

`CLIENTE`, `TARJETA_CLIENTE`, `TIPO_CLIENTE`, `PROFESION_OFICIO`, `TRANSACCION_TARJETA_CLIENTE`, `TIPO_TRANSACCION_TARJETA`, `PRODUCTO`, `CUOTA_TRANSAC_TARJETA_CLIENTE`, `SUCURSAL_RETAIL`, `COMUNA`, `PROVINCIA`, `REGION`, `APORTE_SBIF` y `RESUMEN_COMPRA_AVANCE_PUNTOS`.

## 🖼️ Modelo Relacional


<img width="2201" height="1093" alt="Modelo Relacional" src="https://github.com/user-attachments/assets/04b4b03b-ca39-4b6d-bfae-4a44934c1fb0" />


## 📂 Estructura del proyecto

```
Semana 6/
├── README.md
├── Documentos/
│   ├── Guía_de_aprendizaje_S6.docx
│   ├── Instrucciones_específicas_actividad_sumativa_S6.docx
│   └── Pauta_de_evaluación_actividad_sumativa_S6.docx
├── Scripts-SQL/
│   ├── PRY2205_Exp2_S6_Script_crea_usuario (forma B).SQL
│   ├── PRY2205_Exp2_S6_CreaEsquemaPoblado (forma B).sql
│   └── PRY2205_Exp2_S6_Resolucion_Casos.SQL
└── Imagenes/
    └── PRY2205_Exp2_S6_Modelo_Relacional.png
```

## ▶️ Cómo ejecutar

1. Ejecutar como `SYS` o `SYSTEM` (o como `ADMIN` si se usa Oracle Cloud) el script `PRY2205_Exp2_S6_Script_crea_usuario (forma B).SQL`, que crea el usuario `PRY2205_S6`. El script trae dos bloques: uno para Oracle XE y otro para Oracle Cloud; se ejecuta el que corresponda.
2. Crear una conexión en **Oracle SQL Developer** llamada `PRY2205_ACTIVIDAD_S6` con el usuario creado.
3. Con ese usuario, ejecutar `PRY2205_Exp2_S6_CreaEsquemaPoblado (forma B).sql` para crear y poblar las tablas.
4. Abrir `PRY2205_Exp2_S6_Resolucion_Casos.SQL` y ejecutar los casos **en orden**.
5. En el **Caso 1** el script solicita por pantalla la cantidad mínima de transacciones (`&CANT_MIN_TRANSACCIONES`).
6. El **Caso 3** depende de los datos cargados en el Caso 2, por lo que este debe ejecutarse antes.
7. Los casos 2 y 3 modifican datos y cada uno termina con `COMMIT`. Si el resultado no es el esperado, aplicar `ROLLBACK` antes de confirmar.
8. Las consultas son paramétricas: usan `SYSDATE` y no tienen fechas fijas. Por eso los resultados dependen del año de ejecución y pueden diferir de los ejemplos de las figuras del enunciado.

## 🛠️ Scripts por caso

### Caso 1 — Reporte de clientes

Tarjetas con la cantidad mínima de transacciones **y** al menos un avance o súper avance durante el año anterior. Ambas condiciones se cruzan con `INTERSECT`.

```sql
-- CASO 1: REPORTE DE CLIENTES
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
```

### Caso 2 — Resumen de compra

Clientes con tarjeta inscritos en los últimos 10 años (sin el año actual). Se acumula lo transado el año anterior con todas sus tarjetas y se categoriza según el monto. Los clientes sin transacciones permanecen con monto cero (`LEFT JOIN`).

```sql
-- CASO 2: RESUMEN DE COMPRA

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

-- Guardar los cambios (ejecutar solo si el resultado es correcto, si no, ROLLBACK)
COMMIT;

-- revisar el resultado
SELECT run_cliente, nombre_cliente, monto_compras_avances,
       categorizacion_cliente, puntos
FROM resumen_compra_avance_puntos
ORDER BY nombre_cliente ASC;
```

### Caso 3 — Cálculo de puntos

Actualiza `PUNTOS`: 250 puntos por cada $10.000 transados el año anterior, solo para clientes con categoría distinta de `SIN CATEGORIA` y con al menos una tarjeta de cupo de compra de $1.000.000 o más.

```sql
-- CASO 3: CÁLCULO DE PUNTOS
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

-- Guardar los cambios (ejecutar solo si el resultado es correcto, si no, ROLLBACK)
COMMIT;

-- revisar el resultado
SELECT run_cliente, nombre_cliente, monto_compras_avances,
       categorizacion_cliente, puntos
FROM resumen_compra_avance_puntos
ORDER BY nombre_cliente ASC;
```

## 🧰 Herramientas utilizadas

- **Oracle SQL Developer** — escritura y ejecución de los scripts.
- **Oracle Database** — motor de base de datos.
- **GitHub** — repositorio de entrega.
