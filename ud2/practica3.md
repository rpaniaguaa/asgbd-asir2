# Práctica 3
## 1.Usuarios, clientes y permisos

 Antes de proceder a crear los distintos usuarios y perfiles, usaremos el usuario SYSTEM en XEPDB1 para crear un tablespace y un tablespace temporal para almacenar la información de los usuarios que creemos:
 ```bash
 docker exec -it oracleX213 sqlplus system@xepdb1
 ```

 Tablespace:

 ```sql
create tablespace tbs_clientes datafile '/opt/oracle/oradata/XE/XEPDB1/clientes01.dbf'
size 1M autoextend on next 200k maxsize 5M;
 ```

Tablespace temporal

```sql
create temporary tablespace temp_clientes tempfile '/opt/oracle/oradata/XE/XEPDB1/temp_clientes01.dbf'
size 2M autoextend on next 100k maxsize 3M;
```

Crea un usuario "clientes" que tenga asignados como tablespaces por defecto y temporal los tablespaces "tbs_clientes" y "temp_clientes" ', y que tengan una cuota de 5M en el tablespace USERS.

```sql
create user clientes identified by "12345" 
default tablespace tbs_clientes 
temporary tablespace temp_clientes 
QUOTA 5M on USERS;
```

Asignamos los permisos correspondientes al usuario "clientes" para que pueda conectarse al sistema gestor y crear tablas, vistas, secuencias y procedimientos.

```sql
grant create session, create table, create view, create sequence, create procedure to clientes;
```

Una vez tengamos al usuario usuario clientes con sus permisos, nos crearemos una conexión.

```bash
docker exec -it oracleX213 sqlplus clientes@xepdb1
```

Creamos una tabla llamada temp con nuestras iniciales.
```sql
create table tempRPA(clave varchar(30));
```

Para ver donde se ha creado usaremos la siguiente select y daremos un formato para que la tabla se vea en horizontal.

```sql
SET LINESIZE 200
SET PAGESIZE 50
COLUMN table_name FORMAT A20
COLUMN tablespace_name FORMAT A20
SELECT table_name, tablespace_name 
FROM user_tables 
WHERE table_name LIKE 'TEMPRPA';
```

Como podemos ver, se ha creado en TBS_CLIENTES porque le indicamos que, por defecto, utilice ese tablespace.

![cap1](./img/cap1.png)

Vamos a insertar un registro en la tabla tempRPA.

```sql
insert into tempRPA values ('Ruben');
```

El usuario clientes no tiene permisos (explicación más adelante)

![cap2](./img/cap2.png)

Vamos a conectarnos a SYSTEM

```bash
docker exec -it oracleX213 sqlplus system@xepdb1
```

Asignamos una cuota de 2M al usuario "clientes" en el tablespace TBS_CLIENTES y volvemos a ejecutar la insert con el usuario "clientes".

```sql
alter user clientes quota 2M on tbs_clientes;
```

Como podemos ver, ahora si que podemos insertar un registro ¿Cómo es posible? El usuario clientes tiene permisos para crear tablas, pero no tenía permisos para ocupar espacio físico en el table space.

![cap3](./img/cap3.png)

Mostramos la tabla tempRPA.

```sql
select * from tempRPA;
```

![cap4](./img/cap4.png)

Analizamos la tabla.

```sql
analyze table tempRPA compute statistics;
```

![cap6](./img/cap6.png)

Vamos a visualizar el nombre de la tabla creada, su tablespace y su número de filas.

```sql
SET LINESIZE 200
SET PAGESIZE 50
COLUMN table_name FORMAT A20
COLUMN tablespace_name FORMAT A20
select table_name,tablespace_name, NUM_ROWS 
from user_tables;
```
![cap5](./img/cap5.png)

## 2.Usuario soporte01

Nos conectamos con el usuario SYSTEM en XEPDB1 para crear un nuevo usuario "soporte01" , sin tablespace por defecto ni temporal.

```bash
docker exec -it oracleX213 sqlplus system@xepdb1
```

```sql
create user soporte01 identified by "12345" ;
```

```sql
select username,default_tablespace 
from dba_users 
where username like 'SOPORTE01';
```

Como podemos ver, el usuario soporte01, tiene asignado por defecto el tablespace users.

![cap7](./img/cap7.png)


Asignamos al usuario "soporte01" permisos para poder conectarse y crear usuarios y roles. El usuario podrá reasignar todos esos permisos.

```sql
grant create session, create user, create role to soporte01 with admin option;
```

Ahora asignamos al usuario "soporte01" permisos para insertar, modificar, eliminar y consultar los datos de la tabla TEMP creada por el usuario "clientes", de forma que podamos reasignar dichos permisos.

```sql
grant select, update, delete, insert on clientes.tempRPA to soporte01 with grant option;
```

