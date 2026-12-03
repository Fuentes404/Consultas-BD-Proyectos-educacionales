# Optimizando consultas SQL usando Oracle — Semana 7

Este proyecto corresponde a la actividad formativa **"Optimizando consultas SQL"**, de la asignatura Consulta de Bases de Datos. Se trabaja en **Oracle Database** con **Oracle SQL Developer**, usando vistas, sinónimos, índices y secuencias, junto con joins, subconsultas y funciones de una fila y de grupo.

## 📋 Descripción

Se trabaja sobre la base de datos de **Producciones "SpaceLive"**, empresa de conciertos y eventos en vivo fundada en 2013. La compañía necesita una nueva plataforma para el cálculo de remuneraciones de sus colaboradores, por lo que se realizan una serie de actividades en la base de datos para optimizar el acceso a los datos. A partir del modelo se resuelven dos casos:

- **Caso 1 – Simulación de bonificaciones:** carga de la tabla `DETALLE_BONIFICACIONES_TRABAJADOR` con los trabajadores cuyo sistema de salud tiene un descuento mayor al 4% y que tienen menos de 50 años, incluso si no han vendido tickets. Se calcula la bonificación por ticket (0% hasta $50.000, 5% hasta $100.000 y 7% sobre ese monto) y se simula el sueldo con la bonificación por ticket y con el bono por antigüedad. La antigüedad se obtiene en años completos y se cruza con `BONO_ANTIGUEDAD`. Usa 3 sinónimos privados y una secuencia para el número de registro. Orden: monto descendente y nombre ascendente.
- **Caso 2 – Vistas e índices:**
  - **Parte 1:** vista de solo lectura `V_AUMENTOS_ESTUDIOS`, con la simulación de aumento salarial según el nivel de estudios (`BONO_ESCOLAR`). Considera a los trabajadores CAJEROS y a los que tienen una o dos cargas familiares, calculadas con una subconsulta sobre `ASIGNACION_FAMILIAR`. Usa 2 sinónimos privados. Orden: porcentaje de bono y nombre ascendente.
  - **Parte 2:** creación de 2 índices sobre `TRABAJADOR` para evitar el `FULL SCAN` al filtrar por apellido materno, uno B-Tree y otro basado en función con `UPPER`.

## 🧩 Tablas del modelo

`TRABAJADOR`, `TIPO_TRABAJADOR`, `EST_CIVIL`, `ESTADO_CIVIL`, `TICKETS_CONCIERTO`, `COMISIONES_TICKET`, `ASIGNACION_FAMILIAR`, `BONO_ANTIGUEDAD`, `BONO_ESCOLAR`, `ISAPRE`, `AFP`, `COMUNA_CIUDAD` y `DETALLE_BONIFICACIONES_TRABAJADOR`.

## 🖼️ Modelo Relacional

<img width="1812" height="1040" alt="imagen" src="https://github.com/user-attachments/assets/1fba2309-26ea-4506-87c9-3817fc5a219d" />


## 📂 Estructura del proyecto

```
Semana 7/
├── README.md
├── Documentos/
│   ├── Guia_aprendizaje_Optimizacion_de_Consultas_SQL.docx
│   ├── Instrucciones_específicas.docx
│   └── Pauta_evaluación_formativa.docx
├── Scripts-SQL/
│   ├── PRY2205_Exp3_S7_script_crea_usuario.SQL
│   ├── PRY2205_Exp3_S7_CreaEsquemaPoblado.SQL
│   └── PRY2205_Exp3_S7_Resolucion_Casos.SQL
└── Imagenes/
    └── PRY2205_Exp3_S7_Modelo_Relacional.png
```

## ▶️ Cómo ejecutar

