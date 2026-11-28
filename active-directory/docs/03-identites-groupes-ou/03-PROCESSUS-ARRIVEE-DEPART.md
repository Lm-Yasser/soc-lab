# Processus d'arrivée et de départ d'un employé

## 1. Pourquoi documenter ce processus

Dans un vrai SOC ou une vraie équipe IT, la gestion des comptes n'est jamais improvisée. Un audit de sécurité (ou un incident) pose toujours la même question : *« qui avait accès à quoi, quand, et pourquoi ? »*. Sans procédure écrite, chaque admin gère les arrivées et les départs différemment, ce qui crée des comptes orphelins, des accès oubliés, ou des suppressions précipitées qui effacent des preuves utiles.

Ce document formalise ce que ce lab a réellement testé sur le compte fictif `omar.alaoui` (OU Finance) le 25 juillet 2026, et généralise la procédure pour tout futur utilisateur de GTRtech.

## 2. Processus d'arrivée (onboarding)

| Étape | Action | Commande / emplacement |
|---|---|---|
| 1 | Créer le compte dans l'OU du service concerné | `New-ADUser` dans `OU=<Service>,OU=Utilisateurs,OU=GTRtech,DC=gtrtech,DC=test` |
| 2 | Définir un mot de passe temporaire conforme à la politique de complexité | paramètre `-AccountPassword` de `New-ADUser`, ou ADUC |
| 3 | Forcer le changement de mot de passe à la première connexion | `-ChangePasswordAtLogon $true`, ou case à cocher dans ADUC |
| 4 | Rattacher le compte au groupe global de son service | `Add-ADGroupMember -Identity GG_<Service> -Members <SamAccountName>` |
| 5 | Vérifier l'appartenance et l'OU | `Get-ADUser -Identity <compte> -Properties MemberOf` |
| 6 | Ne jamais attribuer de permission directement à l'utilisateur | voir `02-GROUPES-AGDLP.md` — le rôle passe toujours par le groupe |

C'est exactement la méthode déjà appliquée pour les 5 comptes fictifs du lab (`youssef.idrissi`, `amina.elmansouri`, `salma.bennani`, `omar.alaoui`, `imane.tazi`), chacun créé dans l'OU de son service et rattaché au groupe `GG_*` correspondant, validé par `Get-ADGroupMember`.

## 3. Processus de départ (offboarding)

Le principe central : **on ne supprime jamais un compte immédiatement**. La suppression est un acte définitif et irréversible qui casse potentiellement des références (propriétaire de fichiers, historiques, appartenances), et qui efface toute preuve utile en cas d'enquête interne.

| Étape | Action | Commande / emplacement | Objectif |
|---|---|---|---|
| 1 | Désactiver immédiatement le compte | `Disable-ADAccount -Identity <compte>` ou clic droit → « Désactiver le compte » dans ADUC | Couper tout accès sans supprimer l'objet |
| 2 | Vérifier la désactivation | `Get-ADUser -Identity <compte> -Properties Enabled` (doit renvoyer `Enabled : False`) | Preuve auditable |
| 3 | Documenter le motif et la date de départ | fiche de suivi (hors AD, ex. ce journal) | Traçabilité |
| 4 | Déplacer l'objet vers l'OU de quarantaine `Objets-Desactives` | `Move-ADObject` | Isoler visuellement les comptes inactifs du reste de l'annuaire |
| 5 | Retirer des groupes sensibles si nécessaire (cas spécifique) | `Remove-ADGroupMember` | Limiter le risque si le compte était dans un groupe à privilèges |
| 6 | Après une période de rétention définie (ex. 90 jours), suppression définitive | `Remove-ADUser`, décision documentée | Nettoyage final une fois le risque et le besoin d'audit écartés |

La durée de rétention avant suppression définitive est une décision organisationnelle, pas technique — elle doit être écrite noir sur blanc dans une vraie politique d'entreprise (ce lab la fixe arbitrairement à titre pédagogique, sans l'appliquer réellement faute de départ simulé jusqu'au bout).

## 4. Cas particulier : suspension temporaire (congé, absence longue)

Même mécanisme que le départ à l'étape 1 (`Disable-ADAccount`), mais sans déplacement d'OU ni retrait de groupe — le compte reste à sa place, simplement inutilisable, en attendant la réactivation au retour de l'employé (`Enable-ADAccount`).

## 5. Cas particulier : mot de passe oublié ou compte suspecté compromis

Réinitialisation immédiate, sans désactivation du compte :

```powershell
$nouveauMdp = Read-Host -AsSecureString "Nouveau mot de passe temporaire"
Set-ADAccountPassword -Identity <compte> -NewPassword $nouveauMdp -Reset
Set-ADUser -Identity <compte> -ChangePasswordAtLogon $true
```

`Read-Host -AsSecureString` évite que le mot de passe apparaisse en clair dans l'historique de commandes ou dans un script — bonne pratique à respecter systématiquement, y compris en lab.

## 6. Preuve réalisée dans ce lab (25 juillet 2026)

Sur le compte de test `omar.alaoui` (OU Finance) :

- désactivation via PowerShell (`Disable-ADAccount`), confirmée par `Get-ADUser -Properties Enabled` → `Enabled : False` ;
- réactivation manuelle via ADUC (clic droit → Activer le compte), confirmée par la boîte de dialogue « L'objet Omar Alaoui a été activé » ;
- réinitialisation manuelle du mot de passe via ADUC (clic droit → Réinitialiser le mot de passe, case « changement à la prochaine connexion » cochée), confirmée par « Le mot de passe pour Omar Alaoui a été changé ».

Ces trois preuves couvrent les cas 3 (suspension/réactivation) et 5 (reset) ci-dessus. Le cas 2 (déplacement vers `Objets-Desactives` et suppression après rétention) n'a pas été testé physiquement dans ce lab — seule la procédure est documentée ici, faute d'un vrai scénario de départ simulé jusqu'au bout.

## 7. Erreurs à éviter

- supprimer un compte le jour même du départ sans documentation ni délai ;
- réutiliser le compte AD d'un ancien employé pour un nouvel arrivant (créer un nouveau compte à la place) ;
- laisser un compte activé « au cas où » après un départ confirmé ;
- oublier de retirer un compte désactivé des groupes à privilèges élevés ;
- communiquer un mot de passe définitif par un canal non sécurisé — toujours utiliser le changement obligatoire à la prochaine connexion.
