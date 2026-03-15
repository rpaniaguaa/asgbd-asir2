-- Ej1:
/*
Exercici 1: Procediments i paràmetres¶

    Crea un procediment anomenat salari_mig_departament que reba:
        Un identificador de departament (IN)
        El salari mitjà del departament (OUT)

    Dins del procediment:
        Calcula el salari mitjà dels empleats del departament indicat.
        Retorna el valor mitjançant el paràmetre d’eixida.

    Escriu un bloc PL/SQL per:
        Cridar el procediment.
        Mostrar el salari mitjà obtingut.

*/
CREATE OR REPLACE PROCEDURE salari_mig_departament (p_id IN NUMBER, avg_salari OUT NUMBER) IS
BEGIN
    SELECT ROUND(AVG(SALARY),2) 
    INTO avg_salari --Aquí se guarda el parametro de salida
    FROM EMPLOYEES
    WHERE position_id = p_id;
    DBMS_OUTPUT.PUT_LINE('El salario medio del departamento es: '|| avg_salari);
END;
/

DECLARE
    v_var NUMBER;
BEGIN
    salari_mig_departament(1,v_var);
END;
/

