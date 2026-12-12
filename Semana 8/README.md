# Aplicando control de acceso a bases de datos usando Oracle — Semana 8

Este proyecto corresponde a la actividad sumativa **"Aplicando control de acceso a bases de datos"**, de la asignatura Consulta de Bases de Datos. Se trabaja en **Oracle XE** con **Oracle SQL Developer**, usando usuarios, roles, privilegios de sistema y de objeto, sinónimos públicos y privados, secuencias, vistas e índices, junto con joins, subconsultas, funciones de una fila y de grupo, y planes de ejecución.

## 📋 Descripción

Se trabaja sobre la base de datos de la biblioteca del **DBMS COLLEGE**. Hasta ahora no existe un control real de los préstamos de libros, y las multas por atraso en la devolución se cobraron mal durante el año 2019. Por eso se necesita un proceso mensual que entregue información de calidad sobre los préstamos y las multas, con una estrategia de seguridad que limite lo que cada usuario puede hacer. A partir del modelo se resuelven tres casos:

- **Caso 1 – Estrategia de seguridad:** creación de dos roles, dos usuarios, sinónimos y permisos sobre las tablas, siguiendo el principio de menor privilegio.
  - **`PRY2205_USER1`:** dueño (owner) de las tablas del modelo. Construye y optimiza la vista y los índices. Tiene cuota ilimitada en `USERS`. Recibe el rol `PRY2205_ROL_D`, con los privilegios de sistema `CREATE SESSION`, `CREATE TABLE`, `CREATE VIEW`, `CREATE SYNONYM` y `CREATE PUBLIC SYNONYM`.
  - **`PRY2205_USER2`:** usuario del desarrollador, para generar el informe. Tiene cuota de 10 MB en `USERS`. Recibe el rol `PRY2205_ROL_P`, con `CREATE SESSION`, `CREATE SEQUENCE`, `CREATE PROCEDURE` y `CREATE ROLE`. Además, solo puede acceder a las tablas estrictamente necesarias: `SELECT` sobre 6 tablas e `INSERT` y `SELECT` sobre `DETALLE_PRESTAMO_MENSUAL`.
  - **Sinónimos:** 3 privados para `USER1` y 7 públicos, de modo que ningún usuario use los nombres reales de las tablas.
- **Caso 2 – Informe de detalle mensual de préstamos:** carga de la tabla `DETALLE_PRESTAMO_MENSUAL` con los préstamos iniciados en el mismo mes de hace 12 meses. La fecha de proceso se obtiene en formato `MM/YYYY`. Los días de atraso se calculan con la fecha de entrega y la de término del préstamo. El valor de la multa se obtiene con una subconsulta sobre `VALOR_MULTA_PRESTAMO` según el tramo de días de atraso. Si la carrera del alumno tiene convenio, se aplica el porcentaje de `REBAJA_MULTA`. El resultado se redondea a enteros. El correlativo viene de la secuencia `SEQ_DET_PRESTAMO_MENSUAL`. Se ejecuta con `PRY2205_USER2` y accede a las tablas solo mediante sinónimos públicos.
- **Caso 3 – Optimización de sentencias SQL:**
  - **Parte 1 (vista):** `VW_RESUMEN_PRESTAMO_MENSUAL`, con el resumen mensual por carrera. Muestra el total de alumnos de la carrera, cuántos solicitaron libros, las devoluciones dentro y fuera de plazo y el valor total de multas. Lee desde `DETALLE_PRESTAMO_MENSUAL` mediante sinónimos privados. Orden: nombre de la carrera ascendente.
  - **Parte 2 (índices):** análisis del plan de ejecución de la vista antes y después de crear 3 índices (`IDX_DETALLE_FECHA_CARRERA`, `IDX_CARRERA_DESCRIPCION` e `IDX_ALUMNO_CARRERAID`).

## 🧩 Tablas del modelo

`ALUMNO`, `AUTOR`, `CARRERA`, `EDITORIAL`, `EJEMPLAR`, `EMPLEADO`, `ESCUELA`, `LIBRO`, `PRESTAMO`, `REBAJA_MULTA`, `VALOR_MULTA_PRESTAMO`, `DETALLE_PRESTAMO_MENSUAL`, `RESUMEN_PRESTAMO_MENSUAL` y `ERROR_PROCESO_PRESTAMO`.

## 🖼️ Modelo Relacional

<img width="1860" height="1057" alt="imagen" src="https://github.com/user-attachments/assets/43878567-63a2-40b6-8079-7f9929eef3a5" />


## 📂 Estructura del proyecto

