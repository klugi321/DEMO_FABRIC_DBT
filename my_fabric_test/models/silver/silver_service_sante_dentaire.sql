select
    upper(trim(code_service))                           as code_service,
    trim(description)                                   as description,
    coalesce(nullif(trim(categorie), ''), 'Non classé') as categorie   -- S03, S07, S09 have no category in the source
from {{ source('lakehouse', 'servicesantedentaire') }}
