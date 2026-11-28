# Erreur Elasticsearch single-node et initial master nodes

## Symptôme

Au premier démarrage, le service `elasticsearch.service` échoue avec `status=1/FAILURE`.

Le journal applicatif indique :

```text
fatal exception while booting Elasticsearch
java.lang.IllegalArgumentException: setting [cluster.initial_master_nodes] is not allowed when [discovery.type] is set to [single-node]
```

## Cause

Deux configurations contradictoires étaient présentes :

- `discovery.type: single-node` : mode cluster à un seul noeud ;
- `cluster.initial_master_nodes` : paramètre de bootstrap utilisé pour une élection initiale dans un cluster multi-noeuds.

En mode `single-node`, Elasticsearch n'a pas besoin de liste de noeuds master initiaux.

## Correction

La ligne `cluster.initial_master_nodes` a été commentée dans `/etc/elasticsearch/elasticsearch.yml`.

Configuration conservée :

```yaml
discovery.type: single-node
```

## Validation

Après réinitialisation de l'état d'échec systemd et redémarrage du service, Elasticsearch démarre correctement et répond en HTTPS sur `localhost:9200`.
