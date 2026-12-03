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


-- CASO 2 parte 2: indices para evitar el FULL SCAN en TRABAJADOR

-- indice para busqueda por apellido materno
CREATE INDEX idx_trabajador_apm ON trabajador (apmaterno);

-- indice para busqueda por apellido materno en MAYUSCULA
CREATE INDEX idx_trabajador_apm_2 ON trabajador (UPPER(apmaterno));