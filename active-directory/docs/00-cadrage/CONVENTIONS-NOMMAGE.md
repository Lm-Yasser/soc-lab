# Conventions de nommage GTRtech

## Objectif

Une convention rend les objets prévisibles, faciles à rechercher et compréhensibles par un autre administrateur.

| Objet | Convention | Exemple |
|---|---|---|
| Contrôleur de domaine | `DC` + numéro sur deux chiffres | `DC01` |
| Poste client | `CLIENT` + numéro sur deux chiffres | `CLIENT01` |
| Serveur membre | `SRV` + numéro sur deux chiffres | `SRV01` |
| Utilisateur standard | `prenom.nom` | `youssef.idrissi` |
| Compte administrateur nominatif | `adm.prenom.nom` | `adm.youssef.idrissi` |
| Compte de service | `svc.` + fonction courte | `svc.sauvegarde` |
| Groupe global métier | `GG_` + service/rôle | `GG_Informatique` |
| Groupe local de domaine | `DL_` + ressource + droit | `DL_PartageFinance_Modification` |
| GPO | `GPO-` + cible + objectif | `GPO-Postes-Verrouillage` |

## Règles

- utiliser des noms techniques sans accents ;
- éviter les espaces dans les identifiants de connexion et noms de groupes ;
- ne pas inclure un mot de passe ou une information confidentielle dans un nom ou une description ;
- garder les comptes administratifs séparés des comptes standards ;
- attribuer aux groupes un nom décrivant leur portée et leur fonction ;
- documenter toute exception.

Le nom affiché d'une personne peut garder les accents et espaces, mais son identifiant technique reste simple et prévisible.

