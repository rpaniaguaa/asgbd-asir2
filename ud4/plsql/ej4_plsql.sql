/*
Exercici 4: Cas pràctic integrador (administració)¶

    Crea un procediment anomenat revisar_salaris que:
        No reba paràmetres.

    El procediment haurà de:
        Recórrer els empleats amb un cursor.
        Incrementar un 5% el salari dels empleats amb salari inferior a 20000.
        Mostrar per pantalla:
            Nom de l’empleat
            Salari anterior
            Salari nou

    Inclou:
        Control d’errors amb EXCEPTION
        Confirmació dels canvis amb COMMIT

*/

CREATE OR REPLACE PROCEDURE revisar_salaris IS

    CURSOR c_emps IS SELECT FIRST_NAME, SALARY FROM EMPLOYEES;
    r_emp c_emps%ROWTYPE;

BEGIN
    OPEN c_emps;
    LOOP
        FETCH c_emps INTO r_emp;
        EXIT WHEN c_emps%NOTFOUND;

        IF r_emp.salary < 20000 THEN
            DBMS_OUTPUT.PUT_LINE('Nombre: ' || r_emp.first_name);
            DBMS_OUTPUT.PUT_LINE('Salario anterior: ' || r_emp.salary);
            DBMS_OUTPUT.PUT_LINE('Salario nuevo: ' || (r_emp.salary+(r_emp.salary*0.05)));

            UPDATE EMPLOYEES
            SET salary = (salary+(salary*0.05))
            WHERE salary < 20000;

        END IF;
        DBMS_OUTPUT.PUT_LINE('');

    END LOOP;
    
    CLOSE c_emps;

    DBMS_OUTPUT.PUT_LINE('Guardando cambios...');
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Hecho');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Error: no se han encontrado datos en las tablas');
    WHEN OTHERS THEN
        -- SQLCODE y SQLERRM muestran el número y mensaje de error real
        DBMS_OUTPUT.PUT_LINE('Error código: ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Mensaje: ' || SQLERRM);
END;

BEGIN
    REVISAR_SALARIS;
END;


--ROLLBACK;