select
    trim(id_groupe)                                         as id_groupe,
    -- collapse the runs of spaces left by the source
    trim(replace(replace(nom_groupe, '  ', ' '), '  ', ' ')) as nom_groupe,
    {{ initcap('secteur') }}                                as secteur,
    upper(trim(region))                                     as region
from {{ source('lakehouse', 'groupe') }}
