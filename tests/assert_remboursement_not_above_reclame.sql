{{ config(severity='warn') }}
-- A claim line should never reimburse more than was claimed (source issue: L0091).
select id_ligne, montant_reclame, montant_rembourse
from {{ ref('silver_prestation_sante_dentaire_ligne') }}
where montant_rembourse > montant_reclame
