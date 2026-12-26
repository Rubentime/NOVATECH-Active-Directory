\# Procédure de sauvegarde — NOVATECH Active Directory



\## 1. Objectif



Cette procédure présente les mécanismes de sauvegarde mis en place pour protéger les composants critiques de l'infrastructure NOVATECH.



L'objectif est de disposer des éléments nécessaires à la récupération du contrôleur de domaine, des stratégies de groupe, des configurations réseau, des permissions et des données partagées en cas d'incident.



\## 2. Infrastructure de sauvegarde



Un disque virtuel supplémentaire a été ajouté à DC01 afin de séparer les sauvegardes du volume système.



| Paramètre | Configuration |

|---|---|

| Serveur | DC01 |

| Système | Windows Server 2022 |

| Outil | Windows Server Backup |

| Volume de sauvegarde | E: |

| Capacité | 40 Go |

| Système de fichiers | NTFS |

| Nom du volume | NOVATECH-BACKUP |

| Virtualisation | VMware Workstation |



\## 3. Préparation de l'environnement



La fonctionnalité Windows Server Backup a été installée avec PowerShell.



```powershell

Install-WindowsFeature Windows-Server-Backup

```



Le disque virtuel dédié a ensuite été initialisé avec une table de partition GPT et formaté en NTFS.



La disponibilité du volume a été vérifiée avec les commandes suivantes :



```powershell

Get-Disk

Get-Volume

```



\## 4. Sauvegarde de l'état du système



La sauvegarde de l'état du système permet de conserver les composants essentiels au fonctionnement du contrôleur de domaine.



Elle comprend notamment :



\- La base de données Active Directory.

\- Le répertoire SYSVOL.

\- Le registre Windows.

\- Les composants système nécessaires à la récupération.

\- Les fichiers de démarrage concernés.



La sauvegarde a été réalisée avec la commande suivante :



```powershell

wbadmin start systemstatebackup -backupTarget:E: -quiet

```



La disponibilité de la sauvegarde a ensuite été contrôlée :



```powershell

wbadmin get versions -backupTarget:E:

```



La présence du répertoire WindowsImageBackup a également été vérifiée sur le volume de destination.



\## 5. Sauvegarde des stratégies de groupe



Les objets de stratégie de groupe ont été sauvegardés dans un répertoire dédié.



```powershell

Backup-GPO -All `

&#x20;   -Path "C:\\NOVATECH\\Backups\\GPO" `

&#x20;   -Comment "Sauvegarde infrastructure NOVATECH"

```



Des rapports HTML et XML ont également été générés afin de conserver une représentation lisible des paramètres configurés.



Les rapports facilitent la documentation et l'analyse des stratégies, tandis que les sauvegardes permettent leur restauration.



\## 6. Export des objets Active Directory



Des exports ont été réalisés afin de conserver un inventaire de l'organisation du domaine.



| Fichier | Contenu |

|---|---|

| organizational-units.csv | Unités organisationnelles |

| users.csv | Comptes utilisateurs |

| groups.csv | Groupes de sécurité |

| group-memberships.csv | Appartenances aux groupes |

| computers.csv | Ordinateurs du domaine |

| password-policy.txt | Politique de sécurité des comptes |



Ces fichiers facilitent les contrôles de conformité et la reconstruction manuelle de certaines configurations.



Ils ne remplacent pas une sauvegarde complète d'Active Directory.



\## 7. Export de la configuration DNS



Les zones et les enregistrements DNS ont été exportés afin de conserver une représentation de la configuration du service.



```powershell

Get-DnsServerResourceRecord -ZoneName "novatech.local" |

Export-Clixml "C:\\NOVATECH\\Exports\\Network\\dns-records.xml"

```



Un export de la zone DNS a également été réalisé.



```powershell

$filename = "novatech.local-$(Get-Date -Format 'yyyyMMdd-HHmmss').dns"



Export-DnsServerZone -Name "novatech.local" -FileName $filename

```



Le fichier généré a ensuite été copié dans le répertoire de sauvegarde DNS.



L'utilisation d'un nom horodaté permet de conserver plusieurs versions sans écraser les exports précédents.



\## 8. Sauvegarde des permissions SMB et NTFS



Les configurations des partages SMB et leurs autorisations ont été exportées.



Les listes de contrôle d'accès NTFS ont été sauvegardées avec la commande suivante :



```powershell

icacls "C:\\Shares\\\*" /save "C:\\NOVATECH\\Backups\\NTFS\\permissions.acl" /t /c

