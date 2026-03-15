/*
Exercici 1: Trigger de comprovació d’email¶

    Crea un trigger trg_validar_email que:

    S’executa BEFORE INSERT a la taula employees.
    Comprova que el camp email conté un “@”.
    Si no, llança un error amb RAISE_APPLICATION_ERROR.

*/

CREATE OR REPLACE TRIGGER tgr_validar_email
BEFORE INSERT ON EMPLOYEES
FOR EACH ROW
BEGIN
    IF :NEW.EMAIL NOT LIKE '%@%' THEN
        RAISE_APPLICATION_ERROR(-20001,'Error: el correo no es válido');
    END IF;
END;
/

INSERT INTO employees VALUES
(106, 'Mario', 'Pinazo', DATE '2021-11-30', 32000, 1, 2,'mairo@work.es');
COMMIT;