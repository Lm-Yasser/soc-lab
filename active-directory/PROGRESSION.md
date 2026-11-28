# Suivi de progression — Laboratoire Active Directory

## Comment utiliser cette checklist

- `[ ]` signifie « à faire ».
- `[x]` signifie « terminé et vérifié ».
- Une tâche n'est cochée que si son test de validation réussit.
- Noter les erreurs et solutions dans la documentation de l'étape.
- Ne jamais cocher une fonction simplement parce qu'elle est installée.

Progression globale : **101 / 101 tâches terminées**, soit **100 %**. Laboratoire Active Directory clos le 06 août 2026.

---

## 0. Cadrage et préparation

- [x] Confirmer le processeur, la RAM et la virtualisation.
- [x] Confirmer que VMware Workstation est installé.
- [x] Choisir définitivement le nom de l'entreprise fictive.
- [x] Choisir définitivement le domaine du lab.
- [x] Créer une convention de nommage.
- [x] Télécharger l'ISO officielle de Windows Server.
- [ ] Télécharger ou préparer l'ISO officielle de Windows Client.
- [x] Stocker les ISO sur `E:` pour préserver le SSD.
- [x] Identifier le réseau NAT et la passerelle VMware.
- [x] Finaliser le plan d'adressage IP.
- [x] Vérifier que `C:` possède au moins 80 Go libres.
- [x] Créer le dossier destiné aux VM sur `C:`.

**Validation de phase :**

- [x] Le nom de domaine, le réseau, les VM et les ressources sont documentés avant installation.

## 1. Création de `DC01`

- [x] Créer une VM avec 2 vCPU, 4 Go de RAM et un disque extensible de 40 Go.
- [x] Installer Windows Server avec interface graphique.
- [x] Installer les mises à jour disponibles.
- [x] Installer VMware Tools.
- [x] Renommer le serveur `DC01`.
- [x] Configurer une adresse IP fixe adaptée au réseau NAT.
- [x] Configurer temporairement le DNS avant la promotion.
- [x] Vérifier l'heure et le fuseau horaire.
- [x] Vérifier l'espace restant sur `C:`.
- [x] Prendre un instantané propre avant AD DS.

**Validation de phase :**

- [x] `DC01` démarre, communique sur le réseau et possède une configuration IP documentée.

## 2. Installation d'Active Directory

- [x] Installer le rôle AD DS et ses outils de gestion.
- [x] Promouvoir `DC01` comme premier contrôleur de domaine.
- [x] Redémarrer et ouvrir une session dans le domaine.
- [x] Vérifier le service AD DS.
- [x] Vérifier la zone DNS du domaine.
- [x] Vérifier les enregistrements DNS nécessaires à AD.
- [x] Vérifier les partages `SYSVOL` et `NETLOGON`.
- [x] Enregistrer les premières commandes de diagnostic.

**Validation de phase :**

- [x] Le domaine fonctionne sans erreur critique et `DC01` résout son propre nom.

## 3. Création de `CLIENT01`

- [x] Créer une VM avec 2 vCPU, 4 Go de RAM et un disque extensible de 64 Go.
- [x] Installer Windows Client.
- [x] Installer VMware Tools et les mises à jour.
- [x] Renommer la machine `CLIENT01`.
- [x] Configurer `DC01` comme serveur DNS du client.
- [x] Tester la résolution du nom de domaine.
- [x] Joindre `CLIENT01` au domaine.
- [x] Ouvrir une session avec un compte du domaine.
- [x] Vérifier l'espace restant sur `C:`.

**Validation de phase :**

- [x] `CLIENT01` apparaît dans Active Directory et accepte une connexion de domaine.

## 4. OU, utilisateurs et groupes

- [x] Créer les OU prévues dans la fiche projet.
- [x] Déplacer les objets dans les OU appropriées. *(CLIENT01 déplacé de CN=Computers vers OU=Postes,OU=Ordinateurs,OU=GTRtech, validé par `Get-ADComputer` : `CN=CLIENT01,OU=Postes,OU=Ordinateurs,OU=GTRtech,DC=gtrtech,DC=test`)*
- [x] Créer des utilisateurs fictifs pour chaque service.
- [x] Créer un compte administratif séparé du compte standard.
- [x] Créer les groupes métier globaux.
- [x] Créer les groupes locaux de domaine pour les permissions. *(4 groupes DL_* créés en section 6, avec les partages Finance/RH)*
- [x] Appliquer le modèle AGDLP. *(chaîne complète A-G-DL-P validée en section 6 : GG_* → DL_* → permissions NTFS)*
- [x] Tester l'activation, la désactivation et la réinitialisation d'un compte. *(compte de test `omar.alaoui`, OU Finance : désactivation validée en PowerShell `Disable-ADAccount` + `Get-ADUser` (`Enabled : False`) ; réactivation et reset de mot de passe avec obligation de changement à la prochaine connexion, validés manuellement via ADUC avec captures de confirmation — "L'objet Omar Alaoui a été activé", "Le mot de passe pour Omar Alaoui a été changé")*
- [x] Documenter le processus d'arrivée et de départ d'un employé. *(fiche `docs/03-identites-groupes-ou/03-PROCESSUS-ARRIVEE-DEPART.md` : onboarding, offboarding, suspension, reset — basée sur les tests réels du 25 juillet sur `omar.alaoui`)*

