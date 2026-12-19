# Classification des alertes Slither

| # | Alerte | Contrat | Sévérité | Verdict | Justification |
|---|---|---|---|---|---|
| 1 | reentrancy-eth | VulnerableVault.withdraw() | Haute | Faille confirmée | Solde mis à zéro après l'appel externe. Prouvée par test_ExploitDrainsVault. |
| 2 | missing-zero-check | VulnerableAccess.setOwner() | Faible | Réel, secondaire | Adresse zéro acceptée comme propriétaire. |
| 3 | reentrancy-events | SimpleVault.withdraw() | Faible | Faux positif | Solde mis à jour avant l'appel, seul l'ordre d'un événement est concerné. |
| 4-8 | low-level-calls | 5 contrats | Information | Faux positif | call est nécessaire pour envoyer de l'ETH, résultat vérifié par require. |

## Limite de l'outil
Slither n'a pas détecté l'absence de contrôle d'accès sur setOwner() : il ne connaît pas
les règles métier. Cette faille n'a été prouvée que par le test d'exploitation Forge.