1. Ejecutar como `SYS` o `SYSTEM` (o como `ADMIN` si se usa Oracle Cloud) el script `PRY2205_Exp3_S7_script_crea_usuario.SQL`, que crea el usuario `PRY2205_S7`. El script trae dos bloques: uno para Oracle XE y otro para Oracle Cloud; se ejecuta el que corresponda.
2. Crear una conexión en **Oracle SQL Developer** llamada `PRY2205_ACTIVIDAD_S7` con el usuario creado.
3. Con ese usuario, ejecutar `PRY2205_Exp3_S7_CreaEsquemaPoblado.SQL` para crear y poblar las tablas.
4. Abrir `PRY2205_Exp3_S7_Resolucion_Casos.SQL` y ejecutar los casos **en orden**.
5. El **Caso 1** parte con una limpieza (`DELETE` de la tabla y recreación de la secuencia `SEQ_DET_BONIF`), por lo que se puede ejecutar más de una vez sin duplicar datos.
6. El usuario necesita el privilegio `CREATE SYNONYM` y `CREATE VIEW`, que el script de creación de usuario ya entrega.
7. Las consultas son paramétricas: usan `SYSDATE` y no tienen fechas fijas. Por eso los resultados dependen de la fecha de ejecución y pueden diferir de los ejemplos de las figuras del enunciado.
8. La tabla `BONO_ANTIGUEDAD` define los rangos 2–8 y 10–15 años, entre otros. Un trabajador con exactamente 9 años no calza en ningún rango, por lo que su porcentaje de antigüedad es 0.

## 🛠️ Scripts por caso

### Caso 1 — Simulación de bonificaciones

Inserta en `DETALLE_BONIFICACIONES_TRABAJADOR` a los trabajadores con descuento de ISAPRE mayor al 4% y menores de 50 años. Con `LEFT JOIN` se incluyen los que no tienen tickets ("No hay info"). La secuencia se usa fuera de la vista en línea, porque no se puede combinar con `ORDER BY` en el mismo `SELECT`.

```sql
-- CASO 1: Simulación de bonificaciones por ticket y antigüedad

-- Limpieza 
DELETE FROM detalle_bonificaciones_trabajador;
DROP SEQUENCE seq_det_bonif;
CREATE SEQUENCE seq_det_bonif START WITH 100 INCREMENT BY 10;

-- Sinónimos privados para las tablas del caso
CREATE OR REPLACE SYNONYM syn_trabajador FOR trabajador;
CREATE OR REPLACE SYNONYM syn_bono_antiguedad FOR bono_antiguedad;
CREATE OR REPLACE SYNONYM syn_tickets FOR tickets_concierto;

INSERT INTO detalle_bonificaciones_trabajador
    (num, rut, nombre_trabajador, sueldo_base, num_ticket, direccion,
     sistema_salud, monto, bonif_x_ticket, simulacion_x_ticket, simulacion_antiguedad)

SELECT seq_det_bonif.NEXTVAL,
       d.rut,
       d.nombre_trabajador,
       TO_CHAR(d.sueldo_base, 'FM$999G999G999'),
       d.num_ticket,
       d.direccion,
       d.sistema_salud,
       TO_CHAR(d.monto, 'FM$999G999G999G999'),
       TO_CHAR(d.bonif_ticket, 'FM$999G999G999'),
       TO_CHAR(d.sueldo_base + d.bonif_ticket, 'FM$999G999G999'),
       TO_CHAR(ROUND(d.sueldo_base * (1 + d.pct_antig)), 'FM$999G999G999')
FROM (
    SELECT t.numrut || '-' || UPPER(t.dvrut) AS rut,
           INITCAP(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS nombre_trabajador,
           t.sueldo_base AS sueldo_base,
           -- Sin ticket se muestra : No hay info
           NVL(TO_CHAR(tc.nro_ticket), 'No hay info') AS num_ticket,
           INITCAP(t.direccion) AS direccion,
           UPPER(i.nombre_isapre) AS sistema_salud,
           NVL(tc.monto_ticket, 0) AS monto,
           -- Bonificación: 0% hasta $50.000, 5% hasta $100.000 y 7% sobre eso
           CASE
               WHEN NVL(tc.monto_ticket, 0) <= 50000 THEN 0
               WHEN tc.monto_ticket <= 100000 THEN ROUND(tc.monto_ticket * 0.05)
               ELSE ROUND(tc.monto_ticket * 0.07)
           END AS bonif_ticket,
           -- Si no calza en ningun rango de antiguedad, el porcentaje es 0
           NVL(ba.porcentaje, 0) AS pct_antig
    FROM syn_trabajador t
         JOIN isapre i ON i.cod_isapre = t.cod_isapre
         LEFT JOIN syn_tickets tc ON tc.numrut_t = t.numrut
         LEFT JOIN syn_bono_antiguedad ba
             ON TRUNC(MONTHS_BETWEEN(SYSDATE, t.fecing) / 12)
                BETWEEN ba.limite_inferior AND ba.limite_superior
    -- Descuento de ISAPRE mayor a 4% y menores de 50 años
    WHERE i.porc_descto_isapre > 4
      AND TRUNC(MONTHS_BETWEEN(SYSDATE, t.fecnac) / 12) < 50
    ORDER BY monto DESC, nombre_trabajador
) d;

-- Guardar los Cambios
COMMIT;
```

