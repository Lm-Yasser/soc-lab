# Architecture commune Active Directory et SIEM

## Document de synchronisation du binôme

Ce document présente l'architecture commune à respecter pour que la partie Active Directory et la future plateforme SIEM fonctionnent ensemble. Il sert de référence avant toute création ou modification de machine virtuelle.

> Le socle prioritaire du projet est constitué d'Active Directory et d'Elastic SIEM. GNS3, le firewall et les outils de détection réseau seront ajoutés uniquement si le temps et les ressources le permettent.

## 1. Objectif général

Le laboratoire doit reproduire une petite infrastructure d'entreprise surveillée par une plateforme SIEM :

1. `DC01` fournit le domaine Active Directory, le DNS et l'authentification ;
2. `CLIENT01` représente le poste Windows d'un employé ;
3. `SIEM01` centralise, recherche et visualise les événements de sécurité ;
4. Elastic Agent transmet les journaux Windows vers Elastic ;
5. Elastic Security construit des tableaux de bord et génère des alertes.

## 2. Noms et paramètres communs

### 2.1 Identité Active Directory

| Élément | Valeur commune | État |
|---|---|---|
| Domaine DNS | `gtrtech.test` | Validé |
| Nom NetBIOS | `GTRTECH` | Validé |
| Contrôleur de domaine | `DC01` | Validé |
| Nom DNS complet du DC | `dc01.gtrtech.test` | Validé |
| Poste utilisateur | `CLIENT01` | À créer |
| Serveur SIEM | `SIEM01` | Ubuntu installé, réseau validé ; Elastic à installer |

Ces noms doivent être conservés dans les captures, schémas, règles de détection et documents afin que les deux parties du projet restent cohérentes.

### 2.2 Réseau VMware commun

| Élément | Valeur | Utilisation |
|---|---|---|
| Réseau VMware | `VMnet8` en NAT | Réseau commun de toutes les VM |
| Sous-réseau | `192.168.84.0/24` | Réseau du laboratoire |
| Masque | `255.255.255.0` | Équivalent du préfixe `/24` |
| Passerelle NAT | `192.168.84.2` | Accès aux réseaux extérieurs |
| Plage DHCP | `192.168.84.128` à `192.168.84.254` | Postes clients automatiques |
| DNS du domaine | `192.168.84.10` | Résolution AD pour toutes les VM du laboratoire |

### 2.3 Plan d'adressage

| Machine ou service | Adresse | Mode | Remarque |
|---|---:|---|---|
| Passerelle VMware NAT | `192.168.84.2` | VMware | Ne pas attribuer à une VM |
| `DC01` | `192.168.84.10` | Statique | DNS préféré : lui-même, `192.168.84.10` |
| futur `DC02` | `192.168.84.11` | Réservée | Extension éventuelle, ne pas utiliser |
| futur `SRV01` | `192.168.84.20` | Réservée | Extension éventuelle, ne pas utiliser |
| `SIEM01` | `192.168.84.30` | Statique | Configurée et validée |
| `CLIENT01` | Plage `.128` à `.254` | DHCP initialement | L'adresse réelle sera relevée après création |

`CLIENT01` pourra recevoir plus tard une réservation DHCP si une adresse stable devient utile. Il ne faut pas lui attribuer manuellement `.20`, car cette adresse est déjà réservée à `SRV01` dans le plan AD.

## 3. Vue d'ensemble de l'architecture

Le schéma suivant est une vue de déploiement simplifiée destinée à expliquer où se trouvent les rôles et comment circulent les événements.

