-- Actividad Sumativa 3 : Control de accesos a bases de datos
-- Entorno: Oracle XE.

-- 1. Rol PRY2205_ROL_D

-- SYSTEM crea el rol PRY2205_ROL_D
CREATE ROLE PRY2205_ROL_D;

-- SYSTEM da al rol D el permiso para que PRY2205_USER1 pueda conectarse a la base de datos
GRANT CREATE SESSION TO PRY2205_ROL_D;

-- SYSTEM da al rol D el permiso para que PRY2205_USER1 pueda crear tablas
GRANT CREATE TABLE TO PRY2205_ROL_D;

-- SYSTEM da al rol D el permiso para que PRY2205_USER1 pueda crear vistas
GRANT CREATE VIEW TO PRY2205_ROL_D;

-- SYSTEM da al rol D el permiso para que PRY2205_USER1 pueda crear sinonimos privados
GRANT CREATE SYNONYM TO PRY2205_ROL_D;

-- SYSTEM da al rol D el permiso para que PRY2205_USER1 pueda crear sinonimos publicos
GRANT CREATE PUBLIC SYNONYM TO PRY2205_ROL_D;


-- 2. Rol PRY2205_ROL_P

-- SYSTEM crea el rol PRY2205_ROL_P
CREATE ROLE PRY2205_ROL_P;

-- SYSTEM da al rol P el permiso para que PRY2205_USER2 pueda conectarse a la base de datos
GRANT CREATE SESSION TO PRY2205_ROL_P;

-- SYSTEM da al rol P el permiso para que PRY2205_USER2 pueda crear secuencias
GRANT CREATE SEQUENCE TO PRY2205_ROL_P;

-- SYSTEM da al rol P el permiso para que PRY2205_USER2 pueda crear procedimientos
GRANT CREATE PROCEDURE TO PRY2205_ROL_P;

-- SYSTEM da al rol P el permiso para que PRY2205_USER2 pueda crear roles
GRANT CREATE ROLE TO PRY2205_ROL_P;


-- 3. Creacion de Usuario: PRY2205_USER1

-- SYSTEM crea al usuario PRY2205_USER1.
CREATE USER PRY2205_USER1
IDENTIFIED BY "OracleCloud123"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON USERS;


-- 4. Creacion de Usuario: PRY2205_USER2

-- SYSTEM crea al usuario PRY2205_USER2
CREATE USER PRY2205_USER2
IDENTIFIED BY "OracleCloud123"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA 10M ON USERS;


-- 5. ASIGNACIÓN DEL ROL D

-- SYSTEM asigna el rol PRY2205_ROL_D al usuario PRY2205_USER1
GRANT PRY2205_ROL_D TO PRY2205_USER1;

-- SYSTEM deja el rol D activo automaticamente cada vez que PRY2205_USER1 inicia sesion
ALTER USER PRY2205_USER1 DEFAULT ROLE PRY2205_ROL_D;


-- 6. ASIGNACIÓN DEL ROL P

-- SYSTEM asigna el rol PRY2205_ROL_P al usuario PRY2205_USER2
GRANT PRY2205_ROL_P TO PRY2205_USER2;

-- SYSTEM deja el rol P activo automáticamente cada vez que PRY2205_USER2 inicia sesion
ALTER USER PRY2205_USER2 DEFAULT ROLE PRY2205_ROL_P;



-- NOTA IMPORTANTE : DESDE ESTE PUNTO SE DEBE EJECUTAR EL SCRIPT DE POBLADO DE TABLAS
--
-- NOTA: EJECUTAR LA CREACION DE SINONIMOS Y LOS PERMISOS CON EL USUARIO PRY2205_USER1



-- 7. SINÓNIMOS

-- Sinónimos privados: solo los puede usar PRY2205_USER1.

-- PRY2205_USER1 crea el sinónimo privado SYNPRIV_DETALLE_PRESTAMO para DETALLE_PRESTAMO_MENSUAL
CREATE SYNONYM SYNPRIV_DETALLE_PRESTAMO FOR PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL;

-- PRY2205_USER1 crea el sinónimo privado SYNPRIV_ALUMNO para ALUMNO
CREATE SYNONYM SYNPRIV_ALUMNO FOR PRY2205_USER1.ALUMNO;

-- PRY2205_USER1 crea el sinónimo privado SYNPRIV_CARRERA para CARRERA
CREATE SYNONYM SYNPRIV_CARRERA FOR PRY2205_USER1.CARRERA;


-- Sinónimos públicos: los pueden ver todos los usuarios de la base de datos

-- PRY2205_USER1 crea el sinónimo público SYNPUBLIC_PRESTAMO para PRESTAMO
CREATE PUBLIC SYNONYM SYNPUBLIC_PRESTAMO FOR PRY2205_USER1.PRESTAMO;

