# TEMA 3: AUDITORÍA

# ÍNDICE

*   [**1) Auditoria a nivel de sesión**](#1-auditoria-a-nivel-de-sesión)
    *   [1.1) Creación del usuario](#11-creación-del-usuario)
    *   [1.2) Activar `AUDIT_TRAIL`](#12-activar-audit_trail)
    *   [1.3) Uso de `AUDIT SESSION`](#13-uso-de-audit-session)
*   [**2) Auditoria a nivel de objetos**](#2-auditoria-a-nivel-de-objetos)
    *   [2.1) Creación de usuario](#21-creación-de-usuario)
    *   [2.2) Creación de la tabla](#22-creación-de-la-tabla)
    *   [2.3) Uso de `AUDIT` para registrar acciones de la BD](#23-uso-de-audit-para-registrar-acciones-de-la-bd)
        *   [2.3.1) Registrar `INSERT`](#231-registrar-insert)
        *   [2.3.2) Registrar `DELETE`](#232-registrar-delete)
*   [**3) Auditoría de Gra Fi (Fine Grained Auditing)**](#3-auditoría-de-gra-fi-fine-grained-auditing)
    *   [3.1) Ejercicio 1: Modificaciones de salario](#31-ejercicio1)
    *   [3.2) Ejercicio 2: Acceso a datos sensibles por departamento](#32-ejercicio-2)

*   [**4) Auditoría unificada**](#4-auditoría-unificada)
    * [4.1) Crear rol](#41-crear-un-rol)
    * [4.2) Crear auditoría unificada](#42-creación-de-la-auditoría-unificada)
    * [4.3) Auditar SELECT y UPDATE](#43-auditar-modificación-y-consulta-a-la-tabla-empleats)
    * [4.4) Auditar DROP](#44-auditar-borrado-tablas)

## 1) Auditoria a nivel de sesión

### 1.1) Creación del usuario

Vamos a creaar al usuario admin.

```sql
CREATE USER admin IDENTIFIED BY "admin"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP;
```

Le asignaremos permisos de administrador

```sql
GRANT DBA TO admin;
```

### 1.2) Activar AUDIT_TRAIL.

Para ver los valores de **AUDIT_TRAIL**, vamos a ver los parametros de configuración actuales en **V$PARAMETER**

```sql
SELECT NAME, VALUE FROM V$PARAMETER WHERE NAME = 'audit_trail';
```

Como podemos ver, está activa. Estos son los posibles estados que puede tener:

* **NONE**: desactivado

* **OS**: Activada, pero los acontecimientos se redirigen al S.O

* **DB**: Activada y los datos se registran en tablas de diccionario de Oracle como **SYS.AUD$**

* **XML**: Activo y los datos se registran en ficheros XML en el directorio especificado por el parámetro **AUDIT_FILE_DEST.**

![cap1](.//img/cap1.png)

Si deseas cambiar el valor, utiliza el siguiente comando:

```sql
ALTER SYSTEM SET AUDIT_TRAIL = 'NONE'|'DB'|'OS'|'XML' SCOPE=SPFILE;
```

### 1.3) Uso de AUDIT SESSION

Puede activar la auditoria para 3 tipos de acciones:

- Inicio de sesión del sistema
- Acciones en la BD
- Operaciónes sobre objetos

Para este caso, vamos a auditar los intentos de inicio y cierre de sesión exitosos de los usuarios de la BD y del usuario admin, los intentos fallidos.

```sql
AUDIT SESSION WHENEVER SUCCESSFUL;
AUDIT SESSION BY admin WHENEVER NOT SUCCESSFUL;
```

Para comprobar los intentos exitosos y fallidos de inicio y cierres de sesión, debemos realizar una consulta en la tabla **DBA_AUDIT_SESSION**. Los intentos fallidos de inicio sesión, devuelven un número de código distinto de 0.

```sql
SELECT username,
       action_name,
       returncode,
       timestamp
FROM DBA_AUDIT_SESSION
WHERE username = 'ADMIN' OR USERNAME= 'SECURE_USER'
ORDER BY USERNAME ASC ;
```

Cuando se inicia exitosamente una sesión, se crean dos registros, esto es debido a que en la primera regla definimos que registrara los inicios y fin de sesiones exitosos.

![cap2](./img/cap2.png)

## 2) Auditoria a nivel de objetos

## 2.1) Creación de usuario
Vamos crear un usuario llamado rrhh que pueda añadir registros a la tabla permisos necesarios para iniciar sesión y crear tablas.

```sql
CREATE USER rrhh IDENTIFIED BY "rrhh"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA 1M ON USERS;
```

Le asignamos los permisos correspondientes
(CONNECT Y CREATE SESSION otorgan el mismo permiso, la diferencia es que CONNECT es un rol).

```sql
GRANT CREATE TABLE, CREATE SESSION TO rrhh;
```

Nos conectamos como rrhh

```bash
docker exec -it oracleX213 sqlplus rrhh@XEPDB1 
```

## 2.2) Creación de la tabla

Una vez conectado, creamos la tabla empleats en el tablespace USERS (no recomendado hacerlo en un entorno real, mejor crear un tablespace personalizado) con los siguientes campos:

```sql
CREATE TABLE EMPLEATS(
    id NUMBER PRIMARY KEY,
    nom VARCHAR2(100),
    salari NUMBER,
    departament VARCHAR2(100)
)
TABLESPACE USERS;
```

## 2.3) Uso de AUDIT para registrar acciones de la BD

Ahora crearemos una auditoria que nos permita registrar todos los INSERTS y DELETES en la tabla empleats.

Ahora nos conectamos a sys en XEPDB1

```bash
docker exec -it oracleX213 sqlplus sys@XEPDB1
```

Creamos la auditoria:
```sql
AUDIT INSERT,DELETE ON EMPLEATS;
```

Lo más probable, es que te haya dado un error diciéndote que no existe, pues bien, eso es debido a que sys no es el propietario de la tabla, podemos verlo mediante esta consulta

```sql
SELECT owner, table_name 
FROM dba_tables 
WHERE table_name = 'EMPLEATS';
```

![cap3](./img/cap3.png)

La solución a esto, es especificar el usuario con el que se creó la tabla.

```sql
AUDIT INSERT,DELETE ON rrhh.EMPLEATS;
```

### 2.3.1) Registrar INSERT

Nos conectaremos con el usuario admin, ya que el usuario SYS no se tiene registro de en el las tablas de auditoría normales (DBA_AUDIT_TRAIL o DBA_AUDIT_OBJECT).

```bash
docker exec -it oracleX213 sqlplus sys@XEPDB1
```

Insertamos un registro, importante el commit, sinó, no se añadirá al registro.

```sql
INSERT INTO RRHH.EMPLEATS (id,nom,salari,departament) 
VALUES (2,'Marcos',2000,'Marketing');
COMMIT;
```

Realizamos una consulta a la tabla **DBA_AUDIT_TRAIL** para comprobar que se ha registrado.

```sql
SELECT username,
       obj_name,
       action_name,
       returncode
FROM DBA_AUDIT_TRAIL
WHERE ACTION_NAME='INSERT';
```

![cap4](./img/cap4.png)

### 2.3.2) Registrar DELETE

Realizamos los mismos pasos que en el apartado anterior.

```sql
DELETE FROM RRHH.EMPLEATS WHERE ID=2;
COMMIT;
```

```sql
SELECT username,
       obj_name,
       action_name,
       returncode
FROM DBA_AUDIT_TRAIL
WHERE ACTION_NAME='DELETE';
```

Podemos observar que hay dos registros, esto se debe a que oracle registra las fases de ejecución y cierre.

![cap5](./img/cap5.png)

## 3) Auditoría de Gra Fi (Fine Grained Auditing)

Permite registrar eventos específicos a nivel de fila y columna. Para crear una política de auditoría de gra fi, se usa la función **DBMS_FGA.ADD_POLICY**. Estos son los parámetros más comunes:

* **object_schema**: el esquema donde se encuentra la tabla (el usuario)

* **object_name**: Nombre de la tabla

* **policy_name**: Nombre de la política

* **audit_condition**: condición sql que determina cuando registrar la operación

* **audit_column**: columnas separadas por comas a auditar

* **statement_types**: operaciones a auditar como SELECT, INSERT, UPDATE, DELETE

* **audit_trail**: Indica dónde se guardan los registros (DB,OS,XML)

### 3.1) Ejercicio1

Vamos con el siguiente ejemplo: Esta auditoría permite registrar cualquier aumento de salario que supere los 5000€

```sql
BEGIN
    DBMS_FGA.DROP_POLICY('RRHH', 'EMPLEATS', 'FGA_Ej1'); --Por si cometemos un error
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
```

Vamos a realizar una consulta a la tabla **DBA_AUDIT_POLICIES** para ver las políticas creadas.

```sql
SELECT * FROM DBA_AUDIT_POLICIES;
```

![cap6](./img/cap6.png)

Ahora vamos a conectarnos con el usuario admin.

```bash
docker exec -it oracleX213 sqlplus admin@XEPDB1
```

Modificamos el salario del usuario con el ID 1.

```sql
UPDATE RRHH.EMPLEATS
SET SALARI = 7005
WHERE ID=1;
COMMIT;
```

Realizamos una consulta a la tabla **DBA_FGA_AUDIT_TRAIL** para ver los registos.

```sql
SELECT DB_USER, TIMESTAMP, OBJECT_SCHEMA, OBJECT_NAME, SQL_TEXT
FROM DBA_FGA_AUDIT_TRAIL
WHERE object_name = 'EMPLEATS';
```

Como podemos ver, a detectado que el usuario admin, le ha subido el salario a un usuario.

![cap7](./img/cap7.png)

> <div style="background-color: rgba(255, 0, 0, 0.1); padding: 15px; border-radius: 5px; border: 1px solid #ff0000;">
>
> ### 🛑 ATENCIÓN: LIMITACIÓN TÉCNICA DEL USUARIO SYS
>
> Las políticas de **Auditoría de Gra Fi (FGA)** no registran acciones realizadas por el usuario **`SYS`** o conexiones con privilegios **`SYSDBA`**.
>
> * **Motivo:** Oracle excluye a los superadministradores para evitar bloqueos del sistema y bucles infinitos en el diccionario de datos.
> * **Consecuencia:** Si realizas pruebas con el usuario `SYS`, la vista `DBA_FGA_AUDIT_TRAIL` siempre aparecerá vacía, aunque la política esté bien configurada.
> * **Solución:** Realiza siempre las pruebas con un usuario con privilegios normales (como `RRHH` o un usuario de test).

> </div>
><hr>

### 3.2) Ejercicio 2

Bien, ahora realizaremos una auditoria para registrar en la tabla empleados las consultas en las que se accede al campo NOM Y el departamento es Admin.

```sql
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
```

Vamos a realizar un par de consultas para provar.

```sql
SELECT NOM 
FROM RRHH.EMPLEATS
WHERE DEPARTAMENT = 'Admin'; -- Se cumple

SELECT SALARI 
FROM RRHH.EMPLEATS 
WHERE DEPARTAMENT = 'Admin'; -- No se cumple

SELECT DEPARTAMENT FROM RRHH.EMPLEATS
WHERE NOM = 'Manuel'; -- Se cumple
```

Consultamos los registros

```sql
SELECT DB_USER, TIMESTAMP, OBJECT_SCHEMA, OBJECT_NAME, SQL_TEXT
FROM DBA_FGA_AUDIT_TRAIL
WHERE object_name = 'EMPLEATS';
```

¿Por qué se ha cumplido la tercera SELECT?

1. **Presencia en la cláusula WHERE**: Al incluir WHERE NOM = 'Manuel', estás obligando a Oracle a acceder a los datos de la columna NOM para evaluar la fila.

2. **Evaluación de la condición**: Oracle considera que has "tocado" o "consultado" la columna NOM para poder filtrar los resultados. Como la columna NOM (que es tu audit_column) ha sido necesaria para ejecutar la sentencia, la política se dispara.

3. **Cumplimiento de la condición**: Para que se haya registrado, el empleado 'Manuel' debe pertenecer al departamento 'Admin' en tu tabla. Si Manuel fuera de otro departamento, la condición DEPARTAMENT = 'Admin' sería falsa y no se habría generado el log.

![cap8](./img/cap8.png)

## 4) Auditoría unificada

Permite crear reglas que incluyan varias acciones que puedan ser aplicadas a múltiples objetos o usuarios.

### 4.1) Crear un rol:

Vamos a crear un rol en donde añadiremos al usuario RRHH.

```sql
CREATE ROLE administracio;
```

Ahora le asignamos permisos para crear, borrar tablas.

```sql
GRANT CREATE TABLE, DROP ANY TABLE TO administracio;
```

Por último, asignamos permisos para modificar y realizar consultas en la tabla rrhh.empleats

```sql
GRANT UPDATE, SELECT ON rrhh.empleats to administracio;
```

Para ver la información del rol, consultad estas tablas:

```sql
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
```

### 4.2) Creación de la auditoría unificada

Bien ahora que ya tenemos el rol listo, vamos a comenzar a crear la auditoría:

```sql
CREATE AUDIT POLICY unif_policy
ACTIONS CREATE TABLE, 
        DROP TABLE,
        SELECT ON rrhh.empleats,
        UPDATE ON rrhh.empleats;
```

Por último le especificamos que audite los errores.

```sql
AUDIT POLICY unif_policy WHENEVER NOT SUCCESSFUL;
```

### 4.3) Auditar modificación y consulta a la tabla empleats:

Realizamos consultas erróneas, pero antes, cambiamos al usuario rrhh

```bash
docker exec -it oracleX213 sqlplus rrhh@XEPDB1
```

```sql
SELECT TEST FROM EMPLEATS;

UPDATE EMPLEATS
SET NOM="Jose"
WHERE ID = 33;
```

Cambiamos al usuario admin

```bash
docker exec -it oracleX213 sqlplus admin@XEPDB1
```

Realizamos una consulta a la tabla 
```sql
SELECT DBUSERNAME,
       OBJECT_NAME,
       ACTION_NAME,
       RETURN_CODE,
       EVENT_TIMESTAMP
FROM UNIFIED_AUDIT_TRAIL
ORDER BY EVENT_TIMESTAMP DESC;
```

![cap9](./img/CAP9.png)

### 4.4 Auditar borrado tablas:

```sql
DROP TABLE noexiste;
```

![cap10](./img/cap10.png)

