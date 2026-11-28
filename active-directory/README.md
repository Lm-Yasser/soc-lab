# Laboratoire Active Directory — Projet étudiant et portfolio


> Les abréviations et concepts courts sont centralisés dans [`docs/GLOSSAIRE.md`](docs/GLOSSAIRE.md).

## 1. Présentation du projet

Ce projet consiste à concevoir, déployer, administrer, sécuriser et documenter un laboratoire **Microsoft Active Directory Domain Services (AD DS)** à l'aide de machines virtuelles.

Il poursuit trois objectifs complémentaires :

1. comprendre les concepts fondamentaux d'Active Directory et de l'administration Windows ;
2. acquérir une expérience pratique proche de celle d'un administrateur systèmes junior ;
3. produire un projet démontrable sur un CV, GitHub ou pendant un entretien technique.

Le laboratoire sera construit progressivement. Chaque étape devra comprendre :

- une explication du concept étudié ;
- une procédure d'installation ou de configuration ;
- des tests de validation ;
- des captures d'écran ou preuves techniques ;
- les problèmes rencontrés et leur résolution ;
- les risques de sécurité et les bonnes pratiques associées.

> Ce laboratoire est un environnement d'apprentissage. Il ne doit pas être directement exposé à Internet ni utilisé comme modèle de production sans adaptation et validation supplémentaires.

---

## 2. Résultat final attendu

À la fin du projet, le laboratoire devra comporter au minimum :

- un domaine Active Directory fonctionnel ;
- deux contrôleurs de domaine pour étudier la redondance et la réplication ;
- un DNS intégré à Active Directory ;
- un serveur DHCP, si les ressources de la machine hôte le permettent ;
- une structure logique d'unités d'organisation (OU) ;
- des utilisateurs, groupes, ordinateurs et comptes de service de laboratoire ;
- un ou deux postes Windows membres du domaine ;
- des stratégies de groupe (GPO) documentées et testées ;
- des dossiers partagés protégés par des groupes et des permissions cohérentes ;
- une délégation d'administration limitée ;
- une politique de sécurité de base ;
- une centralisation ou une analyse des journaux importants ;
- une procédure de sauvegarde et un exercice de restauration ;
- des scripts PowerShell simples pour automatiser des tâches répétitives ;
- une documentation technique et un dossier de preuves pour le portfolio.

### Scénario d'entreprise fictive

Le laboratoire représentera une petite entreprise fictive appelée **GTRtech**, comprenant plusieurs services :

- Direction ;
- Ressources humaines ;
- Finance ;
- Informatique ;
- Ventes.

Ce scénario permettra de justifier les OU, groupes, droits d'accès, GPO et délégations. Le nom définitif de l'entreprise et du domaine sera choisi avant l'installation.

---

## 3. Architecture cible

### Version minimale

| Machine | Rôle | Système indicatif | Mémoire conseillée |
|---|---|---|---:|
| `DC01` | AD DS, DNS, éventuellement DHCP | Windows Server | 2 à 4 Go |
| `CLIENT01` | Poste membre du domaine | Windows client | 2 à 4 Go |

Cette version suffit pour commencer si le PC hôte dispose de peu de ressources.

### Version recommandée

| Machine | Rôle | Mémoire conseillée |
|---|---|---:|
| `DC01` | Premier contrôleur de domaine, DNS | 2 à 4 Go |
| `DC02` | Second contrôleur de domaine, DNS, réplication | 2 à 4 Go |
| `SRV01` | Fichiers, DHCP et outils d'administration | 2 à 4 Go |
| `CLIENT01` | Poste utilisateur du domaine | 2 à 4 Go |
| `CLIENT02` | Poste de test facultatif | 2 à 4 Go |

Une machine hôte avec **16 Go de RAM** permet généralement un petit laboratoire en limitant le nombre de VM allumées simultanément. **24 à 32 Go** rendent le travail plus confortable. Ces chiffres sont des estimations : ils dépendront de l'hyperviseur, des systèmes installés et des autres applications ouvertes.

### Réseau du laboratoire

- utiliser un réseau virtuel interne ou NAT contrôlé ;
- ne pas placer les contrôleurs de domaine directement sur un réseau public ;
- attribuer des adresses IP fixes aux serveurs ;
- faire utiliser le DNS Active Directory aux membres du domaine ;
- documenter le plan d'adressage avant le déploiement ;
- isoler les services vulnérables et n'autoriser que les communications nécessaires.

Exemple provisoire :

