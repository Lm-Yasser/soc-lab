# Installation de Kibana

## Objectif

Installer Kibana sur `SIEM01` afin de disposer de l'interface web d'Elastic, des tableaux de bord, de la recherche dans les événements et du module Elastic Security.

## Version

Kibana a été installé en version `9.4.3`, identique à Elasticsearch `9.4.3`. Cet alignement limite les risques d'incompatibilité entre l'interface Kibana et les API Elasticsearch.

## Enrôlement

Kibana a été enrôlé auprès d'Elasticsearch avec un token temporaire généré par Elasticsearch. Ce token n'est pas stocké dans le dépôt.

## Configuration

Kibana communique avec Elasticsearch localement :

```yaml
elasticsearch.hosts: ["https://localhost:9200"]
```

Kibana est exposé sur l'adresse réseau de `SIEM01` :

```yaml
server.host: "192.168.84.30"
server.name: "siem01"
```

Cette séparation permet de garder Elasticsearch non exposé directement au réseau, tout en rendant l'interface Kibana accessible depuis le poste Windows.

## Pare-feu

UFW autorise l'accès à Kibana uniquement depuis le réseau du laboratoire :

```text
192.168.84.0/24 -> 192.168.84.30:5601/TCP
```

## Validation

Kibana répond sur `http://192.168.84.30:5601` et redirige vers la page de connexion. La connexion avec le compte `elastic` a été validée depuis le navigateur Windows.

## État

Kibana est installé, configuré et accessible. L'étape suivante consiste à préparer Elastic Security, puis Fleet et les agents Windows.
