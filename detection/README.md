# Règles de détection

Quatre règles construites dans **Kibana Security → Detection rules**, chacune testée en
**vrai positif** (l'attaque simulée déclenche l'alerte) et en **faux positif** (une action
légitime proche ne la déclenche pas).

| # | Règle | Événement Windows | Type | Sévérité |
|---|---|---|---|---|
| 1 | Échecs de connexion répétés (force brute) | 4625 | Seuil | High |
| 2 | Création de compte | 4720 | Requête | Medium |
| 3 | Ajout à un groupe à privilèges | 4728 / 4732 | Requête | High |
| 4 | Effacement du journal de sécurité | 1102 | Requête | Critical |

## Requêtes

```text
# Règle 1 — Échecs de connexion répétés (Threshold)
event.code:4625
  Seuil : 5 occurrences / 5 minutes, groupé par user.name

# Règle 2 — Création de compte (Custom query)
event.code:4720

# Règle 3 — Ajout à un groupe à privilèges (Custom query)
event.code:(4728 or 4732) and
  group.name:("Admins du domaine" or "Administrateurs de l'entreprise" or "Administrateurs")

# Règle 4 — Effacement du journal de sécurité (Custom query)
event.code:1102
```

La règle 3 filtre sur les groupes à privilèges : sans ce filtre, chaque ajout dans un groupe
métier (`GG_*`, `DL_*`) déclenchait une alerte inutile.

## Tests réalisés

| Règle | Vrai positif | Faux positif |
|---|---|---|
| 1 | 5 mots de passe erronés sur un compte de test → alerte High | 2 échecs seulement → aucune alerte |
| 2 | Compte `test.detection` créé dans ADUC → alerte | — |
| 3 | Compte de test ajouté à « Admins du domaine » → alerte High | Même compte ajouté à `GG_Finance` → aucune alerte |
| 4 | Journal Security effacé sur DC01 → alerte Critical | — |

## Problèmes trouvés pendant les tests

- **Doublon de collecte** : le même événement était ingéré deux fois sur DC01, par l'intégration
  générique et par une intégration dédiée, sous deux `data_stream.dataset` différents.
  Corrigé en désactivant les canaux Security et System de l'intégration générique.
- **Requête incomplète** : la règle 3 ne contenait au départ que `event.code:4728`. Le test a
  révélé l'oubli de `4732` (groupes locaux de domaine), corrigé.
- **Alertes multiples** : un seul effacement de journal a produit 5 alertes (3 + 2 sur deux
  exécutions). Cause probable : la même redondance de collecte. Point ouvert.
- **Piège de navigation** : les alertes de détection sont dans *Security → Alerts*, pas dans
  *Observability → Alerts*.

## Vérifier un canal Windows de façon fiable

`data_stream.dataset` dépend du nom donné à l'intégration et diffère d'une machine à l'autre.
Le champ natif de l'événement est fiable :

```text
winlog.channel : "Security" and agent.name : "CLIENT01"
winlog.channel : "Microsoft-Windows-Sysmon/Operational" and agent.name : "DC01"
```

Captures : [`../captures/detection/`](../captures/detection/).