| Élément | Valeur d'exemple |
|---|---|
| Réseau du lab | `10.10.10.0/24` |
| Passerelle/NAT | `10.10.10.1` |
| `DC01` | `10.10.10.10` |
| `DC02` | `10.10.10.11` |
| `SRV01` | `10.10.10.20` |
| Clients DHCP | `10.10.10.100–199` |

Les valeurs seront adaptées à l'environnement réel et ne devront pas entrer en conflit avec le réseau domestique.

---

## 4. Concepts à maîtriser

### Fondations réseau

- **Adresse IP et masque** : identifient une machine et son sous-réseau.
- **Passerelle** : permet de joindre les réseaux extérieurs.
- **DNS** : traduit des noms en adresses IP. Active Directory dépend fortement du DNS pour localiser ses services.
- **DHCP** : distribue automatiquement les paramètres réseau aux clients.
- **Ports et pare-feu** : contrôlent les flux nécessaires, notamment DNS, Kerberos, LDAP, SMB et RPC.

Une erreur DNS est l'une des causes les plus fréquentes de problèmes Active Directory. Un client du domaine doit normalement interroger le DNS interne du domaine, et non directement un DNS public.

### Concepts Active Directory

- **Forêt** : limite de sécurité et ensemble le plus large de l'annuaire.
- **Domaine** : ensemble d'objets partageant une base d'annuaire, des règles et un espace de noms.
- **Contrôleur de domaine (DC)** : serveur qui héberge AD DS et authentifie les utilisateurs et machines.
- **Objet** : utilisateur, groupe, ordinateur, imprimante ou autre élément enregistré dans l'annuaire.
- **OU** : conteneur servant à organiser les objets, appliquer des GPO et déléguer l'administration.
- **Schéma** : définition des types d'objets et de leurs attributs.
- **Site AD** : représentation de la topologie réseau physique pour optimiser l'authentification et la réplication.
- **Catalogue global** : index contenant les informations nécessaires aux recherches dans la forêt.
- **FSMO** : cinq rôles spéciaux assurés par certains contrôleurs de domaine.
- **Réplication** : synchronisation des données entre contrôleurs de domaine.

### Identité et accès

- **Authentification** : vérifier qui est l'utilisateur ; Kerberos est le mécanisme principal dans un domaine moderne.
- **Autorisation** : déterminer ce que l'identité authentifiée peut faire.
- **Principe du moindre privilège** : ne donner que les droits strictement nécessaires.
- **RBAC** : attribuer les accès selon les rôles métier, principalement au moyen de groupes.
- **AGDLP** : placer les comptes dans des groupes globaux, ceux-ci dans des groupes locaux de domaine, puis attribuer les permissions aux groupes locaux.
- **ACL, permissions NTFS et partage** : définissent les accès aux fichiers et ressources.
- **Délégation** : confier une tâche précise sans donner les droits d'administrateur du domaine.

### Administration

- **GPO** : paramètres appliqués aux utilisateurs ou ordinateurs selon leur emplacement dans Active Directory.
- **PowerShell** : automatisation, inventaire, création en masse et contrôle de conformité.
- **Journaux Windows** : preuves des authentifications, erreurs, modifications et activités sensibles.
- **Sauvegarde de l'état du système** : élément essentiel pour la récupération d'un contrôleur de domaine.

---

## 5. Feuille de route étape par étape

### Phase 0 — Préparer et cadrer le projet

**Objectif :** éviter de construire le laboratoire sans architecture ni critères de réussite.

Travail à réaliser :

1. inventorier le CPU, la RAM, l'espace disque et les fonctions de virtualisation du PC ;
2. choisir l'hyperviseur ;
3. définir le scénario d'entreprise fictive ;
4. choisir le nom du domaine avec soin ;
5. dessiner l'architecture et le plan IP ;
6. définir une convention de nommage des machines, utilisateurs et groupes ;
7. créer un journal de bord.

**Livrables :** schéma réseau, tableau des VM, plan IP, conventions de nommage et liste des objectifs.

**Validation :** chaque future VM, adresse et fonction doit avoir une justification claire.

### Phase 1 — Créer l'infrastructure virtuelle

**Objectif :** obtenir un réseau de laboratoire isolé et reproductible.

Travail à réaliser :

1. installer/configurer l'hyperviseur ;
2. créer le réseau virtuel ;
3. créer `DC01` et `CLIENT01` ;
4. installer les systèmes et les mises à jour ;
5. renommer les machines ;
6. configurer les IP et tester la connectivité ;
7. prendre un instantané propre avant la promotion du serveur.

