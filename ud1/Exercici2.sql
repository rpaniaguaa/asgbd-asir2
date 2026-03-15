--Comprova els canvis realitzats a nivell de sessió.
select *
from NLS_SESSION_PARAMETERS --Diccionario que muestra valores National Language Support
where parameter in ('nls_date_format', 'nls_timestamp_format', 'nls_numeric_characters', 'optimizer_mode', 'query_rewrite_enabled', 'recyclebin');
