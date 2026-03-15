/*
Exercici 2: Trigger de data de contractació automàtica¶

    Crea un trigger trg_hire_date que:

    S’executa BEFORE INSERT a la taula employees.
    Si hire_date és NULL → assigna SYSDATE.
    Mostra un missatge amb DBMS_OUTPUT.PUT_LINE indicant que s’ha assignat la data.

*/

CREATE or REPLACE TRIGGER trg_hire_date
BEFORE INSERT ON EMPLOYEES
FOR EACH ROW
BEGIN
    IF :NEW.hire_date IS NULL THEN
        :NEW.hire_date := SYSDATE;
        DBMS_OUTPUT.PUT_LINE('Se ha asignado fecha de contratación al registro: ' || :NEW.employee_id);

    END IF;
END;

INSERT INTO employees VALUES
(107, 'Carlos', 'Galan', NULL, 32000, 1, 2,'cgalan@gmail.com');
COMMIT;
