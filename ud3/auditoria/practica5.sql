--0)

CREATE USER admin IDENTIFIED BY "admin"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP;

GRANT DBA TO admin;

SELECT * FROM DBA_USERS WHERE USERNAME = 'ADMIN';

SELECT NAME, VALUE FROM V$PARAMETER WHERE NAME = 'audit_trail';
SELECT * FROM v$parameter;

-- EJ 1

--1,2)

AUDIT SESSION WHENEVER SUCCESSFUL;
AUDIT SESSION BY admin WHENEVER NOT SUCCESSFUL;

SELECT username,
       action_name,
       returncode,
       timestamp
FROM DBA_AUDIT_SESSION
WHERE username = 'ADMIN' OR USERNAME= 'SECURE_USER'
ORDER BY USERNAME ASC ;

-- EJ 2

--1)
CREATE USER rrhh IDENTIFIED BY "rrhh"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA 1M ON USERS;

GRANT CREATE TABLE, CREATE SESSION TO rrhh;

-- 2)

CREATE TABLE EMPLEATS(
    id NUMBER PRIMARY KEY,
    nom VARCHAR2(100),
    salari NUMBER,
    departament VARCHAR2(100)
)
TABLESPACE USERS;

AUDIT INSERT,DELETE ON rrhh.EMPLEATS;

SELECT owner, table_name 
FROM dba_tables 
WHERE table_name = 'EMPLEATS';

-- 3)

INSERT INTO RRHH.EMPLEATS (id,nom,salari,departament) 
VALUES (2,'Marcos',2000,'Marketing');
COMMIT;

SELECT username,
       obj_name,
       action_name,
       returncode
FROM DBA_AUDIT_TRAIL
WHERE ACTION_NAME='DELETE';

DELETE FROM RRHH.EMPLEATS WHERE ID=2;
COMMIT;

-- Ej 3

--0)
INSERT INTO RRHH.EMPLEATS (id,nom,salari,departament) 
VALUES (3,'Manuel',6000,'Admin');
COMMIT;

SELECT * FROM RRHH.EMPLEATS;

--1)

BEGIN
    DBMS_FGA.DROP_POLICY('RRHH', 'EMPLEATS', 'FGA_Ej1');
    DBMS_FGA.ADD_POLICY(
        object_schema => 'RRHH',
        object_name => 'EMPLEATS',
        policy_name => 'FGA_EJ1',
        audit_column => 'SALARI',
        audit_condition => 'SALARI > 5000',
        statement_types => 'UPDATE'
    );
END;
/ -- Indica que el bloque de código PL/SQL ha acabado


SELECT * FROM DBA_AUDIT_POLICIES;

UPDATE RRHH.EMPLEATS
SET SALARI = 7005
WHERE ID=1;
COMMIT;

SELECT DB_USER, TIMESTAMP, OBJECT_SCHEMA, OBJECT_NAME, SQL_TEXT
FROM DBA_FGA_AUDIT_TRAIL
WHERE object_name = 'EMPLEATS';

--2)
BEGIN
    DBMS_FGA.ADD_POLICY(
        object_schema => 'RRHH',
        object_name => 'EMPLEATS',
        policy_name => 'FGA_EJ2',
        audit_column => 'NOM',
        audit_condition => 'DEPARTAMENT = ''Admin''',
        statement_types => 'SELECT'
    );
END;
/

SELECT NOM 
FROM RRHH.EMPLEATS
WHERE DEPARTAMENT = 'Admin'; -- Se cumple

SELECT SALARI 
FROM RRHH.EMPLEATS 
WHERE DEPARTAMENT = 'Admin'; -- No se cumple

SELECT DEPARTAMENT FROM RRHH.EMPLEATS
WHERE NOM = 'Manuel'; -- Se cumple

SELECT DB_USER, TIMESTAMP, OBJECT_SCHEMA, OBJECT_NAME, SQL_TEXT
FROM DBA_FGA_AUDIT_TRAIL
WHERE object_name = 'EMPLEATS';

--Ej4
--0)
CREATE ROLE administracio;
GRANT CREATE TABLE, DROP ANY TABLE TO administracio;
GRANT UPDATE, SELECT ON rrhh.empleats to administracio;

--Muestra los privilegios sobre objetos del rol (SELECT, UPDATE)
SELECT table_name, privilege 
FROM ROLE_TAB_PRIVS 
WHERE role = 'ADMINISTRACIO';

--Muestra los privilegios del sistema de ese rol (CREATE, DROP)
SELECT privilege 
FROM ROLE_SYS_PRIVS 
WHERE role = 'ADMINISTRACIO';

--Muestra los usuarios que tienen el rol administracio
SELECT grantee AS usuario, admin_option, default_role
FROM dba_role_privs
WHERE granted_role = 'ADMINISTRACIO';

--1)

CREATE AUDIT POLICY unif_policy
ACTIONS CREATE TABLE, 
        DROP TABLE,
        SELECT ON rrhh.empleats,
        UPDATE ON rrhh.empleats;

AUDIT POLICY unif_policy WHENEVER NOT SUCCESSFUL;

SELECT TEST FROM EMPLEATS;

UPDATE EMPLEATS
SET NOM="Jose"
WHERE ID = 33;

DROP TABLE noexiste;

SELECT DBUSERNAME,
       OBJECT_NAME,
       ACTION_NAME,
       RETURN_CODE,
       EVENT_TIMESTAMP
FROM UNIFIED_AUDIT_TRAIL
ORDER BY EVENT_TIMESTAMP DESC;