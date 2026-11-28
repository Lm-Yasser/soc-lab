# Fiche d'incident — Refus d'accès au partage `Finance`

**Date** : 06 août 2026
**Machine concernée** : `CLIENT01`
**Compte concerné** : `hicham.fassi` (Finance)
**Sévérité** : Élevée (utilisateur légitime bloqué dans son propre service)
**Statut** : Résolu

## Symptôme

`hicham.fassi`, retiré par erreur du groupe `GG_Finance`, ne peut plus créer ni modifier de fichiers dans `\\DC01\Finance` : *« You do not have permission to access \\DC01\Finance »*.

## Diagnostic

Vérification de l'appartenance aux groupes du compte via `whoami /groups` sur `CLIENT01` : `GTRTECH\GG_Finance` absent. Confirmation côté annuaire sur `DC01` que `hicham.fassi` n'appartient plus à `GG_Finance`, seul chemin vers `DL_PartageFinance_Modification` dans la chaîne AGDLP déjà validée en section 6 (aucune permission n'est jamais assignée directement à un utilisateur individuel sur le dossier).

## Incident secondaire rencontré en cours de manipulation

Suppression accidentelle du compte `hicham.fassi` dans l'annuaire pendant les tests. Vérification de la corbeille AD :

```powershell
Get-ADOptionalFeature -Filter 'Name -like "Recycle Bin Feature"' | Select-Object Name, EnabledScopes
```

`EnabledScopes` vide : la corbeille AD n'a jamais été activée sur ce domaine. `Restore-ADObject` échoue donc (*« Opération de modification non autorisée »*) — sans corbeille, un objet supprimé perd la majorité de ses attributs et ne peut pas être restauré proprement par ce cmdlet. Recréation manuelle du compte (`New-ADUser`, même OU Finance), ce qui a permis de tester en conditions réelles la procédure de recréation jusque-là seulement documentée en théorie dans `03-PROCESSUS-ARRIVEE-DEPART.md`.

## Deuxième couche de diagnostic : jeton non rafraîchi

Après réintégration de `hicham.fassi` dans `GG_Finance` (confirmée côté annuaire par `Get-ADGroupMember`), l'accès restait refusé malgré une déconnexion/reconnexion apparente. `whoami /groups` ne montrait alors **aucun groupe de domaine**, pas même `Domain Users` — signe que la reconnexion n'était pas une véritable nouvelle session interactive (probable bascule rapide/exécution sous une autre identité plutôt qu'une déconnexion complète). Une déconnexion complète via le menu Démarrer (« Se déconnecter », retour à l'écran de connexion Windows, puis nouvelle authentification) a permis d'obtenir un jeton correctement reconstruit, confirmé par `whoami /groups` puis par la création réussie du fichier `TEST Hicham` dans `\\DC01\Finance`.

## Cause racine

Trois causes cumulées et indépendantes : retrait légitime (simulé) de `GG_Finance` ; suppression accidentelle du compte sans corbeille AD activée ; jeton de session non reconstruit après une reconnexion incomplète (à distinguer d'une vraie déconnexion/reconnexion via l'écran de verrouillage Windows).

## Correction

1. Recréation du compte `hicham.fassi` (`New-ADUser`, OU Finance).
2. Réintégration dans `GG_Finance` (`Add-ADGroupMember`).
3. Déconnexion complète (menu Démarrer → Se déconnecter) et nouvelle authentification interactive sur `CLIENT01`.
4. Validation : `whoami /groups` confirme `GTRTECH\GG_Finance` ; création réussie d'un fichier dans `\\DC01\Finance`.

## Prévention

- Activer la corbeille AD (`Enable-ADOptionalFeature -Identity 'Recycle Bin Feature' -Scope ForestOrConfigurationSet`) serait la vraie mesure préventive contre une suppression accidentelle — identifiée ici comme un manque réel du lab, à corriger.
- Un changement de groupe ne prend effet qu'à la prochaine authentification Kerberos complète : toujours vérifier `whoami /groups` après une reconnexion avant de conclure à un problème de permissions NTFS/partage.
- Une reconnexion "rapide" (bascule d'utilisateur, exécution sous un autre compte) n'équivaut pas à une déconnexion complète et peut laisser un jeton incomplet — utiliser systématiquement "Se déconnecter" suivi d'une authentification à l'écran de verrouillage pour tout test de bout en bout.
