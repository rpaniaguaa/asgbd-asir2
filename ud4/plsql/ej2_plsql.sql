/*
Exercici 2: Funcions i ús en SQL¶

    Crea una funció anomenada calcular_bonus que:
        Reba un salari com a paràmetre (IN).
        Retorne un bonus segons la següent regla:
            Menor de 30000 → 10%
            Major o igual a 30000 → 5%

    Escriu una sentència SELECT sobre la taula employees que mostre:
        Nom de l’empleat
        Salari actual
        Bonus calculat per la funció
        Salari total (salari + bonus)

*/

CREATE OR REPLACE FUNCTION calcular_bonus (p_salary NUMBER) RETURN NUMBER
IS
BEGIN

    IF p_salary < 30000 THEN
        RETURN p_salary*0.1;
    ELSIF p_salary >= 30000 THEN
        RETURN p_salary*0.05;
    END IF;

END;
/

SELECT  FIRST_NAME, 
        SALARY, 
        CALCULAR_BONUS(SALARY) AS BONUS, 
        (CALCULAR_BONUS(SALARY)+SALARY) AS TOTAL_SALARY
FROM EMPLOYEES;