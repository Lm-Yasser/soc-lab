# Fiche visuelle — Laboratoire Active Directory

## Le projet en une phrase

Construire sur VMware un petit réseau d'entreprise sécurisé avec un serveur Active Directory et un poste Windows, puis apprendre à gérer les utilisateurs, les groupes, les permissions et les stratégies de sécurité.

## Matériel disponible

| Élément | Configuration constatée | Décision |
|---|---|---|
| Processeur | AMD Ryzen 7 5800H, 8 cœurs/16 threads | Suffisant |
| Virtualisation | Activée dans l'UEFI | Prête |
| RAM | 15,4 Go utilisables | 2 VM simultanées au début |
| SSD `C:` | 85 Go libres | VM actives, avec limite stricte |
| HDD USB `E:` | 519 Go libres | ISO, exports et sauvegardes uniquement |
| Hyperviseur | VMware Workstation 25.0.0 | Déjà installé |
| Système hôte | Windows 11 64 bits | Suffisant |

## Schéma du laboratoire initial

```mermaid
flowchart TB
    Internet["Internet"]
    NAT["Réseau NAT VMware<br/>Passerelle : à confirmer"]

    subgraph LAB["Laboratoire GTRtech — gtrtech.test"]
        DC01["DC01<br/>Windows Server<br/>AD DS + DNS<br/>IP fixe<br/>RAM : 4 Go"]
        CLIENT01["CLIENT01<br/>Windows Client<br/>Membre du domaine<br/>RAM : 4 Go"]
    end

    Internet --> NAT
    NAT --> DC01
    NAT --> CLIENT01
    CLIENT01 -- "DNS + authentification<br/>Kerberos/LDAP" --> DC01
```

Le domaine retenu est `gtrtech.test`. Le suffixe `.test` est réservé aux laboratoires et évite d'utiliser un vrai domaine ou le suffixe `.local`.

## À quoi sert chaque machine ?

### `DC01`

`DC01` sera le premier contrôleur de domaine. Il contiendra l'annuaire de l'entreprise fictive et fournira :

- **AD DS** : stockage des utilisateurs, groupes, ordinateurs et règles du domaine ;
- **DNS** : localisation du contrôleur de domaine et résolution des noms internes ;
- **authentification** : vérification de l'identité des utilisateurs et ordinateurs ;
- **GPO** : application centralisée de paramètres aux postes et utilisateurs.

### `CLIENT01`

`CLIENT01` simulera le PC d'un employé. Il permettra de vérifier :

- l'adhésion au domaine ;
- l'ouverture de session avec un compte du domaine ;
- l'application des GPO ;
- l'accès autorisé ou refusé aux ressources ;
- le comportement d'un utilisateur standard.

## Ressources des VM

| VM | vCPU | RAM | Disque virtuel | Emplacement |
|---|---:|---:|---:|---|
| `DC01` | 2 | 4 Go | 40 Go extensible | SSD `C:` |
| `CLIENT01` | 2 | 4 Go | 64 Go extensible | SSD `C:` |

Un disque **extensible** ne consomme pas immédiatement sa taille maximale : son fichier grandit avec les données écrites. `DC01` aura 40 Go de capacité virtuelle et `CLIENT01` 64 Go pour respecter les exigences de Windows 11. Malgré cela, il faudra contrôler l'espace libre après chaque installation.

### Règles de stockage

- garder en permanence au moins **20 à 25 Go libres sur `C:`** ;
- ne pas préallouer la totalité des disques virtuels ;
- éviter de multiplier les instantanés ;
- supprimer un instantané devenu inutile après validation, depuis VMware ;
- placer les fichiers ISO et les exports arrêtés sur `E:` ;
- ne jamais déplacer une VM allumée vers le disque USB ;
- vérifier l'espace libre avant une mise à jour ou un instantané.

Si `C:` descend sous 25 Go, on arrête les installations et on nettoie ou archive avant de continuer.

## Organisation fictive

