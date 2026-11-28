# SIEM Elastic


Ce dossier regroupe les procédures, configurations réutilisables et résultats liés à `SIEM01`.

## Architecture initiale prévue

- VM : `SIEM01`
- OS : Ubuntu Server officiellement pris en charge par Elastic ; Ubuntu Server 24.04 LTS recommandé
- Réseau : VMware `VMnet8` NAT
- IP prévue : `192.168.84.30/24`
- Passerelle : `192.168.84.2`
- DNS : `192.168.84.10`
- Services : Elasticsearch, Kibana et Elastic Security

Les ressources matérielles définitives seront fixées juste avant la création de la VM, en tenant compte de la mémoire réellement disponible.

## Dossiers

- `procedures/` : guides de déploiement et validation ;
- `configurations/` : exemples nettoyés de configurations ;
- `scripts/` : automatisations réutilisables ;
- `tests/` : scénarios et résultats de validation.
