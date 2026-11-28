# Comprendre les groupes et le modèle AGDLP

## 1. Pourquoi utiliser des groupes ?

Attribuer une permission directement à chaque utilisateur devient difficile à maintenir.

```text
Mauvais modèle :
Omar → permission sur Finance
Nouvel employé → nouvelle permission manuelle
Départ d'Omar → rechercher toutes ses permissions
```

Avec un groupe :

```text
Omar → groupe Finance → accès prévu pour Finance
```

Lors d'une arrivée ou d'un départ, on modifie l'appartenance au groupe plutôt que toutes les ressources.

## 2. Type de groupe

### Groupe de sécurité

Il peut recevoir des droits sur des fichiers, dossiers, applications et autres ressources. C'est le type utilisé dans ce projet.

### Groupe de distribution

Il sert principalement aux listes de courrier électronique et ne peut pas être utilisé comme principal de sécurité pour attribuer les mêmes permissions.

## 3. Étendue des groupes

### Groupe global

Il regroupe normalement des comptes ou rôles provenant du même domaine.

```text
GG_Finance
└── omar.alaoui
```

`GG` est notre préfixe pour **Global Group — groupe global**.

### Groupe local de domaine

Il représente un droit sur une ressource située dans le domaine.

```text
DL_PartageFinance_Modification
```

`DL` signifie **Domain Local — local de domaine**.

### Groupe universel

Il peut regrouper des membres venant de plusieurs domaines d'une forêt. Il est utile dans les environnements multi-domaines, mais inutile pour notre premier scénario à un seul domaine.

## 4. AGDLP

AGDLP signifie :

```text
A  Accounts             comptes utilisateurs
G  Global groups        groupes globaux représentant les rôles
DL Domain Local groups  groupes locaux de domaine représentant les droits
P  Permissions          permissions sur la ressource
```

Exemple :

```text
omar.alaoui
    ↓ membre de
GG_Finance
    ↓ membre de
DL_PartageFinance_Modification
    ↓ reçoit
Permission Modifier sur le dossier Finance
```

La personne est séparée du droit technique :

- `GG_Finance` répond à « quel est son rôle ? » ;
- `DL_PartageFinance_Modification` répond à « quel droit sur quelle ressource ? ».

## 5. Pourquoi deux groupes ?

Utiliser seulement `GG_Finance` directement sur un dossier fonctionne techniquement dans un petit lab, mais mélange le rôle métier et la permission technique.

AGDLP permet :

- de réutiliser un rôle sur plusieurs ressources ;
- de donner lecture ou modification à des rôles différents ;
- de comprendre rapidement pourquoi une personne possède un accès ;
- de retirer une personne sans modifier les listes de permissions des dossiers ;
- d'auditer plus facilement les accès.

## 6. Groupes prévus

Groupes globaux métier :

```text
GG_Direction
GG_RH
GG_Finance
GG_Informatique
GG_Ventes
```

Les groupes locaux de domaine seront créés avec les partages, par exemple :

```text
DL_PartageFinance_Lecture
DL_PartageFinance_Modification
```

## 7. Sécurité

- ne pas attribuer directement des permissions à un utilisateur sans justification ;
- éviter d'ajouter les comptes standards aux groupes administratifs ;
- décrire la fonction de chaque groupe ;
- vérifier les appartenances imbriquées ;
- supprimer ou désactiver les groupes devenus inutiles selon un processus documenté ;
- ne pas utiliser un groupe de distribution pour les permissions.

