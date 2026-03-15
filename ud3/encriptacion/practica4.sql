--Exercici 1: DBMS_CRYPTO¶

--1)

create tablespace cryptoRPA
datafile '/opt/oracle/oradata/XE/XEPDB1/cryptoRPA01.dbf' size 3M autoextend 
on next 512K maxsize 10M;


--La funcion RAW() permite conviertir todos esos datos a hexadecimal
CREATE TABLE clients(
    id NUMBER PRIMARY KEY,
    nom VARCHAR2(100),
    tarjeta_credit RAW(200),
    contrasenya RAW(200) 

) TABLESPACE cryptoRPA;

--2)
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

SELECT * FROM clients;

--3)
SELECT DBMS_CRYPTO.HASH(
        UTL_RAW.CAST_TO_RAW('admin123'),
        6
) AS CONTRASENYA_INTRODUCIDA,
CONTRASENYA FROM CLIENTS;

SELECT  CASE
            WHEN contrasenya = DBMS_CRYPTO.HASH(UTL_RAW.CAST_TO_RAW('admin123'), 6)
            THEN 'COINCIDE!!'
            ELSE 'NO COINCIDE'
        END AS validacion
FROM clients;

--4)

--Borrar este registro e insertar uno nuevo con cifrado AES256
SELECT UTL_RAW.CAST_TO_VARCHAR2(
    DBMS_CRYPTO.DECRYPT(
        src => tarjeta_credit,
        typ => 4353,
        key => UTL_RAW.CAST_TO_RAW('ClaveSegura_16ch')
    )

)AS tarjeta_desencritada, tarjeta_credit
FROM CLIENTS;

SELECT UTL_RAW.CAST_TO_VARCHAR2(
    DBMS_CRYPTO.DECRYPT(
        src => tarjeta_credit,
        typ => 8 + 256 + 4096,
        key => UTL_RAW.CAST_TO_RAW(RPAD('Clave_de_Seguridad_T3_2025',32,' '))

    )

) AS tarjeta_desencriptada, tarjeta_credit
FROM clients;

DELETE FROM CLIENTS WHERE id=1;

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

SELECT UTL_RAW.CAST_TO_VARCHAR2(
    DBMS_CRYPTO.DECRYPT(
        src => tarjeta_credit,
        typ => 8 + 256 + 4096,
        key => UTL_RAW.CAST_TO_RAW(RPAD('ClaveSegura_16ch',32,' '))
    )
) AS tarjeta_desc, tarjeta_credit
FROM clients
WHERE ID=1;

--TDE: pasos previos

SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;
SHOW CON_NAME;

--1)
ADMINISTER KEY MANAGEMENT
    CREATE KEYSTORE '/opt/oracle/admin/XE/wallet'
    IDENTIFIED BY "wallet_password";

--2)
ADMINISTER KEY MANAGEMENT
    SET KEYSTORE OPEN
    IDENTIFIED BY "wallet_password";

--3)
ADMINISTER KEY MANAGEMENT
    SET KEY
    IDENTIFIED BY "wallet_password"
    WITH BACKUP;

SELECT wrl_parameter, status, wallet_type FROM V$ENCRYPTION_WALLET;

SELECT key_id,keystore_type, creator, creator_instance_name, creator_pdbname
FROM V$ENCRYPTION_KEYS;

--Autologin

ADMINISTER KEY MANAGEMENT 
    CREATE AUTO_LOGIN KEYSTORE FROM KEYSTORE '/opt/oracle/admin/XE/wallet' 
    IDENTIFIED BY "wallet_password";

SELECT WRL_TYPE, WRL_PARAMETER, STATUS, WALLET_TYPE 
FROM V$ENCRYPTION_WALLET;

--4)

CREATE USER secure_user IDENTIFIED BY "secure_user"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
GRANT CONNECT ,CREATE TABLE, CREATE TABLESPACE TO secure_user;

--5,6)

CREATE TABLESPACE secure_tablespace
DATAFILE '/opt/oracle/oradata/XE/XEPDB1/sec_tbs.dbf'
SIZE 50M LOGGING EXTENT MANAGEMENT LOCAL SEGMENT SPACE MANAGEMENT AUTO
DEFAULT STORAGE(ENCRYPT) ENCRYPTION USING 'AES256' ENCRYPT;

SELECT TABLESPACE_NAME, ENCRYPTED 
FROM DBA_TABLESPACES
WHERE TABLESPACE_NAME = 'SECURE_TABLESPACE';

ALTER USER secure_user DEFAULT TABLESPACE SECURE_TABLESPACE;
ALTER USER secure_user QUOTA UNLIMITED ON SECURE_TABLESPACE;

--7,8)
CREATE TABLE treballadors(
    id NUMBER PRIMARY KEY,
    nom VARCHAR2(100),
    salari NUMBER ENCRYPT USING 'AES256'
) TABLESPACE secure_tablespace;

SELECT table_name, column_name, encryption_alg
FROM user_encrypted_columns
WHERE table_name = 'TREBALLADORS';