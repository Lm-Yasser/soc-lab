# Fiche d'incident — Résolution DNS défaillante sur `CLIENT01`

**Date** : 06 août 2026
**Machine concernée** : `CLIENT01`
**Sévérité** : Élevée (perte de la jonction fonctionnelle au domaine)
**Statut** : Résolu

## Symptôme

`CLIENT01` ne parvient plus à communiquer avec le domaine `gtrtech.test` :

- `nslookup gtrtech.test` : timeout, requête envoyée vers un serveur DNS inconnu (`192.168.84.99`).
- `gpupdate /force` : échec avec le message *« The processing of Group Policy failed. Windows could not resolve the computer name »*, orientant déjà le diagnostic vers une cause DNS.
- `ping dc01.gtrtech.test` : *« Ping request could not find host »* — échec de résolution de nom, alors que le réseau lui-même reste fonctionnel (aucune coupure physique).

## Diagnostic

`ipconfig /all` sur `CLIENT01` confirme la cause : le champ `DNS Servers` pointe vers `192.168.84.99`, une adresse qui n'existe sur aucune machine du lab, au lieu de `192.168.84.10` (`DC01`, seul serveur DNS valide du domaine).

Le reste de la configuration IP est correct (adresse DHCP `192.168.84.132`, passerelle `192.168.84.2`) — ce qui confirme que le problème est isolé au DNS et non à la connectivité réseau générale.

## Cause racine

Configuration DNS statique incorrecte sur la carte réseau du client (`Ethernet0`), simulée volontairement pour cet exercice de dépannage. En conditions réelles, cette panne peut venir d'une saisie manuelle erronée, d'une politique DHCP mal configurée, ou d'un reliquat de configuration après changement de réseau.

## Correction

1. `ncpa.cpl` → propriétés de la carte réseau → IPv4 → serveur DNS préféré remis à `192.168.84.10` (via l'interface graphique, cohérent avec le reste du lab).
2. `ipconfig /flushdns` pour vider le cache de résolution corrompu.
3. Validation : `nslookup gtrtech.test` résout correctement vers `192.168.84.10` ; `ping dc01.gtrtech.test` réussit (4/4 paquets reçus, 0 % de perte, ~1 ms) ; `gpupdate /force` se termine avec *« Computer Policy update has completed successfully »* et *« User Policy update has completed successfully »*.

## Prévention

- Documenter et afficher clairement l'adresse DNS attendue pour chaque rôle de machine (postes clients → `192.168.84.10`).
- Éviter la configuration DNS statique manuelle sur les postes clients quand c'est possible ; préférer une distribution via DHCP pour supprimer le risque de saisie erronée.
- Vérifier `ipconfig /all` en premier réflexe dès qu'un poste ne communique plus avec le domaine — c'est souvent la cause la plus rapide à confirmer ou écarter.
- Limite identifiée : ce lab ne centralise pas encore les échecs de résolution DNS côté client dans le SIEM ; une alerte sur des échecs `nslookup`/résolution répétés serait une amélioration naturelle une fois la Phase 4 (détection) en place.