```



Cette opération permet de conserver les autorisations discrétionnaires associées aux fichiers et répertoires concernés.



La sauvegarde des permissions est complémentaire à celle des données.



\## 9. Sauvegarde des fichiers et configurations



Les fichiers partagés ont été copiés vers le disque de sauvegarde à l'aide de Robocopy.



```powershell

robocopy C:\\Shares E:\\NOVATECH-Shares /E /COPYALL /DCOPY:DAT /R:2 /W:2

```



Les configurations, scripts, rapports et exports ont également été copiés.



```powershell

robocopy C:\\NOVATECH E:\\NOVATECH-Configuration /E /R:2 /W:2

```



L'option COPYALL permet de conserver les données, les attributs, les horodatages et les informations de sécurité des fichiers.



Les codes de retour Robocopy doivent être contrôlés après chaque opération. Un code supérieur ou égal à 8 indique au moins un échec de copie.



\## 10. Conservation des journaux de sécurité



Les journaux Windows ont été exportés afin de conserver les événements utiles aux investigations et aux analyses ultérieures.



```powershell

wevtutil epl Security "C:\\NOVATECH\\Exports\\Security\\DC01-Security.evtx" /ow:true

```



Le journal opérationnel des stratégies de groupe a également été conservé.



Ces fichiers restent dans l'environnement local du laboratoire et ne sont pas publiés dans le dépôt GitHub.



\## 11. Snapshots VMware



Après les vérifications techniques, les machines virtuelles ont été arrêtées proprement et des snapshots ont été créés.



| Machine | Snapshot |

|---|---|

| DC01 | NOVATECH-DC01-Validated |

| CLIENT01 | NOVATECH-CLIENT01-Validated |



Les snapshots constituent des points de retour pratiques pour les expérimentations réalisées dans le laboratoire.



Ils ne remplacent pas une sauvegarde indépendante et ne constituent pas une stratégie complète de reprise d'activité.



\## 12. Vérification des sauvegardes



| Élément contrôlé | Résultat |

|---|---|

| Disponibilité du disque dédié | Conforme |

| Sauvegarde de l'état du système | Disponible |

| Sauvegardes des GPO | Disponibles |

| Exports Active Directory | Disponibles |

| Exports DNS | Disponibles |

| Sauvegarde des permissions NTFS | Disponible |

| Copie des données partagées | Réalisée |

| Export des journaux | Réalisé |

| Snapshots VMware | Créés |

| Restauration complète | Non testée |



\## 13. Procédure de récupération envisagée



En cas d'incident majeur, la récupération du contrôleur de domaine nécessiterait les opérations suivantes :



1\. Identifier la nature et l'étendue de l'incident.

2\. Sélectionner une sauvegarde antérieure à l'incident.

3\. Préparer un environnement de récupération isolé.

4\. Restaurer l'état du système selon la procédure adaptée à Active Directory.

5\. Vérifier les services AD DS, DNS, Netlogon et SYSVOL.

6\. Contrôler les utilisateurs, les groupes et les stratégies de groupe.

7\. Restaurer les données partagées et leurs permissions si nécessaire.

8\. Vérifier l'authentification et les accès depuis un poste client.



Cette procédure constitue un scénario de récupération envisagé. Elle n'a pas fait l'objet d'un test complet de restauration dans le cadre du projet.



\## 14. Limites et améliorations



La sauvegarde est stockée sur un disque virtuel distinct, mais celui-ci reste hébergé sur le même support physique que les machines virtuelles.



Une défaillance matérielle du poste hôte pourrait donc entraîner la perte simultanée de l'infrastructure et des sauvegardes.



Dans un environnement de production, plusieurs améliorations seraient nécessaires :



\- Mise en place d'une stratégie de sauvegarde 3-2-1.

\- Externalisation des sauvegardes.

\- Chiffrement des données sauvegardées.

\- Automatisation et planification des sauvegardes.

\- Surveillance des erreurs de sauvegarde.

\- Définition des objectifs RPO et RTO.

\- Réalisation régulière de tests de restauration.

\- Protection des sauvegardes contre les modifications non autorisées et les rançongiciels.



\## 15. Conclusion



Les mécanismes mis en place permettent de conserver les principaux composants et configurations de l'infrastructure NOVATECH.



Cette réalisation constitue une première approche de la sauvegarde et de la continuité d'activité dans un environnement Active Directory.



La validation d'une restauration complète et l'externalisation des sauvegardes restent les principales évolutions nécessaires.

