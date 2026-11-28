# Guide de reproduction — Laboratoire Active Directory GTRtech

Ce document résume l'architecture Active Directory construite dans le cadre du projet PFA-SOC-Lab, pour qu'un binôme puisse reproduire (ou s'en inspirer pour bâtir sa propre variante) un laboratoire équivalent sur sa machine. Il complète le SIEM déjà en place chez le binôme : les deux volets (AD + SIEM) sont pensés pour être reliés à terme (collecte des logs Windows du contrôleur de domaine et du poste client vers Elastic).

Toute la documentation détaillée pas à pas existe déjà dans `active-directory/docs/` (fiches pédagogiques par thème) et `active-directory/PROGRESSION.md` (checklist complète, 101 tâches). Ce guide en est la synthèse structurée, avec les valeurs exactes utilisées.

---

## 1. Scénario et contexte fictif

- **Entreprise fictive** : `GTRtech`
- **Domaine Active Directory** : `gtrtech.test` (suffixe `.test`, jamais un vrai TLD ni `.local`, pour rester clairement dans un cadre de laboratoire)
- **Nom NetBIOS** : `GTRTECH`
- **Objectif pédagogique** : construire un petit réseau d'entreprise sécurisé (annuaire, utilisateurs, groupes, GPO, permissions), documenté et testé, pouvant ensuite alimenter un SIEM.

Le binôme peut reprendre exactement ce scénario (même nom d'entreprise et domaine) si les deux labs doivent rester cohérents entre eux, ou choisir sa propre entreprise/domaine fictifs si son instance doit être totalement indépendante — dans ce cas, adapter tous les noms ci-dessous en gardant la même logique de construction.

## 2. Prérequis matériels et logiciels

| Élément | Recommandation |
|---|---|
| Processeur | Virtualisation activée dans l'UEFI/BIOS |
| RAM | 16 Go conseillés (2 VM actives simultanément : ~4 Go chacune + hôte) |
| Stockage | Au moins 80 Go libres sur le disque système avant de commencer ; garder en permanence 20-25 Go libres pendant les manipulations |
| Hyperviseur | VMware Workstation (ou équivalent) |
| ISO | Windows Server (édition avec interface graphique) + Windows 11 Pro (obligatoire, pas Home, pour la jonction de domaine) |
| Réseau virtuel | Un réseau NAT dédié (type `VMnet8`) |

## 3. Architecture réseau

| Paramètre | Valeur utilisée dans ce lab |
|---|---|
| Réseau virtuel | `VMnet8`, NAT |
| Sous-réseau | `192.168.84.0/24` |
| Passerelle | `192.168.84.2` |
| Plage DHCP | `192.168.84.128` – `192.168.84.254` |
| `DC01` | `192.168.84.10` (IP fixe) |
| `CLIENT01` | IP dynamique (DHCP), DNS pointé manuellement vers `192.168.84.10` |
| DNS | `DC01` fait office de DNS interne, avec `192.168.84.2` (passerelle NAT) comme redirecteur vers l'extérieur |

Le binôme doit choisir un sous-réseau NAT propre à sa propre machine (VMware attribue généralement un sous-réseau différent par installation) — adapter les adresses en conséquence, la logique reste identique.

## 4. Conventions de nommage

| Objet | Convention | Exemple réel utilisé |
|---|---|---|
| Contrôleur de domaine | `DC` + numéro | `DC01` |
| Poste client | `CLIENT` + numéro | `CLIENT01` |
| Utilisateur standard | `prenom.nom` | `youssef.idrissi` |
| Compte administrateur nominatif | `adm.prenom.nom` | `adm.youssef.idrissi` |
| Groupe global métier | `GG_` + service | `GG_Informatique` |
| Groupe local de domaine (prévu, phase partages) | `DL_` + ressource + droit | `DL_PartageFinance_Modification` |
| GPO | `GPO-` + cible/objectif | `GPO-Verrouillage-Session-Test` |

Règles générales : pas d'accents ni d'espaces dans les identifiants techniques, aucun mot de passe dans un nom/description/script/capture, comptes admin toujours séparés des comptes standards.

## 5. Ressources des VM

| VM | vCPU | RAM | Disque | Rôle |
|---|---:|---:|---:|---|
| `DC01` | 2 | 4 Go | 40 Go extensible | Contrôleur de domaine (AD DS + DNS) |
| `CLIENT01` | 2 | 4 Go | 64 Go extensible | Poste de travail membre du domaine |

Points d'attention rencontrés à la création de `CLIENT01` : activer UEFI + Secure Boot + vTPM chiffré, désactiver l'accélération 3D dans les paramètres d'affichage de la VM si un plantage Vulkan (`vkrSwapchain.c:371`) survient au premier démarrage, et utiliser le contournement « Set up for work or school → Domain join instead » pour éviter d'imposer un compte Microsoft en ligne pendant l'installation.

## 6. Étapes de construction, dans l'ordre réellement suivi

1. **Cadrage** : nom d'entreprise, domaine, plan d'adressage, convention de nommage, vérification des ressources — décidés une fois pour toutes avant la première VM.
2. **Création de `DC01`** : VM, installation de Windows Server avec interface graphique, VMware Tools, mises à jour, renommage en `DC01`, IP statique, DNS temporaire, instantané propre avant l'installation d'AD DS.
3. **Installation d'Active Directory** : rôle AD DS + outils de gestion, promotion en tant que premier contrôleur d'une nouvelle forêt (`gtrtech.test`, niveau fonctionnel 2025, NetBIOS `GTRTECH`), vérification des services (NTDS, DNS, Netlogon, KDC), de la zone DNS, des partages `SYSVOL`/`NETLOGON`.
4. **Structure des OU** (voir arborescence détaillée section 7) créée avant les premiers comptes.
5. **Création des utilisateurs fictifs**, un par service, dans l'OU correspondante.
6. **Création des groupes globaux métier** `GG_*`, un par service, avec l'utilisateur correspondant rattaché — validé par `Get-ADGroupMember`.
7. **Création du compte administrateur séparé** `adm.<prenom.nom>`, dans une OU dédiée `Comptes-Admin`, ajouté au groupe intégré `Admins du domaine` (nom traduit en français sur un DC installé en français — équivalent de `Domain Admins`, à référencer par SID `-512` si un script doit être indépendant de la langue).
8. **Création et jonction de `CLIENT01`** : VM Windows 11 Pro, DNS pointé vers `DC01`, résolution testée (`nslookup gtrtech.test`), jonction au domaine via `sysdm.cpl` avec le compte admin séparé, première ouverture de session avec un compte standard du domaine, vérification de l'objet ordinateur créé (`Get-ADComputer`).
9. **Déplacement de l'objet `CLIENT01`** du conteneur par défaut `CN=Computers` vers une vraie OU (`OU=Postes`) — indispensable pour pouvoir lier des GPO, un conteneur par défaut n'accepte pas de liaison GPO.
10. **Tests du cycle de vie d'un compte** : désactivation, réactivation, réinitialisation de mot de passe avec obligation de changement à la prochaine connexion — sur un compte de test, jamais sur le compte admin. Documentation du processus arrivée/départ associé (voir `docs/03-identites-groupes-ou/03-PROCESSUS-ARRIVEE-DEPART.md`).
11. **Stratégies de groupe (GPO)** : création d'une OU pilote isolée pour tester chaque GPO avant tout déploiement définitif, puis création des GPO une par une (détail section 8).

## 7. Arborescence des unités d'organisation (OU)

```text
gtrtech.test
├── Domain Controllers        (OU spéciale intégrée — DC01 y reste, ne jamais le déplacer)
└── GTRtech
    ├── Utilisateurs
    │   ├── Direction
    │   ├── Ressources-Humaines
    │   ├── Finance
    │   ├── Informatique
    │   └── Ventes
    ├── Ordinateurs
    │   ├── Postes            (CLIENT01 y réside en fonctionnement normal)
    │   └── Serveurs-Membres
    ├── Groupes
    ├── Comptes-Admin
    ├── Comptes-Service
    ├── Objets-Desactives     (quarantaine pour comptes désactivés, avant suppression éventuelle)
    └── Pilote-GPO            (zone de test isolée, créée pour la section GPO)
```

Chaque OU (sauf les conteneurs par défaut `Computers`/`Users`) est créée avec la case **« Protéger le conteneur contre une suppression accidentelle »** cochée.

`Users` et `Computers` (conteneurs par défaut à la racine du domaine) ne doivent jamais servir de destination finale : ce sont des conteneurs techniques, pas des OU, et aucune GPO ne peut s'y lier.

## 8. Inventaire exact des comptes créés

### Utilisateurs standards fictifs

| Nom affiché | Identifiant (SamAccountName) | OU |
|---|---|---|
| Youssef Idrissi | `youssef.idrissi` | Informatique |
| Amina El Mansouri | `amina.elmansouri` | Direction |
| Salma Bennani | `salma.bennani` | Ressources-Humaines |
| Omar Alaoui | `omar.alaoui` | Finance |
| Imane Tazi | `imane.tazi` | Ventes |

### Compte administratif

| Identifiant | OU | Appartenance |
|---|---|---|
| `adm.youssef.idrissi` | Comptes-Admin | Membre du groupe intégré `Admins du domaine` |

### Groupes globaux métier (`GG_*`)

| Groupe | Type / Étendue | Membre(s) |
|---|---|---|
| `GG_Direction` | Sécurité, Global | `amina.elmansouri` |
| `GG_RH` | Sécurité, Global | `salma.bennani` |
| `GG_Finance` | Sécurité, Global | `omar.alaoui` |
| `GG_Informatique` | Sécurité, Global | `youssef.idrissi` |
| `GG_Ventes` | Sécurité, Global | `imane.tazi` |

Modèle appliqué : **AGDLP** — un compte (`A`) est membre d'un groupe global représentant son rôle (`G`), qui sera lui-même membre d'un groupe local de domaine représentant un droit (`DL`, prévu en phase 6 avec les partages), qui reçoit la permission (`P`) sur la ressource. Ne jamais attribuer une permission directement à un compte.

## 9. Stratégies de groupe (GPO) créées, testées sur `Pilote-GPO`

Toutes testées d'abord sur `CLIENT01` temporairement déplacé dans `OU=Pilote-GPO`, jamais directement sur `OU=Postes` en production.

| GPO | Paramètre configuré | Emplacement dans l'éditeur | Effet observé / preuve |
|---|---|---|---|
| `GPO-Verrouillage-Session-Test` | Ouverture de session interactive : limite d'inactivité de la machine = 30 secondes | Config. ordinateur → Stratégies → Paramètres Windows → Paramètres de sécurité → Stratégies locales → Options de sécurité | Verrouillage automatique de l'écran confirmé après 30s d'inactivité, capture d'écran à l'appui. **Piège** : ce paramètre n'est relu par Windows qu'à l'ouverture de session, pas dynamiquement — un `gpupdate /force` seul ne suffit pas, il faut se déconnecter/reconnecter (ou redémarrer) pour voir l'effet changer. |
| `GPO-Autoriser-Ping-Test` | Règle de trafic entrant personnalisée : ICMPv4, type « Demande d'écho », action Autoriser | Config. ordinateur → Stratégies → Paramètres Windows → Paramètres de sécurité → Pare-feu Windows Defender avec fonctions avancées de sécurité → Règles de trafic entrant | `ping CLIENT01` depuis `DC01` : échec (100% perte) avant la GPO, succès (0% perte, 4/4 reçus) après `gpupdate /force` — ce paramètre s'applique immédiatement, sans nécessiter de reconnexion. |
| `GPO-Message-Connexion-Demo` | Titre + texte du message affiché avant l'ouverture de session (bannière légale) | Même emplacement que la GPO de verrouillage, entrées « Ouverture de session interactive : titre du message... » et « ...message pour les utilisateurs essayant de se connecter » | GPO pédagogique de démonstration visuelle, utile pour une soutenance. |

### Outils de diagnostic GPO utilisés

- **`gpupdate /force`** (invite de commandes) : force l'application immédiate des GPO, sans attendre le cycle automatique (90-120 min).
- **`rsop.msc`** : console graphique « Ensemble de stratégie résultant », montre ce qui est réellement appliqué sur la machine locale. Nécessite d'être lancé depuis une invite de commandes **en administrateur** (un compte de domaine standard non-admin local reçoit l'erreur « insufficient permissions » sur la partie Configuration ordinateur).
- **GPMC → onglet « Étendue » d'un lien de GPO** : montre l'état « Lien activé : Oui/Non » de chaque GPO liée à une OU — pratique pour désactiver temporairement une GPO sans la supprimer.
- **Assistant « Résultats de stratégie de groupe » (GPMC)** : interroge une machine à distance via WMI/RPC — nécessite que les 3 règles de pare-feu entrantes du groupe « Instrumentation de gestion Windows (WMI) » soient actives sur la machine ciblée, et fonctionne mieux en interrogeant la machine en local plutôt qu'à distance en cas d'erreur RPC persistante.

## 10. Pièges rencontrés et solutions (à connaître avant de reproduire)

| Piège | Cause | Solution |
|---|---|---|
| Jonction au domaine refusée (« password must be changed before signing in ») | Le compte admin utilisé pour la jonction avait le flag « doit changer le mot de passe à la prochaine connexion » actif | Décocher ce flag dans ADUC avant de relancer la jonction |
| `Domain Admins` introuvable en PowerShell | Le groupe intégré est traduit selon la langue d'installation du serveur (`Admins du domaine` en français) | Utiliser le nom traduit, ou référencer par SID bien connu (`-512`) pour un script indépendant de la langue |
| Plantage VMware au premier démarrage de `CLIENT01` (`vkrSwapchain.c:371`) | Bug Vulkan connu de VMware | Désactiver l'accélération 3D dans les paramètres d'affichage de la VM |
| `rsop.msc` : « insufficient permissions » | Le compte de domaine connecté n'est pas administrateur local de la machine | Relancer depuis une invite de commandes en administrateur, avec un compte membre de `Admins du domaine` (automatiquement admin local sur toute machine jointe) |
| Assistant Résultats de stratégie de groupe : « Le serveur RPC n'est pas disponible » | Pare-feu Windows bloque le trafic WMI/RPC entrant sur la machine ciblée | Activer les 3 règles pare-feu entrantes du groupe WMI ; si l'erreur persiste, vérifier en local plutôt qu'à distance |
| GPO de verrouillage de session « ne marche pas » après modification/désactivation | Le paramètre n'est relu par Windows qu'à l'ouverture de session, pas en continu | Toujours faire `gpupdate /force` **puis** une déconnexion/reconnexion complète (ou redémarrage) avant de conclure qu'une GPO ne fonctionne pas |
| GPO de verrouillage de session encore active après désactivation du lien **et** redémarrage | Les paramètres de la catégorie « Options de sécurité » (Security Options) sont « tatoués » (*tattooed*) : ils restent gravés dans la base de sécurité locale même après désactivation/suppression de la GPO qui les a définis — comportement documenté de Microsoft, propre à cette catégorie de paramètres (contrairement aux Modèles d'administration classiques) | Corriger manuellement **en local** sur la machine concernée, via `secpol.msc` (Stratégie de sécurité locale, à lancer en administrateur), en remettant le paramètre à sa valeur par défaut (`0` pour la limite d'inactivité = désactivé) |
| `data_stream.dataset` incohérent entre machines (partie SIEM, à connaître si lien avec Elastic) | Dépend du nom donné à l'intégration côté Kibana, pas standardisé | Toujours vérifier un canal de log Windows via le champ natif `winlog.channel` plutôt que `data_stream.dataset` |

## 11. Règles de sécurité et bonnes pratiques appliquées

- Le laboratoire reste entièrement derrière le réseau NAT virtuel ; aucun service AD n'est exposé à Internet.
- Tous les noms, utilisateurs et mots de passe sont fictifs ; aucun mot de passe n'apparaît dans Git, les captures ou les scripts.
- Le compte administrateur (`adm.*`) n'est utilisé que pour des tâches d'administration, jamais comme compte de connexion quotidien.
- Chaque changement significatif (GPO notamment) est d'abord testé sur une OU pilote isolée avant tout déploiement sur `OU=Postes`.
- Un compte quittant l'entreprise est **désactivé**, jamais supprimé immédiatement (voir `docs/03-identites-groupes-ou/03-PROCESSUS-ARRIVEE-DEPART.md` pour le détail complet du processus).
- Chaque tâche de la checklist n'est cochée qu'après un test de validation réel et documenté (captures, comptes de documents, sorties de commandes) — jamais parce qu'une fonctionnalité est simplement installée.

## 12. Où trouver le détail pas à pas

- `active-directory/PROGRESSION.md` — checklist complète (101 tâches), avec le journal détaillé de chaque étape réellement effectuée, preuves et pièges inclus.
- `active-directory/docs/00-cadrage/` — fiche projet, conventions de nommage.
- `active-directory/docs/01-virtualisation-reseau/` — création de `DC01`.
- `active-directory/docs/02-deploiement-ad-ds/` — DNS, LDAP, Kerberos.
- `active-directory/docs/03-identites-groupes-ou/` — conception des OU, modèle AGDLP, processus arrivée/départ.
- `progression/PROGRESSION-GLOBALE.md` — vue d'ensemble toutes phases confondues (AD + SIEM + rapport).

## 13. État d'avancement au moment de la rédaction de ce guide

Progression Active Directory : **54/101 tâches (53,5%)**. Section 4 (OU, utilisateurs, groupes) close pour tout ce qui ne dépend pas des partages. Section 5 (GPO) en cours : 2 GPO testées et validées (verrouillage de session, pare-feu/ping), 1 GPO de démonstration en cours de finalisation. Restent à faire : vérification du périmètre/filtrage des GPO, méthode de retour arrière documentée, puis les sections 6 (partages/permissions), 7 (PowerShell/sécurité) et 8 (dépannage/portfolio).
