-- ###EJERCICIO 1###

-- Creamos un tablespace de 1 MB y el segundo si se llena  se incrementa 128K hasta 5M
--Por defecto, el almacenamiento inicial será 16K con 1 extensión como mínimo y 3 como máximo
CREATE TABLESPACE vendesXXX
DATAFILE '/opt/oracle/oradata/XE/XEPDB1/vendesXXX_01.pdf' SIZE 1M,
'/opt/oracle/oradata/XE/XEPDB1/vendesXXX_02.pdf' SIZE 1M AUTOEXTEND ON NEXT 128K MAXSIZE 5M
DEFAULT STORAGE (INITIAL 16K NEXT 16K minextents 1 MAXEXTENTS 3);

-- ##EJERCICIO 2##

--vendesXXX.productes indica que la tabla productos pertenece al esquema (usuario) vendesXXX
--Si da error es por que no tenemos al usuario vendesXXX creado.
CREATE USER vendesXXX IDENTIFIED BY tu_contraseña
DEFAULT TABLESPACE vendesXXX
TEMPORARY TABLESPACE TEMP;

-- Dar permisos mínimos
GRANT CONNECT, RESOURCE TO vendesXXX;

CREATE TABLE vendesXXX.productes(
    id number PRIMARY KEY,
    nom VARCHAR2(50),
    preu NUMBER
) TABLESPACE vendesXXX;
--Si el usuario ventasXXX no puede insertar datos es porque no se le ha asignado cuota.
ALTER USER vendesXXX QUOTA 2M on vendesXXX

INSERT INTO vendesXXX.productes (id,nom,preu) VALUES(1, 'Producte A',10);
INSERT INTO vendesXXX.productes (id,nom,preu) VALUES(2, 'Producte B',20);

SELECT * FROM VENDESXXX.productes;

-- ##EJERCICIO 3##

--Miramos el diccionario de datos desde el usuario system
SELECT owner,table_name, tablespace_name
from all_tables
where tablespace_name = 'VENDESXXX';

--Si estamos conectados en el usuario vendesXXX usar esta select
select table_name, tablespace_name
    from user_tables
    where tablespace_name = 'VENDESXXX';

-- ##EJERCICIO 4##
SELECT * FROM DBA_TABLESPACES;

SELECT * FROM DBA_DATA_FILES;

-- ##EJERCICIO 6 --
--Añadimos un nuevo datafile
ALTER TABLESPACE vendesXXX ADD DATAFILE '/opt/oracle/oradata/XE/XEPDB1/vendesXXX_03.dbf' SIZE 8M 
AUTOEXTEND ON NEXT 128K MAXSIZE 20M;

--##EJERCICIO 7##
--vamos a desconectar la BD para poder mover el datafile a la nueva ubicación (ejecutar en consola SQL)
--para ello debemos conectarnos con "docker exec -it oracleX213 / as sysdba"
SHUTDOWN IMMEDIATE;

--Despues iniciamos la BD en modo MOUNT
startup mount;

--Canviamos la ubicación del datafile

ALTER DATABASE
RENAME FILE '/opt/oracle/oradata/XE/XEPDB1/vendesXXX_02.dbf'
TO '/opt/oracle/oradata/XE/XEPDB1/vendes/vendesXXX_02.dbf';

--Si nos equivocamos o desistimos de hacerlo: usar
--1) alter database open;
--2)  ALTER PLUGGABLE DATABASE XEPDB1 OPEN;


---Canviar la ubicación de los futuros datafiles definida con el parámetro DB_CREATE_FILE_DEST
alter system set db_create_file_dest = '/new/path/to/datafiles' scope=both;
show parameter db_create_file_dest;

--##Ejercicio 8##

--Borrar el tablespace y sus datafiles
drop tablespace vendesXXX including contents and datafiles cascade constraints;

--Creamos una nueva PDB:
CREATE PLUGGABLE DATABASE PDB_XXX 
ADMIN USER admin_pdb IDENTIFIED by oracle
TEMPORARY TABLESPACE TEMP
FILE_NAME_CONVERT = 
('/opt/oracle/oradata/XE/XEPDB1/pdbseed/',
'/opt/oracle/oradata/XE/XEPDB1/pdb_XXX/');

--Oracle copia automáticamente los tablespaces SYSTEM, USERS y TEMP de pdbseed en el comando anterior
ALTER PLUGGABLE DATABASE PDB_XXX DEFAULT TABLESPACE USERS
ALTER PLUGGABLE DATABASE PBD_XXX TEMPORARY TABLESPACE TEMP;
--Comprobar estado de la pdb
SHOW PDBS;
SELECT NAME, OPEN_MODE, RESTRICTED FROM V$PDBS;
--Guardar el estado actual de la PDB
ALTER PLUGGABLE DATABASE xxxxxxx SAVE STATE;
SELECT con_name, state FROM dba_pdb_saved_states;