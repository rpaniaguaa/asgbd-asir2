--Comprova els canvis realitzats a nivell de sistema.
select *
from v$spparameter
where name in ('nls_date_format', 'nls_timestamp_format', 'nls_numeric_characters', 'optimizer_mode', 'query_rewrite_enabled', 'recyclebin');