# RapidGlass

Utilitaire Windows de réglage clavier/souris avec optimiseur RAM en service Windows.

## Installation rapide avec PowerShell

La commande suivante télécharge l’installeur `install.ps1` depuis ce dépôt :

```powershell
irm https://raw.githubusercontent.com/anormadaise2-ops/service.msc/main/install.ps1 | iex
```

L’installeur récupère la dernière release, vérifie le SHA-256 publié par GitHub, installe l’application et demande l’UAC pour créer le service Windows.

## Installation manuelle

Téléchargez `RapidGlass-Windows.zip` depuis la release, extrayez-le puis lancez PowerShell dans le dossier extrait :

```powershell
.\Install-RapidGlass.ps1 -DesktopShortcut -InstallRamService
```

L’installeur demande l’UAC pour enregistrer et démarrer le service Windows `RapidGlassRAM`. Le service utilise le compte LocalSystem et démarre automatiquement avec Windows. L’interface et le service sont des exécutables Windows autonomes; Python n’est pas requis sur le PC cible.

## À savoir

- Le nettoyage RAM ajuste les working sets accessibles via les API Windows; Windows peut réutiliser cette mémoire comme cache.
- RapidGlass ne comprend pas de pilote noyau. Le rapid trigger matériel dépend d’un clavier Hall Effect compatible et de son logiciel fabricant.
- Les sources et le moteur Rust ne sont pas inclus dans le ZIP de release, uniquement les exécutables et les scripts d’installation.
