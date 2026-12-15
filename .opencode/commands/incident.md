---
description: Traite un incident de production (diagnostic puis correction par l'équipe)
agent: chef
---
Un incident est signalé en production. Passe en mode incident : appelle le `diagnostic` avec le rapport ci-dessous, mot pour mot, et le chemin de `prod/STATUS.json` s'il existe. Puis suis le mode incident de ton déroulé. Les notes de l'équipe sont dans le dossier `equipe/` (le diagnostic crée `equipe/DIAGNOSTIC.md`).

Incident : $ARGUMENTS
