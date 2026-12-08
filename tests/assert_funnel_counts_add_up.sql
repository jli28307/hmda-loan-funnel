select *
from {{ ref('mart_application_funnel') }}
where originated + approved_not_accepted + denied + withdrawn + incomplete != applications