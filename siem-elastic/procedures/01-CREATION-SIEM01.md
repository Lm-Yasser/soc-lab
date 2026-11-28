# Création de la machine virtuelle SIEM01

## Objectif

Créer une VM dédiée au SIEM sur le même réseau VMware que l'infrastructure Active Directory, avec des ressources adaptées au PC hôte.

## Configuration validée

| Paramètre | Valeur |
|---|---|
| Nom de la VM | `SIEM01` |
| Système invité | Ubuntu Server 64 bits |
| Mémoire | 4 Go, extensible à 5 ou 6 Go si nécessaire |
| Processeur | 2 vCPU |
| Disque | 60 Go extensible, divisé en plusieurs fichiers |
| Réseau | `VMnet8` personnalisé |
| ISO initiale | Ubuntu Server 26.04 AMD64 |
| Emplacement prévu | `C:\VMs\PFA-SOC-Lab\SIEM01` |

Ubuntu Server 26.04 a été choisi pour le premier essai malgré son absence actuelle de la matrice officielle Elastic. Ubuntu Server 24.04 LTS reste la solution de repli en cas d'incompatibilité.

## Justification des ressources

La VM commence avec 4 Go de RAM afin de préserver la mémoire nécessaire à `DC01` et aux futures VM. Elasticsearch et Kibana seront installés sans Logstash et avec une rétention limitée. La RAM pourra être augmentée lorsque la VM est arrêtée si les mesures montrent une saturation.

Le disque virtuel de 60 Go est extensible : le fichier VMware grandira avec les données réellement écrites. Une politique de conservation des index sera configurée pour empêcher un remplissage incontrôlé.

## Preuve

![Paramètres matériels de SIEM01](../../captures/siem/2026-07-16_siem_0101_parametres-materiels-siem01.png)

La capture confirme 4 Go de mémoire, 2 vCPU, un disque de 60 Go et l'utilisation de `VMnet8`.

## Partitionnement LVM validé

L'installateur Ubuntu proposait initialement un volume racine `/` de `28,996 Go`, tout en laissant `29 Go` libres dans le groupe `ubuntu-vg`.

![Allocation LVM initiale](../../captures/siem/2026-07-16_siem_0102_lvm-allocation-initiale.png)

Cette valeur aurait laissé trop peu de place à `/var/lib/elasticsearch`, où seront stockés les index. Le volume logique `ubuntu-lv` a donc été porté à `50 Go`.

![Allocation LVM finale](../../captures/siem/2026-07-16_siem_0103_lvm-allocation-finale.png)

La configuration finale conserve `/boot` à `2 Go` et environ `7,996 Go` libres dans LVM pour une extension ultérieure.

## État

Configuration matérielle et partitionnement LVM validés. L'installation du système d'exploitation est documentée dans [02-INSTALLATION-UBUNTU.md](02-INSTALLATION-UBUNTU.md).