```mermaid
flowchart LR
    INTERNET["Internet"]

    subgraph HOST["PC hôte - VMware Workstation"]
        NAT["VMnet8 NAT\n192.168.84.0/24\nPasserelle 192.168.84.2"]

        subgraph AD["Zone Active Directory"]
            DC["DC01\nWindows Server\n192.168.84.10\nAD DS + DNS + Kerberos + LDAP"]
            C1["CLIENT01\nWindows Client\nIP par DHCP\nMembre de gtrtech.test"]
        end

        subgraph SOC["Zone supervision"]
            SIEM["SIEM01\nUbuntu Server\n192.168.84.30\nElasticsearch + Kibana\nElastic Security + Fleet"]
        end
    end

    INTERNET <--> NAT
    NAT --- DC
    NAT --- C1
    NAT --- SIEM

    C1 -->|"DNS et authentification du domaine"| DC
    DC -->|"Journaux Security, System, PowerShell, Defender"| SIEM
    C1 -->|"Journaux Windows et Sysmon"| SIEM
    SIEM -->|"Tableaux de bord, alertes et enquêtes"| ANALYSTE["Analyste / binôme"]
```

### Lecture du schéma

- toutes les VM utilisent la même carte virtuelle `VMnet8` ;
- `DC01` reste l'autorité du domaine et le serveur DNS du laboratoire ;
- `CLIENT01` utilise `192.168.84.10` comme DNS pour trouver le domaine ;
- `SIEM01` utilise également le DNS `192.168.84.10` pour résoudre les noms internes ;
- Elastic Agent est installé sur les machines Windows et envoie les événements à la plateforme Elastic ;
- les alertes sont consultées dans Kibana / Elastic Security.

## 4. Ce que signifie « synchroniser AD et SIEM »

Il ne s'agit pas de répliquer la base Active Directory dans Elastic. La synchronisation repose sur cinq cohérences :

1. **Réseau commun** : `DC01`, `CLIENT01` et `SIEM01` sont joignables sur `VMnet8`.
2. **DNS commun** : les VM utilisent `DC01` (`192.168.84.10`) pour résoudre `gtrtech.test`.
3. **Temps cohérent** : les horloges doivent être alignées pour corréler correctement les événements.
4. **Noms stables** : les noms des hôtes et du domaine ne changent pas entre les deux projets.
5. **Collecte des événements** : Elastic Agent transmet à Elastic les journaux produits par les machines Windows.

`SIEM01` n'a pas besoin d'être joint au domaine pour collecter les événements. Une jonction au domaine ne sera envisagée que si un besoin technique précis apparaît.

## 5. Composants Elastic prévus sur SIEM01

| Composant | Rôle |
|---|---|
| Elasticsearch | Stocker et rechercher les événements |
| Kibana | Visualiser les données et administrer Elastic |
| Elastic Security | Afficher les alertes et conduire les investigations |
| Fleet | Administrer les politiques Elastic Agent |
| Fleet Server | Relier les agents Windows à Fleet ; emplacement sur `SIEM01` à confirmer lors du déploiement |

La version Ubuntu définitive doit être compatible avec la matrice de support Elastic. Ubuntu Server 24.04 LTS est actuellement recommandé ; Ubuntu 26.04 ne sera pas utilisé sans validation officielle.

## 6. Sources de journaux prévues

### Première collecte sur DC01

- Windows Security ;
- Windows System ;
- PowerShell ;
- Microsoft Defender ;
- événements liés à Active Directory et DNS selon leur utilité.

### Collecte suivante sur CLIENT01

- Windows Security ;
- Windows System ;
- PowerShell ;
- Microsoft Defender ;
- Sysmon après stabilisation de la collecte de base.

La collecte commence par `DC01`. `CLIENT01` est connecté ensuite afin de limiter les variables pendant le diagnostic.

## 7. Flux et ports à prévoir

| Flux | Port usuel | Sens | Fonction |
|---|---:|---|---|
| DNS | `53/TCP` et `53/UDP` | VM vers `DC01` | Résolution interne et découverte AD |
| Kerberos | `88/TCP` et `88/UDP` | `CLIENT01` vers `DC01` | Authentification du domaine |
| LDAP | `389/TCP` et `389/UDP` | `CLIENT01` vers `DC01` | Accès à l'annuaire |
| SMB | `445/TCP` | `CLIENT01` vers `DC01` | SYSVOL, NETLOGON et services Windows |
| Kibana | `5601/TCP` | Navigateur vers `SIEM01` | Interface d'administration et d'analyse |
| Elasticsearch | `9200/TCP` | Services Elastic autorisés vers `SIEM01` | API et ingestion ; accès à limiter |
| Fleet Server | `8220/TCP` | Elastic Agent vers `SIEM01` | Gestion centralisée des agents |