**Validation de phase :**

- [x] L'annuaire est organisé et les droits ne sont pas affectés directement aux utilisateurs. *(confirmé par la matrice de permissions AGDLP de la section 6 et par les incidents de la section 8, qui ont montré qu'aucune permission n'est jamais assignée directement à un compte)*

## 5. Stratégies de groupe

- [x] Créer une OU pilote pour les tests. *(`OU=Pilote-GPO,OU=GTRtech,DC=gtrtech,DC=test`, créée manuellement dans ADUC, protégée contre la suppression accidentelle ; `CLIENT01` temporairement déplacé dedans pour les tests)*
- [x] Créer une GPO de verrouillage de session. *(`GPO-Verrouillage-Session-Test`, liée à `Pilote-GPO`, paramètre « Ouverture de session interactive : limite d'inactivité de la machine » = 30 secondes ; effet réel confirmé par capture d'écran verrouillé automatiquement après une nouvelle ouverture de session)*
- [x] Créer une GPO de sécurité ou de pare-feu simple. *(`GPO-Autoriser-Ping-Test`, liée à `Pilote-GPO`, règle de trafic entrant personnalisée ICMPv4/Demande d'écho autorisée ; test avant/après depuis `DC01` : `ping CLIENT01` échoue (100% perte) avant la GPO, puis réussit (0% perte, 4/4 reçus) après `gpupdate /force`, capture d'écran à l'appui)*
- [x] Créer une GPO visible de démonstration. *(`GPO-Message-Connexion-Demo`, liée à `Pilote-GPO` : titre « Avertissement de sécurité — GTRtech » + contenu du message affiché avant l'ouverture de session, testée et confirmée visuellement sur `CLIENT01` après `gpupdate /force` et déconnexion complète)*
- [x] Tester `gpupdate` sur le client. *(`gpupdate /force` exécuté sur `CLIENT01`)*
- [x] Générer un rapport avec `gpresult`. *(équivalent graphique utilisé : `rsop.msc` en élevé sur `CLIENT01`, confirmant `GPO-Verrouillage-Session-Test` comme source appliquée — nécessite un compte administrateur local, ici `adm.youssef.idrissi` via élévation UAC)*
- [x] Vérifier le périmètre et le filtrage de chaque GPO. *(les 3 GPO liées uniquement à `Pilote-GPO`, filtrage de sécurité par défaut `Utilisateurs authentifiés`, vérifié via l'onglet Étendue de GPMC)*
- [x] Documenter une méthode de retour arrière. *(fiche `docs/04-strategies-groupe/01-METHODE-RETOUR-ARRIERE.md` : désactivation de lien, sauvegarde/restauration, suppression, et le cas particulier des paramètres « tatoués » nécessitant une correction locale via `secpol.msc`)*

**Validation de phase :**

- [x] Chaque GPO possède un objectif, une cible et une preuve d'application. *(3 GPO : verrouillage de session, autorisation du ping, bannière de connexion — toutes liées uniquement à `Pilote-GPO`, filtrage par défaut, preuves par capture d'écran ou test réseau avant/après)*

## 6. Partages et permissions

- [x] Créer au moins deux dossiers de service. *(`C:\Partages\Finance` et `C:\Partages\RH` sur `DC01` — simplification assumée en l'absence de serveur de fichiers dédié)*
- [x] Créer un groupe lecture et un groupe modification. *(4 groupes locaux de domaine créés dans `OU=Groupes` : `DL_PartageFinance_Modification`, `DL_PartageFinance_Lecture`, `DL_PartageRH_Modification`, `DL_PartageRH_Lecture`)*
- [x] Configurer les permissions NTFS. *(héritage désactivé sur les deux dossiers, groupes larges retirés, seuls `Administrateurs`/`SYSTEM` + les `DL_*` correspondants conservés — Modification pour les `DL_*_Modification`, Lecture et exécution pour les `DL_*_Lecture`)*
- [x] Configurer les permissions de partage. *(partage réseau créé sur les deux dossiers, `Tout le monde : Contrôle total` au niveau partage — restriction réelle laissée entièrement à NTFS, pratique standard)*
- [x] Attribuer les accès via AGDLP. *(`GG_Finance` → `DL_PartageFinance_Modification` ; `GG_Direction` → `DL_PartageFinance_Lecture` ; `GG_RH` → `DL_PartageRH_Modification` ; `GG_Direction` → `DL_PartageRH_Lecture` — chaîne AGDLP complète, compte → GG → DL → permission)*
- [x] Tester un accès autorisé. *(`omar.alaoui` sur `\\DC01\Finance` : création et enregistrement d'un fichier réussis, via `DL_PartageFinance_Modification`)*
- [x] Tester un accès refusé. *(`imane.tazi` sur `\\DC01\Finance` : accès refusé confirmé, aucune appartenance aux `DL_PartageFinance_*`)*
- [x] Documenter la matrice des permissions. *(fiche `docs/05-partages-permissions/01-MATRICE-PERMISSIONS.md` : groupes DL, matrice finale par utilisateur, preuves de test)*

**Validation de phase :**

- [x] Les résultats correspondent exactement à la matrice des permissions. *(accès autorisé et accès refusé testés et conformes à la matrice documentée)*

## 7. PowerShell et sécurité

- [x] Créer plusieurs utilisateurs depuis un CSV fictif. *(script `active-directory/scripts/Import-Utilisateurs.ps1`, CSV sans mot de passe — mot de passe temporaire généré en mémoire par le script ; 3 comptes créés : `karim.ziani` (Informatique), `nadia.berrada` (Ventes), `hicham.fassi` (Finance), chacun rattaché à son groupe `GG_*`)*
- [x] Exporter un inventaire des utilisateurs et groupes. *(script `active-directory/scripts/Export-Inventaire.ps1`, exécuté avec succès sur `DC01` — deux CSV datés générés dans `C:\Scripts` : utilisateurs avec statut actif/désactivé et emplacement, groupes avec étendue et membres)*
- [x] Gérer les erreurs dans les scripts. *(bloc try/catch dans `Import-Utilisateurs.ps1` : détection des doublons avant création, capture et affichage des erreurs sans interrompre le traitement des autres utilisateurs du lot)*
- [x] Vérifier qu'aucun secret n'est présent dans les fichiers. *(recherche par motif sur tout le dépôt — scripts, CSV, documentation, journal — aucun mot de passe ni token trouvé ; conforme au choix de conception du script d'import, mot de passe généré en mémoire, jamais écrit sur disque)*
- [x] Séparer les comptes standards et administratifs. *(acquis depuis la création d'`adm.youssef.idrissi`, OU `Comptes-Admin` dédiée, jamais utilisé comme compte de connexion quotidien — reconfirmé par la répartition des nouveaux comptes du CSV, tous standards)*
- [x] Activer une politique d'audit adaptée au lab. *(GPO dédiée `GPO-Audit-Securite-DC`, liée à `OU=Domain Controllers` — 4 sous-catégories Réussite + Échec : « Auditer l'ouverture de session », « Auditer la gestion des comptes d'utilisateur », « Auditer la gestion des groupes de sécurité », « Auditer le service d'authentification Kerberos ». `gpupdate /force` appliqué sur `DC01`. Débloque les futures détections SIEM : 4771/4768 (connexion Kerberos échouée/réussie), 4720 (création compte), 4728/4732 (ajout à un groupe))*
- [x] Examiner les journaux de connexion. *(test réel sur `imane.tazi` avec mauvais mot de passe volontaire depuis `CLIENT01` : événement 4771 confirmé sur `DC01` — compte `imane.tazi`, code d'échec `0x18`, adresse source `192.168.84.132`, horodaté ; connexions réussies confirmées via 4768/4624)*
- [x] Vérifier les membres des groupes privilégiés. *(`Admins du domaine` et `Administrateurs de l'entreprise` vérifiés dans ADUC : uniquement `Administrateur` (compte intégré) et `adm.youssef.idrissi`, aucun ajout suspect)*
- [x] Documenter cinq risques et leurs protections. *(fiche `docs/06-securite-scripts/01-CINQ-RISQUES.md` : GPO par défaut modifiée par erreur, absence de verrouillage de compte, compte admin non séparé, mot de passe en clair, paramètres tatoués — tous les cinq réellement rencontrés/testés dans ce lab)*

**Validation de phase :**

- [x] Les scripts sont reproductibles et les mesures de sécurité sont démontrées. *(2 scripts fonctionnels dans `active-directory/scripts/`, audit AD actif et prouvé par test réel, groupes privilégiés vérifiés, 5 risques documentés avec preuves)*

## 8. Dépannage et portfolio

- [x] Diagnostiquer une mauvaise configuration DNS simulée. *(DNS de CLIENT01 basculé vers une IP invalide, symptômes confirmés par nslookup/gpupdate/ping, cause confirmée par ipconfig /all, corrigé et revalidé — fiche `07-depannage-portfolio/01-FICHE-INCIDENT-DNS.md`)*
- [x] Diagnostiquer une GPO non appliquée. *(GPO-Autoriser-Ping-Test : deux causes cumulées — filtrage de sécurité cassé puis CLIENT01 hors de l'OU liée — diagnostiquées via rsop.msc, corrigées, ping revalidé à 0 % de perte — fiche `02-FICHE-INCIDENT-GPO.md`)*
- [x] Diagnostiquer un refus d'accès à un partage. *(hicham.fassi retiré de GG_Finance, incident secondaire réel de suppression de compte sans corbeille AD activée, puis piège du jeton non rafraîchi après une reconnexion incomplète — accès en écriture revalidé sur \\DC01\Finance — fiche `03-FICHE-INCIDENT-PARTAGE.md`)*
- [x] Rédiger trois fiches d'incident. *(les 3 fiches ci-dessus, structurées symptôme → diagnostic → cause racine → correction → prévention)*
- [x] Nettoyer les captures de toute information sensible. *(14 captures de la session copiées et nommées dans `assets/captures/active-directory/` ; aucune information sensible trouvée — environnement fictif, IP privées)*
- [x] Mettre à jour le schéma final. *(`documentation/02-architectures/SCHEMA-INTERACTIF.html` : 4 nouveaux nœuds — GPO, Partages/AGDLP, PowerShell/audit, Dépannage — Phase 1 passée à 100 %, validé sans erreur)*
- [x] Ajouter les scripts commentés au projet. *(scripts déjà commentés, `active-directory/scripts/README.md` ajouté pour les présenter)*
- [x] Écrire un bilan des compétences acquises. *(`07-depannage-portfolio/04-BILAN-COMPETENCES.md`)*
- [x] Préparer une présentation du projet en deux minutes. *(`07-depannage-portfolio/05-PRESENTATION-2MIN-ET-CV.md`)*
- [x] Adapter la phrase du projet pour le CV. *(deux versions dans le même fichier que la présentation)*

**Validation finale :**

- [x] Une autre personne peut comprendre et reproduire le laboratoire avec la documentation. *(guide de reproduction, fiches d'incident et journal détaillé disponibles)*
- [x] Toutes les compétences annoncées sur le CV ont été réellement testées. *(bilan de compétences rédigé exclusivement à partir de manipulations réellement effectuées et documentées)*

---

## Extensions facultatives

Ces tâches ne bloquent pas la réussite du projet principal :

- [ ] Ajouter `DC02` lorsque le stockage le permet.
- [ ] Tester la réplication entre les deux DC.
- [ ] Identifier et déplacer un rôle FSMO dans un exercice contrôlé.
- [ ] Ajouter DHCP.
- [ ] Étudier Windows LAPS.
- [ ] Tester une sauvegarde de l'état du système.
- [ ] Réaliser un exercice de restauration.
- [ ] Centraliser certains événements Windows.

## Journal rapide

| Date | Tâche | Résultat | Problème rencontré | Solution/prochaine action |
|---|---|---|---|---|
| 2026-07-14 | Inventaire du PC | Matériel compatible | SSD limité | Deux VM initiales et contrôle du stockage |
| 2026-07-14 | ISO Windows Server | ISO française de 7,616 Go trouvée sur `E:` ; SHA-256 calculé | Empreinte officielle exacte non trouvée publiquement | Conserver l'empreinte et utiliser l'ISO téléchargée depuis Microsoft |
| 2026-07-14 | Réseau VMnet8 | Réseau `192.168.84.0/24`, passerelle `.2`, DHCP `.128–.254` | Aucun | Réserver `.10` à `DC01` et `.11` à un futur `DC02` |
| 2026-07-14 | Dossier des VM | `C:\VMs\ActiveDirectory\DC01` présent ; 84,4 Go libres sur `C:` | Aucun | Conserver les VM hors du dépôt Git |
| 2026-07-14 | Création de `DC01` | 2 vCPU, 4 Go RAM, UEFI, NVMe 40 Go extensible, NAT, ISO française | Connexion automatique du lecteur ISO à confirmer | Démarrer seulement après ce contrôle |
| 2026-07-14 | Installation Windows Server | Bureau et Gestionnaire de serveur affichés | La VM occupe déjà 21,83 Go | Installer VMware Tools puis surveiller `C:` (62 Go libres) |
| 2026-07-14 | VMware Tools | Installation terminée et redémarrage demandé | L'ISO Windows Server avait d'abord été relancée par erreur, sans poursuivre | Vérifier les Tools puis renommer Windows en `DC01` |
| 2026-07-14 | Renommage du serveur | Le Gestionnaire de serveur affiche `DC01` | Aucun | Configurer ensuite l'IP statique `192.168.84.10` |
| 2026-07-14 | IP statique de `DC01` | `.10/24`, passerelle et DNS temporaire `.2` ; tests réseau et DNS réussis | Aucun | Installer les mises à jour puis remplacer le DNS après AD DS |
| 2026-07-14 | Mises à jour serveur | Cycle Windows Update terminé | `C:` est descendu à 55,5 Go libres | Créer un seul instantané à froid avant AD DS |
| 2026-07-14 | Instantané avant AD DS | `DC01-avant-ADDS` créé VM éteinte | Un instantané peut grossir avec le temps | Le conserver temporairement comme point de retour |
| 2026-07-14 | Installation du rôle AD DS | Rôle et outils installés ; assistant de promotion ouvert | Confusion évitée avec AD LDS | Créer une nouvelle forêt puis utiliser le nom définitif choisi avant promotion |
| 2026-07-14 | Nom de l'entreprise | Nom choisi : `GTRtech`, domaine : `gtrtech.test`, NetBIOS prévu : `GTRTECH` | Ancien nom AtlasTech abandonné avant promotion | Utiliser uniquement le nouveau nom |
| 2026-07-14 | Promotion de `DC01` | Nouvelle forêt `gtrtech.test` créée ; connexion `GTRTECH\Administrateur` réussie | Avertissement DNS parent attendu | Vérifier services, DNS, SYSVOL et NETLOGON |
| 2026-07-14 | Contrôles AD DS | NTDS, DNS, Netlogon et KDC actifs ; forêt/domaine 2025 ; SYSVOL et NETLOGON présents | Résultat SRV LDAP encore à confirmer | Tester les enregistrements DNS et les redirecteurs |
| 2026-07-14 | Contrôles DNS | A `DC01 → .10`, SRV LDAP port 389 et résolution Internet réussis via DNS local | Aucun | Utiliser `.10` comme DNS client et ajouter `.2` comme redirecteur |
| 2026-07-15 | Diagnostic final de `DC01` | `dcdiag /q` et test DNS annoncés sans erreur | `C:` n'a plus que 35,6 Go libres avec la VM active | Reporter `CLIENT01` et commencer la structure logique AD |
| 2026-07-15 | Structure des OU | Arborescence GTRtech créée ; `DC01` reste dans Domain Controllers | Protection à confirmer par PowerShell | Créer un premier utilisateur fictif manuellement |
| 2026-07-15 | Premier utilisateur | `youssef.idrissi@gtrtech.test` créé dans Informatique avec changement de mot de passe imposé | Premier mot de passe refusé par la complexité, puis corrigé | Vérifier les attributs et créer les autres services |
| 2026-07-15 | Utilisateurs des services | 5 comptes actifs, bons UPN et bonnes OU | Aucun | Créer les groupes globaux métier et appliquer AGDLP |
| 2026-07-21 | Groupes globaux métier | 5 groupes `GG_*` créés (Global, Security) dans l'OU Groupes ; chaque utilisateur ajouté au groupe de son service, validé par `Get-ADGroupMember` (1 membre par groupe, OU correspondante confirmée) | Aucun | Créer un compte administrateur séparé, puis créer et joindre `CLIENT01` |
| 2026-07-21 | Compte administrateur séparé | `adm.youssef.idrissi` créé dans l'OU Comptes-Admin, ajouté au groupe intégré `Admins du domaine`, validé par `Get-ADUser -Properties MemberOf` | Premier mot de passe refusé (contenait `Adm`, présent dans le nom complet) ; `Domain Admins` introuvable en PowerShell car le groupe intégré est traduit en français (`Admins du domaine`) sur ce DC | Créer `CLIENT01` et le joindre au domaine |
| 2026-07-22 | Création de `CLIENT01` | VM créée dans VMware (`C:\VMs\ActiveDirectory\CLIENT01`, 2 vCPU, 4 Go RAM, disque NVMe 64 Go, réseau NAT/VMnet8, UEFI + Secure Boot, vTPM chiffré) ; Windows 11 Pro installé (ISO English International, aucune version française disponible) ; nom `CLIENT01` fixé pendant l'OOBE ; compte local `labadmin` créé via le contournement « Set up for work or school → Domain join instead » ; VMware Tools installé et validé | Plantage VMware au premier démarrage (`Erreur irrécupérable : svga`, `vkrSwapchain.c:371`, bug Vulkan connu) ; RAM hôte à 93 % avec `DC01`+`SIEM01` actifs en simultané | Éteindre `SIEM01` pendant les manipulations `CLIENT01` ; désactiver l'accélération 3D dans les paramètres d'affichage de la VM ; terminer les mises à jour Windows, puis configurer le DNS vers `DC01` et joindre le domaine |
| 2026-07-22 | Jonction de `CLIENT01` au domaine | Mises à jour Windows terminées ; DNS de `CLIENT01` basculé manuellement vers `192.168.84.10` (IP en DHCP conservée) ; résolution validée par `nslookup gtrtech.test` et `nslookup dc01.gtrtech.test` ; jonction réussie via `sysdm.cpl` avec `GTRTECH\adm.youssef.idrissi` ; première ouverture de session réussie avec le compte de domaine `youssef.idrissi` ; objet ordinateur confirmé par `Get-ADComputer -Identity CLIENT01` (`CN=CLIENT01,CN=Computers,DC=gtrtech,DC=test`, OS `Windows 11 Pro`) ; espace disque `C:` validé par `Get-Volume` (35,91 Go libres sur 62,95 Go) | Premier essai de jonction refusé : « The user's password must be changed before signing in » — le compte `adm.youssef.idrissi` avait le flag « doit changer le mot de passe à la prochaine connexion » actif, incompatible avec l'authentification Kerberos nécessaire à la jonction | Réinitialiser le mot de passe du compte via ADUC en décochant ce flag, avant de relancer la jonction. Phase 3 (`CLIENT01`) entièrement validée ; passer à l'installation groupée de Sysmon sur `DC01` et `CLIENT01` |
| 2026-07-25 | Déplacement de `CLIENT01` vers son OU | `CLIENT01` déplacé du conteneur par défaut `CN=Computers` vers `OU=Postes,OU=Ordinateurs,OU=GTRtech,DC=gtrtech,DC=test` via `Move-ADObject` ; nouvel emplacement confirmé par `Get-ADComputer -Identity CLIENT01` : `CN=CLIENT01,OU=Postes,OU=Ordinateurs,OU=GTRtech,DC=gtrtech,DC=test` | Aucun | Section 4 : il reste à tester activation/désactivation/réinitialisation d'un compte et à documenter le processus arrivée/départ |
| 2026-07-25 | Test activation/désactivation/reset sur `omar.alaoui` (Finance) | Désactivation en PowerShell (`Disable-ADAccount`) confirmée par `Get-ADUser -Properties Enabled` (`Enabled : False`) ; réactivation manuelle via ADUC (clic droit → Activer le compte), confirmée par la boîte de dialogue "L'objet Omar Alaoui a été activé" ; réinitialisation manuelle du mot de passe via ADUC (clic droit → Réinitialiser le mot de passe, case "changement à la prochaine connexion" cochée), confirmée par "Le mot de passe pour Omar Alaoui a été changé" | Aucun | Documenter le processus arrivée/départ d'un employé (dernière tâche non bloquante de la section 4) |
| 2026-07-25 | Documentation arrivée/départ | Fiche `docs/03-identites-groupes-ou/03-PROCESSUS-ARRIVEE-DEPART.md` rédigée : onboarding (création, groupe, changement de mot de passe forcé), offboarding (désactivation immédiate, jamais de suppression directe, quarantaine `Objets-Desactives`, rétention avant suppression), suspension temporaire, reset mot de passe — basée sur les preuves réelles d'`omar.alaoui` | Le cas "déplacement vers Objets-Desactives + suppression après rétention" n'a pas été testé physiquement (pas de départ simulé jusqu'au bout) — seule la procédure est documentée | Section 4 : il reste les groupes locaux de domaine `DL_*` et l'AGDLP complet (phase 6, avec les partages) ; la section reste ouverte en attendant ces deux points et sa validation de phase globale |
| 2026-07-25 | Début section 5 : OU pilote et première GPO de verrouillage | `OU=Pilote-GPO` créée manuellement dans ADUC ; `CLIENT01` déplacé dedans par glisser-déposer (confirmation AD standard acceptée) ; GPO `GPO-Verrouillage-Session-Test` créée et liée via GPMC, paramètre « Ouverture de session interactive : limite d'inactivité de la machine » réglé à 30 secondes ; `gpupdate /force` exécuté sur `CLIENT01` | (1) `rsop.msc` a d'abord échoué avec le compte de domaine standard (« insufficient permissions », nécessite un compte administrateur local) — résolu en relançant une invite de commandes en administrateur avec `GTRTECH\adm.youssef.idrissi`, puis `rsop.msc` depuis cette fenêtre élevée. (2) L'assistant « Résultats de stratégie de groupe » de GPMC (interrogation à distance depuis `DC01`) a échoué avec « Le serveur RPC n'est pas disponible » — cause probable : règles de pare-feu WMI entrantes désactivées par défaut sur `CLIENT01` (activées manuellement, groupe « Instrumentation de gestion Windows (WMI) », 3 règles), mais l'échec RPC a persisté ; contournement retenu : vérification en local sur `CLIENT01` via `rsop.msc` élevé plutôt que la requête distante depuis `DC01`. (3) Premier test d'inactivité sans effet : le paramètre n'a pas été repris par la session déjà ouverte au moment du `gpupdate` — ce paramètre n'est lu par Windows qu'à l'ouverture de session, pas dynamiquement | Déconnexion/reconnexion sur `CLIENT01` effectuée, puis nouveau test d'inactivité 30s : verrouillage automatique confirmé par capture d'écran horodatée (17:02, 25 juillet). Prochaine étape : remettre `CLIENT01` dans `OU=Postes`, puis créer la GPO de sécurité/pare-feu et la GPO de démonstration |
| 2026-07-25 | Retour de `CLIENT01` dans `OU=Postes` | Fin des tests sur l'OU pilote ; `CLIENT01` redéplacé via `Move-ADObject` de `OU=Pilote-GPO` vers `OU=Postes,OU=Ordinateurs,OU=GTRtech,DC=gtrtech,DC=test`, confirmé par `Get-ADComputer` | Aucun | Créer la GPO de sécurité/pare-feu simple et la GPO de démonstration visible, sur `Pilote-GPO` |
| 2026-07-25 | GPO de pare-feu (autoriser le ping) | `CLIENT01` remis temporairement dans `Pilote-GPO` ; test de référence `ping CLIENT01` depuis `DC01` : échec, perte 100% (comportement par défaut, ICMP entrant bloqué) ; GPO `GPO-Autoriser-Ping-Test` créée et liée à `Pilote-GPO` via GPMC, règle de trafic entrant personnalisée (ICMPv4, Demande d'écho, Autoriser) ; `gpupdate /force` sur `CLIENT01` ; nouveau `ping CLIENT01` depuis `DC01` : succès, 4/4 reçus, 0% perte | Aucun cette fois — contrairement à la GPO de verrouillage de session, ce paramètre de pare-feu s'applique immédiatement après `gpupdate /force`, sans nécessiter de déconnexion/reconnexion | Remettre `CLIENT01` dans `OU=Postes` ; créer la GPO de démonstration visible ; vérifier le périmètre/filtrage des GPO ; documenter une méthode de retour arrière |
| 2026-07-25 | Retour de `CLIENT01` dans `OU=Postes` (après test pare-feu) | `CLIENT01` redéplacé de `OU=Pilote-GPO` vers `OU=Postes,OU=Ordinateurs,OU=GTRtech,DC=gtrtech,DC=test` | Aucun | Créer la GPO de démonstration visible sur `Pilote-GPO` |
| 2026-07-26 | Piège du « tatouage » des paramètres de sécurité (Security Options) | Après désactivation du lien de `GPO-Verrouillage-Session-Test` et retour de `CLIENT01` dans `OU=Postes`, le verrouillage à 30s persistait malgré `gpupdate /force` et un redémarrage complet | Les paramètres de la catégorie « Options de sécurité » (Security Options) sont « tatoués » (*tattooed*) : contrairement aux Modèles d'administration, ils restent gravés dans la base de sécurité locale même après désactivation/suppression de la GPO qui les a définis — comportement documenté de Microsoft, pas un bug | Correction manuelle en local sur `CLIENT01`, via `secpol.msc` (Stratégie de sécurité locale) lancé en administrateur (`adm.youssef.idrissi`) : remise à `0` (valeur par défaut, fonctionnalité désactivée) de « Ouverture de session interactive : limite d'inactivité de la machine ». Vérifié : plus de verrouillage automatique. Point à retenir pour la section 8 (dépannage) |
| 2026-07-26 | GPO de démonstration (bannière de connexion) | `CLIENT01` remis dans `Pilote-GPO` ; GPO `GPO-Message-Connexion-Demo` créée et liée via GPMC ; « Ouverture de session interactive : titre du message... » = `Avertissement de sécurité — GTRtech` ; « Ouverture de session interactive : contenu du message... » = `Accès réservé au personnel autorisé de GTRtech. Toute activité est susceptible d'être surveillée.` ; `gpupdate /force` puis déconnexion complète sur `CLIENT01` : bannière confirmée visuellement avant l'écran de mot de passe | Confusion initiale sur le nom exact du deuxième paramètre (« contenu du message », pas juste « message ») | Remettre `CLIENT01` dans `OU=Postes` ; il reste : vérifier le périmètre/filtrage des GPO, documenter une méthode de retour arrière |
| 2026-07-26 | Retour final de `CLIENT01` dans `OU=Postes` | Fin des tests des 3 GPO pilote ; `CLIENT01` redéplacé de `OU=Pilote-GPO` vers `OU=Postes,OU=Ordinateurs,OU=GTRtech,DC=gtrtech,DC=test` | Aucun | Vérifier le périmètre/filtrage de chaque GPO, documenter une méthode de retour arrière |
| 2026-07-26 | Section 7 (PowerShell et sécurité), en cours | Script `Import-Utilisateurs.ps1` exécuté avec succès (3 comptes créés depuis CSV sans mot de passe, mot de passe temporaire généré en mémoire) ; script `Export-Inventaire.ps1` exécuté avec succès (2 CSV datés générés) ; vérification d'absence de secrets sur tout le dépôt : rien trouvé ; séparation comptes standards/admin reconfirmée | Aucun | GPO `GPO-Audit-Securite-DC` en cours de création (liée à `Domain Controllers`, 3 sous-catégories d'audit avancé à activer : ouverture de session, gestion des comptes, gestion des groupes) — instructions données, **complétion non confirmée**, à vérifier/terminer à la reprise |
| 2026-07-27 | GPO d'audit finalisée | `GPO-Audit-Securite-DC` confirmée complète : les 3 sous-catégories (ouverture de session, gestion des comptes d'utilisateur, gestion des groupes de sécurité) réglées sur Réussite + Échec, `gpupdate /force` exécuté sur `DC01` | Aucun | Examiner les journaux de connexion, vérifier les membres des groupes privilégiés, documenter 5 risques et leurs protections |
| 2026-07-27 | Correction : audit modifié par erreur dans `Default Domain Controllers Policy` | En cherchant à ajouter la 4ᵉ sous-catégorie manquante (« Connexion de compte » / Kerberos, nécessaire pour capter les échecs 4771 sur un compte de domaine — les 3 premières sous-catégories ne les couvrent pas), découverte que les 3 réglages précédents avaient été faits par erreur directement dans `Default Domain Controllers Policy` au lieu d'une GPO dédiée | Ne jamais modifier `Default Domain Controllers Policy` ni `Default Domain Policy` directement — règle de base en administration AD, elles doivent rester un état de référence stable ; toute personnalisation passe par une GPO séparée | Les 3 réglages annulés (remis à « Non défini ») dans `Default Domain Controllers Policy` ; vraie GPO dédiée `GPO-Audit-Securite-DC` créée et liée à `Domain Controllers`, avec les 4 sous-catégories correctement configurées cette fois (dont Kerberos). Bon exemple concret à garder pour la tâche « documenter cinq risques » |
| 2026-08-06 | Section 8 : incident DNS | DNS de `CLIENT01` basculé volontairement vers une IP invalide (`192.168.84.99`) ; symptômes confirmés (`nslookup` timeout, `gpupdate /force` en échec, `ping dc01.gtrtech.test` sans résolution) ; cause confirmée par `ipconfig /all` | Aucun | Correction via `ncpa.cpl` (GUI) + `ipconfig /flushdns` ; revalidation complète (`nslookup`, `ping` 0 % perte, `gpupdate /force` réussi). Fiche `07-depannage-portfolio/01-FICHE-INCIDENT-DNS.md` |
| 2026-08-06 | Section 8 : incident GPO | `GPO-Autoriser-Ping-Test` ne s'appliquait plus à `CLIENT01` (`ping` en échec) | Deux causes cumulées découvertes successivement via `rsop.msc` (ouvert avec le compte admin en session directe, pas en `runas` croisé) : (1) filtrage de sécurité remplacé par un groupe non pertinent (`GG_Finance` au lieu de `Utilisateurs authentifiés`) — la GPO disparaît alors complètement du rapport RSoP au lieu d'apparaître « Refusée » ; (2) `CLIENT01` de retour dans `OU=Postes`, hors du périmètre de la GPO liée à `OU=Pilote-GPO` | Filtrage de sécurité corrigé, `CLIENT01` redéplacé dans `Pilote-GPO`, `gpupdate /force`, GPO réapparue en « Applied » dans RSoP, `ping` revalidé (0 % perte). Fiche `02-FICHE-INCIDENT-GPO.md` |
| 2026-08-06 | Section 8 : incident partage + suppression accidentelle de compte | `hicham.fassi` retiré de `GG_Finance` : accès en écriture à `\\DC01\Finance` refusé comme attendu. Suppression accidentelle du compte `hicham.fassi` en cours de manipulation | Corbeille AD jamais activée sur ce domaine (`Get-ADOptionalFeature` : `EnabledScopes` vide) — `Restore-ADObject` refuse (« Opération de modification non autorisée »). Compte recréé manuellement (`New-ADUser`), testant enfin en conditions réelles la procédure jusque-là seulement théorique (`03-PROCESSUS-ARRIVEE-DEPART.md`). Après réintégration dans `GG_Finance`, l'accès restait refusé malgré une reconnexion apparente : `whoami /groups` ne montrait aucun groupe de domaine — reconnexion incomplète (pas une vraie déconnexion via l'écran de verrouillage Windows) | Déconnexion complète (menu Démarrer) puis réauthentification ; `whoami /groups` confirme `GTRTECH\GG_Finance` ; fichier créé avec succès dans `\\DC01\Finance`. Fiche `03-FICHE-INCIDENT-PARTAGE.md`. **Action de prévention identifiée et non appliquée : activer la corbeille AD** (`Enable-ADOptionalFeature -Identity 'Recycle Bin Feature' -Scope ForestOrConfigurationSet`) |
| 2026-08-06 | Clôture complète du laboratoire Active Directory | Section 8 entièrement close : 3 fiches d'incident, captures nettoyées et classées, schéma interactif mis à jour (4 nouveaux nœuds, Phase 1 à 100 %), scripts documentés (`scripts/README.md`), bilan de compétences, présentation 2 minutes et phrase CV rédigés | Aucun | Progression AD : **101/101 (100 %)**. Laboratoire AD déclaré clos ; passage prévu à la Phase 2/4 (SIEM — dashboards et détection), puis ajout de TheHive et d'un outil SOAR léger pour compléter le SOC |
|  |  |  |  |  |
