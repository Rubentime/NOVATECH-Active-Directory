\# Rapport technique — Infrastructure Active Directory NOVATECH



\## 1. Contexte et expression du besoin



NOVATECH est une entreprise fictive composée de 100 employés répartis dans six départements.



L'entreprise souhaite centraliser la gestion de ses utilisateurs, sécuriser les accès aux ressources informatiques et disposer d'un environnement d'administration homogène.



Les besoins identifiés sont les suivants :



\- Centralisation des identités et de l'authentification.

\- Organisation des utilisateurs par département.

\- Gestion des permissions selon les responsabilités.

\- Mise à disposition de ressources réseau partagées.

\- Application centralisée des politiques de sécurité.

\- Automatisation des tâches répétitives.

\- Journalisation des événements de sécurité.

\- Sauvegarde des composants critiques.



\## 2. Architecture technique



L'environnement est virtualisé avec VMware Workstation sur un poste Windows 11.



Le réseau VMnet1 fonctionne en mode Host-only afin d'isoler le laboratoire du réseau extérieur.



| Équipement | Adresse IPv4 | Rôle |

|---|---|---|

| DC01 | 192.168.125.10/24 | AD DS, DNS, SMB |

| CLIENT01 | 192.168.125.20/24 | Poste membre du domaine |



Le serveur DNS utilisé par CLIENT01 est DC01. Aucune passerelle par défaut n'est nécessaire dans cette architecture isolée.



Le domaine Active Directory est `novatech.local`.



\## 3. Déploiement Active Directory



Les rôles AD DS et DNS ont été installés sur Windows Server 2022.



Le serveur a ensuite été promu en contrôleur de domaine pour créer une nouvelle forêt.



L'organisation des ressources repose sur une unité organisationnelle principale NOVATECH.



```text

novatech.local

└── NOVATECH

&#x20;   ├── Direction

&#x20;   ├── Informatique

&#x20;   ├── Ressources\_Humaines

&#x20;   ├── Finance

&#x20;   ├── Commercial

&#x20;   ├── Production

&#x20;   ├── Utilisateurs

&#x20;   ├── Groupes

&#x20;   ├── Ordinateurs

&#x20;   └── Serveurs

```



Cette organisation facilite l'administration des objets et l'application ciblée des stratégies de groupe.



\## 4. Gestion des identités



La création manuelle de 100 utilisateurs aurait représenté une tâche répétitive et une source potentielle d'erreurs.



Un processus de provisionnement automatisé a donc été mis en place avec PowerShell.



Le processus comprend :



1\. Génération des données utilisateurs dans un fichier CSV.

2\. Lecture et traitement des informations.

3\. Création des comptes dans les OU correspondantes.

4\. Affectation aux groupes de sécurité.

5\. Génération d'un rapport d'importation.

6\. Vérification des comptes et des appartenances.



Les mots de passe temporaires sont saisis de manière interactive et ne sont pas enregistrés dans les scripts.



Une modification du mot de passe est demandée lors de la première connexion.



\## 5. Gestion des groupes et des permissions



Le modèle AGDLP a été retenu pour séparer les identités des permissions attribuées aux ressources.



Les utilisateurs sont membres de groupes globaux correspondant à leur département.



Ces groupes globaux sont intégrés dans des groupes locaux de domaine auxquels sont attribuées les permissions.



Exemple pour le département Finance :



```text

fin001

&#x20; └── GG\_Finance

&#x20;     └── DL\_Finance\_RW

&#x20;         └── Modification du dossier Finance

```



L'infrastructure comprend six groupes globaux et treize groupes locaux de domaine, soit dix-neuf groupes de sécurité personnalisés.



Les groupes RO permettent de prévoir des accès en lecture seule, tandis que les groupes RW permettent la modification des ressources.



Le groupe DL\_Commun\_RW regroupe les six groupes globaux des départements.



\## 6. Services de fichiers



Les dossiers partagés sont hébergés dans `C:\\Shares`.



| Partage | Population autorisée par défaut |

|---|---|

| Direction | Département Direction |

| Informatique | Département Informatique |

| RH | Département Ressources humaines |

| Finance | Département Finance |

| Commercial | Département Commercial |

| Production | Département Production |

| Commun | Ensemble des employés |



Les permissions sont appliquées aux niveaux SMB et NTFS.



Les groupes RW disposent des droits de modification. Les groupes RO disposent des droits de lecture.



L'énumération basée sur l'accès (Access-Based Enumeration) est activée sur les partages afin de limiter la visibilité de leur contenu selon les permissions des utilisateurs.



