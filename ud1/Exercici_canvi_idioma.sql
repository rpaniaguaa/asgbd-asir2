--Busca el paràmetre relacionat amb l’idioma de les dates (ajuda’t de v$nls_parameters) i mostra’n el valor actual.
--Assigna-li el valor corresponent a l’alemany.
--Torna a mostrar el valor del paràmetre.
--Mostra el mes actual (haurà de vore’s el mes en alemany):
--Torna a deixar el valor per defecte.
--Mostra el mes actual (haurà de vore’s amb l'idioma per defecte):

--AMERICAN: default language

--Muestra el idioma, el tipo de formato, fecha y moneda del país y el tipo de ordenación
select parameter, value
from v$nls_parameters
where parameter IN('NLS_LANGUAGE', 'NLS_TERRITORY', 'NLS_SORT');

--Cambiar el idioma al Alemán
ALTER SESSION SET NLS_LANGUAGE = 'GERMAN';

--Hacemos una consulta para ver el mes en el que estamos para comprobar que el nombre del més está en alemán
SELECT TO_CHAR(SYSDATE, 'Month') AS mes FROM dual;

--Volvemos a dejar el valor por defecto
ALTER SESSION SET NLS_LANGUAGE = 'AMERICAN';

--Volvemos a ejecutar la select para ver si se ha aplicado el valor por defecto.