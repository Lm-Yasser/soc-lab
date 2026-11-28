# Installation d'Elasticsearch

## Objectif

Installer Elasticsearch sur `SIEM01` afin de disposer du moteur de stockage, d'indexation et de recherche du futur SIEM.

## État initial

Avant installation, `SIEM01` disposait d'environ `2,8 Gio` de RAM disponible, de `40 Go` libres sur le volume racine et d'aucun service en échec.

## Dépôt APT Elastic

Elasticsearch n'est pas installé depuis les dépôts Ubuntu standards. Le dépôt officiel Elastic `9.x` a donc été ajouté à APT avec une clé GPG dédiée.

La clé publique Elastic permet à APT de vérifier localement les signatures des métadonnées et des paquets téléchargés. Ubuntu n'envoie pas de données à Elastic pour signer les paquets pendant l'installation : les paquets sont signés à l'avance par Elastic, puis vérifiés localement par `SIEM01`.

Empreinte vérifiée :

```text
4609 5ACC 8548 582C 1A26 99A9 D27D 666C D88E 42B4
```

Le dépôt ajouté est :

```text
deb [signed-by=/usr/share/keyrings/elasticsearch-keyring.gpg] https://artifacts.elastic.co/packages/9.x/apt stable main
```

L'option `signed-by` limite l'utilisation de cette clé au dépôt Elastic concerné.

## Installation

Le paquet installé est `elasticsearch` en version `9.4.3`, fourni par le dépôt officiel Elastic.

Après installation, le service `elasticsearch.service` était présent mais non démarré et non activé automatiquement. Cette étape a permis de contrôler la configuration avant le premier lancement.

## Limitation mémoire

Elasticsearch fonctionne avec une JVM. Dans ce laboratoire, la VM dispose d'environ `3,3 Gio` visibles par Ubuntu. Le heap JVM a donc été limité à `1g` dans :

```text
/etc/elasticsearch/jvm.options.d/99-pfa-heap.options
```

Contenu :

```text
-Xms1g
-Xmx1g
```

Cette limite laisse de la mémoire au système, à la mémoire hors heap d'Elasticsearch et au cache disque Linux.

## Configuration du noeud

Configuration principale retenue :

```yaml
cluster.name: pfa-soc-lab
node.name: siem01
network.host: 127.0.0.1
discovery.type: single-node
```

Le cluster `pfa-soc-lab` contient actuellement un seul noeud : `siem01`. Le mode `single-node` évite la découverte et l'élection multi-noeuds, inutiles dans ce laboratoire.

`network.host: 127.0.0.1` limite l'écoute à la machine locale pendant la première validation. L'exposition réseau sera décidée plus tard, après l'installation de Kibana et la configuration du pare-feu.

## Incident corrigé

Le premier démarrage a échoué avec l'erreur suivante :

```text
setting [cluster.initial_master_nodes] is not allowed when [discovery.type] is set to [single-node]
```

Cause : `cluster.initial_master_nodes` sert au bootstrap d'un cluster multi-noeuds, alors que `discovery.type: single-node` indique explicitement un cluster à un seul noeud.

Correction : commenter la ligne `cluster.initial_master_nodes` et conserver uniquement `discovery.type: single-node`.

## Validation

Après correction, Elasticsearch a démarré correctement. L'API locale HTTPS a été validée avec le certificat CA généré par Elastic :

```bash
sudo curl --cacert /etc/elasticsearch/certs/http_ca.crt -u elastic https://localhost:9200
```

Une première tentative a retourné `unable to authenticate user [elastic]`, indiquant que le service, HTTPS et le certificat fonctionnaient, mais que le mot de passe fourni n'était pas valide. Le mot de passe du compte intégré `elastic` a donc été réinitialisé avec l'outil officiel `elasticsearch-reset-password`. Le nouveau mot de passe n'est pas stocké dans le dépôt.

La réponse confirme :

```text
name: siem01
cluster_name: pfa-soc-lab
version.number: 9.4.3
tagline: You Know, for Search
```

Preuve de service actif :

![Service Elasticsearch actif](../../captures/siem/2026-07-17_siem_0109_elasticsearch-service-actif.png)

## État

Elasticsearch est installé, démarré et validé localement en HTTPS. Kibana n'est pas encore installé.