**À apprendre :** NAT, réseau interne, IP fixe, DNS, ping, routage basique et pare-feu.

**Validation :** les machines communiquent sur le réseau du lab, sans exposition inutile.

### Phase 2 — Déployer le premier domaine

**Objectif :** installer AD DS et comprendre la création d'une forêt.

Travail à réaliser :

1. ajouter le rôle AD DS et DNS à `DC01` ;
2. promouvoir `DC01` comme premier contrôleur de domaine ;
3. vérifier les zones et enregistrements DNS ;
4. tester les outils d'administration ;
5. joindre `CLIENT01` au domaine ;
6. tester une ouverture de session avec un utilisateur du domaine.

**À apprendre :** forêt, domaine, DC, DNS intégré, Kerberos, LDAP, SYSVOL et catalogue global.

**Validation :** le client rejoint le domaine, résout les noms internes et ouvre une session de domaine.

### Phase 3 — Concevoir les OU, utilisateurs et groupes

**Objectif :** organiser l'annuaire selon les besoins de l'entreprise, pas seulement selon l'organigramme.

Travail à réaliser :

1. créer des OU séparant utilisateurs, postes, serveurs, comptes privilégiés et comptes de service ;
2. créer des utilisateurs de test ;
3. appliquer une convention de nommage ;
4. créer les groupes métier et les groupes de permission ;
5. appliquer le modèle AGDLP ;
6. documenter le cycle de vie d'un compte : arrivée, mobilité et départ.

**À apprendre :** objets, attributs, SID, groupes globaux/locaux de domaine, imbrication et corbeille AD.

**Validation :** aucun droit sur une ressource n'est attribué directement à un utilisateur sans justification.

### Phase 4 — Déployer les stratégies de groupe

**Objectif :** administrer plusieurs machines de manière centralisée.

Exemples de GPO à étudier :

- verrouillage automatique de session ;
- paramètres du pare-feu ;
- politique d'audit ;
- restrictions adaptées aux utilisateurs standards ;
- mappage d'un lecteur réseau ;
- fond d'écran d'entreprise uniquement comme démonstration visible ;
- configuration de Windows LAPS si l'environnement le permet ;
- paramètres de sécurité Microsoft recommandés, testés d'abord dans une OU pilote.

**À apprendre :** liaison, héritage, ordre LSDOU, filtrage de sécurité, bouclage, modèles administratifs, `gpresult` et `gpupdate`.

**Validation :** chaque GPO a un objectif, un périmètre, une preuve de fonctionnement et une méthode de retour arrière.

### Phase 5 — Configurer les fichiers et permissions

**Objectif :** mettre en pratique l'autorisation par rôle.

Travail à réaliser :

1. créer des partages pour les services ;
2. créer les groupes d'accès en lecture et modification ;
3. appliquer AGDLP ;
4. configurer les permissions de partage et NTFS ;
5. tester avec plusieurs profils ;
6. documenter les accès autorisés et refusés.

**Validation :** un utilisateur autorisé accède aux données prévues ; un autre reçoit un refus explicable.

### Phase 6 — Ajouter redondance et services

**Objectif :** comprendre qu'un domaine ne doit pas dépendre d'un seul serveur.

Travail à réaliser :

1. créer `DC02` ;
2. l'ajouter au domaine puis le promouvoir ;
3. installer DNS et vérifier la réplication ;
4. identifier les rôles FSMO ;
5. arrêter temporairement un DC et observer le comportement ;
6. configurer DHCP et son autorisation dans AD si inclus ;
7. étudier la synchronisation du temps, essentielle à Kerberos.

**À apprendre :** réplication multi-maître, FSMO, disponibilité, DNS redondant, temps et tolérance aux pannes.

**Validation :** l'authentification et le DNS restent opérationnels lors d'un test contrôlé d'indisponibilité.

### Phase 7 — Administrer avec PowerShell

**Objectif :** rendre les opérations répétables et auditables.

Scripts progressifs à produire :

- créer des utilisateurs à partir d'un CSV de données fictives ;
- ajouter les comptes aux groupes appropriés ;
- inventorier les utilisateurs, groupes et ordinateurs ;
- détecter les comptes désactivés ou inactifs ;
- exporter un rapport sans mots de passe ni données sensibles ;
- vérifier certains paramètres attendus.

**Validation :** les scripts gèrent les erreurs, évitent les secrets en clair et possèdent un mode de test lorsque cela est pertinent.

### Phase 8 — Sécuriser le laboratoire