Nos conectamos con el usuario "soporte01".

```bash
docker exec -it oracleX213 sqlplus soporte01@xepdb1
```

Seleccionamos todos los campos en la tabla temp

```sql
select * from clientes.tempRPA;
```
![cap8](./img/cap8.png)

Creamos un rol llamado "soporte" y un usuario llamado "soporte02".

```sql
create role soporte;
```

```sql
create user soporte02 identified by "12345";
```

Asignamos al rol "soporte" todos los permisos del usuario "soporte01".

```sql
GRANT CREATE SESSION, CREATE USER, CREATE ROLE TO soporte;
```

Asignamos el rol "soporte" al usuario "soporte02".

```sql
GRANT soporte TO soporte02;
```

Ahora mostramos las siguientes vistas para ver privilegios de los usuarios soporte:

Para ver los roles otorgados, hay que mirar la vista <strong>DBA_ROLE_PRIVS</strong>

```sql
SELECT * 
FROM DBA_ROLE_PRIVS
WHERE GRANTEE LIKE 'SOPORTE__';
```

![cap9](./img/cap9.png)

Para ver los privilegios del sistema, hay que mirar la vista <strong>DBA_SYS_PRIVS</strong>

```sql
SELECT * 
FROM DBA_SYS_PRIVS
WHERE GRANTEE LIKE 'SOPORTE__';
```

![cap10](./img/cap10.png)

Para ver los privilegios sobre objetos, hay que mirar la vista <strong>DBA_TAB_PRIVS</strong>

```sql
SELECT * 
FROM DBA_TAB_PRIVS
WHERE GRANTEE LIKE 'SOPORTE__';
```

![cap11](./img/cap11.png)

## 3.Quitar permisos

Le quitamos todos los permisos sobre la tabla TEMPRPA al usuario soporte01

```sql
revoke DELETE on CLIENTES.TEMPRPA from soporte01;
revoke INSERT on CLIENTES.TEMPRPA from soporte01;
revoke SELECT on CLIENTES.TEMPRPA from soporte01;
revoke UPDATE on CLIENTES.TEMPRPA from soporte01;
```

Realizamos una consulta a la tabla TEMPRPA para comprobar que no tiene permisos.

```sql
select * from TEMPRPA;
```

Como podemos ver, no tenemos permisos para realizar consultas.

![cap12](./img/cap12.png)

El rol de soporte tiene los siguentes privilegios. Sabemos que el usuario soporte02 tiene el rol de soporte como ya mostramos en las vistas.

```sql
SELECT * 
FROM DBA_SYS_PRIVS
WHERE GRANTEE LIKE 'SOPORTE';
```

![cap13](./img/cap13.png)

## 4. Perfil "prf_clientes"

Habilitamos el modo de limitación de recursos.

```sql
alter system set resource_limit = true;
```

Ahora creamos un perfil (PRF_CLIENTES) que permita crear un máximo de una sola conexión 

```sql
create profile prf_clientes limit sessions_per_user 1;
```

Asignamos el perfil PRF_CLIENTES al usuario "clientes"

```sql
alter user clientes profile PRF_CLIENTES;
```

Vamos a intentar abrir dos conexiones con el usuario clientes.
Primera conexión:

![cap13](./img/cap14.png)

Segunda conexión: Como podemos ver, no podemos tener dos conexiones simultáneamente.

![cap15](./img/cap15.png)

Modificamos el perfil para que únicamente permita dos intentos erróneos de inicio de sesión 

```sql
alter profile prf_clientes limit failed_login_attempts 2; 
```

Introducimos mal la contraseña y como podemos ver nos hecha de la conexión

![cap16](./img/ca16.png)

Realizamos una consulta para ver los datos de bloqueo del usuario clientes.

```sql
select  username, lock_date from dba_users order by lock_date desc;
```

![cap17](./img/cap17.png)

Con el usuario SYSTEM desbloquearemos al usuario "clientes".

```sql
alter user clientes account unlock;
```

Le quitamos el perfil PRF_CLIENTES, asignándole el perfil por defecto.

```sql
alter user clientes profile DEFAULT;
```

Ahora asignamos los permisos para borrar usuarios y roles al rol "soporte".

```sql
grant drop user to soporte;
grant drop any role to soporte;
```

Estos son los nuevos permisos del rol soporte.
![cap18](./img/cap18.png)

Nos conectamos como soporteo1 y borramos a los usuarios en cascada (usuarios y sus objetos)

```bash
docker exec -it oracleX213 sqlplus soporte01@xepdb1
```

Borramos al usuario soporte02 en cascada
```sql
drop user SOPORTE02 cascade;
```

No podemos porque el usuario soporte01 no tiene permisos para borrar usuarios 

![cap19](./img/cap19.png)

```sql
drop user SOPORTE01 cascade;
```

![cap20](./img/cap20.png)
