# TEMA 3: COPIAS DE SEGURIDAD

## INDICE

- [1. Backups con Data Pump](#1-backups-con-data-pump)
    - [1.1 Crear directorio para Data Pump](#11-crear-directorio-para-data-pump)
    - [1.2 Crear usuario y asignar permisos](#12-crear-usuario-y-asignar-permisos)
    - [1.3 Crear el objeto directorio](#13-crear-el-objeto-directorio)
        - [1.3.1 Dar permisos lectura y escritura a usuarios](#131-dar-permisos-lectura-y-escritura-a-usuarios)
    - [1.4 Crear tabla subjects](#14-crear-tabla-subjects)
        - [1.4.1 Insertar registros en subjects](#141-insertar-registros-en-subjects)
    - [1.5 Exportar copias de seguridad](#15-exportar-copias-de-seguridad)
        - [1.5.1 Copia completa](#151-copia-completa)
        - [1.5.2 Abrir el almacén de claves (Wallet)](#152-abrir-el-almacén-de-claves-si-se-ha-configurado)
        - [1.5.3 Asignar privilegios](#153-asignar-privilegios)
        - [1.5.4 Backup del esquema de usuario](#154-backup-del-esquema-de-usuario)
        - [1.5.5 Exportar backup de columnas de una tabla](#155-exportar-backup-de-las-columnas-de-una-tabla)
    - [1.6 Importar copias de seguridad](#16-importar-copias-de-seguridad)
        - [1.6.1 Tabla subjects](#161-tabla-subjects)
        - [1.6.2 Esquema school_admin](#162-esquema-school_admin)
        - [1.6.2 Esquema completo de la BD](#162-esquema-completo-de-la-bd)

- [2 Backups con RMAN](#2-crear-backups-con-rman)
    - [2.1 Activar archivelog](#21-activar-archivelog)
    - [2.2 Configurar destino archivos FRA](#22-configurar-el-destino-de-los-archivos-fra)
    - [2.3 Realizar backups](#23-realizar-los-backups)
    - [2.4 Backup completo BD](#24-backup-completo-de-la-bd)
    - [2.5 Backup PDB](#25-backup-de-la-pdb)
    - [2.6 Backup tablespace](#26-backup-de-un-tablespace)

## 1) Backups con Data Pump

## 1.1) Crear directorio para Data Pump

Antes de crear backups, es conveniente especificar una ruta para almacenar los ficheros de volcado (.dmp) y de registro (.log). Para ello, entramos en el contenedor.

```bash
docker exec -it oracleX213 bash
```

En el directorio /home de oracle creamos un directorio llamado dpump, le cambiamos de propietario y le asignamos todos los permisos solo al usuario oracle.

```bash
mkdir -p /home/oracle/dpump
chown oracle:oinstall /home/oracle/dpump
chmod 700 /home/oracle/dpump
```

### 1.2) Crear usuario y asignar permisos

```sql
CREATE USER school_admin IDENTIFIED BY "school_admin"
DEFAULT TABLESPACE USERS
QUOTA UNLIMITED ON USERS;
```

**CREATE ANY TABLE** permite a un usario crear una tabla en cualquier esquema de usuario. Esto es necesario para Data Pump

```sql
GRANT CREATE SESSION, CREATE ANY TABLE TO school_admin;
```

### 1.3) Crear el objeto directorio

```sql
CREATE DIRECTORY DPUMP_DIR AS '/home/oracle/dpump';
```

Aquí podemos ver los directorios de oracle.

```sql
SELECT owner, directory_name, directory_path 
FROM dba_directories
WHERE directory_name LIKE 'DPUMP_%';
```

Si nos equivocamos al poner el nombre del objeto, para borrarlo utilizad la siguiente instrucción.

```sql
DROP DIRECTORY DPUMP;
```

#### 1.3.1) Dar permisos lectura y escritura a usuarios

```sql
GRANT READ, WRITE ON DIRECTORY DPUMP_DIR TO school_admin;
```
Una vez hecho todo esto, nos conectamos al usuario school_admin.

```bash
docker exec -it oracleX213 sqlplus school_admin@XEPDB1
```

### 1.4) Crear tabla subjects

```sql
CREATE TABLE subjects(
    subject_id NUMBER PRIMARY KEY,
    subject_name VARCHAR2(100),
    hores NUMBER
)TABLESPACE USERS;
```

#### 1.4.1) Insertar registros en subjects

```sql
INSERT INTO SUBJECTS (SUBJECT_ID, SUBJECT_NAME, HORES)
VALUES (1,'SAD',8);

INSERT INTO SUBJECTS (SUBJECT_ID, SUBJECT_NAME, HORES)
VALUES (2,'SRI',8);

INSERT INTO SUBJECTS (SUBJECT_ID, SUBJECT_NAME, HORES)
VALUES (3,'ASO',6);

INSERT INTO SUBJECTS (SUBJECT_ID, SUBJECT_NAME, HORES)
VALUES (4,'ASGBD',2);

INSERT INTO SUBJECTS (SUBJECT_ID, SUBJECT_NAME, HORES)
VALUES (5,'IP',4);

COMMIT;
```

## 1.5) Exportar copias de seguridad.

### 1.5.1) Copia completa.

Vamos a entrar en el contenedor.

```bash
docker exec -it oracleX213 bash
```

Y ejecutamos el siguiente comando:

```bash
expdp school_admin/school_admin@XEPDB1 FULL=Y DIRECTORY=DPUMP_DIR DUMPFILE=backup1.dmp LOGFILE
=backup1.log

```
Si estás usando otra PDB y falla el comando anterior, fuérzalo con el siguiente comando:

```bash
expdp system/oracle@//localhost:1521/PRUEBAS_PDB FULL=Y DIRECTORY=DPUMP_DIR DUMPFILE=backup_test1.dmp LOGFILE=bk_log1.log
```
### 1.5.2) Abrir el almacén de claves (Si se ha configurado)

Si nos muestra el error marcado, bastaría con abrir el wallet que definimos anteriormente.

![cap1](./img/cap1.png)

Vamos a XE y abrimos el almacén de claves 

```bash
docker exec -it oracleX213 sqlplus sys@XE as sysdba
```

```sql
ADMINISTER KEY MANAGEMENT
    SET KEYSTORE OPEN
    IDENTIFIED BY "wallet_password";
```

Comprobamos que el estado del wallet está en Open.

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

Ahora vamos a XEPDB1 y abrimos la llave.

```bash
docker exec -it oracleX213 sqlplus sys@XEPDB1 as sysdba
```

```sql
ADMINISTER KEY MANAGEMENT
    SET KEYSTORE OPEN
    IDENTIFIED BY "wallet_password";
```

Ahora comprobamos que está abierta.

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

### 1.5.3) Asignar privilegios

Una vez hecho todo esto, podemos intentar ejecutar el comando expdp anterior. Pero ahora nos aparece el siguiente error. Bueno, más que un error, es una medida de seguridad. El usuario school_admin, solo puede realizar copias de su esquema, al realizar un backup de toda la BD, evidentemente no podrá.

![cap1](./img/cap2.png)

Aunque no creo que sea buena idea, vamos a hacer una exepción y vamos a asignarle el rol para exportar la BD completa.

```sql
GRANT DATAPUMP_EXP_FULL_DATABASE TO school_admin;
```

Si ahora intentamos ejecutar el comando, nos debería de funcionar. En este caso, a funcionado correctamente.

![cap3](./img/cap3.png)

Si por algún casual nos encontramos en docker y queremos copiar el fichero desde el contenedor a la máquina anfitrión usad el siguiente comando: 

```bash
docker cp bases_simu:/home/oracle/dpump/backup_test1.dmp .
```

### 1.5.4) Backup del esquema de usuario

Para este backup, en vez de ejecutar los los parámetros de expdb directamente en la línea de comandos, vamos a ejecutarlo a través de un fichero.

```bash
echo "DIRECTORY=DPUMP_DIR" > schema_bk.par
echo "DUMPFILE=schema_school_bk.dmp" >> schema_bk.par
echo "LOGFILE=schema_school_bk.log" >> schema_bk.par
 echo "SCHEMAS=school_admin" >> schema_bk.par
```
Ahora ejecutamos el fichero, en este caso, no se necesita asignar privilegios extra, puesto que el usuario puede realizar backups de su esquema:

```bash
expdp school_admin/school_admin@XEPDB1 PARFILE=schema_bk.par
```

![cap4](./img/cap4.png)

### 1.5.5) Exportar backup de las columnas de una tabla.

Primero le daremos permisos para crear vistas al usuario school_admin.

```sql
GRANT CREATE VIEW TO SCHOOL_ADMIN;
```

Luego crearemos una vista para evitar incluir todos los campos de la tabla.

```sql
CREATE VIEW EXPORT_SUBJECTS AS
SELECT SUBJECT_ID, SUBJECT_NAME
FROM SUBJECTS;
```

```sql
SELECT * FROM EXPORT_SUBJECTS;
```

Ahora podemos exportar la vista:

```bash
expdp school_admin/school_admin@XEPDB1 VIEWS_AS_TABLES=EXPORT_SUBJECTS DIRECTORY=DPUMP_DIR DUMPFILE=subjects_bk1.dmp LOGFILE=subjects_bK1.log
```

## 1.6) Importar copias de seguridad

### 1.6.1) Tabla subjects
Vamos a comenzar importando la tabla subject. Pero primero, borraremos la tabla.

```sql
DROP TABLE SUBJECTS;
```

Ahora vamos a importar la vista y le pondremos el nombre de la tabla.

```bash
impdp school_admin/school_admin@XEPDB1 REMAP_TABLE=EXPORT_SUBJECTS:SUBJECTS 
DIRECTORY=DPUMP_DIR DUMPFILE=subjects_bk1.dmp LOGFILE=subjects_bK1.log
```

Como podemos ver, la vista se ha importado correctamente.

![cap5](./img/cap5.png)

```sql
SELECT * FROM SUBJECTS;
```

Por último, borramos la vista.

```sql
DROP VIEW EXPORT_SUBJECTS;
```

### 1.6.2) Esquema school_admin

Nos conectamos como sys en XEPDB1.

```bash
docker exec -it oracleX213 sqlplus sys@XEPDB1 as sysdba
```

Ahora vamos a borrar al usuario en cascada para borrar todo lo relacionado con él. Es importante que no tenga la sesión iniciada, de lo contrario no podremos borrarlo.

```sql
DROP USER school_admin CASCADE;
```

Para evitar problemas en la importación, es recomendable primero crear el usuario y asignarle los permisos.

```sql
CREATE USER school_admin IDENTIFIED BY "school_admin"
DEFAULT TABLESPACE USERS
QUOTA UNLIMITED ON USERS;

GRANT CREATE SESSION, CREATE ANY TABLE TO school_admin;
GRANT READ, WRITE ON DIRECTORY DPUMP_DIR TO school_admin;
```

Ahora podemos importar el esquema.

```bash
impdp school_admin/school_admin@XEPDB1 PARFILE=schema_bk.par
```

Es normal que hayan aparecido errores, puesto que hay privilegios que no le hemos asignado al crearlo de nuevo.

![cap6](./img/cap6.png)

Si realizamos una consulta en la select, vemos que se ha restaurado la tabla completa y no la vista. Esto es debido a que en el mismo comando de importación teníamos el esquema (SCHEMAS=school_admin), Data Pump importó la tabla original. La vista no porque la creamos mucho después del backup. 

```sql
SELECT * FROM SCHOOL_ADMIN.SUBJECTS;
```

### 1.6.2) Esquema completo de la BD

Bien, ahora vamos a borrar la Base de datos XEPDB1. Para ello, debemos conectarnos a XE.

```bash
docker exec -it oracleX213 sqlplus sys@XE as sysdba
```

Ahora vamos a cerrar la PDB

```sql
ALTER PLUGGABLE DATABASE XEPDB1 CLOSE IMMEDIATE;
```

Borramos todos los archivos de la PDB.

```sql
DROP PLUGGABLE DATABASE XEPDB1 INCLUDING DATAFILES;
```

Ahora creamos una nueva PDB con el mismo nombre para importar el backup.

```sql
CREATE PLUGGABLE DATABASE XEPDB1 ADMIN USER ruben_bk IDENTIFIED BY "ruben_bk"
FILE_NAME_CONVERT = ('/opt/oracle/oradata/XE/pdbseed/', '/opt/oracle/oradata/XE/XEPDB1/');
```

Abrimos la PDB:

```sql
ALTER PLUGGABLE DATABASE XEPDB1 OPEN;
```

Nos conectamos a la XEPDB1 y abrimos el almacén de claves.
```sql
ALTER SESSION SET CONTAINER = XEPDB1;
```

Comprobamos que estamos en XEPDB1.

```sql
SHOW CON_NAME;
```

Ahora ejecutamos la siguiente consulta y vemos que el campo STATUS tiene OPEN_NO_MASTER_KEY, lo que significa que la base de datos ha encontrado y abierto el archivo del Wallet (gracias al Auto-login), pero la PDB actual no tiene asignada una llave maestra para cifrar o descifrar sus propios datos.

```sql
SELECT WRL_TYPE, WRL_PARAMETER, STATUS, WALLET_TYPE 
FROM V$ENCRYPTION_WALLET;
```

![cap7](./img/cap7.png)

Cambio de planes, vamos a desactivar forzosamente el autologin debido a muchos problemas:

Vamos a entrar en el contenedor
```bash
docker exec -it oracleX213 sqlplu
```

Nos situamos en el directorio wallet
```bash
cd /opt/oracle/admin/XE/wallet/
```

Cambiamos el nombre del fichero.

```bash
mv cwallet.sso cwallet.sso.bk
```

Ahora vamos a la BD y nos situamos en CDB$ROOT

```sql
ALTER SESSION SET CONTAINER = CDB$ROOT;
```

Cerramos el almacén:

```sql
ADMINISTER KEY MANAGEMENT SET KEYSTORE CLOSE;
```

Lo volvemos a abrir manualmente:

```sql
ADMINISTER KEY MANAGEMENT SET KEYSTORE OPEN IDENTIFIED BY "wallet_password";
```

Ahora vamos A XEPDB1:

```sql
ALTER SESSION SET CONTAINER = XEPDB1;
```

Abrimos el almacen y generamos la llave maestra:

```sql
ADMINISTER KEY MANAGEMENT SET KEYSTORE OPEN IDENTIFIED BY "wallet_password";

ADMINISTER KEY MANAGEMENT SET KEY IDENTIFIED BY "wallet_password" WITH BACKUP;
```

Con esto ya deberiamos de tener el almacén abierto:

```sql
SELECT WRL_TYPE, WRL_PARAMETER, STATUS, WALLET_TYPE 
FROM V$ENCRYPTION_WALLET;
```

Ahora hay otro problema, se ha borrado el directorio DPUMP_DIR

```sql
SELECT owner, directory_name, directory_path 
FROM dba_directories
WHERE directory_name LIKE 'DPUMP_%';
```

Pero, no pasa nada, podemos volver a crearlo.

```sql
CREATE DIRECTORY DPUMP_DIR AS '/home/oracle/dpump';
```

Bien, ahora si que podemos importar el backup:

```bash
 impdp system/oracle@XEPDB1 DIRECTORY=DPUMP_DIR DUMPFILE=backup1.dmp LOGFILE=import_final.log FULL=Y TABLE_EXISTS_ACTION=REPLACE
```

En mi caso se ha recuperado con cuatro errores, pero esos errores son irrelevantes.

![cap8](./img/cap8.png)

## 2) Crear backups con RMAN

## 2.1) Activar ARCHIVELOG

Nos conectamos como sysdba y escribimos los siguientes comandos:

```bash
docker exec -it oracleX213 sqlplus / as sysdba
```

```sql
--Apagamos la base de datos
SHUTDOWN IMMEDIATE;

--Arrancamos la BD en modo mount
STARTUP MOUNT;

--Activamos el archivelog
ALTER DATABASE ARCHIVELOG;

--Volvemos a abrir la BD
ALTER DATABASE OPEN;

--Comprobamos que está activado
ARCHIVE LOG LIST;
```

Ahora nos conectamos al contenedor y creamos una carpeta:

```bash
docker exec -it oracleX213 bash
mkdir rman_backup
```

## 2.2) Configurar el destino de los archivos (FRA)

Volvemos a conectarnos como system y 

```bash
docker exec -it oracleX213 sqlplus / as sysdba
```

Limitamos el tamaño máximo de las copias a 5GB

```sql
ALTER SYSTEM SET DB_RECOVERY_FILE_DEST_SIZE=5G SCOPE=BOTH;
```

Definimos la ruta donde se almacenarán los backups

```sql
ALTER SYSTEM SET DB_RECOVERY_FILE_DEST='/home/oracle/rman_backup' SCOPE=BOTH;
```

## 2.3 Realizar los backups

Nos conectamos a la consola de RMAN
```bash
docker exec -it oracleX213 bash
rman target sys@XEPDB1
#Recomandado esta forma
rman target sys@XE
```

## 2.4) Backup completo de la BD
Una vez dentro de la consola, ejecutamos el siguiente comando:

```sql
BACKUP DATABASE;
```

Podemos ver los backups con

```sql
LIST BACKUP OF DATABASE;
```

## 2.5) Backup de la PDB

```sql
BACKUP PLUGGABLE DATABASE PDB_RUBEN;
```

## 2.6) Backup de un tablespace

```sql
BACKUP TABLESPACE USERS;
```