```
Semana 8/
├── README.md
├── Documentos/
│   ├── Guía_de_aprendizaje_S8.docx
│   ├── Instrucciones_específicas_actividad_sumativa_S8.docx
│   └── Pauta_de_evaluación_actividad_sumativa_S8.docx
├── Scripts-SQL/
│   ├── PRY2205_Exp3_S8_CreaEsquemaPoblado__forma_B__1.sql
│   └── PRY2205_Exp3_S8_Resolucion_Casos.sql
└── Imagenes/
    └── PRY2205_Exp3_S8_Modelo_Relacional.png
```

## ▶️ Cómo ejecutar

El script de resolución está organizado **por usuario**, y cada bloque indica con qué usuario se ejecuta. Se ejecuta en este orden:

1. Con `SYSTEM` (Oracle XE), ejecutar las secciones 1 a 6 de `PRY2205_Exp3_S8_Resolucion_Casos.sql`. Crean los roles `PRY2205_ROL_D` y `PRY2205_ROL_P`, los usuarios `PRY2205_USER1` y `PRY2205_USER2`, y asignan cada rol como rol por defecto.
2. Crear una conexión en **Oracle SQL Developer** para cada usuario.
3. Con `PRY2205_USER1`, ejecutar `PRY2205_Exp3_S8_CreaEsquemaPoblado__forma_B__1.sql` para crear y poblar las tablas.
4. Con `PRY2205_USER1`, ejecutar la sección 7 (sinónimos privados y públicos) y la sección 8 (permisos de objeto para `PRY2205_ROL_P`).
5. Con `PRY2205_USER2`, ejecutar la sección 9: crea la secuencia `SEQ_DET_PRESTAMO_MENSUAL` e inserta el informe en `DETALLE_PRESTAMO_MENSUAL` mediante el sinónimo público.
6. Con `PRY2205_USER1`, ejecutar la sección 10: crea la vista, actualiza las estadísticas, muestra el plan de ejecución **antes** de los índices, crea los índices y muestra el plan **después**.
7. Al final del script hay consultas de revisión (usuarios, roles, privilegios, sinónimos, permisos e índices). No forman parte de la solución y sirven para verificar cada paso.
8. Las consultas son paramétricas: usan `SYSDATE`, `TRUNC` y `ADD_MONTHS`, sin fechas fijas. Por eso los resultados dependen de la fecha de ejecución y pueden diferir de los ejemplos de las figuras del enunciado.
9. La vista `VW_RESUMEN_PRESTAMO_MENSUAL` filtra por la fecha de proceso del mes actual. Por lo tanto, el informe del Caso 2 y la vista deben ejecutarse dentro del mismo mes.
10. La tabla `DETALLE_PRESTAMO_MENSUAL` tiene como clave primaria `(CORRELATIVO, FECHA_PROCESO)`. Si se vuelve a ejecutar el informe en el mismo mes, hay que limpiar antes la tabla y recrear la secuencia para no duplicar datos.
11. Las contraseñas de los usuarios están definidas en el script de resolución.

## 🛠️ Scripts por caso

### Caso 1 — Estrategia de seguridad

Con `SYSTEM` se crean los roles con sus privilegios de sistema, y luego los usuarios con su tablespace y cuota. Cada rol se asigna al usuario y se deja como rol por defecto, para que los privilegios queden habilitados al iniciar sesión.

```sql
-- SYSTEM: rol D (para PRY2205_USER1)
CREATE ROLE PRY2205_ROL_D;
GRANT CREATE SESSION        TO PRY2205_ROL_D;
GRANT CREATE TABLE          TO PRY2205_ROL_D;
GRANT CREATE VIEW           TO PRY2205_ROL_D;
GRANT CREATE SYNONYM        TO PRY2205_ROL_D;
GRANT CREATE PUBLIC SYNONYM TO PRY2205_ROL_D;

-- SYSTEM: rol P (para PRY2205_USER2)
CREATE ROLE PRY2205_ROL_P;
GRANT CREATE SESSION   TO PRY2205_ROL_P;
GRANT CREATE SEQUENCE  TO PRY2205_ROL_P;
GRANT CREATE PROCEDURE TO PRY2205_ROL_P;
GRANT CREATE ROLE      TO PRY2205_ROL_P;

-- SYSTEM: usuarios (cuota ilimitada para el owner, 10M para el desarrollador)
CREATE USER PRY2205_USER1
IDENTIFIED BY "<contraseña>"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON USERS;

CREATE USER PRY2205_USER2
IDENTIFIED BY "<contraseña>"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON USERS;

-- SYSTEM: asignación de roles y rol por defecto
GRANT PRY2205_ROL_D TO PRY2205_USER1;
ALTER USER PRY2205_USER1 DEFAULT ROLE PRY2205_ROL_D;
GRANT PRY2205_ROL_P TO PRY2205_USER2;
ALTER USER PRY2205_USER2 DEFAULT ROLE PRY2205_ROL_P;
```

