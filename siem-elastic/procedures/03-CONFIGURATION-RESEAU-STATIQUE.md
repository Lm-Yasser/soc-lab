# Configuration réseau statique de SIEM01

## Objectif

Attribuer une identité réseau stable à `SIEM01` afin que Kibana, Elasticsearch et les futurs agents Windows utilisent toujours la même adresse.

## Pourquoi une adresse statique ?

Une adresse obtenue par DHCP peut changer. Pour un serveur SIEM, ce changement rendrait invalides les adresses configurées dans les agents, les règles de pare-feu, les certificats, les procédures et les schémas d'architecture.

Le laboratoire associe donc durablement le nom `SIEM01` à l'adresse `192.168.84.30`.

## Netplan et YAML

Netplan est l'outil de description réseau utilisé par Ubuntu Server. Il lit les fichiers YAML de `/etc/netplan/`, puis génère la configuration destinée au service réseau du système.

YAML représente les paramètres sous forme hiérarchique. L'indentation avec des espaces est significative : une indentation incorrecte peut rendre le fichier invalide.

## Configuration appliquée

Le fichier initial `/etc/netplan/00-installer-config.yaml` a été sauvegardé sous le nom `00-installer-config.yaml.bak-dhcp`. La configuration validée est la suivante :

```yaml
network:
  version: 2
  ethernets:
    ens33:
      dhcp4: false
      dhcp6: false
      addresses:
        - 192.168.84.30/24
      routes:
        - to: default
          via: 192.168.84.2
      nameservers:
        addresses:
          - 192.168.84.10
      match:
        macaddress: 00:0c:29:69:2b:ad
      set-name: ens33
```

| Paramètre | Rôle |
|---|---|
| `dhcp4: false` | Désactiver l'adresse IPv4 automatique |
| `192.168.84.30/24` | Fixer l'adresse de `SIEM01` sur le sous-réseau du laboratoire |
| route via `192.168.84.2` | Utiliser la passerelle NAT de VMware |
| DNS `192.168.84.10` | Résoudre les noms internes grâce à `DC01` |
| `match` | Associer la configuration à la carte VMware par son adresse MAC |

La syntaxe a d'abord été contrôlée avec `netplan generate`. La configuration a ensuite été testée avec `netplan try`, qui peut restaurer automatiquement l'ancienne configuration si elle n'est pas confirmée avant le délai prévu.

## Validation

Les contrôles confirment :

- l'adresse `192.168.84.30/24` sur `ens33` ;
- une route par défaut via `192.168.84.2` ;
- quatre réponses de la passerelle, sans perte ;
- quatre réponses de `8.8.8.8`, sans perte.

![Validation de l'adresse statique, de la passerelle et d'Internet](../../captures/siem/2026-07-16_siem_0106_reseau-statique-passerelle-internet.png)

L'adresse IPv6 `fe80::/64` visible est une adresse locale au lien générée automatiquement. Elle ne signifie pas que DHCPv6 est actif et n'affecte pas le plan d'adressage IPv4 du laboratoire.

## Validation de la liaison avec Active Directory

Avec `DC01` allumé, les contrôles supplémentaires confirment :

- quatre réponses de `192.168.84.10`, sans perte ;
- la résolution de `dc01.gtrtech.test` vers `192.168.84.10` ;
- la résolution de `ubuntu.com` par l'intermédiaire du DNS Active Directory ;
- l'utilisation effective et exclusive du serveur DNS `192.168.84.10` sur `ens33`.

![Validation de la liaison DNS entre SIEM01 et DC01](../../captures/siem/2026-07-16_siem_0107_liaison-dns-active-directory.png)

Le test de résolution Internet prouve également que le DNS de `DC01` transmet correctement les requêtes externes qu'il ne gère pas lui-même.

## État

Adresse statique, passerelle, accès Internet, DNS Active Directory et communication avec `DC01` validés.
