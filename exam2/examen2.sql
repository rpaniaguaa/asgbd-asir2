--Ej1.1

CREATE OR REPLACE PROCEDURE create_user(p_username VARCHAR2,p_password VARCHAR2)
IS
BEGIN
    INSERT INTO exam2.users (username,password)
    VALUES(
        p_username,
        DBMS_CRYPTO.HASH(
            src => UTL_RAW.CAST_TO_RAW(p_password),
            typ => 6
        )
    );

END;
/

BEGIN
    create_user('paco','paco123');
END;
/

SELECT * FROM users;

--EJ 1.2
CREATE OR REPLACE FUNCTION check_credentials (p_user VARCHAR2,p_password VARCHAR2)
RETURN NUMBER
IS
    v_password VARCHAR2(250);
BEGIN
    SELECT DBMS_CRYPTO.HASH(
        UTL_RAW.CAST_TO_RAW(p_password),
        6
    ) INTO v_password FROM users WHERE USERNAME LIKE p_user ;

    IF v_password != DBMS_CRYPTO.HASH( UTL_RAW.CAST_TO_RAW(p_password), 6 ) THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END;
/
DECLARE
    v_pass NUMBER;
BEGIN 
    v_pass := CHECK_CREDENTIALS('paco','paco123');
    DBMS_OUTPUT.PUT_LINE('Resultado: '||v_pass);
END;
/

--EJ2.1
CREATE DIRECTORY DPUMP_DIR AS '/home/oracle/dpump';

SELECT owner, directory_name, directory_path 
FROM dba_directories
WHERE directory_name LIKE 'DPUMP_%';

GRANT READ, WRITE ON DIRECTORY DPUMP_DIR TO exam2;

--EJ2.2

DROP TABLE exam2.users;

SELECT * FROM EXAM2.USERS;
