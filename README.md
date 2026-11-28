# SOC Lab — Active Directory + Elastic SIEM

Un mini-SOC construit de bout en bout sur des machines virtuelles : un domaine **Active Directory**
administré et durci, des postes qui remontent leurs journaux Windows et **Sysmon** vers un
**SIEM Elastic** via **Fleet**, des **règles de détection** testées en conditions réelles, et
l'analyse de conformité du tout contre **ISO 27001** et le **NIST CSF**.

*Laboratoire personnel, développé en juillet–août 2026 et publié en novembre 2026 (d'où un historique git court ; les captures sont datées). Domaine, entreprise (« GTRtech ») et comptes fictifs.*

![Architecture](architecture/architecture-ad-siem.png)

## Architecture

| Machine | Rôle | Système |
|---|---|---|
| `DC01` | Contrôleur de domaine `gtrtech.test`, DNS | Windows Server |
| `CLIENT01` | Poste de travail joint au domaine | Windows 11 Pro |
| `SIEM01` | Elasticsearch, Kibana, Fleet Server | Ubuntu Server 26.04 LTS |

Les trois machines sont sur un réseau VMware NAT (`192.168.84.0/24`). Les agents Elastic de
`DC01` et `CLIENT01` collectent les canaux Security, System, PowerShell, Defender et Sysmon.

## Ce qui est réalisé

**Active Directory** — [`active-directory/`](active-directory/) — 101 tâches sur 101
- Unités d'organisation par service, groupes selon le modèle **AGDLP**, compte d'administration séparé.
- Stratégies de groupe (GPO) testées sur une OU pilote, avec méthode de retour arrière
  (y compris les paramètres « tatoués » qui ne disparaissent pas avec la GPO).
- Partages et permissions NTFS au moindre privilège, avec matrice des droits.
- Scripts PowerShell : import d'utilisateurs depuis un CSV (aucun mot de passe écrit sur disque)
  et export d'inventaire.
- GPO d'audit dédiée, dont l'authentification Kerberos (événement 4771).
- Trois incidents provoqués puis diagnostiqués : DNS, GPO, droits d'accès.

**SIEM Elastic** — [`siem-elastic/`](siem-elastic/)
- Ubuntu durci (SSH par clé uniquement, UFW en refus par défaut), Elasticsearch et Kibana 9.4.
- Fleet Server et 3 agents en bonne santé ; Sysmon (configuration SwiftOnSecurity) sur DC01 et CLIENT01.

**Détection** — [`detection/`](detection/)
- 4 règles : force brute (4625), création de compte (4720), ajout à un groupe à privilèges
  (4728/4732), effacement du journal (1102), chacune testée en vrai et faux positif.
- Tableau de bord SOC (connexions réussies/échouées, codes d'événement, comptes ciblés, machines).

**Conformité** — [`conformite/`](conformite/SOC-cartographie-ISO27001-NIST.pdf)
- Cartographie de 20 mesures de l'Annexe A d'ISO 27001:2022 vers le NIST CSF 2.0, analyse
  d'écarts et recommandations priorisées.

## Ce que le projet m'a appris (problèmes réels rencontrés)

- Un agent Fleet « degraded » venait d'une règle de pare-feu manquante vers le port 9200.
- Le champ `data_stream.dataset` n'est pas fiable pour vérifier un canal : `winlog.channel` l'est.
- Une collecte en double produisait des alertes en double ; une requête de règle incomplète
  n'a été découverte que par un test.
- Supprimer un compte sans corbeille AD activée oblige à le recréer : la sauvegarde n'est pas optionnelle.

## Limites et suite

Le laboratoire n'a ni sauvegarde, ni cloisonnement réseau, ni processus de réponse aux
incidents, et les agents sont enrôlés sans vérification du certificat de Fleet. Ces écarts sont
détaillés dans la [cartographie de conformité](conformite/SOC-cartographie-ISO27001-NIST.pdf).
Prochaine étape prévue : gestion des incidents avec TheHive.

## Documentation

| Dossier | Contenu |
|---|---|
| [`architecture/`](architecture/) | Architecture détaillée et schéma interactif (à ouvrir dans un navigateur) |
| [`active-directory/`](active-directory/) | Guide de reproduction, fiches par thème, incidents, scripts, progression |
| [`siem-elastic/`](siem-elastic/) | Procédures d'installation pas à pas et dépannage |
| [`detection/`](detection/) | Règles, requêtes et tests |
| [`conformite/`](conformite/) | Cartographie ISO 27001 / NIST CSF |
| [`captures/`](captures/) | Preuves (captures d'écran datées) |

## Licence

MIT
