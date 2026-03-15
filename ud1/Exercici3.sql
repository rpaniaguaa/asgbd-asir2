--Modifica els mateixos paràmetres a nivell de sistema, 
--amb els canvis permanents (requereix reinici de la base de dades).
ALTER SYSTEM SET nls_date_format =	'DD/MM/YYYY' SCOPE = SPFILE;
ALTER SYSTEM SET nls_timestamp_format = 'DD/MM/YYYY HH24:MI:SS' SCOPE = SPFILE;
ALTER SYSTEM SET nls_numeric_characters = ',.' SCOPE = SPFILE;
ALTER SYSTEM SET optimizer_mode = 'FIRST_ROWS_100' SCOPE = BOTH; 
ALTER SYSTEM SET query_rewrite_enabled = FALSE SCOPE = BOTH;
ALTER SYSTEM SET recyclebin = OFF SCOPE = SPFILE;
