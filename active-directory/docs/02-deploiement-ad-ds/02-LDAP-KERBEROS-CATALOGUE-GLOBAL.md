# Comprendre LDAP, Kerberos et le catalogue global

## Vue d'ensemble

Ces trois éléments répondent à des questions différentes :

| Élément | Question principale |
|---|---|
| Kerberos | « Peux-tu prouver qui tu es ? » |
| LDAP | « Quelles informations et quels groupes sont enregistrés dans l'annuaire ? » |
| Catalogue global | « Où se trouve cet objet dans toute la forêt ? » |

Ils ne se remplacent pas. Ils coopèrent pendant les connexions et l'accès aux ressources.

## 1. LDAP : parler avec l'annuaire

LDAP signifie **Lightweight Directory Access Protocol**. C'est un protocole permettant de consulter et, avec les droits nécessaires, modifier les objets d'un annuaire.

Active Directory contient par exemple :

```text
gtrtech.test
├── Utilisateurs
│   └── Sara
├── Groupes
│   └── Finance
└── Ordinateurs
    └── CLIENT01
```

LDAP permet de demander :

- existe-t-il un utilisateur nommé Sara ?
- quelle est son adresse e-mail professionnelle ?
- de quels groupes est-elle membre ?
- quels ordinateurs se trouvent dans telle OU ?
- faut-il ajouter cet utilisateur à un groupe, si le demandeur possède le droit ?

Un nom LDAP, appelé **Distinguished Name**, pourrait ressembler à :

```text
CN=Sara,OU=Utilisateurs,DC=gtrtech,DC=test
```

- `CN=Sara` : objet Sara ;
- `OU=Utilisateurs` : unité d'organisation ;
- `DC=gtrtech,DC=test` : domaine `gtrtech.test`.

Ports usuels :

| Usage | Port |
|---|---:|
| LDAP | TCP/UDP 389 |
| LDAPS, LDAP protégé par TLS | TCP 636 |

Le port seul ne garantit pas toute la sécurité. En environnement professionnel, on étudie aussi TLS, la signature LDAP et la protection contre les liaisons faibles.

## 2. Kerberos : prouver son identité avec des tickets

Kerberos est le principal protocole d'authentification d'un domaine Active Directory moderne. Son objectif est d'éviter d'envoyer le mot de passe à chaque serveur utilisé.

### Analogie de l'hôtel

1. Le client montre son identité une première fois à la réception.
2. La réception lui remet un bracelet prouvant qu'il est un client autorisé.
3. Pour entrer à la piscine, il présente le bracelet au lieu de montrer de nouveau ses papiers.

Dans Active Directory :

```text
Utilisateur → KDC sur DC01 → ticket TGT
TGT → KDC → ticket pour un service précis
Ticket de service → serveur de fichiers, application, etc.
```

Le **KDC**, Key Distribution Center, est exécuté sur le contrôleur de domaine.

### Les deux tickets principaux

#### TGT — Ticket Granting Ticket

Après une authentification réussie, le KDC remet un TGT. Ce ticket prouve que l'identité a déjà été vérifiée et permet de demander d'autres tickets.

#### Ticket de service

Quand l'utilisateur veut accéder à un partage, le poste demande au KDC un ticket destiné à ce service précis. Il présente ensuite ce ticket au serveur concerné.

Le mot de passe n'est donc pas renvoyé au serveur de fichiers à chaque accès.

### Pourquoi l'heure est critique

Les tickets Kerberos possèdent des dates de début et d'expiration. Un décalage important entre le client et le contrôleur peut faire croire qu'un ticket est ancien ou vient du futur.

```text
Heure CLIENT01 ≈ heure DC01
```

C'est pourquoi nous avons vérifié la date et l'heure avant de créer le domaine.

Ports usuels de Kerberos : TCP/UDP 88.

## 3. Catalogue global : index de toute la forêt

Une forêt peut contenir plusieurs domaines :

```text
Forêt gtrtech.test
├── gtrtech.test
├── rabat.gtrtech.test
└── europe.gtrtech.test
```

Chaque domaine possède sa propre partie de l'annuaire. Sans index global, une recherche dans toute la forêt pourrait nécessiter d'interroger chaque domaine séparément.