-- PRY2205_USER1 crea el sinónimo público SYNPUBLIC_LIBRO para LIBRO
CREATE PUBLIC SYNONYM SYNPUBLIC_LIBRO FOR PRY2205_USER1.LIBRO;

-- PRY2205_USER1 crea el sinónimo público SYNPUBLIC_ALUMNO para ALUMNO
CREATE PUBLIC SYNONYM SYNPUBLIC_ALUMNO FOR PRY2205_USER1.ALUMNO;

-- PRY2205_USER1 crea el sinónimo público SYNPUBLIC_CARRERA para CARRERA
CREATE PUBLIC SYNONYM SYNPUBLIC_CARRERA FOR PRY2205_USER1.CARRERA;

-- PRY2205_USER1 crea el sinónimo público SYNPUBLIC_VALOR_MULTA para VALOR_MULTA_PRESTAMO
CREATE PUBLIC SYNONYM SYNPUBLIC_VALOR_MULTA FOR PRY2205_USER1.VALOR_MULTA_PRESTAMO;

-- PRY2205_USER1 crea el sinónimo público SYNPUBLIC_REBAJA_MULTA para REBAJA_MULTA
CREATE PUBLIC SYNONYM SYNPUBLIC_REBAJA_MULTA FOR PRY2205_USER1.REBAJA_MULTA;

-- PRY2205_USER1 crea el sinónimo público SYNPUBLIC_DETALLE_PRESTAMO para DETALLE_PRESTAMO_MENSUAL
CREATE PUBLIC SYNONYM SYNPUBLIC_DETALLE_PRESTAMO FOR PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL;


-- 8. PERMISOS SOBRE LAS TABLAS PARA EL ROL PRY2205_ROL_P

-- PRY2205_USER1 permite al rol P (PRY2205_USER2) consultar PRESTAMO
GRANT SELECT ON PRY2205_USER1.PRESTAMO TO PRY2205_ROL_P;

-- PRY2205_USER1 permite al rol P (PRY2205_USER2) consultar LIBRO
GRANT SELECT ON PRY2205_USER1.LIBRO TO PRY2205_ROL_P;

-- PRY2205_USER1 permite al rol P (PRY2205_USER2) consultar ALUMNO
GRANT SELECT ON PRY2205_USER1.ALUMNO TO PRY2205_ROL_P;

-- PRY2205_USER1 permite al rol P (PRY2205_USER2) consultar CARRERA
GRANT SELECT ON PRY2205_USER1.CARRERA TO PRY2205_ROL_P;

-- PRY2205_USER1 permite al rol P (PRY2205_USER2) consultar VALOR_MULTA_PRESTAMO
GRANT SELECT ON PRY2205_USER1.VALOR_MULTA_PRESTAMO TO PRY2205_ROL_P;

-- PRY2205_USER1 permite al rol P (PRY2205_USER2) consultar REBAJA_MULTA
GRANT SELECT ON PRY2205_USER1.REBAJA_MULTA TO PRY2205_ROL_P;

-- PRY2205_USER1 permite al rol P (PRY2205_USER2) insertar filas en DETALLE_PRESTAMO_MENSUAL,
-- tabla donde se almacena el informe
GRANT INSERT ON PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL TO PRY2205_ROL_P;

-- PRY2205_USER1 permite al rol P (PRY2205_USER2) consultar DETALLE_PRESTAMO_MENSUAL,
-- para poder revisar el informe que inserto
GRANT SELECT ON PRY2205_USER1.DETALLE_PRESTAMO_MENSUAL TO PRY2205_ROL_P;


-- NOTA: CONECTARSE Y EJECUTAR LAS SECUENCIAS E INFORMES CON EL USUARIO PRY2205_USER2

-- 9. Secuencia e informe detalle mensual de prestamos

-- PRY2205_USER2 crea la secuencia del correlativo del informe
CREATE SEQUENCE SEQ_DET_PRESTAMO_MENSUAL
START WITH 1
INCREMENT BY 1;

-- PRY2205_USER2 inserta el informe en DETALLE_PRESTAMO_MENSUAL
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
      SELECT b.fecha_inicio,
             b.prestamoid,
             b.libro,
             b.ejemplarid,
             b.alumno,
             b.carrera,
             b.dias_atraso,
             b.porc_rebaja,
             -- Valor de la multa segun el tramo de dias de atraso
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
                     -- Dias de atraso en la devolucion
                     GREATEST(NVL(p.fecha_entrega, p.fecha_termino) - p.fecha_termino, 0) AS dias_atraso,
                     -- Porcentaje de rebaja de la carrera en convenio
                     (SELECT r.porc_rebaja_multa
                        FROM SYNPUBLIC_REBAJA_MULTA r
                       WHERE r.carreraid = c.carreraid) AS porc_rebaja
                FROM SYNPUBLIC_PRESTAMO p
                JOIN SYNPUBLIC_LIBRO l ON l.libroid = p.libroid
                JOIN SYNPUBLIC_ALUMNO a ON a.alumnoid = p.alumnoid
                JOIN SYNPUBLIC_CARRERA c ON c.carreraid = a.carreraid
               -- Prestamos iniciados en el mismo mes de hace 12 meses
               WHERE p.fecha_inicio >= ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -12)
                 AND p.fecha_inicio < ADD_MONTHS(TRUNC(SYSDATE, 'MM'), -11)
             ) b
       ORDER BY b.fecha_inicio, b.prestamoid
     ) t;

