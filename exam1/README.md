## 1. Crear una PDB

Primero crearemos en el contenedor una carpeta llamada EXAM_PDB

```bash
docker exec -it oracleX213 bash
```
```bash
mkdir /opt/oracle/oradata/XE/EXAM_PDB
```
Ahora vamos a la base de datos y nos conectamos como sysdba
```bash
docker exec -it oracleX213 sqlplus / as sysdba
```
Creamos la PDB
```sql
create tablespace EXAM_PDB
datafile '/opt/oracle/oradata/XE/EXAM_PDB/exam_pdb01.dbf' size 100M
autoextend on next 10M;
```
![cap1](./img/cap1.png)

## 2. Configurar la PDB para que se abra de forma autmática

Para ello usaremos el siguiente parámetro:

Nos canviamos a la PDB EXAM
```sql
ALTER SESSION SET CONTAINER = EXAM_PDB;
```

Guardamos el estado.
```sql
ALTER PLUGGABLE DATABASE EXAM_PDB SAVE STATE;
```

## 3.Creación del usuario

Vamos a conectarnos con system.
```sql
docker exec -it oracleX213 sqlplus system@xepdb1
```
Creamos al usuario exam_dba
```sql
create user exam_dba identified by exam_dba
default tablespace USERS
QUOTA 100M on USERS
GRANT SYSDBA TO exam_dba;
```
![cap2](./img/cap2.png)

## 4.Creación Conexión
Creamos una conexión para el usuario exam_dba con el rol SYSDBA.
![cap3](./img/cap3.png)

Como podemos ver, funciona
![cap4](./img/cap4.png)

## 5.Creación de tablas

Creamos la tabla productos dentro de la conexión del usuario exam_DBA

```sql
CREATE TABLE productes (
    id_producte NUMBER PRIMARY KEY,
    nom_producte VARCHAR2(100) NOT NULL,
    preu NUMBER(10, 2) NOT NULL,
    stock NUMBER NOT NULL
);
```

![cap5](./img/cap5.png)

## 6. Configuración de un usuario común
Entramos como sysdba
```bash
docker exec -it oracleX213 sqlplus / as sysdba
```

Creamos un usuario común.
```sql
CREATE USER c##exam_user IDENTIFIED BY exam_user
DEFAULT TABLESPACE USERS
QUOTA 50M on USERS;
```

## 7.Crear una conexión básica
Creamos la conexión básica para exam_user.

![cap7](./img/cap7.png)


