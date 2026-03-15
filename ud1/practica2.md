# Práctica 2
## 1. Creación del contenedor
Primero debemos descargar la imágen de Oracle en docker.

```bash
docker pull container-registry.oracle.com/database/express:21.3.0-xe
```
Después, podemos crear el contenedor de forma manual.

```bash
docker run -d --name oracleX213 -p 1522:1521 -p 5500:5500 -e ORACLE_PWD=oracle container-registry.oracle.com/database/express:21.3.0-xe   
```

Pero si queremos evitar escribir todos los parámetros anteriores, podemos crear un fichero llamado docker-compose.yml. Nos permite iniciar el contenedor de una forma más rápida.

```yml
services:
  oracle-db:
    container_name: oracleX213
    image: container-registry.oracle.com/database/express:21.3.0-xe
    environment:
      - ORACLE_PWD=oracle
    ports:
      - 1521:1521
      - 5500:5500
      - 8080:8080
    volumes:
      - ./oradata:/opt/oracle/oradata
    ulimits:
      nofile:
        soft: 65536
        hard: 65536
```

Una vez tengamos el fichero creado, iniciamos el contenedor en segundo plano
```bash
docker compose up -d 
```
![start continer](./img/start_container.png)

## 2. Conexión básica
Una vez iniciemos el contenedor, deberiamos poder acceder a el. Debería aparecerte el siguiente prompt: bash-4.2$ o similar.

```bash
docker exec -it oracleX213 bash
```

Ahora vamos a comprobar el el servicio de escucha de la base de datos, deberia estar en READY.

```bash
lsnrctl status
```

![status listener](./img/status_listener.png)

Ahora sal del contenedor, y en la máquina anfitrión crea un fichero llamado tnsnames.ora para poder realizar la conexión a la base de datos.

```sh
XE=

(DESCRIPTION =
  (ADDRESS = (PROTOCOL = TCP)(HOST = localhost)(PORT = 1521))
  (CONNECT_DATA =
    (SERVER = DEDICATED)
    (SERVICE_NAME = XE)
  )
)
XEPDB1=
(DESCRIPTION =
  (ADDRESS = (PROTOCOL = TCP)(HOST = 0.0.0.0)(PORT = 1521))
  (CONNECT_DATA =
    (SERVER = DEDICATED)
    (SERVICE_NAME = XEPDB1)
  )
)
```

Por último comprobamos la conexión. Debería salirnos OK en ambos comandos.

```bash
tnsping xe
tnsping xepdb1
```

Para permitir la conexión a la base de datos, tenemos que descargarnos una extensión de vscode llamada Oracle SQL Developer.

![oracle ext](./img/oracleext.png)

Esperamos a que nos aparezca el icono de una base de datos en la barra lateral y creamos una nueva conexión.

![connect oracle](./img/connectora.png)

Primero creamos una conexión básica de oracle con los siguentes parámetros:
* <strong>Username:</strong> sys
* <strong>Password:</strong> la que está configurada en la BD
* <strong>Role:</strong> SYSDBA
* <strong>Hostname: localhost</strong>
* <strong>Port:</strong> 1521
* <strong>Type:</strong> Service Name
* <strong>Service Name:</strong>  XEPDB1

![conn_basic](./img/create_basic_conn.png)

Luego creamos una conexión TNS y le asignamos los siguentes parámetros: 
* <strong>Username:</strong> sys
* <strong>Password:</strong> la que está configurada en la BD
* <strong>Role:</strong> SYSDBA
* <strong>Hostname: localhost</strong>
* <strong>Port:</strong> 1521
* <strong>Type:</strong> Network Alias
* <strong>Network Alias:</strong>  XEPDB1

En TNS File Location solo hay que poner el directorio en donde se encuentra el fichero tnsnames.ora
![edit connection](./img/editconn.png)

## 3. Configuración de parámetros

Para conectarnos a Oracle TNS, nos situamos en ella, clic derecho -> connect. Vamos a cambiar el idioma por defecto (inglés) por el alemán. Primero debemos mostrar los siguentes parámetros para cambiar el idioma, estos parámetros podemos verlos en la tabla v$nls_parameters.

```sql
select parameter, value
from v$nls_parameters
where parameter IN('NLS_LANGUAGE', 'NLS_TERRITORY', 'NLS_SORT');
```

