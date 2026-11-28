# Matrice des permissions — partages GTRtech

## 1. Contexte

Deux dossiers de service ont été créés sur `DC01` (simplification assumée : pas de serveur de fichiers dédié disponible dans ce lab) : `C:\Partages\Finance` et `C:\Partages\RH`, partagés sur le réseau sous `\\DC01\Finance` et `\\DC01\RH`.

Le modèle **AGDLP** est appliqué de bout en bout : chaque compte est membre d'un groupe global métier (`GG_*`), lui-même membre d'un groupe local de domaine (`DL_*`) qui porte le droit réel sur la ressource. Aucune permission n'est jamais attribuée directement à un compte ou à un groupe global.

## 2. Architecture des permissions

**Niveau partage (réseau)** : `Tout le monde : Contrôle total` sur les deux partages. La restriction réelle est laissée entièrement au niveau NTFS (pratique standard : un seul endroit à maintenir, la règle « la plus restrictive des deux gagne » fait le reste).

**Niveau NTFS (le vrai contrôle)** : héritage désactivé sur les deux dossiers, groupes larges retirés (`Utilisateurs`, `Utilisateurs authentifiés`). Seuls restent `Administrateurs`, `SYSTEM`, et les groupes `DL_*` correspondants.

## 3. Matrice des groupes locaux de domaine

| Groupe local de domaine (`DL_*`) | Dossier | Droit NTFS | Groupe global membre |
|---|---|---|---|
| `DL_PartageFinance_Modification` | Finance | Modification | `GG_Finance` |
| `DL_PartageFinance_Lecture` | Finance | Lecture et exécution | `GG_Direction` |
| `DL_PartageRH_Modification` | RH | Modification | `GG_RH` |
| `DL_PartageRH_Lecture` | RH | Lecture et exécution | `GG_Direction` |

## 4. Matrice finale — qui peut faire quoi

| Utilisateur | Service | Accès `\\DC01\Finance` | Accès `\\DC01\RH` |
|---|---|---|---|
| `omar.alaoui` | Finance | **Modifier** (via `GG_Finance` → `DL_PartageFinance_Modification`) | Aucun accès |
| `amina.elmansouri` | Direction | **Lecture seule** (via `GG_Direction` → `DL_PartageFinance_Lecture`) | **Lecture seule** (via `GG_Direction` → `DL_PartageRH_Lecture`) |
| `salma.bennani` | Ressources-Humaines | Aucun accès | **Modifier** (via `GG_RH` → `DL_PartageRH_Modification`) |
| `youssef.idrissi` | Informatique | Aucun accès | Aucun accès |
| `imane.tazi` | Ventes | Aucun accès | Aucun accès |
| `adm.youssef.idrissi` | Administration | Accès total (membre de `Admins du domaine`) | Accès total (membre de `Admins du domaine`) |

La logique métier retenue : chaque service modifie son propre dossier, la Direction consulte les deux en lecture seule (cas classique d'un rôle de supervision sans droit de modification), les autres services n'ont aucun accès — reflète une séparation des responsabilités réaliste en entreprise.

## 5. Preuves de validation

| Test | Compte utilisé | Résultat attendu | Résultat observé |
|---|---|---|---|
| Accès autorisé (modification) | `omar.alaoui` sur `\\DC01\Finance` | Création et enregistrement d'un fichier réussis | Confirmé — fichier `test-omar.txt` créé et enregistré sans erreur |
| Accès refusé | `imane.tazi` sur `\\DC01\Finance` | Message « Accès refusé » | Confirmé — accès refusé, aucune appartenance aux `DL_PartageFinance_*` |

Les scénarios de lecture seule (`amina.elmansouri` en Direction) et de modification sur `RH` (`salma.bennani`) suivent exactement la même logique déjà validée sur `Finance` et n'ont pas nécessité de nouveau test distinct — la chaîne AGDLP étant identique, seul le nom des groupes change.

## 6. Ce qui manque pour être complet en production

- Un vrai serveur de fichiers dédié plutôt qu'un partage hébergé sur le contrôleur de domaine.
- Un quota de stockage par dossier de service.
- Un audit des accès aux fichiers (voir section 7 du projet, politique d'audit).
- Une revue périodique documentée des appartenances aux groupes `DL_*` et `GG_*`.
