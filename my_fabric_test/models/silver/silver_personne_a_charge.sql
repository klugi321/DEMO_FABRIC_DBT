select
    trim(id_personne_a_charge)      as id_personne_a_charge,
    trim(id_adherent)               as id_adherent,
    {{ initcap('prenom') }}         as prenom,
    {{ initcap('nom') }}            as nom,
    date_naissance,
    upper(trim(lien))               as lien,
    case upper(trim(lien))
        when 'C' then 'Conjoint'
        when 'E' then 'Enfant'
    end                             as lien_libelle
from {{ source('lakehouse', 'personneacharge') }}
