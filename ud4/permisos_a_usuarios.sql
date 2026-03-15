--Fichero para SYS
-- Esto permite crear procedimientos, funciones y paquetes
GRANT CREATE PROCEDURE TO rrhh;

SELECT *
FROM DBA_SYS_PRIVS
WHERE GRANTEE = 'RRHH';

--Crear triggers solo en el esquema rrhh (previamente se necesitan permisos para crear las tablas y procedimientos)

GRANT CREATE TRIGGER TO rrhh;

DROP TABLE rrhh.work_centers CASCADE CONSTRAINT;
DROP TABLE rrhh.POSITIONS CASCADE CONSTRAINT;
DROP TABLE rrhh.EMPLOYEES CASCADE CONSTRAINT;
