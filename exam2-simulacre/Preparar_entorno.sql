--0 Nos conectamos a CDB$ROOT

--1 Creación PDB
CREATE PLUGGABLE DATABASE PRUEBAS_PDB ADMIN USER pruebas IDENTIFIED BY "pruebas"
FILE_NAME_CONVERT = ('/opt/oracle/oradata/XE/pdbseed/', '/opt/oracle/oradata/XE/PRUEBAS_PDB/')

--2 Aqui podemos ver las PDB's creadas
SELECT * FROM DBA_PDBS WHERE PDB_NAME LIKE 'PRUEBAS_PDB';
--2.1 Y aquí el estado (READ WRITE es que está abierto y puede editarse)
SELECT con_id, name, open_mode FROM v$containers;

--3 Abrimos la PDB (importante realizar este paso antes de entrar a la PDB)
ALTER PLUGGABLE DATABASE PRUEBAS_PDB OPEN

--4 Cambiamos a la PDB
ALTER SESSION SET CONTAINER = PRUEBAS_PDB;

--5 mostramos que estamos en la PDB
SHOW CON_NAME;

--6 Guardamos el estado de la PDB
ALTER PLUGGABLE DATABASE PRUEBAS_PDB SAVE STATE;

--6.1 Añadimos la PDB a la conexión TNS y le asignamos el rol default.

--6.2 Nos conectamos como sys@PRUEBAS_PDB y realizamos lo siguiente:

--7 Creamos el tablespace user, ya que por defecto no está
CREATE TABLESPACE USERS 
DATAFILE '/opt/oracle/oradata/XE/PRUEBAS_PDB/users01.dbf' 
SIZE 100M AUTOEXTEND ON;

--8 Le damos permisos para que inicie sesión y pueda crear tablas Y EJECUTAR PL/SQL
GRANT CREATE SESSION, CREATE TABLE, CREATE PROCEDURE, CREATE TRIGGER TO pruebas;

--9 Le asignamos el nuevo tablespace a pruebas
ALTER USER PRUEBAS QUOTA UNLIMITED ON USERS
ALTER USER pruebas DEFAULT TABLESPACE USERS

--EJ1 (ejecutar como administrador)
CREATE OR REPLACE FUNCTION encry_256 (text VARCHAR2)
RETURN RAW
IS
    v_encrypted RAW(2000); 
BEGIN
    
    v_encrypted := DBMS_CRYPTO.ENCRYPT(
        src => UTL_RAW.CAST_TO_RAW(text),
        typ => 8 + 256 + 4096,
        key => UTL_RAW.CAST_TO_RAW(RPAD('CLAU DE SEGURETAT', 32, ' '))
    );
    RETURN v_encrypted;
END;
/

CREATE OR REPLACE FUNCTION decry_256 (text_encry RAW)
RETURN VARCHAR2
IS
    v_decrypted VARCHAR2(100);
BEGIN
    v_decrypted := DBMS_CRYPTO.DECRYPT(
        src => text_encry,
        typ => 8 + 256 + 4096,
        key => UTL_RAW.CAST_TO_RAW(RPAD('CLAU DE SEGURETAT', 32, ' '))
    );
    RETURN UTL_RAW.CAST_TO_VARCHAR2(v_decrypted);
END;
/

--Ej2
SELECT
    DBMS_CRYPTO.HASH(
        UTL_RAW.CAST_TO_RAW('passwd'),
        4 -- DBMS_CRYPTO.HASH_SH256
    ) AS hash_contrasenya
FROM dual;

--Ej 3
SELECT
    DBMS_CRYPTO.MAC(
        UTL_RAW.CAST_TO_RAW('Missatge important'),
        3, -- DBMS_CRYPTO.MAC_HMAC_SH256,
        UTL_RAW.CAST_TO_RAW(rpad('CLAU_SECRETA_MAC', 32, ' '))
    ) AS mac_missatge
FROM dual;

DECLARE
    v_dato  RAW(2000);
    d_dato VARCHAR(100);
BEGIN
    v_dato := encry_256('Hola a todos');
    d_dato := decry_256(v_dato);
    DBMS_OUTPUT.PUT_LINE('DATO: ' ||v_dato);
    DBMS_OUTPUT.PUT_LINE('DATO DESENCRIPTADO: ' ||d_dato);
END;