Luego, con `PRY2205_USER1`, se crean los sinónimos y se entregan los permisos de objeto al rol `PRY2205_ROL_P`. Se usan sinónimos **privados** para los objetos que solo usa el owner, y **públicos** para los que debe usar `PRY2205_USER2`.

```sql
-- PRY2205_USER1: sinónimos privados (solo los usa PRY2205_USER1)
CREATE SYNONYM SYNPRIV_DETALLE_PRESTAMO FOR PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL;
CREATE SYNONYM SYNPRIV_ALUMNO           FOR PRY2205_USER1.ALUMNO;
CREATE SYNONYM SYNPRIV_CARRERA          FOR PRY2205_USER1.CARRERA;

-- PRY2205_USER1: sinónimos públicos (los pueden ver todos los usuarios)
CREATE PUBLIC SYNONYM SYNPUBLIC_PRESTAMO         FOR PRY2205_USER1.PRESTAMO;
CREATE PUBLIC SYNONYM SYNPUBLIC_LIBRO            FOR PRY2205_USER1.LIBRO;
CREATE PUBLIC SYNONYM SYNPUBLIC_ALUMNO           FOR PRY2205_USER1.ALUMNO;
CREATE PUBLIC SYNONYM SYNPUBLIC_CARRERA          FOR PRY2205_USER1.CARRERA;
CREATE PUBLIC SYNONYM SYNPUBLIC_VALOR_MULTA      FOR PRY2205_USER1.VALOR_MULTA_PRESTAMO;
CREATE PUBLIC SYNONYM SYNPUBLIC_REBAJA_MULTA     FOR PRY2205_USER1.REBAJA_MULTA;
CREATE PUBLIC SYNONYM SYNPUBLIC_DETALLE_PRESTAMO FOR PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL;

-- PRY2205_USER1: permisos de objeto para el rol P (menor privilegio)
GRANT SELECT ON PRY2205_USER1.PRESTAMO             TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.LIBRO                TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.ALUMNO               TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.CARRERA              TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.VALOR_MULTA_PRESTAMO TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.REBAJA_MULTA         TO PRY2205_ROL_P;
GRANT INSERT ON PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL TO PRY2205_ROL_P;
GRANT SELECT ON PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL TO PRY2205_ROL_P;
```

### Caso 2 — Informe detalle mensual de préstamos

Con `PRY2205_USER2` se crea la secuencia del correlativo y se inserta el informe. Las tablas se acceden solo por sinónimos públicos. Los días de atraso se calculan con `GREATEST` y `NVL`. La multa se obtiene con una subconsulta que busca el tramo más cercano (`MAX(cant_dias_ini)`) y luego se aplica la rebaja de la carrera, si corresponde. El periodo se calcula con `ADD_MONTHS` y `TRUNC`, sin fechas fijas.

```sql
-- PRY2205_USER2: secuencia del correlativo
CREATE SEQUENCE SEQ_DET_PRESTAMO_MENSUAL
START WITH 1
INCREMENT BY 1;

-- PRY2205_USER2: informe
INSERT INTO SYNPUBLIC_DETALLE_PRESTAMO
    (correlativo, fecha_proceso, prestamoid, libro, ejemplarid,
     alumno, carrera, dias_atraso_devolucion, valor_multa)
SELECT SEQ_DET_PRESTAMO_MENSUAL.NEXTVAL,
       TO_CHAR(SYSDATE, 'MM/YYYY'),
       t.prestamoid,
       t.libro,
       t.ejemplarid,
       t.alumno,
       t.carrera,
       t.dias_atraso,
       ROUND(NVL(t.multa_base, 0) * (1 - NVL(t.porc_rebaja, 0) / 100))
FROM (
      SELECT b.fecha_inicio, b.prestamoid, b.libro, b.ejemplarid, b.alumno,
             b.carrera, b.dias_atraso, b.porc_rebaja,
             -- Valor de la multa según el tramo de días de atraso
             (SELECT v.valor_multa
                FROM SYNPUBLIC_VALOR_MULTA v
               WHERE v.cant_dias_ini = (SELECT MAX(v2.cant_dias_ini)
                                          FROM SYNPUBLIC_VALOR_MULTA v2
                                         WHERE v2.cant_dias_ini <= b.dias_atraso)) AS multa_base
        FROM (
              SELECT p.fecha_inicio,
                     p.prestamoid,
                     l.nombre_libro AS libro,
                     p.ejemplarid,
                     a.nombre || ' ' || a.apaterno || ' ' || a.amaterno AS alumno,
                     c.descripcion AS carrera,
                     -- Días de atraso en la devolución
                     GREATEST(NVL(p.fecha_entrega, p.fecha_termino) - p.fecha_termino, 0) AS dias_atraso,
                     -- Porcentaje de rebaja de la carrera en convenio
                     (SELECT r.porc_rebaja_multa
                        FROM SYNPUBLIC_REBAJA_MULTA r
                       WHERE r.carreraid = c.carreraid) AS porc_rebaja
                FROM SYNPUBLIC_PRESTAMO p
                JOIN SYNPUBLIC_LIBRO l   ON l.libroid = p.libroid
                JOIN SYNPUBLIC_ALUMNO a  ON a.alumnoid = p.alumnoid
                JOIN SYNPUBLIC_CARRERA c ON c.carreraid = a.carreraid
               -- Préstamos iniciados en el mismo mes de hace 12 meses
               WHERE p.fecha_inicio >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -12)
                 AND p.fecha_inicio <  ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -11)
             ) b
       ORDER BY b.fecha_inicio, b.prestamoid
     ) t;

COMMIT;
```

