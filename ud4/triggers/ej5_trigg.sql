/*
Exercici 5: Trigger amb cursor i control de condicions¶

    Crea un trigger trg_revisio_departament que:

    S’executa AFTER UPDATE a employees.
    Si el salari supera 38000 i la posició és Jefe de proyecto, envia un missatge amb DBMS_OUTPUT.PUT_LINE indicant que cal revisar el salari.
    Recorre tots els empleats modificats dins de l’actualització.

*/

CREATE OR REPLACE TRIGGER trg_revisio_departament
AFTER UPDATE ON EMPLOYEES
FOR EACH ROW
BEGIN
    IF :NEW.SALARY > 38000 AND :OLD.POSITION_ID = 4 THEN
        DBMS_OUTPUT.PUT_LINE('Revisar el salario del registro: '|| :NEW.employee_id);
    END IF;
END;

UPDATE EMPLOYEES
SET SALARY = SALARY+1000
WHERE POSITION_ID = 4;
COMMIT;

SELECT * FROM EMPLOYEES
WHERE POSITION_ID = 4;