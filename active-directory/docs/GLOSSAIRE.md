# Glossaire du laboratoire Active Directory

Ce fichier regroupe les abréviations et termes techniques rencontrés. Lorsqu'une abréviation apparaît pour la première fois dans une nouvelle explication, son nom complet doit également être indiqué.

| Terme | Signification | Explication courte |
|---|---|---|
| AD | Active Directory | système Microsoft de gestion centralisée des identités et ressources |
| AD DS | Active Directory Domain Services | rôle permettant de créer les domaines et contrôleurs de domaine |
| AGDLP | Accounts, Global groups, Domain Local groups, Permissions | modèle d'attribution des droits par comptes, rôles, groupes de ressource et permissions |
| ACL | Access Control List | liste indiquant quelles identités possèdent quels droits sur un objet |
| DHCP | Dynamic Host Configuration Protocol | distribue automatiquement des paramètres IP aux machines |
| DNS | Domain Name System | traduit des noms et publie l'emplacement des services |
| DC | Domain Controller | contrôleur de domaine hébergeant AD DS |
| DSRM | Directory Services Restore Mode | mode spécial de réparation/restauration d'Active Directory |
| FQDN | Fully Qualified Domain Name | nom DNS complet, par exemple `dc01.gtrtech.test` |
| GC | Global Catalog | catalogue global permettant les recherches dans toute la forêt |
| GG | Global Group | préfixe choisi pour les groupes globaux métier |
| GPO | Group Policy Object | objet de stratégie de groupe appliquant centralement des paramètres |
| IP | Internet Protocol | protocole d'adressage et d'acheminement réseau |
| ISO | image disque au format ISO 9660 | fichier représentant un média d'installation |
| KDC | Key Distribution Center | composant Kerberos qui délivre les tickets |
| LDAP | Lightweight Directory Access Protocol | protocole de consultation et modification d'un annuaire |
| DL | Domain Local | préfixe choisi pour les groupes locaux de domaine représentant un droit sur une ressource |
| LDAPS | LDAP over TLS | communication LDAP protégée par TLS |
| NAT | Network Address Translation | traduction permettant aux VM d'accéder à l'extérieur via l'hôte |
| NTFS | New Technology File System | système de fichiers Windows avec permissions avancées |
| OU | Organizational Unit | unité d'organisation utilisée pour organiser, déléguer et cibler les GPO |
| RODC | Read-Only Domain Controller | contrôleur de domaine principalement en lecture seule |
| SMB | Server Message Block | protocole Windows de partage de fichiers et ressources |
| SRV | Service record | enregistrement DNS publiant l'emplacement d'un service |
| TGT | Ticket Granting Ticket | ticket Kerberos servant à demander des tickets de service |
| TLS | Transport Layer Security | protocole de protection cryptographique des communications |
| UEFI | Unified Extensible Firmware Interface | firmware moderne utilisé pour démarrer une machine |
| UPN | User Principal Name | nom de connexion de type `utilisateur@gtrtech.test` |
| VM | Virtual Machine | machine virtuelle exécutée par un hyperviseur |

## Différence entre politique, GPO et paramètre

- Une **politique** est une règle décidée par l'organisation.
- Une **GPO** est l'objet Active Directory utilisé pour distribuer cette politique.
- Un **paramètre** est une configuration précise contenue dans la GPO.

Exemple :

```text
Politique : verrouiller les postes laissés sans surveillance
GPO : GPO-Postes-Verrouillage
Paramètre : délai d'inactivité de 10 minutes
```