> La tabla `VALOR_MULTA_PRESTAMO` define los tramos 1–3 días ($2.000), 4–6 ($5.000), 7–9 ($8.000), 10–12 ($10.000) y 13–99 ($20.000). La tabla `REBAJA_MULTA` define las rebajas de las carreras en convenio: 6%, 7%, 4% y 2%.

### Caso 3.1 — Vista resumen mensual por carrera

Con `PRY2205_USER1` se crea la vista. Usa un `JOIN` entre el detalle y la carrera, funciones de grupo (`COUNT`, `SUM`), `GROUP BY` y una subconsulta para el total de alumnos de la carrera.

```sql
-- PRY2205_USER1: vista con el resumen mensual de préstamos por carrera
CREATE OR REPLACE VIEW VW_RESUMEN_PRESTAMO_MENSUAL AS
SELECT ROW_NUMBER() OVER (ORDER BY c.descripcion) AS correlativo,
       d.fecha_proceso AS fecha_proceso,
       c.descripcion AS carrera,
       (SELECT COUNT(*)
          FROM SYNPRIV_ALUMNO a
         WHERE a.carreraid = c.carreraid) AS total_alumnos_carrera,
       COUNT(DISTINCT d.alumno) AS total_alumnos_solicita_libro,
       SUM(CASE WHEN d.dias_atraso_devolucion = 0 THEN 1 ELSE 0 END) AS total_devol_en_plazo,
       SUM(CASE WHEN d.dias_atraso_devolucion > 0 THEN 1 ELSE 0 END) AS total_devol_fuera_plazo,
       NVL(SUM(d.valor_multa), 0) AS valor_total_multa
  FROM SYNPRIV_DETALLE_PRESTAMO d
  JOIN SYNPRIV_CARRERA c ON c.descripcion = d.carrera
 WHERE d.fecha_proceso = TO_CHAR(SYSDATE, 'MM/YYYY')
 GROUP BY c.carreraid, c.descripcion, d.fecha_proceso
 ORDER BY c.descripcion;
```

### Caso 3.2 — Índices y planes de ejecución

Primero se actualizan las estadísticas de la tabla y se genera el plan de ejecución de la vista **antes** de crear los índices. Después se crean los índices y se vuelve a generar el plan **después**, para comparar los accesos (`FULL SCAN`, `INDEX RANGE SCAN`, etc.).

```sql
-- PRY2205_USER1: estadísticas
EXEC DBMS_STATS.GATHER_TABLE_STATS (ownname => 'PRY2205_USER1', tabname => 'DETALLE_PRESTAMO_MENSUAL', estimate_percent => 100);

-- Plan de ejecución ANTES de crear los índices
EXPLAIN PLAN FOR
SELECT * FROM VW_RESUMEN_PRESTAMO_MENSUAL;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Índice por fecha de proceso y carrera (filtro y agrupación de la vista)
CREATE INDEX IDX_DETALLE_FECHA_CARRERA ON DETALLE_PRESTAMO_MENSUAL (fecha_proceso, carrera);

-- Índice por descripción de carrera (join con el detalle)
CREATE INDEX IDX_CARRERA_DESCRIPCION ON CARRERA (descripcion);

-- Índice por carrera del alumno (subconsulta del total de alumnos)
CREATE INDEX IDX_ALUMNO_CARRERAID ON ALUMNO (carreraid);

-- Plan de ejecución DESPUÉS de crear los índices
EXPLAIN PLAN FOR
SELECT * FROM VW_RESUMEN_PRESTAMO_MENSUAL;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
```

## 🧰 Herramientas utilizadas

- **Oracle SQL Developer**: escritura y ejecución de los scripts.
- **Oracle XE**: motor de base de datos.
- **GitHub**: repositorio de entrega.
