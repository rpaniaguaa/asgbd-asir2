# Ejercicio 1

Vamos al contenedor y habilitamos TDE

```bash
docker exec -it bases_simu bash
```
```bash
mkdir /opt/oracle/admin/XE/wallet/
```

Creamos el almacende claves desde CDB$ROOT

```sql
ADMINISTER KEY MANAGEMENT
    CREATE KEYSTORE '/opt/oracle/admin/XE/wallet'
    IDENTIFIED BY "wallet_password";
```
![cap1](./img/cap1.png)

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;

```
![cap2](./img/cap2.png)

```sql

ADMINISTER KEY MANAGEMENT
    SET KEYSTORE OPEN
    IDENTIFIED BY "wallet_password";
```

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;

```
![cap3](./img/cap3.png)

```sql
ADMINISTER KEY MANAGEMENT
    SET KEY
    IDENTIFIED BY "wallet_password"
    WITH BACKUP;
```

```sql
SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

![cap4](./img/cap4.png)


Ahora abrimos el almacen y creamos la clave maestra en XEPDB1

```sql
ADMINISTER KEY MANAGEMENT
    SET KEYSTORE OPEN
    IDENTIFIED BY "wallet_password";

ADMINISTER KEY MANAGEMENT
    SET KEY
    IDENTIFIED BY "wallet_password"
    WITH BACKUP;

SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
```

![cap5](./img/cap5.png)

Encriptamos el tablespace

```sql
ALTER TABLESPACE SIMULACRE_USERS 
ENCRYPTION ONLINE USING 'AES256' ENCRYPT;
```

![cap6](./img/cap6.png)

```sql
SELECT TABLESPACE_NAME, ENCRYPTED 
FROM DBA_TABLESPACES
WHERE TABLESPACE_NAME = 'SECURE_TABLESPACE';
```

```sql
SELECT TABLESPACE_NAME, ENCRYPTED 
FROM DBA_TABLESPACES
WHERE TABLESPACE_NAME = 'SIMULACRE_USERS';
```
![cap7](./img/cap7.png)

# Ejercicio2

Comprobamos que la auditoria está activa

```sql
SELECT NAME, VALUE FROM V$PARAMETER WHERE NAME = 'audit_trail';
```

![cap8](./img/cap8.png)

auditamos inserts, deletes y updates erróneos.

```sql
AUDIT INSERT,DELETE, UPDATE ON simulacre2.productes WHENEVER NOT SUCCESSFUL;
```

Vamos a darle permisos al usuario simulacre para iniciar sesion y nos conectamos con él

```
grant CREATE SESSION to simulacre2;
```

```sql
INSERT INTO productes VALUES('e','llet',50);
```

```sql
SELECT username,
       obj_name,
       action_name,
       returncode
FROM DBA_AUDIT_TRAIL
WHERE ACTION_NAME='INSERT';
```

![cap9](./img/cap9.png)

creamos una auditoria para registrar deletes de precios superiores a 100.

```sql
BEGIN
    --DBMS_FGA.DROP_POLICY('SIMULACRE2', 'PRODUCTES', 'FGA_EXAM2'); --Por si cometemos un error
    DBMS_FGA.ADD_POLICY(
        object_schema => 'SIMULACRE2',
        object_name => 'PRODUCTES',
        policy_name => 'FGA_EXAM2',
        audit_column => 'PREU',
        audit_condition => 'PREU > 100',
        statement_types => 'DELETE'
    );
END;
/
```

Introducimos un dato

```sql
INSERT INTO productes VALUES(1,'llet',110);
commit;
```
Cambiamos al usuario sys y asignamos permisos para que simulacre2 borre registros.
```SQL
GRANT DELETE ON SIMULACRE2.PRODUCTES TO simulacre2;
```
Cambiamos a simulacre2
```sql
DELETE FROM PRODUCTES WHERE id=1;
COMMIT;
```

Cambiamos a  sys y como podemos ver, se ha registrado
```sql
SELECT * FROM DBA_AUDIT_POLICIES;

```

![cap10](./img/cap10.png)
# Ejercicio 3

Le damos permisos al usuario simulacre2 permisos para crear triggers

```sql
GRANT CREATE TRIGGER TO simulacre2;
```

```sql
CREATE OR REPLACE TRIGGER trig_ej3
BEFORE INSERT ON simulacre2.compres
FOR EACH ROW
DECLARE
    v_cantidad_total NUMBER;
BEGIN
    
    SELECT NVL(SUM(QUANTITAT),0) INTO v_cantidad_total FROM SIMULACRE2.COMPRES WHERE :NEW.producte_id = producte_id;

    IF v_cantidad_total > 10 THEN
        RAISE_APPLICATION_ERROR(-20002,'Error: no debe haber productos con más de 10 unidades compradas');
    ELSIF :NEW.quantitat > 10 THEN
        RAISE_APPLICATION_ERROR(-20001,'Error: No se permite comprar mas de 10 unidades');
    END IF;
END;
/
```