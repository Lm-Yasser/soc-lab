# Conception des unités d'organisation de GTRtech

## 1. Qu'est-ce qu'une OU ?

Une **Organizational Unit**, ou unité d'organisation, est un conteneur Active Directory permettant d'organiser des objets et surtout de :

- cibler des stratégies de groupe ;
- déléguer certaines tâches administratives ;
- séparer logiquement utilisateurs, postes, serveurs et comptes sensibles.

Une OU ressemble visuellement à un dossier, mais son objectif est administratif.

## 2. OU, groupe et dossier : différences

| Élément | Fonction |
|---|---|
| OU | organiser, appliquer des GPO, déléguer l'administration |
| Groupe | attribuer des rôles et permissions |
| Dossier de fichiers | stocker des fichiers |

Exemple : placer Sara dans l'OU Finance ne lui donne pas automatiquement accès au partage Finance. Elle devra aussi être membre d'un groupe possédant cette permission.

## 3. Conteneurs par défaut et OU

Après la création du domaine, Active Directory contient notamment :

```text
Builtin
Computers
Domain Controllers
Users
```

`Users` et `Computers` sont des conteneurs par défaut, pas des OU ordinaires. On ne peut pas leur lier des GPO comme à une OU. Nous créerons donc notre propre structure.

L'OU `Domain Controllers` est spéciale. `DC01` doit y rester ; nous ne le déplacerons pas.

## 4. Structure proposée

```text
gtrtech.test
├── Domain Controllers
│   └── DC01
└── GTRtech
    ├── Utilisateurs
    │   ├── Direction
    │   ├── Ressources-Humaines
    │   ├── Finance
    │   ├── Informatique
    │   └── Ventes
    ├── Ordinateurs
    │   ├── Postes
    │   └── Serveurs-Membres
    ├── Groupes
    ├── Comptes-Admin
    ├── Comptes-Service
    └── Objets-Desactives
```

## 5. Justification

- `Utilisateurs` sépare les personnes par besoin de GPO ou délégation.
- `Ordinateurs/Postes` recevra les GPO destinées aux postes clients.
- `Serveurs-Membres` contiendra les futurs serveurs non-DC.
- `Groupes` centralise les groupes métier et de permission.
- `Comptes-Admin` isole les comptes privilégiés des comptes quotidiens.
- `Comptes-Service` isole les identités utilisées par des services ou applications.
- `Objets-Desactives` sert de quarantaine administrative avant suppression, avec des règles restrictives à définir.

## 6. Protection contre la suppression accidentelle

Chaque OU créée doit cocher :

```text
Protéger le conteneur contre une suppression accidentelle
```

Cette protection ajoute des autorisations empêchant une suppression simple. Elle n'est pas une sauvegarde : un administrateur peut la retirer, et elle ne protège pas contre toutes les erreurs.

## 7. Erreurs à éviter

- créer une arborescence excessivement profonde ;
- utiliser les OU pour attribuer des permissions sur les fichiers ;
- déplacer `DC01` hors de l'OU `Domain Controllers` ;
- créer une OU par utilisateur ;
- reproduire l'organigramme sans réfléchir aux GPO et délégations ;
- mélanger comptes administratifs et comptes bureautiques ;
- supprimer immédiatement les comptes d'anciens employés sans processus documenté.

## 8. Validation prévue

Après création :

```powershell
Get-ADOrganizationalUnit -Filter * |
Select-Object Name,DistinguishedName |
Sort-Object DistinguishedName
```

La sortie devra correspondre à l'architecture approuvée, et `DC01` devra rester dans `OU=Domain Controllers,DC=gtrtech,DC=test`.

