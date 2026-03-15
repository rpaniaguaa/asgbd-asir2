/*
Exercici 4: Trigger complex amb regles de negoci¶

    Crea un trigger trg_bonus_departament que:

    S’executa BEFORE INSERT a employees.
    Si l’empleat entra amb la posició Jefe de proyecto i el salari és menor de 38000 → li assigna un bonus de 500 automàticament.
    Mostra un missatge amb DBMS_OUTPUT.PUT_LINE.

*/

CREATE OR REPLACE TRIGGER trg_bonus_departament
BEFORE INSERT ON EMPLOYEES
FOR EACH ROW
BEGIN
    IF :NEW.SALARY < 38000 AND :NEW.POSITION_ID = 4 THEN
        :NEW.SALARY := :NEW.SALARY + 500;
        DBMS_OUTPUT.PUT_LINE('Se han sumado 500€ al registro '|| :NEW.employee_id);
    END IF;

END;

INSERT INTO employees VALUES
(108, 'Pepe', 'Villuela', DATE '2018-09-05', 30000, 2, 4,'pvilluela@work.es');
COMMIT;

SELECT * from EMPLOYEES WHERE position_id = 4;