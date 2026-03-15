--Ej1

--1.1

ADMINISTER KEY MANAGEMENT
    CREATE KEYSTORE '/opt/oracle/admin/XE/wallet'
    IDENTIFIED BY "wallet_password";

SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;

ADMINISTER KEY MANAGEMENT
    SET KEYSTORE OPEN
    IDENTIFIED BY "wallet_password";

ADMINISTER KEY MANAGEMENT
    SET KEY
    IDENTIFIED BY "wallet_password"
    WITH BACKUP;

--1.2

ALTER TABLESPACE SIMULACRE_USERS 
ENCRYPTION ONLINE USING 'AES256' ENCRYPT;

--3.1
SELECT TABLESPACE_NAME, ENCRYPTED 
FROM DBA_TABLESPACES
WHERE TABLESPACE_NAME = 'SIMULACRE_USERS';

--2

-- 2.1

grant CREATE SESSION to simulacre2;
SELECT NAME, VALUE FROM V$PARAMETER WHERE NAME = 'audit_trail';

AUDIT INSERT,DELETE, UPDATE ON simulacre2.productes WHENEVER NOT SUCCESSFUL;

INSERT INTO productes VALUES('e','llet',50);

SELECT username,
       obj_name,
       action_name,
       returncode
FROM DBA_AUDIT_TRAIL
WHERE ACTION_NAME='INSERT';

--2.2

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

INSERT INTO productes VALUES(1,'llet',110);

SELECT * FROM PRODUCTES;

GRANT DELETE ON SIMULACRE2.PRODUCTES TO simulacre2;

DELETE FROM PRODUCTES WHERE id=1;
COMMIT;

SELECT * FROM DBA_AUDIT_POLICIES;

--3

GRANT CREATE TRIGGER TO simulacre2;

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
INSERT INTO COMPRES VALUES(1,1,11,SYSDATE);
