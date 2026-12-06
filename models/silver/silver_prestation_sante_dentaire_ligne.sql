select distinct   -- the source contains an exact duplicate line (L0025)
    trim(id_ligne)                  as id_ligne,
    trim(id_prestation)             as id_prestation,
    no_ligne,
    upper(trim(code_service))       as code_service,
    montant_reclame,
    montant_rembourse,
    upper(trim(statut))             as statut,
    case upper(trim(statut))
        when 'P' then 'Payé'
        when 'R' then 'Refusé'
    end                             as statut_libelle
from {{ source('lakehouse', 'prestationsantedentaireligne') }}
