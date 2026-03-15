-- Paràmetres de la sessió actual
select name, value, default_value, ismodified
from v$parameter
where name in ('nls_date_format', 'nls_timestamp_format', 'nls_numeric_characters', 'optimizer_mode', 'query_rewrite_enabled', 'recyclebin');

-- Paràmetres del sistema
select name, value, default_value, ismodified
from v$system_parameter
where name in ('nls_date_format', 'nls_timestamp_format', 'nls_numeric_characters', 'optimizer_mode', 'query_rewrite_enabled', 'recyclebin');

-- Paràmetres del fitxer spfile
select *
from v$spparameter
where name in ('nls_date_format', 'nls_timestamp_format', 'nls_numeric_characters', 'optimizer_mode', 'query_rewrite_enabled', 'recyclebin');