Le **catalogue global**, ou GC, contient :

- une copie complète des objets de son propre domaine ;
- une copie partielle des attributs les plus utiles des objets des autres domaines de la forêt.

Il fonctionne comme l'index général d'une bibliothèque : il indique rapidement dans quelle partie de la forêt se trouve un objet.

Il contribue notamment :

- aux recherches à l'échelle de la forêt ;
- aux connexions utilisant un nom UPN comme `sara@gtrtech.test` ;
- à l'évaluation de certaines appartenances à des groupes universels ;
- à certaines fonctions Exchange et applications intégrées à AD.

Ports usuels :

| Usage | Port |
|---|---:|
| Catalogue global LDAP | TCP 3268 |
| Catalogue global protégé par TLS | TCP 3269 |

Dans notre forêt à un seul domaine et un seul DC, la différence est moins visible. `DC01` reste catalogue global pour respecter le fonctionnement normal du premier contrôleur et préparer les extensions futures.

## 4. Exemple complet d'une connexion

Supposons que Sara ouvre une session sur `CLIENT01` puis accède au partage Finance.

### Étape A — DNS trouve le contrôleur

```text
CLIENT01 → DNS 192.168.84.10
« Quel serveur fournit Kerberos et LDAP pour gtrtech.test ? »
DNS → « DC01.gtrtech.test »
```

### Étape B — Kerberos authentifie Sara

```text
CLIENT01 → KDC sur DC01
KDC vérifie l'identité
KDC → remet un TGT
```

### Étape C — LDAP consulte l'annuaire

Active Directory consulte les informations nécessaires : compte actif, groupes, restrictions et autres attributs.

```text
Sara → membre du groupe Finance
```

### Étape D — Le catalogue global aide à la recherche

Le GC peut retrouver l'utilisateur et les informations utiles dans toute la forêt. Dans notre petit domaine, il se trouve aussi sur `DC01`.

### Étape E — Kerberos obtient un ticket pour le partage

```text
CLIENT01 + TGT → KDC
KDC → ticket destiné au service de fichiers
CLIENT01 → présente ce ticket au serveur
```

### Étape F — Les permissions autorisent ou refusent

Kerberos prouve l'identité, mais ne décide pas seul du droit final. Le serveur compare l'identité et les groupes avec les permissions du dossier.

```text
Authentification : « C'est bien Sara »
Autorisation : « Sara, via le groupe Finance, peut modifier ce dossier »
```

## 5. Résumé à mémoriser

```text
DNS       → trouve DC01
Kerberos  → prouve l'identité avec des tickets
LDAP      → consulte ou modifie les objets de l'annuaire
GC        → recherche des objets dans toute la forêt
ACL       → décide finalement si l'accès à la ressource est autorisé
```

## 6. Sécurité et erreurs courantes

- Ne jamais exposer directement LDAP, Kerberos ou le catalogue global à Internet.
- Maintenir les horloges synchronisées pour Kerberos.
- Utiliser le DNS Active Directory sur tous les membres du domaine.
- Éviter les comptes excessivement privilégiés.
- Protéger LDAP avec les mécanismes recommandés avant un usage de production.
- Comprendre que LDAPS ne remplace pas Kerberos : il protège une communication LDAP, tandis que Kerberos traite principalement l'authentification par tickets.
- Comprendre qu'une authentification réussie ne garantit pas l'autorisation d'accéder à une ressource.

## 7. Commandes d'observation pour plus tard

```powershell
# Localiser les services publiés
nslookup -type=SRV _ldap._tcp.dc._msdcs.gtrtech.test
nslookup -type=SRV _kerberos._tcp.dc._msdcs.gtrtech.test

# Voir les tickets Kerberos de la session
klist

# Trouver un contrôleur de domaine et voir s'il est GC
Get-ADDomainController -Identity DC01 |
Select-Object HostName,IPv4Address,IsGlobalCatalog

# Exemple de recherche LDAP via le module AD
Get-ADUser -Filter *
```

Ces commandes seront exécutées au moment où elles auront un objet réel à observer, notamment après la création des utilisateurs et de `CLIENT01`.