**Objectif :** apprendre à réduire la surface d'attaque et protéger les identités privilégiées.

Mesures à mettre en œuvre ou à étudier :

- comptes administratifs séparés des comptes bureautiques ;
- aucun usage quotidien d'un compte `Domain Admins` ;
- moindre privilège et délégations ciblées ;
- mots de passe de laboratoire uniques, jamais réutilisés ailleurs ;
- Windows LAPS pour les mots de passe administrateur locaux ;
- limitation des connexions des comptes privilégiés ;
- correctifs réguliers ;
- pare-feu actif ;
- protocoles anciens ou faibles désactivés après vérification des dépendances ;
- audit des connexions, changements de groupes et opérations sensibles ;
- protection et rotation des comptes de service ;
- étude des comptes de service gérés (`gMSA`) ;
- sauvegardes protégées et testées ;
- analyse des recommandations d'un outil d'évaluation reconnu, dans le lab uniquement.

**Attaques et risques à comprendre sans les reproduire sur un réseau réel :** vol d'identifiants, pass-the-hash, abus de tickets Kerberos, Kerberoasting, mouvements latéraux, mauvaises délégations, ACL excessives, mots de passe faibles et persistance par groupes privilégiés.

**Validation :** produire une mini-analyse de risques listant actifs, menaces, mesures et risques résiduels.

### Phase 9 — Superviser, dépanner et restaurer

**Objectif :** savoir diagnostiquer un domaine et récupérer après une panne.

Travail à réaliser :

1. consulter les journaux AD DS, DNS, système et sécurité ;
2. utiliser les outils de diagnostic adaptés ;
3. provoquer uniquement des pannes contrôlées et réversibles ;
4. diagnostiquer un problème DNS, une GPO non appliquée et une réplication défaillante simulée ;
5. sauvegarder l'état du système ;
6. documenter la différence entre restauration autoritaire et non autoritaire ;
7. réaliser un exercice de restauration adapté au lab.

**Validation :** rédiger au moins trois fiches d'incident : symptôme, hypothèses, commandes, cause racine, correction et prévention.

### Phase 10 — Finaliser le portfolio

**Objectif :** transformer le laboratoire en preuve de compétences compréhensible par un recruteur.

Livrables finaux :

- un README synthétique et professionnel ;
- un diagramme de l'architecture ;
- une documentation d'installation sans secrets ;
- des captures d'écran nettoyées ;
- les scripts PowerShell commentés ;
- une matrice utilisateurs/groupes/permissions ;
- une liste de GPO avec objectif et périmètre ;
- trois fiches de dépannage ;
- une analyse de sécurité avant/après ;
- un court bilan : difficultés, choix, apprentissages et améliorations futures.

Exemple de formulation CV :

> Conception d'un laboratoire Active Directory multi-serveurs sous virtualisation : AD DS/DNS, réplication, GPO, modèle de permissions AGDLP, délégation, automatisation PowerShell, audit, sécurisation et tests de restauration.

Cette phrase devra être adaptée uniquement aux fonctions réellement réalisées et vérifiées.

---

## 6. Sécurité et précautions importantes

1. **Isoler le laboratoire.** Ne jamais exposer LDAP, SMB, RDP ou les contrôleurs de domaine directement à Internet.
2. **Ne jamais utiliser de vraies données.** Les noms, adresses, mots de passe et fichiers doivent être fictifs.
3. **Ne jamais publier de secrets.** Aucun mot de passe, clé, jeton, fichier de configuration sensible ou capture révélatrice ne doit entrer dans Git.
4. **Séparer les identités.** Utiliser un compte standard au quotidien et un compte d'administration uniquement quand nécessaire.
5. **Tester les GPO progressivement.** Utiliser une OU pilote avant un déploiement plus large afin d'éviter de verrouiller toutes les machines.
6. **Être prudent avec les instantanés de DC.** Ils sont utiles dans un lab compatible, mais ne remplacent pas une vraie sauvegarde ni une procédure de restauration.
7. **Documenter avant de modifier.** Noter l'état initial, le changement, le résultat et le retour arrière.
8. **Ne pas apprendre uniquement par les attaques.** Comprendre les techniques offensives sert à mieux défendre ; les exercices doivent rester dans le lab isolé et autorisé.
9. **Appliquer les mises à jour.** Garder l'hôte, l'hyperviseur et les VM corrigés.
10. **Vérifier les sources.** Pour les paramètres de production, privilégier la documentation Microsoft et les référentiels de sécurité reconnus.

---