### Caso 2 (parte 1) — Vista de aumentos por nivel de estudios

Vista de solo lectura con los CAJEROS y los trabajadores que tienen una o dos cargas familiares. La cantidad de cargas se obtiene con una subconsulta que agrupa por trabajador.

```sql
-- CASO 2 parte 1: Vista de aumentos por nivel de estudios

-- Sinónimos privados para las tablas de la vista
CREATE OR REPLACE SYNONYM syn_asig_familiar FOR asignacion_familiar;
CREATE OR REPLACE SYNONYM syn_bono_escolar FOR bono_escolar;

CREATE OR REPLACE VIEW v_aumentos_estudios AS
SELECT TO_CHAR(t.numrut, 'FM99G999G999') AS rut_trabajador,
       INITCAP(t.nombre || ' ' || t.appaterno || ' ' || t.apmaterno) AS trabajador,
       be.descrip AS descrip,
       -- Porcentaje de bono con ceros a la izquierda
       LPAD(be.porc_bono, 7, '0') AS pct_estudios,
       t.sueldo_base AS sueldo_actual,
       -- Aumento segun el porcentaje del nivel de estudios
       ROUND(t.sueldo_base * be.porc_bono / 100) AS aumento,
       TO_CHAR(t.sueldo_base + ROUND(t.sueldo_base * be.porc_bono / 100), 'FM$999G999G999') AS sueldo_aumentado
FROM trabajador t
     JOIN tipo_trabajador tt ON tt.id_categoria = t.id_categoria_t
     JOIN syn_bono_escolar be ON be.id_escolar = t.id_escolaridad_t
-- Cajeros, o trabajadores con 1 o 2 cargas familiares
WHERE tt.desc_categoria = 'CAJERO'
   OR t.numrut IN (SELECT af.numrut_t
                   FROM syn_asig_familiar af
                   GROUP BY af.numrut_t
                   HAVING COUNT(*) BETWEEN 1 AND 2)
ORDER BY be.porc_bono, trabajador
WITH READ ONLY;


SELECT * FROM v_aumentos_estudios ORDER BY 4, 1;
```

### Caso 2 (parte 2) — Índices

Sin índices, las consultas por apellido materno hacen un `FULL SCAN` sobre `TRABAJADOR`. El índice normal sirve para `apmaterno = 'CASTILLO'`, y el basado en función sirve para `UPPER(apmaterno) = 'CASTILLO'`, ya que el primero no se puede usar cuando la columna lleva una función.

```sql
-- CASO 2 parte 2: indices para evitar el FULL SCAN en TRABAJADOR

-- indice para busqueda por apellido materno
CREATE INDEX idx_trabajador_apm ON trabajador (apmaterno);

-- indice para busqueda por apellido materno en MAYUSCULA
CREATE INDEX idx_trabajador_apm_2 ON trabajador (UPPER(apmaterno));
```

## 🧰 Herramientas utilizadas

- **Oracle SQL Developer** — escritura y ejecución de los scripts.
- **Oracle Database** — motor de base de datos.
- **GitHub** — repositorio de entrega.
