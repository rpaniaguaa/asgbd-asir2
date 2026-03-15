/*
Exercici 3: Trigger d’auditoria de salaris¶

    Crea una taula audit_salary amb les columnes:

    emp_id NUMBER
    old_salary NUMBER
    new_salary NUMBER
    changed_at DATE

    Crea un trigger trg_audit_salary que:

    S’executa AFTER UPDATE a employees.
    Registra en audit_salary els canvis de salari.
    Només quan el salari canvia.

*/

CREATE TABLE audit_salary (
    emp_id NUMBER,
    old_salary NUMBER,
    new_salary NUMBER,
    changed_at DATE DEFAULT SYSDATE
);

ALTER TABLE audit_salary ADD USERNAME VARCHAR(50);

--VER EL USUARIO ACTUAL CONECTADO
SELECT USER FROM DUAL;


CREATE OR REPLACE TRIGGER trg_audit_salary
AFTER UPDATE OF salary ON EMPLOYEES
FOR EACH ROW
DECLARE
    v_user VARCHAR2(50);
BEGIN
    SELECT USER INTO v_user FROM DUAL;
    INSERT INTO AUDIT_SALARY VALUES(:NEW.employee_id,:OLD.salary,:NEW.salary,SYSDATE,v_user);
END;

UPDATE EMPLOYEES
SET SALARY = 45000
WHERE EMPLOYEE_ID = 106;

SELECT * from AUDIT_SALARY;