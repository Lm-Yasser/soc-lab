# Méthode de retour arrière pour une GPO

## 1. Pourquoi documenter ça avant d'en avoir besoin

Une GPO mal réglée peut verrouiller un poste, bloquer une connexion réseau, ou empêcher une ouverture de session. Avoir une méthode de retour arrière connue à l'avance évite de chercher une solution en panique le jour où une GPO de production pose problème. C'est aussi exactement pour ça qu'on teste toujours d'abord sur l'OU pilote (`Pilote-GPO`) avant tout déploiement sur `OU=Postes` — la meilleure méthode de retour arrière reste de ne jamais avoir besoin d'y recourir en production.

## 2. Niveaux de retour arrière, du plus léger au plus radical

| Méthode | Effet | Réversibilité | Quand l'utiliser |
|---|---|---|---|
| Désactiver le lien de la GPO | La GPO reste liée mais ne s'applique plus à l'OU | Immédiate (recocher la case) | Premier réflexe : on veut arrêter l'effet sans perdre la configuration |
| Désactiver la GPO elle-même (config ordinateur et/ou utilisateur) | Comme ci-dessus, mais visible sur la GPO plutôt que sur le lien | Immédiate | Si la GPO est liée à plusieurs OU et qu'on veut la couper partout d'un coup |
| Restaurer une sauvegarde de la GPO | Remet la GPO dans un état antérieur enregistré | Dépend d'une sauvegarde existante | Après une modification ratée d'un paramètre, si on avait sauvegardé avant |
| Supprimer la GPO | Retire complètement l'objet | Irréversible sauf sauvegarde | Dernier recours, une fois certain de ne plus en avoir besoin |

### Désactiver un lien (le plus courant)

Dans GPMC, clique sur l'OU concernée, sélectionne la GPO dans la liste "Objets de stratégie de groupe liés", décoche la case **"Lien activé"** dans l'onglet Étendue.

Équivalent PowerShell :
```powershell
Set-GPLink -Name "<Nom de la GPO>" -Target "<DN de l'OU>" -LinkEnabled No
```

### Sauvegarder une GPO avant modification

Bonne pratique avant de modifier une GPO déjà en production : clic droit sur la GPO dans "Objets de stratégie de groupe" → **"Sauvegarder..."** → choisir un dossier. En cas de problème, clic droit sur "Objets de stratégie de groupe" → **"Gérer les sauvegardes..."** → sélectionner la sauvegarde → **"Restaurer"**.

## 3. Cas particulier découvert dans ce lab : les paramètres « tatoués »

Toutes les GPO ne se retirent pas de la même façon. Les paramètres de la catégorie **Options de sécurité** (Configuration ordinateur → Paramètres Windows → Paramètres de sécurité → Stratégies locales → Options de sécurité) sont **tatoués** (*tattooed*) dans la base de sécurité locale de chaque machine : contrairement aux Modèles d'administration, désactiver le lien ou supprimer la GPO **ne retire pas** automatiquement la valeur appliquée.

**Preuve réelle rencontrée dans ce lab** : la GPO `GPO-Verrouillage-Session-Test` (paramètre « Ouverture de session interactive : limite d'inactivité de la machine » = 30 secondes) est restée active sur `CLIENT01` après désactivation du lien, `gpupdate /force` et même un redémarrage complet de la machine.

**Méthode de retour arrière spécifique à ce cas** : il faut corriger la valeur **directement en local** sur la machine concernée, via `secpol.msc` (Stratégie de sécurité locale, à lancer en administrateur), en remettant le paramètre à sa valeur par défaut (`0` = désactivé pour la limite d'inactivité). Désactiver ou supprimer la GPO seule ne suffit pas pour cette catégorie de paramètres.

## 4. Réflexe général avant toute modification de GPO en production

1. Sauvegarder la GPO existante si elle est déjà en production.
2. Modifier et tester d'abord sur `Pilote-GPO`, jamais directement sur `OU=Postes`.
3. Documenter le paramètre modifié et sa valeur précédente avant de la changer.
4. Après application, prévoir explicitement comment revenir en arrière si un poste réel se comporte mal (savoir laquelle des méthodes ci-dessus s'applique selon le type de paramètre).