Les ports Elastic seront protégés par TLS et ne seront ouverts que lorsque le composant correspondant sera installé et testé.

## 8. Ordre de réalisation commun

### Phase A - Stabiliser Active Directory

1. terminer les groupes métier `GG_*` ;
2. créer le compte administrateur séparé ;
3. créer `CLIENT01` ;
4. joindre `CLIENT01` à `gtrtech.test` ;
5. valider DNS, Kerberos, LDAP et ouverture de session.

### Phase B - Créer le socle SIEM

1. créer `SIEM01` sur `VMnet8` ;
2. installer une version Ubuntu officiellement compatible avec Elastic ;
3. configurer `192.168.84.30/24`, la passerelle `.2` et le DNS `.10` ;
4. tester la communication avec `DC01` et Internet ;
5. installer Elasticsearch et Kibana ;
6. sécuriser et valider les services.

### Phase C - Connecter AD au SIEM

1. configurer Fleet et l'intégration Windows ;
2. connecter d'abord `DC01` ;
3. vérifier l'arrivée et l'horodatage des événements ;
4. connecter ensuite `CLIENT01` ;
5. ajouter Sysmon ;
6. construire les premières règles de détection.

### Phase D - Étendre si le temps le permet

1. tester des scénarios contrôlés ;
2. créer des fiches et procédures de réponse aux incidents ;
3. ajouter GNS3, un firewall et éventuellement Suricata ou Zeek ;
4. envoyer les événements réseau vers Elastic.

## 9. Contraintes matérielles

Le PC hôte dispose d'environ 15,4 Go de RAM. Au début, il est préférable de ne faire fonctionner que deux VM simultanément :

- `DC01` + `SIEM01` pour intégrer les journaux du contrôleur de domaine ;
- puis `CLIENT01` + `SIEM01` pour tester le poste client ;
- les trois VM ensemble uniquement après mesure réelle de la mémoire disponible.

Les disques VMware doivent rester extensibles. Les snapshots sont réservés aux changements importants ou risqués, car ils consomment progressivement de l'espace.

## 10. Règles communes à ne pas modifier sans accord

- conserver `gtrtech.test`, `GTRTECH`, `DC01`, `CLIENT01` et `SIEM01` ;
- conserver `VMnet8` et le sous-réseau `192.168.84.0/24` ;
- ne pas utiliser les adresses `.10`, `.11`, `.20` ou `.30` pour une autre machine ;
- ne pas configurer un DNS public directement sur un membre du domaine ;
- ne jamais enregistrer de mot de passe ou de clé dans Git, les captures ou le rapport ;
- ne valider une étape qu'après un test ;
- signaler tout changement d'IP, de nom ou de rôle avant de continuer l'autre partie du projet.

## 11. Tests de cohérence avant l'intégration Elastic

- [ ] `DC01` répond sur `192.168.84.10`.
- [ ] `dc01.gtrtech.test` se résout vers `192.168.84.10`.
- [ ] `CLIENT01` utilise `192.168.84.10` comme DNS.
- [ ] `CLIENT01` est membre de `gtrtech.test`.
- [ ] Une ouverture de session avec un utilisateur du domaine réussit.
- [x] `SIEM01` utilise `192.168.84.10` comme DNS.
- [x] `SIEM01` et `DC01` communiquent sur `VMnet8`.
- [ ] Les horloges des machines sont cohérentes.
- [ ] Elasticsearch et Kibana fonctionnent avant l'installation des agents.
- [ ] Les événements de `DC01` apparaissent dans Elastic avec le bon nom d'hôte et le bon horodatage.

## 12. Résultat attendu

À la fin du socle prioritaire, un événement produit sur `DC01` ou `CLIENT01` doit être collecté par Elastic Agent, stocké dans Elasticsearch, visible dans Kibana et exploitable par une règle de détection. Ce résultat constituera la liaison fonctionnelle entre le projet Active Directory et le projet SIEM.