La sécurité effective repose sur les autorisations SMB et NTFS, et non uniquement sur la visibilité des dossiers.



\## 7. Stratégies de groupe



Six GPO personnalisées ont été créées pour séparer les différents besoins d'administration et de sécurité.



\### Sécurité des comptes



\- Longueur minimale : 14 caractères.

\- Complexité : activée.

\- Historique : 24 mots de passe.

\- Durée minimale : un jour.

\- Expiration périodique : non imposée.

\- Seuil de verrouillage : cinq échecs.

\- Durée de verrouillage : 15 minutes.



\### Sécurité des postes



La stratégie de sécurité des postes comprend la configuration du pare-feu Windows, de l'UAC et des paramètres de lecture automatique.



\### Sécurité des utilisateurs



Les sessions sont configurées pour se verrouiller après dix minutes d'inactivité et demander une authentification lors de la reprise.



\### Restrictions utilisateurs



Certaines fonctionnalités, notamment le panneau de configuration et l'éditeur du registre, sont restreintes pour les départements concernés.



Le département Informatique est exclu de cette stratégie sans bénéficier pour autant de privilèges administratifs supplémentaires.



\### Lecteurs réseau



La configuration prévoit deux lecteurs :



\- S: pour le partage du département.

\- Z: pour le partage commun.



L'affectation du lecteur départemental repose sur l'appartenance aux groupes de sécurité.



\### Audit du contrôleur de domaine



Une stratégie dédiée a été créée pour configurer la journalisation des authentifications, des modifications de comptes et de groupes ainsi que des événements Kerberos.



\## 8. Intégration du poste client



CLIENT01 a été intégré au domaine Active Directory et placé dans l'OU Ordinateurs.



Les vérifications ont confirmé son appartenance au domaine et le fonctionnement du canal sécurisé.



Les stratégies de groupe ordinateur ont été récupérées depuis DC01.



Les tests d'accès réalisés avec un compte Finance ont démontré la possibilité de manipuler les fichiers autorisés et le refus d'accès aux ressources des autres départements.



\## 9. Sécurité et investigation



Un scénario de verrouillage de compte a été réalisé à l'aide d'un compte de test dédié.



L'objectif était de vérifier le fonctionnement de la politique de verrouillage et la capacité à rechercher les événements associés dans les journaux Windows.



Une anomalie de journalisation a nécessité un diagnostic des stratégies d'audit effectives et une correction avec auditpol.



La validation de la configuration centralisée par GPO indépendamment des paramètres locaux constitue un point de contrôle complémentaire.



\## 10. Sauvegarde



Une stratégie de sauvegarde a été mise en place comprenant :



\- Sauvegarde de l'état du système.

\- Sauvegarde des GPO.

\- Export des objets Active Directory.

\- Export des zones DNS.

\- Sauvegarde des permissions NTFS.

\- Copie des données partagées.

\- Conservation locale des journaux.

\- Snapshots des machines virtuelles.



Un disque virtuel dédié est utilisé comme destination de sauvegarde.



La présence des sauvegardes a été vérifiée. Une restauration complète n'a cependant pas été réalisée.



\## 11. Limites de l'architecture



Le laboratoire présente plusieurs limites :



\- Absence de redondance du contrôleur de domaine.

\- Hébergement des services de fichiers sur DC01.

\- Sauvegardes conservées sur le même support physique.

\- Absence de test complet de restauration.

\- Absence de centralisation des journaux dans un SIEM.

\- Couverture fonctionnelle à compléter pour certains profils utilisateurs.



Ces limites résultent du périmètre du laboratoire et des ressources disponibles.



\## 12. Perspectives d'évolution



Les améliorations possibles comprennent :



\- Déploiement d'un second contrôleur de domaine.

\- Installation d'un serveur de fichiers dédié.

\- Mise en place d'une stratégie de sauvegarde 3-2-1.

\- Validation d'une restauration en environnement isolé.

\- Centralisation des événements Windows dans Wazuh.

\- Automatisation des contrôles de conformité.

\- Amélioration de la reprise sur erreur des scripts de provisionnement.

\- Renforcement de la séparation des comptes administratifs et utilisateurs.



\## 13. Conclusion



Ce projet a permis de mettre en place une infrastructure Active Directory couvrant la gestion des identités, l'administration centralisée, la gestion des permissions et plusieurs mécanismes de sécurité.



La réalisation a également permis de traiter des problèmes concrets de connectivité, de provisionnement des utilisateurs et de journalisation.



L'environnement constitue une base pour des travaux complémentaires en sécurisation Active Directory, supervision et investigation d'incidents.

