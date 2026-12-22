# RapidGlass

Utilitaire Windows de réglage clavier/souris avec optimiseur RAM en service Windows.

## Téléchargement et installation

Téléchargez `RapidGlass-Windows.zip` depuis la release, extrayez-le puis lancez PowerShell dans le dossier extrait :

```powershell
.\Install-RapidGlass.ps1 -DesktopShortcut -InstallRamService
```

L’installeur demande l’UAC pour enregistrer et démarrer le service Windows `RapidGlassRAM`. Le service utilise le compte LocalSystem et démarre automatiquement avec Windows. L’interface et le service sont des exécutables Windows autonomes; Python n’est pas requis sur le PC cible.

## À savoir

- Le nettoyage RAM ajuste les working sets accessibles via les API Windows; Windows peut réutiliser cette mémoire comme cache.
- RapidGlass ne comprend pas de pilote noyau. Le rapid trigger matériel dépend d’un clavier Hall Effect compatible et de son logiciel fabricant.
- Les sources et le moteur Rust ne sont pas inclus dans le ZIP de release, uniquement les exécutables et les scripts d’installation.
