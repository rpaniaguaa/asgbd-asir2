/*
Exercici 3: Cursores i control de flux¶

    Crea un bloc PL/SQL amb un cursor explícit que:
        Recórrega tots els empleats de la taula employees.

    Per a cada empleat:
        Mostra el nom i el salari.
        Si el salari és inferior a 25000, mostra el missatge: "Salari baix"
        En cas contrari, mostra: "Salari adequat"

    Al final del procés, mostra quants empleats tenen salari baix.

*/

--Con cursor implícito

DECLARE
    v_low_salary NUMBER;
BEGIN
    FOR LINE IN (SELECT FIRST_NAME, SALARY FROM EMPLOYEES) LOOP
        DBMS_OUTPUT.PUT_LINE('Nombre: ' || LINE.FIRST_NAME);
        
        IF LINE.SALARY < 25000 THEN
            DBMS_OUTPUT.PUT_LINE('Salario: ' || LINE.SALARY || ' (salario bajo)');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Salario: ' || LINE.SALARY || ' (salario adecuado)');
        END IF;
        DBMS_OUTPUT.PUT_LINE('');

    END LOOP;

    SELECT COUNT(FIRST_NAME) into v_low_salary FROM EMPLOYEES WHERE SALARY < 25000;
    DBMS_OUTPUT.PUT_LINE('Cantidad de empleados con salario bajo: ' || v_low_salary);
END;
/

--Con cursor explícito:

DECLARE
    CURSOR c_emps IS SELECT first_name, salary FROM EMPLOYEES;
    r_emp c_emps%ROWTYPE;

    count_low_salary NUMBER;
BEGIN
    OPEN c_emps;
    count_low_salary := 0;

    LOOP
        FETCH c_emps INTO r_emp;
        EXIT WHEN c_emps%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE('Nombre: ' || r_emp.first_name);
        
        IF r_emp.salary < 25000 THEN
            DBMS_OUTPUT.PUT_LINE('Salario: ' || r_emp.salary || ' (salario bajo)');
            count_low_salary := count_low_salary + 1;
        ELSE
            DBMS_OUTPUT.PUT_LINE('Salario: ' || r_emp.salary|| ' (salario adecuado)');
        END IF;
        DBMS_OUTPUT.PUT_LINE('');        
    END LOOP;
    CLOSE c_emps;
    DBMS_OUTPUT.PUT_LINE('Cantidad de empleados con salario bajo: ' || count_low_salary);

END;
/