Como podemos ver el idioma es el ingles
![mostrar idioma](./img/mostrar_idioma.png)

Para cambiarlo, basta con alterar la sesión

```sql
ALTER SESSION SET NLS_LANGUAGE = 'GERMAN';
```

Mostramos el més para comprobar que se ha cambiado el idioma a alemán.

```sql
SELECT TO_CHAR(SYSDATE, 'Month') AS mes FROM dual;
```

![oktober](./img/oktober.png)

Volvemos a dejar la sesión como estaba
```sql
ALTER SESSION SET NLS_LANGUAGE = 'AMERICAN';
```

Nuevamente mostramos si se  han aplicado los canvios

```sql
select parameter, value
from v$nls_parameters
where parameter IN('NLS_LANGUAGE', 'NLS_TERRITORY', 'NLS_SORT');

```
![mostrar idioma](./img/mostrar_idioma.png)
## 4. Almacenamiento

### 4.1. Creación de tablespace y datafiles
Para conectacnos como SYSTEM a la base de datos, debemos meternos al contenedor y ejecutar sqlplus con el usuario y el servicio

```bash
docker exec -it oracleX213 sqlplus system@xepdb1
```

Debería aparecernos algo así. A partir de este momento utilizaremos la consola de SQL para tareas administrativas.

![cap4.1](./img/sql_conn_cli.png)

Creamos un nuevo tablespace llamado "ventasXXX" con dos datafiles: ventasXXX01.dbf y ventasXXX02.dbf

```sql
create tablespace ventasRPA
datafile '/opt/oracle/oradata/XE/XEPDB1/ventasRPA01.dbf' size 1M,
'/opt/oracle/oradata/XE/XEPDB1/ventasRPA02.dbf' size 1M autoextend on next 100k maxsize 5M
default storage (initial 16k next 16k minextents 1 maxextents 3);
```

Ahora creamos una tabla en dicho tablespace e insertamos un par de registros en dicha tabla.

```sql
CREATE TABLE pruebaRPA(id number) TABLESPACE ventasRPA;
Insert into pruebaRPA(id) values (1) ;
Insert into pruebaRPA(id) values (2) ;
COMMIT;
```

Podemos comprobar en el diccionario de datos donde se está almacenando esta información:

```sql
SELECT table_name, tablespace_name
FROM user_tables 
WHERE table_name='PRUEBARPA';

```
![select1](./img/select1.png)

Tambien podemos ver los campos de una tabla con el siguiente comando:

```sql
DESC PRUEBARPA;

```
![desc](./img/desc_tabla.png)

Para visualizar información de los TableSpaces, podemos utilizar la siguiente consulta:

```sql
SELECT TABLESPACE_NAME, EXTENT_MANAGEMENT,FORCE_LOGGING,BLOCK_SIZE,SEGMENT_SPACE_MANAGEMENT FROM DBA_TABLESPACES WHERE TABLESPACE_NAME='VENTASRPA';

```
![tablespace](./img/tablespace_dinamico.png)

Y para los DataFiles, podemos utilizar la siguiente consulta.

```sql
SELECT FILE_NAME, BLOCKS, TABLESPACE_NAME FROM DBA_DATA_FILES WHERE TABLESPACE_NAME='VENTASRPA';

```
![datafile](./img/datafile_dinamico.png)

Listamos los datafiles creados al principio.

```bash
ls -l /opt/oracle/oradata/XE/XEPDB1/
```
![ls_datafiles](./img/listar_datafiles.png)

### 4.2. Añadir datafile

Vamos a añadir un datafile con las siguientes características:
* <strong>Tamaño por defecto:</strong> 8M
* <strong>Aumento automático en bloques:</strong> desde 100k hasta 20M

```sql
alter tablespace ventasRPA 
ADD datafile '/opt/oracle/oradata/XE/XEPDB1/new_datafile.dbf' 
size 8M autoextend on next 100K maxsize 20M;
```

Mostramos el resultado:
![new_datafile](./img/new_datafile.png)

Por último, volvemos a listar todos los datafiles creados.

```bash
ls -l /opt/oracle/oradata/XE/XEPDB1/
```

![list_new_datafiles](./img/list_new_data_files.png)