## 7. Méthode de travail pour chaque étape

Chaque étape du projet suivra le même modèle :

1. **But** — ce que la fonction apporte à l'entreprise ;
2. **Concepts** — vocabulaire et fonctionnement interne ;
3. **Pré-requis** — ressources, réseau, comptes et sauvegardes ;
4. **Plan** — actions prévues et critères de réussite ;
5. **Réalisation** — procédure expliquée commande par commande ;
6. **Validation** — tests positifs et négatifs ;
7. **Sécurité** — risques, droits requis et réduction de privilèges ;
8. **Dépannage** — erreurs rencontrées et cause racine ;
9. **Preuves** — captures, résultats de commandes et diagrammes ;
10. **Bilan** — ce qui a été appris et ce qui reste à améliorer.

Un journal simple peut contenir les colonnes suivantes : date, objectif, changement, résultat, problème, solution et prochaine action.

---

## 8. Estimation du temps

Le temps dépend du niveau initial, du matériel et du niveau de documentation souhaité.

| Niveau visé | Contenu | Temps estimé |
|---|---|---:|
| Découverte | 1 DC, 1 client, utilisateurs, groupes, GPO simples | 20 à 30 h |
| Projet portfolio solide | 2 DC, DNS/DHCP, permissions, GPO, PowerShell, sécurité et documentation | 50 à 80 h |
| Maîtrise intermédiaire | dépannage avancé, sauvegarde/restauration, audit, durcissement et scénarios complexes | 100 à 150 h |

À raison de **6 à 8 heures par semaine**, un portfolio solide peut prendre environ **2 à 3 mois**. Une base fonctionnelle peut être obtenue en **3 à 4 semaines**, mais maîtriser les concepts demande ensuite de répéter les manipulations, résoudre des pannes et reconstruire le laboratoire.

Proposition de rythme sur 10 semaines :

| Semaine | Sujet principal |
|---:|---|
| 1 | cadrage, réseau et virtualisation |
| 2 | premier DC, DNS et jonction au domaine |
| 3 | OU, utilisateurs, groupes et AGDLP |
| 4 | GPO et validation côté client |
| 5 | serveur de fichiers et permissions |
| 6 | second DC, DNS, réplication et FSMO |
| 7 | PowerShell et automatisation |
| 8 | sécurité, délégation et audit |
| 9 | dépannage, sauvegarde et restauration |
| 10 | documentation, diagrammes et portfolio |

---

## 9. Compétences d'ingénieur à développer

Au-delà des assistants graphiques, l'objectif est de savoir :

- expliquer pourquoi Active Directory dépend du DNS ;
- concevoir avant de déployer ;
- raisonner en identités, rôles, groupes et privilèges ;
- lire des journaux et formuler des hypothèses de diagnostic ;
- vérifier un changement au lieu de supposer qu'il fonctionne ;
- automatiser de façon sûre et idempotente ;
- prévoir un retour arrière ;
- documenter pour qu'une autre personne puisse reproduire le travail ;
- distinguer disponibilité, sauvegarde et reprise après sinistre ;
- communiquer les risques en termes techniques et métier ;
- reconnaître les limites d'un laboratoire par rapport à la production.

---

## 10. Arborescence documentaire prévue

```text
Active Directory/
├── README.md
├── docs/
│   ├── 00-cadrage/
│   ├── 01-virtualisation-reseau/
│   ├── 02-deploiement-ad-ds/
│   ├── 03-identites-groupes-ou/
│   ├── 04-gpo/
│   ├── 05-fichiers-permissions/
│   ├── 06-replication-services/
│   ├── 07-securite-audit/
│   ├── 08-sauvegarde-depannage/
│   └── 09-portfolio/
├── scripts/
│   └── powershell/
├── diagrams/
├── evidence/
│   └── README.md
└── samples/
    └── README.md
```

Le dossier `evidence` ne devra contenir que des preuves nettoyées. Les fichiers volumineux de VM, images ISO, sauvegardes, secrets et données personnelles ne devront jamais être versionnés.

---

## 11. Première prochaine étape

La prochaine séance sera consacrée à la **Phase 0** :

1. relever les caractéristiques du PC hôte ;
2. vérifier la virtualisation ;
3. choisir l'hyperviseur et les systèmes ;
4. définir le scénario GTRtech ;
5. choisir le domaine de laboratoire ;
6. finaliser le plan IP et le nombre de VM ;
7. créer le premier document de cadrage.

Aucune installation de contrôleur de domaine ne sera lancée avant que ces décisions soient documentées.
