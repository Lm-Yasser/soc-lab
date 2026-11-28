# Installation et validation initiale d'Ubuntu

## Objectif

Installer le système de base de `SIEM01`, puis vérifier son identité, ses ressources, son stockage et sa connectivité avant toute installation Elastic.

## Profil installé

| Paramètre | Valeur validée |
|---|---|
| Système | Ubuntu Server 26.04 LTS |
| Nom d'hôte | `siem01` |
| Utilisateur d'administration | `yasser` |
| Architecture | `x86-64` |
| Hyperviseur détecté | VMware |
| Interface réseau | `ens33` |
| Réseau initial | DHCP sur `VMnet8` |

Ubuntu 26.04 LTS est conservé pour l'essai demandé. Cette version n'étant pas encore indiquée dans la matrice de prise en charge Elastic consultée au démarrage du projet, Ubuntu 24.04 LTS reste la solution de repli en cas d'incompatibilité réelle.

## Validation du système et du stockage

Les commandes de contrôle confirment les éléments suivants :

| Contrôle | Résultat |
|---|---|
| Mémoire utilisable | environ 3,3 Gio sur 4 Go attribués à la VM |
| Mémoire disponible après démarrage | environ 2,7 Gio |
| Swap | environ 3,8 Gio |
| Disque virtuel | 60 Go |
| Volume racine `/` | 49 Go utilisables, dont environ 40 Go disponibles |
| Partition `/boot` | 2 Go en `ext4` |
| LVM | volume racine de 50 Go dans `ubuntu-vg` |

![Validation initiale du système Ubuntu](../../captures/siem/2026-07-16_siem_0104_validation-systeme-initiale.png)

La différence entre les 4 Go attribués et les 3,3 Gio affichés est notamment liée aux unités de mesure et à la mémoire réservée au fonctionnement de la machine virtuelle. Cette capacité suffit pour démarrer le laboratoire, mais devra être surveillée lorsque Elasticsearch et Kibana fonctionneront ensemble.

## Validation du réseau initial

Avant le passage en adresse statique, `SIEM01` a reçu l'adresse temporaire `192.168.84.131/24` par DHCP.

| Contrôle | Résultat |
|---|---|
| Route par défaut | `192.168.84.2` via `ens33` |
| Accès Internet | quatre réponses de `8.8.8.8`, aucune perte |
| Résolution DNS | `ubuntu.com` résolu correctement |
| Synchronisation horaire | horloge synchronisée, service NTP actif |
| Fuseau actuel | UTC |

![Validation du réseau DHCP, du DNS et de NTP](../../captures/siem/2026-07-16_siem_0105_validation-reseau-dhcp-ntp.png)

La synchronisation de l'heure est essentielle dans un SIEM : elle permet de comparer correctement la chronologie des événements provenant de plusieurs machines.

## Limite actuelle et prochaine étape

L'adresse `192.168.84.131` a été attribuée dynamiquement et peut changer. Elle ne sera donc pas utilisée pour les services SIEM. Après la mise à jour initiale du système, `SIEM01` recevra l'adresse statique prévue `192.168.84.30/24`, avec la passerelle `192.168.84.2` et le DNS Active Directory `192.168.84.10`.

## Mise à jour initiale

Le catalogue APT et les paquets installés ont été mis à jour. Après redémarrage, `SIEM01` utilise le noyau `7.0.0-27-generic`. Les composants devenus inutiles de l'ancien noyau `7.0.0-14` ont ensuite été retirés avec `apt autoremove`.

Deux paquets liés à la gestion des dépôts sont momentanément restés en attente à cause du mécanisme Ubuntu de déploiement progressif (*phased rollout*). Ils n'ont pas été forcés. Ce mécanisme limite l'exposition à une mise à jour défectueuse en la distribuant progressivement.

Le contrôle final du volume racine indique `6,7 Go` utilisés, `40 Go` disponibles et un taux d'occupation de `15 %`.

## État

Installation Ubuntu, mise à jour initiale, ressources de base, accès Internet, DNS public et NTP validés. Aucun composant Elastic n'a encore été installé.