### 4.3. Borrar tablespace
¡¡Advertencia!! Este apartado es meramente informativo, por el momento no necesitamos borrar ningún tablespace y sus datafiles

```sql
drop tablespace ventasRPA  including contents and datafiles cascade constraints;
```

### 4.4. Informes
Vamos a ver los informes de la base de datos para ver los datos de nuestro tablespace creado.
Para ello vamos a Reports -> Database Administration -> Storage. Para ver la información, pulsamos sobre el informe, elegimos la conexión, en mi caso es TNS_CONNECTION, nos aparecerá otra pestaña ocupando la mitad de la pantalla y pulsamos en Apply.

1. Tablespaces: aquí podemos ver toda la informacion acerca del tablespace, como su tamaño o el máximo datos que puede almacenar
![tablespace_info](./img/tablespace_info.png) También podemos ver si tiene activo el aumento automático de datafiles. 
![auto_size](./img/auto_size.png)

2. Tablespace Segments: aquí vemos los segmentos asociados al tablespace de ventasRPA
![info_segments](./img/info_segments.png)

3. Offline Tablespaces: aquí se guardan los tablespaces inaccesibles, pero no tenemos ninguno
![offline_tablespace](./img/offline_tablespace.png)

4. Free Space: nos muestra el espacio total, espacio libre y porcentaje de espacio libre existente en cada uno de los tablespaces. 
![free_space](./img/free_space.png)

5. Tablespace Quotas: muestra los límites de espacio asignados a cada usuario en cada tablespace. Pero nuestro tablespace aún no se le ha asignado un límite de espacio.
![cuotas-tablespace](./img/cuotas_tablespace.png)

### 4.5. Crear PDBs
Para crear la PDB primero crearemos un directorio.

```bash
mkdir /opt/oracle/oradata/XE/PDB_RUBEN
```

Ahora creamos nuestro PDB
```sql
CREATE PLUGGABLE DATABASE PDB_RUBEN
ADMIN USER ruben IDENTIFIED BY oracle
FILE_NAME_CONVERT = ('/opt/oracle/oradata/XE/pdbseed/', '/opt/oracle/oradata/XE/PDB_RUBEN/');
```

Importante: si no te permite crear el PDB, es posible que no tengas permisos de adminitrador,
para ello, ejecuta dentro del contenedor el siguente comando:

```bash
docker exec -it oracleX213 bash
sqlplus / as sysdba
```

Nos aparecerá la consola de SQL y escribiremos el siguente comando:

```sql
SHOW CON_NAME
```

Si muestra CDB$ROOT, entonces ya eres administrador.

![root](./img/root_user.png)

Para mostrar las PDB's basta con escribir el siguente comando:

```sql
SHOW PDBS;
```

Visualizamos los ficheros con extensión dbf que se han creado en la nueva pdb.

```bash
ls -l /opt/oracle/oradata/XE/PDB_RUBEN/
```

![list_pdb](./img/list_pdb.png)

### 4.6. Abrir la base de datos

Primero nos conectamos a la instancia XE con el usuario SYS con rol SYSDBA, y abrimos la PDB que acabamos de crear.

```bash
docker exec -it oracleX213 sqlplus sys@xe as sysdba
```

Ahora cambiamos de base de datos con el siguente comando:

```sql
alter pluggable database PDB_RUBEN OPEN;
```

Si queremos almacenar el estado de la PDB, que ahora está en OPEN, utilizaremos el siguiente comando:

```sql
ALTER PLUGGABLE DATABASE PDB_RUBEN SAVE STATE;
```

Mostramos los estados guardados mediante la siguiente select:

```sql
SELECT con_name, state FROM dba_pdb_saved_states;
```

![save_state](./img/save_state.png)

### 4.7. Logs

Vamos a visualizar los logs mediante una select

```sql
SELECT * FROM V$DIAG_INFO;
```

![logs](./img/logs.png)

Mostramos el contenido del directorio /opt/oracle/diag.

```bash
ls -l /opt/oracle/diag
```

![show_diag](./img/show_diag.png)

Y todos los archivos logs que hayan dentro del directorio.

```bash
find /opt/oracle/diag -type f  -name '*.log'
```

![find_logs](./img/find_logs.png)