--Modifica els paràmetres anteriors a nivell de sessió:
ALTER SESSION SET nls_date_format =	'DD/MM/YYYY';
ALTER SESSION SET nls_timestamp_format = 'DD/MM/YYYY HH24:MI:SS';
ALTER SESSION SET nls_numeric_characters = ',.';
ALTER SESSION SET optimizer_mode = 'FIRST_ROWS_100'; 
ALTER SESSION SET query_rewrite_enabled = FALSE;
ALTER SESSION SET recyclebin = OFF;