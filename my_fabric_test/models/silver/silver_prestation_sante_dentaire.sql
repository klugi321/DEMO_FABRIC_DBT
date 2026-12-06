select
    trim(NO_PREST)                  as id_prestation,
    trim(NO_ADH)                    as id_adherent,
    nullif(trim(NO_PAC), '')        as id_personne_a_charge,   -- null = the claim is for the member
    cast(DT_SERV as date)           as date_service
from {{ source('lakehouse', 'prestationsantedentaire') }}