```mermaid
flowchart TB
    DOMAIN["Domaine gtrtech.test"]
    USERS["OU Utilisateurs"]
    COMPUTERS["OU Postes"]
    SERVERS["OU Serveurs"]
    ADMINS["OU Comptes-Admin"]

    DOMAIN --> USERS
    DOMAIN --> COMPUTERS
    DOMAIN --> SERVERS
    DOMAIN --> ADMINS

    USERS --> RH["RH"]
    USERS --> FIN["Finance"]
    USERS --> IT["Informatique"]
    USERS --> SALES["Ventes"]
```

Les OU servent à organiser les objets, appliquer les GPO et déléguer certaines tâches. Elles ne remplacent pas les groupes de sécurité utilisés pour accorder les permissions.

## Parcours simplifié avant août

```mermaid
flowchart LR
    P0["1. Cadrage"] --> P1["2. Créer les VM"]
    P1 --> P2["3. Installer AD DS + DNS"]
    P2 --> P3["4. Joindre le client"]
    P3 --> P4["5. OU, comptes et groupes"]
    P4 --> P5["6. GPO"]
    P5 --> P6["7. Permissions"]
    P6 --> P7["8. Sécurité + PowerShell"]
    P7 --> P8["9. Tests + portfolio"]
```

### Priorité 1 — Projet minimum présentable

À terminer en premier :

1. `DC01` et DNS fonctionnels ;
2. `CLIENT01` joint au domaine ;
3. OU, utilisateurs et groupes propres ;
4. deux ou trois GPO utiles ;
5. un partage avec permissions par groupes ;
6. une petite automatisation PowerShell ;
7. tests, captures nettoyées et documentation.

### Priorité 2 — Extension après le projet minimum

- second contrôleur de domaine `DC02` ;
- réplication et rôles FSMO ;
- DHCP ;
- sauvegarde/restauration avancée ;
- journalisation et durcissement supplémentaires.

Avec seulement 16 Go de RAM, `DC02` ne sera pas exécuté en permanence avec toutes les autres VM. Il sera ajouté uniquement lorsque le socle sera terminé et que l'espace du SSD aura été contrôlé.

## Planning intensif proposé

| Période | Travail | Résultat visible |
|---|---|---|
| Jours 1–2 | cadrage, ISO, réseau VMware | architecture prête |
| Jours 3–5 | création et installation de `DC01` | serveur propre |
| Jours 6–7 | AD DS, DNS et domaine | domaine opérationnel |
| Jours 8–9 | installation et jonction de `CLIENT01` | connexion au domaine |
| Jours 10–12 | OU, utilisateurs, groupes | annuaire organisé |
| Jours 13–15 | GPO et tests | administration centralisée |
| Jours 16–18 | partage et permissions | contrôle d'accès démontrable |
| Jours 19–21 | PowerShell et sécurité | automatisation documentée |
| Jours 22–24 | incidents simples et corrections | preuves de dépannage |
| Jours 25–28 | captures, diagrammes et bilan | portfolio présentable |

Ce planning correspond à environ **2 heures par jour**. Les journées peuvent être déplacées : la qualité des validations compte davantage que le respect exact des dates.

## Règles de sécurité dès le début

1. Le laboratoire reste derrière le réseau virtuel VMware ; aucun service AD n'est exposé à Internet.
2. Tous les noms, utilisateurs et documents sont fictifs.
3. Aucun mot de passe n'est écrit dans Git, les captures ou les scripts.
4. Le compte administrateur n'est utilisé que pour les tâches administratives.
5. Chaque changement important possède un test et une possibilité de retour arrière.
6. Un instantané aide pendant le lab, mais ne remplace pas une sauvegarde.
7. Les techniques offensives éventuelles restent limitées au laboratoire isolé et autorisé.

## Prochaine action concrète

Avant de créer `DC01`, il reste à :

1. obtenir les images ISO de Windows Server et Windows Client depuis une source officielle ;
2. confirmer définitivement le domaine `gtrtech.test` ;
3. relever le sous-réseau NAT créé par VMware ;
4. créer le dossier des VM sur `C:` ;
5. vérifier que `C:` possède encore au moins 80 Go libres au début de l'installation.
