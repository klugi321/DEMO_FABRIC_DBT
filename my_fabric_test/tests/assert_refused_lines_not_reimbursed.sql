-- A refused line (R) must have a zero reimbursement.
select id_ligne, statut, montant_rembourse
from {{ ref('silver_prestation_sante_dentaire_ligne') }}
where statut = 'R' and montant_rembourse <> 0
