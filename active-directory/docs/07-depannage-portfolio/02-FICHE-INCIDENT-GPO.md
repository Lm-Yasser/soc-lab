# Fiche d'incident — GPO non appliquée sur `CLIENT01`

**Date** : 06 août 2026
**Machine concernée** : `CLIENT01`
**GPO concernée** : `GPO-Autoriser-Ping-Test`
**Sévérité** : Moyenne (règle pare-feu de démonstration, sans impact métier réel dans ce lab)
**Statut** : Résolu

## Symptôme

`ping CLIENT01` depuis `DC01` échoue (4 paquets envoyés, 4 perdus, perte 100 %), alors que la GPO censée autoriser le trafic ICMPv4 entrant existe et a déjà été validée fonctionnelle en section 5. Aucune erreur explicite : `gpupdate /force` sur `CLIENT01` se termine sans message d'échec.

## Diagnostic

Vérification via `rsop.msc` (session ouverte directement avec le compte admin `GTRTECH\adm.youssef.idrissi` — un lancement en `runas` depuis une session utilisateur standard produit une erreur Group Policy, RSoP calculant le résultat pour l'utilisateur interactif et non pour le compte d'élévation). Clic droit sur le nœud **Computer Configuration** → Propriétés : liste des GPO associées à l'ordinateur.

Deux causes indépendantes identifiées successivement :

1. **Filtrage de sécurité retiré** : le groupe `Utilisateurs authentifiés` avait été retiré du filtrage de sécurité de `GPO-Autoriser-Ping-Test` et remplacé par `GG_Finance` (un groupe d'utilisateurs, sans rapport avec le compte ordinateur `CLIENT01$`). Résultat : la machine n'a plus aucune permission sur la GPO — ni lecture, ni application. Comportement notable : la GPO **disparaît complètement** de la liste `rsop.msc` au lieu d'apparaître avec un statut « Refusé (Filtré) », ce qui rend le diagnostic plus trompeur qu'un simple retrait du droit « Appliquer la stratégie de groupe » seul.
2. **Objet hors du périmètre de la GPO**, même après correction du filtrage : `CLIENT01` se trouvait dans `OU=Postes`, alors que `GPO-Autoriser-Ping-Test` n'est liée qu'à `OU=Pilote-GPO`. Un objet en dehors du conteneur lié n'évalue jamais la GPO, quel que soit l'état du filtrage.

## Cause racine

Cumul de deux causes réelles : filtrage de sécurité modifié par erreur (groupe non pertinent substitué à `Utilisateurs authentifiés`) et déplacement de `CLIENT01` hors de l'OU pilote après les tests précédents (retour normal dans `OU=Postes` en fin de section 5), sans remise en scope avant ce nouveau test.

## Correction

1. GPMC → `GPO-Autoriser-Ping-Test` → onglet Étendue → Filtrage de sécurité → suppression de `GG_Finance`, ajout de `Utilisateurs authentifiés`.
2. `Get-ADComputer -Identity CLIENT01` pour confirmer l'emplacement (`OU=Postes`), puis déplacement vers `OU=Pilote-GPO` (ADUC).
3. `gpupdate /force` sur `CLIENT01`.
4. Validation par `rsop.msc` (Computer Configuration → Propriétés) : `GPO-Autoriser-Ping-Test` réapparaît dans la liste des GPO appliquées.
5. Validation fonctionnelle finale : `ping CLIENT01` depuis `DC01` → 4/4 paquets reçus, 0 % de perte, ~1 ms.

## Prévention

- Ne jamais retirer `Utilisateurs authentifiés` du filtrage de sécurité sans ajouter un groupe qui contient réellement les objets ciblés (utilisateur **ou** ordinateur selon le type de paramètre).
- Vérifier systématiquement **deux choses** en cas de GPO qui ne s'applique pas : le filtrage de sécurité (onglet Étendue) **et** l'emplacement réel de l'objet dans l'annuaire — l'un peut masquer l'autre.
- Un GPO absent de `rsop.msc` (plutôt qu'affiché « Refusé ») doit faire suspecter un problème de permission de lecture, pas seulement un problème de liaison.
- Remettre systématiquement les machines de test dans leur OU pilote avant de rejouer un scénario qui en dépend.
