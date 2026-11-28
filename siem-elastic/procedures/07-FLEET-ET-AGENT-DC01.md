# Fleet Server et agent Windows DC01

## Objectif

Mettre en place Fleet pour gérer les agents Elastic, puis enrôler `DC01` afin de commencer la collecte des journaux Windows.

## Architecture

```text
Kibana Fleet UI
        ↓
Fleet Server sur SIEM01:8220
        ↓
Elastic Agent sur DC01
        ↓
Journaux Windows vers Elasticsearch
```

## Fleet Server

Fleet Server a été installé sur `SIEM01`. Il sert d'intermédiaire entre Kibana/Fleet et les agents installés sur les machines surveillées.

URL Fleet Server utilisée par les agents :

```text
https://192.168.84.30:8220
```

Le port `8220/TCP` est autorisé par UFW uniquement depuis `192.168.84.0/24`.

## Clés de chiffrement Kibana

Fleet nécessite une clé stable pour chiffrer certains saved objects sensibles. Les clés `xpack` ont été générées avec l'outil officiel Kibana et ajoutées à `/etc/kibana/kibana.yml`.

Les valeurs des clés ne sont pas stockées dans ce dépôt.

## Intégration Windows

Une intégration Windows a été associée à la policy :

```text
PFA-DC01-Windows-Policy
```

Cette policy est destinée à la collecte initiale des journaux et métriques Windows de `DC01`.

Les canaux spécialisés comme AppLocker, ForwardedEvents et Sysmon sont conservés pour des étapes ultérieures afin de limiter le bruit et la consommation disque au démarrage.

## Enrôlement de DC01

Elastic Agent `9.4.3` a été installé sur `DC01`. La première tentative d'enrôlement a échoué à cause du certificat auto-signé de Fleet Server :

```text
x509: certificate signed by unknown authority
```

Dans le cadre du laboratoire isolé `VMnet8`, l'enrôlement a été relancé avec l'option `--insecure`. Le trafic reste chiffré, mais la validation de confiance du certificat est assouplie.

En production, cette approche devrait être remplacée par une autorité de certification interne ou un certificat approuvé par les hôtes Windows.

## État

`DC01` apparaît dans Fleet. La prochaine étape consiste à vérifier l'arrivée effective des journaux Windows dans les data streams et dans Discover.
