# TEMA 3: ENCRIPTACIÓN

# Índice

  - [Introducción](#introducción)
  - [1. Crear una tabla con datos encriptados](#1-crear-una-tabla-con-datos-encriptados)
    - [1.1 Creación del tablespace y la tabla clients](#11-creación-del-tablespace-y-la-tabla-clients)
    - [1.2 Insertar datos cifrados](#12-insertar-datos-cifrados)
    - [1.3 Realización de consultas](#13-realización-de-consultas)
    
 - [2. Transparent Data Encryption (TDE)](#2-transparent-data-encryption-tde)
    - [2.1 Habilitar TDE](#21-habilitar-tde)
    - [2.2 Creación del almacén de claves](#22-creación-del-almacén-de-claves)
        - [2.2.1 Abrir el almacén](#221-abrir-el-almacen)
    - [2.3 Crear la llave maestra](#23-crear-la-llave-maestra)
        - [2.3.1 Crear autologin para el almacén de claves](#231-crear-autologin-para-tde)
    - [2.4 Creación y asignación de permisos al usuario](#24-creación-y-asignación-de-permisos-al-usuario)
    - [2.5 Creación del tablespace encriptado](#25-creación-del-tablespace-encriptado)
    - [2.6 Creación de la tabla encriptada](#26-creación-de-la-tabla-encriptada)

## Introducción
En esta práctica aprenderemos a cifrar registros mediante algoritmos de encriptación y hashing e incluso a cifrar datos sensibles (datos en reposo) almacenados en tablas y tablespaces de forma transparente mediante TDE (Transparent Data Encryption)

## 1. Crear una tabla con datos encriptados


### 1.1 Creación del tablespace y la tabla clients 

Nos conectamos como system en la XEPDB1

```bash
docker exec -it oracleX213 sqlplus system@xepdb1
```

Dentro de XEPDB1 crearemos un tablespace

```sql
create tablespace cryptoRPA
datafile '/opt/oracle/oradata/XE/XEPDB1/cryptoRPA01.dbf' size 3M autoextend 
on next 512K maxsize 10M;
```

Después de crear un tablespace, crearemos una tabla con dos campos sensibles. La funcion RAW() permite almacenar datos binarios sin que oracle lo interprete como caracteres. En este caso, pasará los datos de ASCII a hexadecimal.

```sql
CREATE TABLE clients(
    id NUMBER PRIMARY KEY,
    nom VARCHAR2(100),
    tarjeta_credit RAW(200),
    contrasenya RAW(200) 

) TABLESPACE cryptoRPA;
```

### 1.2 Insertar datos cifrados

Ahora vamos a insertar un par de datos y encriptar los  campos. Para cifrar las tarjetas de crédito, lo mejor será utilizar un algoritmo de encriptación para poder recuperar esos datos si desearamos verlos. En cambio, para las contraseñas utilizaremos un algoritmo de hashing, ya que no nos interesa que se puedan recuperar mediante una clave para descifrar. Además los paneles de inicio de sesión, suelen comparar la contraseña introducida con el hash de la original, evitando mostrar la contraseña en texto plano.

```sql
INSERT INTO clients(id, nom, tarjeta_credit, contrasenya)
VALUES(
    1,
    'Pepe',
    DBMS_CRYPTO.ENCRYPT(
        src => UTL_RAW.CAST_TO_RAW('1234-5678-9012-3456'),
        typ => 4353,
        key => UTL_RAW.CAST_TO_RAW('ClaveSegura_16ch')
    ),
    DBMS_CRYPTO.HASH(
        src => UTL_RAW.CAST_TO_RAW('admin123'),
        typ => 6
    )
);
```

Para el siguiente registro, vamos a utilizar un algoritmo mucho más potente:

-   En el campo **``typ``**, en vez de sumar el total del algoritmo, podemos escribirlo por partes para saber la estructura del cifrado. 

-   En el campo **``key``**, para evitar escribir exáctamente 32 caracteres, podemos usar la función ``RPAD()``, que nos permitirá rellenar hasta el número que le indiquemos con los carácteres que queramos.


```sql
INSERT INTO clients(id, nom, tarjeta_credit,contrasenya)
VALUES(
    2,
    'Juan',
    DBMS_CRYPTO.ENCRYPT(
        src => UTL_RAW.CAST_TO_RAW('9876-5432-1987-3002'),
        typ => 8 + 256 + 4096, --Algoritmo cifrado (AES256) + Modo (CHAIN_CBC) + Relleno bytes (4096)
        key => UTL_RAW.CAST_TO_RAW(RPAD('Clave_de_Seguridad_T3_2025',32,' '))
    ),
    DBMS_CRYPTO.HASH(
        src => UTL_RAW.CAST_TO_RAW('juan123'),
        typ => 6
    )
);
COMMIT;
```

### 1.3 Realización de consultas

Una vez cifrados los datos, vamos a mostrarlos mediante una consulta y comprobaremos que el hash de la contraseña coincide con la que introduciremos a continuación:

```sql
SELECT DBMS_CRYPTO.HASH(
        UTL_RAW.CAST_TO_RAW('admin123'),
        6
) AS CONTRASENYA_INTRODUCIDA,
CONTRASENYA FROM CLIENTS;
```

![cap1](./img/cap1.png)

![cap2](./img/cap2.png)

Como podemos ver, coinciden. Pero como es muy tedioso comparar caracter a caracter, vamos a hacer una consulta que nos diga directamente si coinciden o no.

```sql
SELECT CASE
            WHEN contrasenya = DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('admin123'), 6)
            THEN 'COINCIDE!!'
            ELSE 'NO COINCIDE'
        END AS validacion
FROM clients;
```

![cap3](./img/cap3.png)

Ahora vamos a desencriptar la tarjeta de crédito y mostrarla en una consulta

>⚠️ **¡¡ADVERTENCIA!!** Si se ha añadido un registro con un algoritmo diferente al resto, oracle no podrá desencriptar el campo de la tabla sin importar el tipo de cifrado. La solución es borrar el registro e insertarlo con el algoritmo deseado o especificando el ID del registro.

Vamos a borrar el registro 1.

```sql
DELETE FROM CLIENTS WHERE id=1;
```

Ahora insertamos otro registro.

```sql
INSERT INTO clients VALUES(
    1,
    'pepe',
    DBMS_CRYPTO.ENCRYPT(
        src => UTL_RAW.CAST_TO_RAW('1234-5678-9012-3456'),
        typ => 8 + 256 + 4096,
        key => UTL_RAW.CAST_TO_RAW(RPAD('ClaveSegura_16ch',32,' '))
    ),
    DBMS_CRYPTO.HASH(
        src => UTL_RAW.CAST_TO_RAW('admin123'),
        typ => 6
    )
);
```

```sql
SELECT UTL_RAW.CAST_TO_VARCHAR2(
    DBMS_CRYPTO.DECRYPT(
        src => tarjeta_credit,
        typ => 8 + 256 + 4096,
        key => UTL_RAW.CAST_TO_RAW(RPAD('ClaveSegura_16ch',32,' '))
    )
) AS tarjeta_desc, tarjeta_credit
FROM clients
WHERE ID=1;
```

![cap4](./img/cap4.png)

## 2. Transparent Data Encryption (TDE)

### 2.1 Habilitar TDE

Por defecto, no hay ningún almacen de claves. Para verlo, solo tenemos que realizar una consulta al la tabla **V$ENCRYPTION_WALLET**.

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

![cap5](./img/cap5.png)

El campo **WLR_PARAMETER** es la ruta donde se guardarán las claves. En caso de no haber una ruta, entramos al contenedor y creamos la carpeta **wallet** en la siguiente ruta: 

```bash
docker exec -it oracleX213 bash
```

```bash
mkdir /opt/oracle/admin/XE/wallet/
```

Una vez hecho esto, vamos a crear el almacen de claves por contraseña. Pero, para ello, debemos crearlo en el CDB, ya que las claves se comparten entre todas la PDB.

Vamos a revisar si estamos en CDB.

```sql
SHOW CON_NAME;
```

![cap7](./img/cap7.png)

Como podemos ver, seguimos en XEPDB1, vamos a crear una nueva conexión para acceder a XE y realizar configuraciones más cómodamente.

![cap6](./img/cap6.png)

Bien, ahora ejecutamos el comando anterior y como podemos ver, ya estamos en CDB

```sql
SHOW CON_NAME;
```

![cap8](./img/cap8.png)

Si volvemos a realizar la siguiente consulta, vemos que ya nos muestra la ruta. Antes no la mostraba porque no teníamos permisos suficientes.

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;

```

![cap9](./img/cap9.png)

### 2.2 Creación del almacén de claves

Vamos a acrear un almacen de claves en la ruta indicada y le asignaremos una contraseña (el tipo más básico).

```sql
ADMINISTER KEY MANAGEMENT
    CREATE KEYSTORE '/opt/oracle/admin/XE/wallet'
    IDENTIFIED BY "wallet_password";
```

Si volvemos a realizar una consulta en **V$ENCRYPTION_WALLET**. El campo **WALLET_TYPE** aparecerá como UNKNOWN. Es normal, puesto que aún no ha sido inicializado.

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

![cap10](./img/cap10.png)

#### 2.2.1 Abrir el almacen

Abrimos el almacen identificándolo con la contraseña asignada.

```sql
ADMINISTER KEY MANAGEMENT
    SET KEYSTORE OPEN
    IDENTIFIED BY "wallet_password";
```

Como podemos ver, ahora ya sabe que el almacen es de tipo contraseña. Pero, aún nos falta crear la llave maestra.

![cap11](./img/cap11.png)

### 2.3 Crear la llave maestra

La llave maestra sirve para proteger las claves de cifrado de tablas y columnas como se muestra en la imágen:

![cap12](./img/cap12.png)

Creamos la clave maestra.  
```sql
ADMINISTER KEY MANAGEMENT
    SET KEY
    IDENTIFIED BY "wallet_password"
    WITH BACKUP;
```

Bien, ahora si que está abierto el almacén de claves.

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

![cap13](./img/cap13.png)

Si hacemos una consulta a la tabla **V$ENCRYPTION_KEYS** podemos ver la llaves maestras creadas en cada PDB

![cap14](./img/cap14.png)

Bien, ahora nos conectamos a XEPDB1 y creamos la clave maestra.

```bash
docker exec -it oracleX213 sqlplus sys@XEPDB1 as sysdba
```

Asegurate de estar conectado a XEPDB1.

```sql
SHOW CON_NAME;
```

![cap7](./img/cap7.png)

Sino, ejecuta esta instrucción para cambiar de PDB.

```sql
ALTER SESSION SET CONTAINER = XEPDB1;
```

Ahora creamos la clave maestra.

```sql
ADMINISTER KEY MANAGEMENT
    SET KEY
    IDENTIFIED BY "wallet_password"
    WITH BACKUP;
```

Nos saltará el siguiente error:

```bash
Error starting at line : 1 in command -
ADMINISTER KEY MANAGEMENT
    SET KEY
    IDENTIFIED BY "wallet_password"
    WITH BACKUP
Error report -
ORA-46658: keystore not open in the container
https://docs.oracle.com/error-help/db/ora-46658/
46658. 00000 -  "keystore not open in the container"
*Cause:    The keystore was not open in the container.
*Action:   Open the keystore in the container
```

El hecho de que de que el Keystore esté abierto en CDB/XE no significa que la PDB tenga permiso para usarlo todavía.

Si nos fijamos en la siguiente select, vemos que el almacén no está abierto.
```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

![cap10](./img/cap10.png)

Vamos a abrirlo:

```sql
ADMINISTER KEY MANAGEMENT
    SET KEYSTORE OPEN
    IDENTIFIED BY "wallet_password";
```

Si nos fijamos, vemos que WRL_PARAMETER está vacio porque las PDB no tienen un archivo wallet propio y porque no tiene permisos para gestionar la ruta. Aunque eso no deberíamos darle importancia, en las PDB lo importante es el estado del almacén.

![cap15](./img/cap15.png)

Bien, ahora solo necesitamos crear la clave maestra para activar por completo el almacén.

```sql
ADMINISTER KEY MANAGEMENT
    SET KEY
    IDENTIFIED BY "wallet_password"
    WITH BACKUP;
```

Volvemos a comprobar el estado del almacén y como podemos ver, ya está completamente abierto.

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

![cap16](./img/cap16.png)

Nos conextamos a XE para ver todas las claves maestras

```bash
docker exec -it oracleX213 sqlplus sys@XE as sysdba
```

Realizamos una consulta a la tabla **V$ENCRYPTION_KEYS** y como podemos ver, se han creado para XE y XEPDB1

```sql
SELECT key_id,keystore_type, creator, creator_instance_name, creator_pdbname
FROM V$ENCRYPTION_KEYS;
```

![cap17](./img/cap17.png)

### 2.3.1 Crear autologin para TDE

Dentro de XE, ejecutamos la siguiente sentencia para crear el autologin, pero antes debemos asegurarnos de que los almacenes de clave estén abiertos: 

```sql
ADMINISTER KEY MANAGEMENT 
    CREATE AUTO_LOGIN KEYSTORE FROM KEYSTORE '/opt/oracle/admin/XE/wallet' 
    IDENTIFIED BY "wallet_password";
```

Una vez ejecutado, debería apareceros en el contenedor el fichero `cwallet.sso`.

### Notas de seguridad importantes:
1. **Backup**: Nunca borres el archivo original ewallet.p12. El archivo cwallet.sso (auto-login) depende de él. Si pierdes el .p12, no podrás recuperar los datos si el auto-login falla.

2. **Reinicios**: Si alguna vez cambias la contraseña del keystore, deberás borrar el archivo .sso manualmetne y volver a ejecutar el paso 4 para que se actualice.


```bash
bash-4.2$ cd /opt/oracle/admin/XE/wallet/
bash-4.2$ ls
cwallet.sso  ewallet.p12  ewallet_2026011813201921.p12  ewallet_2026011813574162.p12
```

Ahora vamos a reiniciar la base de datos para comprobar que funciona:
1. Nos logueamos como CDB$ROOT

2. Ejecutamos la consulta y como podemos ver, funciona.

```sql
SELECT WRL_TYPE, WRL_PARAMETER, STATUS, WALLET_TYPE 
FROM V$ENCRYPTION_WALLET;
```

![cap20](./img/cap20.png)



### 2.4 Creación y asignación de permisos al usuario

Vamos a crear un usuario llamado user_secure y le asignamos permisos para conectarnos crear tablas y tablespace.

```sql
CREATE USER secure_user IDENTIFIED BY "secure_user"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
GRANT CONNECT ,CREATE TABLE, CREATE TABLESPACE TO secure_user;
```

### 2.5 Creación del tablespace encriptado

Ahora vamos a crear un tablespace encriptado:

```sql
CREATE TABLESPACE secure_tablespace
DATAFILE '/opt/oracle/oradata/XE/XEPDB1/sec_tbs.dbf'
SIZE 50M LOGGING EXTENT MANAGEMENT LOCAL SEGMENT SPACE MANAGEMENT AUTO
DEFAULT STORAGE(ENCRYPT) ENCRYPTION USING 'AES256' ENCRYPT;
```

Realizamos una consulta a la tabla **DBA_TABLESPACES** para comprobar que está encriptado.

```sql
SELECT TABLESPACE_NAME, ENCRYPTED 
FROM DBA_TABLESPACES
WHERE TABLESPACE_NAME = 'SECURE_TABLESPACE';
```

![cap18](./img/cap18.png)

### 2.6 Creación de la tabla encriptada

Primero vamos a cambiar el tablespace por defecto de secure_user:

```sql
ALTER USER secure_user DEFAULT TABLESPACE SECURE_TABLESPACE;
```

Importante asignarle un tamaño, sinó, no podrémos insertar datos.
```sql
ALTER USER secure_user QUOTA UNLIMITED ON SECURE_TABLESPACE;
```

Nos conectamos como secure_user.

```bash
docker exec -it oracleX213 sqlplus secure_user@XEPDB1
```

Creamos la siguiente tabla con un campo encriptado:

```sql
CREATE TABLE treballadors(
    id NUMBER PRIMARY KEY,
    nom VARCHAR2(100),
    salari NUMBER ENCRYPT USING 'AES256'
) TABLESPACE secure_tablespace;
```

Por último, realizamos una consulta a **user_encrypted_columns** y comprobamos que
la columna salari, está encriptada.

```sql
SELECT table_name, column_name, encryption_alg
FROM user_encrypted_columns
WHERE table_name = 'TREBALLADORS';
```

![cap19](./img/cap19.png)