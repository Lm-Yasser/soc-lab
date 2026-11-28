# Scripts PowerShell — Active Directory GTRtech

Deux scripts écrits et exécutés avec succès sur `DC01` en section 7 (PowerShell et sécurité). Aucun mot de passe n'est jamais écrit sur disque : les mots de passe temporaires sont générés en mémoire au moment de l'exécution.

## `Import-Utilisateurs.ps1`

Crée en masse des comptes utilisateurs à partir d'un CSV (`C:\Scripts\nouveaux-utilisateurs.csv`, colonnes `Prenom`, `Nom`, `Service`), sans jamais stocker de mot de passe dans un fichier :

- Mot de passe temporaire aléatoire (14 caractères, alphanumérique + symboles) généré en mémoire pour chaque compte, jamais écrit sur disque.
- Détection des doublons avant création (`Get-ADUser -Filter`) pour ne pas planter sur un compte déjà existant.
- Gestion d'erreurs par `try/catch` : une erreur sur un utilisateur n'interrompt pas le traitement du reste du lot.
- Rattachement automatique au groupe métier `GG_<Service>` correspondant.

Utilisé pour créer 3 comptes réels dans ce lab : `karim.ziani` (Informatique), `nadia.berrada` (Ventes), `hicham.fassi` (Finance).

## `Export-Inventaire.ps1`

Exporte un instantané daté de l'annuaire vers deux CSV (`C:\Scripts\inventaire-utilisateurs-<date>.csv` et `inventaire-groupes-<date>.csv`) :

- Utilisateurs : nom, identifiant, statut actif/désactivé, emplacement (OU).
- Groupes : nom, étendue, liste des membres.

Sert de trace auditable de l'état de l'annuaire à un instant donné — utile avant/après une modification importante (audit, revue de comptes).

## Exécution

```powershell
# Depuis une invite PowerShell élevée sur DC01
.\Import-Utilisateurs.ps1
.\Export-Inventaire.ps1
```

Les deux scripts supposent l'existence du dossier `C:\Scripts` sur `DC01` et, pour l'import, d'un fichier `nouveaux-utilisateurs.csv` avec les colonnes `Prenom,Nom,Service`.