-- Confirmar los cambios
COMMIT;



-- NOTA: CONECTARSE COMO PRY2205_USER1 PARA CREAR LA VISTA Y LOS INDICES

-- 10. Vista resumen e indices

-- PRY2205_USER1 crea la vista con el resumen mensual de prestamos por carrera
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

-- PRY2205_USER1 actualiza las estadisticas de DETALLE_PRESTAMO_MENSUAL
EXEC DBMS_STATS.GATHER_TABLE_STATS (ownname => 'PRY2205_USER1', tabname => 'DETALLE_PRESTAMO_MENSUAL', estimate_percent => 100);

-- PRY2205_USER1 muestra el plan de ejecucion de la vista ANTES de crear los indices
EXPLAIN PLAN FOR
SELECT * FROM VW_RESUMEN_PRESTAMO_MENSUAL;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- PRY2205_USER1 crea indice en DETALLE_PRESTAMO_MENSUAL por fecha de proceso y carrera
CREATE INDEX IDX_DETALLE_FECHA_CARRERA
ON DETALLE_PRESTAMO_MENSUAL (fecha_proceso, carrera);

-- PRY2205_USER1 crea indice en CARRERA por descripcion
CREATE INDEX IDX_CARRERA_DESCRIPCION
ON CARRERA (descripcion);

-- PRY2205_USER1 crea indice en ALUMNO por carrera
CREATE INDEX IDX_ALUMNO_CARRERAID
ON ALUMNO (carreraid);

-- PRY2205_USER1 muestra el plan de ejecucion de la vista DESPUES de crear los indices
EXPLAIN PLAN FOR
SELECT * FROM VW_RESUMEN_PRESTAMO_MENSUAL;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);



-- NOTA: CONSULTAS DE REVISION (NO FORMAN PARTE DE LA SOLUCION)
-- CONECTADO COMO SYSTEM



-- Usuarios creados y sus tablespaces
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username IN ('PRY2205_USER1', 'PRY2205_USER2');

-- Roles asignados a cada usuario
SELECT grantee, granted_role, default_role
FROM dba_role_privs
WHERE grantee IN ('PRY2205_USER1', 'PRY2205_USER2');

-- Privilegios de sistema de cada rol
SELECT grantee, privilege
FROM dba_sys_privs
WHERE grantee IN ('PRY2205_ROL_D', 'PRY2205_ROL_P')
ORDER BY grantee, privilege;



-- CONECTADO COMO PRY2205_USER1



-- Roles activos de PRY2205_USER1
SELECT role FROM session_roles;

-- Sinonimos privados de PRY2205_USER1
SELECT synonym_name, table_owner, table_name
FROM user_synonyms
ORDER BY synonym_name;

-- Sinonimos publicos creados
SELECT synonym_name, table_owner, table_name
FROM all_synonyms
WHERE owner = 'PUBLIC'
AND synonym_name LIKE 'SYNPUBLIC_%'
ORDER BY synonym_name;

-- Permisos de objeto entregados al rol PRY2205_ROL_P
SELECT table_name, privilege
FROM user_tab_privs_made
WHERE grantee = 'PRY2205_ROL_P'
ORDER BY table_name, privilege;

-- Resumen mensual (vista)
SELECT * FROM VW_RESUMEN_PRESTAMO_MENSUAL;

-- Indices creados
SELECT index_name, table_name, column_name, column_position
FROM user_ind_columns
WHERE index_name LIKE 'IDX_%'
ORDER BY index_name, column_position;



-- CONECTADO COMO PRY2205_USER2



-- Roles activos de PRY2205_USER2
SELECT role FROM session_roles;

-- Cantidad de filas del informe
SELECT COUNT(*) FROM SYNPUBLIC_DETALLE_PRESTAMO;

-- Informe detalle mensual
SELECT * FROM SYNPUBLIC_DETALLE_PRESTAMO ORDER BY correlativo;

-- Acceso a las demas tablas por sinonimo
SELECT COUNT(*) FROM SYNPUBLIC_PRESTAMO;

