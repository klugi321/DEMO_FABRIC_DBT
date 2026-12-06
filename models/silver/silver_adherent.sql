select
    trim(id_adherent)                                       as id_adherent,
    trim(id_groupe)                                         as id_groupe,
    {{ initcap('prenom') }}                                 as prenom,
    {{ initcap('nom') }}                                    as nom,
    -- the CSV holds yyyymmdd; works whether the column landed as text, int or date
    try_cast(try_cast(date_naissance as varchar(10)) as date) as date_naissance
from {{ source('lakehouse', 'adherent') }}
