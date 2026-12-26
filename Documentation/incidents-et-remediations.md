\# Incidents et remédiations



Ce document présente les principales anomalies rencontrées pendant le déploiement de l'infrastructure NOVATECH.



\## INC-001 — Échec du provisionnement des utilisateurs



\*\*Symptôme :\*\* erreur de conformité du mot de passe pendant l'importation des utilisateurs.



\*\*Diagnostic :\*\* la création des objets Active Directory avait partiellement réussi, mais certains comptes étaient restés désactivés à la suite de l'échec de définition du mot de passe.



Une nouvelle exécution du script identifiait les comptes comme existants sans corriger leur état.



\*\*Remédiation :\*\*



\- Identification des comptes désactivés.

\- Réinitialisation des mots de passe temporaires.

\- Activation des comptes.

\- Vérification des appartenances aux groupes.

\- Génération d'un rapport de remédiation.



\*\*Résultat :\*\* provisionnement des 100 employés finalisé.



\*\*Amélioration :\*\* renforcer la gestion des créations partielles et la reprise sur erreur du script d'importation.



\## INC-002 — Absence de communication entre CLIENT01 et DC01



\*\*Symptômes :\*\*



\- Échec des requêtes ICMP.

\- Délais d'attente DNS.

\- Impossibilité de résoudre le nom du contrôleur de domaine.

\- Échec des tests de connectivité aux services Active Directory.



\*\*Diagnostic :\*\*



Les vérifications ont porté sur la configuration IP, le réseau virtuel VMware, les services DNS et les règles de pare-feu.



\*\*Résultat :\*\* communication rétablie et intégration de CLIENT01 au domaine réussie.



La cause exacte de l'interruption initiale n'a pas été conservée dans les résultats disponibles.



\## INC-003 — Paramètres de sécurité incomplets sur CLIENT01



\*\*Symptômes :\*\*



\- Actions par défaut du pare-feu affichées comme NotConfigured.

\- Valeur NoDriveTypeAutoRun différente de la valeur attendue.



\*\*Remédiation :\*\*



\- Vérification des paramètres effectifs du pare-feu.

\- Configuration explicite des profils via la GPO des postes de travail.

\- Configuration de la valeur NoDriveTypeAutoRun à 255.

\- Actualisation des stratégies de groupe.



\*\*Validation :\*\* contrôle des paramètres effectifs sur CLIENT01.



\## INC-004 — Absence d'événements lors d'un verrouillage de compte



\*\*Symptôme :\*\* le compte de test sec-test01 était verrouillé, mais aucun événement correspondant n'était retrouvé dans le journal de sécurité.



\*\*Diagnostic :\*\*



La commande auditpol a révélé que les sous-catégories d'audit étaient désactivées malgré l'activation du paramètre de priorité des stratégies d'audit avancées.



Le verrouillage des comptes fonctionnait, mais la visibilité sur les événements associés était insuffisante.



\*\*Remédiation :\*\*



\- Vérification des liens et de l'application de la GPO.

\- Contrôle du fichier de configuration audit.csv dans SYSVOL.

\- Vérification des stratégies d'audit effectives.

\- Activation des sous-catégories nécessaires avec auditpol.

\- Nouvelle simulation d'échecs d'authentification.

\- Déverrouillage et désactivation du compte de test.



\*\*Résultat :\*\* fonctionnement de l'audit et de la simulation confirmé après correction.



\*\*Limite :\*\* la persistance de la configuration exclusivement par GPO reste à démontrer indépendamment des paramètres locaux.



\## INC-005 — Échec de l'exportation DNS



\*\*Symptôme :\*\* erreur WIN32 183 (ResourceExists) lors de l'exportation de la zone novatech.local.



\*\*Diagnostic :\*\* un fichier portant le nom demandé existait déjà.



\*\*Remédiation :\*\* utilisation d'un nom de fichier horodaté afin de réaliser un nouvel export sans écraser le précédent.



\*\*Résultat :\*\* exportation et conservation de la configuration DNS.



\## Bilan



Les anomalies rencontrées ont permis de mettre en pratique plusieurs méthodes de dépannage :



\- Diagnostic de connectivité réseau.

\- Vérification des services Windows.

\- Analyse des stratégies de groupe.

\- Contrôle des paramètres de sécurité effectifs.

\- Analyse des erreurs PowerShell.

\- Investigation des événements de sécurité.

\- Remédiation et validation après correction.

