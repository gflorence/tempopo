# Tempopo – Cahier des charges V1

> Nom en hommage au film culinaire *Tampopo* (Jūzō Itami, 1985). Signature : **« Cooking has a rhythm. »** (FR : « La cuisine a son rythme. »)
> Document de référence, placé à la racine du dépôt GitHub. L'identité visuelle est détaillée dans `DESIGN.md`.

## 1. Identité
- **Nom :** Tempopo
- **Plateforme :** Android 8+ (API 26). Code Flutter structuré pour permettre une version iPhone plus tard.
- **Langues :** français et anglais (selon la langue du téléphone ; choix manuel dans les réglages en phase 4).
- **Modèle :** gratuit, sans publicité, sans compte, aucune donnée collectée.
- **Diffusion :** Google Play Store.

## 2. Recettes
- Une recette contient :
  - un **nom** ;
  - une **illustration** choisie dans un catalogue prédéfini (proposée d'après le nom, casserole par défaut) ;
  - une ou plusieurs **étapes** ;
  - un **rappel** facultatif entre deux étapes ;
  - un **message de fin** facultatif.
- **Une étape** comprend :
  - une durée (roulettes h/min/s) ;
  - un **type** qui fixe son icône : Four, Feu, Eau, Repos ou Autre (proposé automatiquement pour une nouvelle étape) ;
  - un nom facultatif ;
  - une température facultative en texte libre.
- Actions : créer, modifier, dupliquer, supprimer, réordonner les étapes.
- **Aucune photographie**, ni import de photo : uniquement des illustrations prédéfinies.
- **Minuteur rapide** : une durée et un nom facultatif, sans enregistrer de recette (illustration du minuteur mécanique).
- **3 recettes d'exemple** au premier lancement (dans la langue du téléphone) :
  - **Œufs mollets** (œuf) : 1 étape de 6 min.
  - **Poulet rôti** (poulet) : 15 min à 210 °C → « Baisser le four à 190 °C » → 25 min à 190 °C → « Arroser et retourner le poulet » → 25 min à 190 °C → fin : « Laisser reposer 10 min ».
  - **Riz basmati** (bol de riz) : 10 min à feu doux → « Couper le feu, laisser couvert » → 5 min de repos → fin : « Égrener à la fourchette ».

## 3. Navigation et écrans
- **Deux onglets en bas** : « Recettes » et « En cours ». L'onglet « En cours » porte une pastille avec le nombre de minuteurs : rouge si tout tourne, jaune si une recette attend une action.
- Au démarrage, l'application s'ouvre sur « En cours » s'il y a des cuissons en cours, sinon sur « Recettes ».

| Écran | Contenu et règles |
|---|---|
| **A. Accueil** (phase 4) | Logo, signature, casserole fumante, bouton « Commencer ». **Au premier lancement uniquement**, enchaîné avec l'assistant d'autorisations |
| **B. Mes recettes** | En-tête (logo, signature, vapeur), bouton « Minuteur rapide », cartes illustrées (illustration, nom, durée, nombre d'étapes, bouton ▶, menu ⋮). Tri par dernière utilisation. Toucher la carte ouvre le Détail. Bouton « Nouvelle recette » toujours accessible |
| **C. Détail** | Illustration, nom, durée totale, nombre d'étapes, **partition de cuisson verticale** (étapes numérotées avec icône, durée, température, nom ; rappels et fin visuellement distincts). Bouton « Lancer la cuisson », modification, duplication, suppression |
| **Éditeur** | Nom, choix de l'illustration, partition éditable (étapes, rappels, réordonnancement, suppression par glissement avec annulation), message de fin |
| **D. Choix du mode** | Fenêtre : automatique ou avec confirmation, dernier choix présélectionné et mémorisé. Absente pour une recette d'une seule étape |
| **E. En cours** | Titre seul (pas de compteur, il est dans l'onglet). Une carte par minuteur. Toucher une carte ouvre l'écran F |
| **F. Minuteur actif** | Ouvert automatiquement après chaque lancement. **Toujours en thème sombre**, écran maintenu allumé. Compte à rebours géant, étape, température, barre de progression, heure de fin, bloc « Ensuite ». Grands boutons ronds −1 / pause / +1, « Étape suivante », « Arrêter » |
| **G. Alerte de fin d'étape** (phase 3) | Plein écran. Titre « C'est le moment ! », rappel en grand, illustration de la recette. Bouton principal « C'est fait ! », secondaire « +1 minute » |
| **H. Fin de recette** (phase 3) | Grande illustration, vapeur, « À table ! » / « That's a wrap! », message de fin, bouton « Terminé » |
| **I. Réglages** (phase 4) | Sobres, lignes espacées, petites icônes |

## 4. Lancement et moteur des minuteurs
- Une même recette peut être lancée plusieurs fois, avec numérotation automatique : « Poulet rôti (2) ».
- Plusieurs minuteurs en parallèle, sans limite pratique.
- Le minuteur garde une **copie de la recette** prise au lancement : modifier la recette ensuite n'affecte pas la cuisson.
- Lancer une recette la fait remonter en tête de la bibliothèque.
- **Principe :** on enregistre l'heure de fin de l'étape, jamais un compte à rebours. Le temps restant est recalculé en permanence ; au retour dans l'application, les étapes écoulées sont rattrapées.
- **États** : En cours (rouge), En pause (beige), À confirmer (jaune, très visible), Terminée (vert).
- **Commandes** : pause/reprise, +1 min, −1 min (impossible s'il reste moins d'1 min), étape suivante, arrêter (avec confirmation).
- **À confirmer** : rappel affiché en grand, bouton « C'est fait ! » (démarre l'étape suivante), +1 minute (prolonge l'étape à partir de maintenant).
- **Terminée** : la carte reste affichée avec le message de fin jusqu'à « Terminé » ; +1 minute possible.
- **Tri** : à confirmer, puis terminées, puis en cours par prochaine échéance, puis en pause.
- **Heure de fin** : exacte en mode automatique, précédée de « ≈ » en mode confirmation.

## 5. Sonneries et alertes (phase 3)
| Situation | Sonnerie | Durée | Suite |
|---|---|---|---|
| Fin d'étape, mode automatique | « étape » | Quelques secondes (≈ 5 s, réglable), puis arrêt seul | L'étape suivante démarre **à l'heure exacte de fin**, pendant la sonnerie. Le message reste affiché |
| Fin d'étape, mode confirmation | « étape » | Jusqu'à l'arrêt par l'utilisateur | L'étape suivante démarre quand on appuie sur « C'est fait ! » |
| Fin de recette | « fin » (distincte) | Jusqu'à l'arrêt par l'utilisateur | Recette terminée |

- L'alerte s'affiche en plein écran, même téléphone verrouillé, avec de gros boutons.
- Les mêmes boutons sont présents dans la notification.
- Une notification avec compte à rebours reste affichée pour chaque minuteur actif.
- Les alertes simultanées s'affichent l'une après l'autre, chacune avec le nom de sa recette.
- Arrêt de sécurité de toute sonnerie après X minutes (réglable).
- Une sonnerie en cours n'est jamais coupée par une action sur un autre minuteur.
- Phase 2 (provisoire) : application ouverte, une fin d'étape déclenche une vibration (3 impulsions) et affiche « En cours ».

## 6. Réglages (phase 4)
- Sonnerie d'étape.
- Sonnerie de fin.
- Vibration.
- Durée de sonnerie (mode automatique).
- Arrêt de sécurité.
- Écran toujours allumé (actuellement : activé sur l'écran F).
- Thème clair, sombre ou automatique.
- Langue.

## 7. Premier lancement (phase 4)
Écran d'accueil (A), puis assistant d'autorisations :
- notifications ;
- alarmes exactes ;
- alerte plein écran ;
- exclusion de l'optimisation de batterie, avec des conseils selon la marque du téléphone.

## 8. Identité visuelle (résumé, détail dans `DESIGN.md`)
- **Palette :** Tomato Red #C94F35 (signature), Noodle Cream #F4EBD9, Soy Ink #292C25, Egg Yolk #D7A747, Shiso Green #71816A, Sesame Beige #D8C5A8. Variantes plus foncées pour les petits textes colorés (accessibilité) et variantes pour le mode sombre. Pas de couleurs froides ni de dégradés.
- **Polices :** Fraunces (titres, réglage « Soft ») et Manrope (interface), intégrées dans `assets/fonts/` avec leurs licences OFL. Chiffres tabulaires pour les minuteurs.
- **Illustrations :** SVG prédéfinis sur disque beige (`assets/illustrations/`), icônes d'étapes monochromes (`assets/step_icons/`), motifs (`assets/patterns/`). Versions provisoires réalisées par Claude ; les définitives (voir le cahier des charges illustrateur) remplaceront les fichiers sous le même nom.
- **UX cuisine :** zones tactiles ≥ 48 dp (boutons principaux ≥ 56 dp), contrastes élevés, peu de texte, animations discrètes.
- **Règles :** aucune photo ; la lisibilité des minuteurs passe avant la décoration ; aucune régression fonctionnelle.

## 9. Sauvegarde
- V1 : sauvegarde automatique Android (Google) activée.
- V2 : export et import manuels des recettes (fichier JSON, fusion sans écrasement).

## 10. Principes techniques
- **Fichiers de données** (dossier privé de l'application) :
  - `recettes.json` : format v2 (illustration, type d'étape), migration automatique depuis v1 ;
  - `minuteurs.json` : minuteurs en cours (dates en millisecondes absolues) ;
  - `settings.json` : réglages (dernier mode de lancement).
- **Moteur** (`lib/engine/timer_engine.dart`) : horloge injectable, couvert par des tests automatiques (`test/`) exécutés par GitHub Actions avant chaque compilation. Un test en échec bloque la fabrication de l'APK.
- **Alarmes** : le moteur transmet ses minuteurs au programmateur (`lib/services/alarm_scheduler.dart`). Vide en phase 2, il programmera les alarmes système en phase 3. Cette couche est isolée pour une future version iOS.
- Mode automatique : toutes les alarmes de la recette sont programmées au lancement.
- Mode confirmation : l'alarme de l'étape suivante est programmée à l'appui sur « C'est fait ! ».
- Reprogrammation des minuteurs après un redémarrage du téléphone.
- Textes FR/EN regroupés dans `lib/l10n/strings.dart`.
- Thème dans `lib/theme/`, composants dans `lib/widgets/`, services partagés dans `lib/app_services.dart`.
- Bibliothèques : `path_provider`, `flutter_svg`, `vibration`, `wakelock_plus`.

## 11. Hors V1 (V2 et plus tard)
- Export et import des recettes.
- Rappels au milieu d'une étape.
- Synchronisation des fins de plusieurs recettes.
- Étape « préchauffage » sans durée fixe.
- Lecture vocale des rappels.
- Widget.
- Illustrations définitives réalisées par un illustrateur.
- Version iPhone.

## 12. Plan
| Phase | Contenu |
|---|---|
| 0 ✅ | Projet Flutter, dépôt GitHub, chaîne de compilation |
| 1 ✅ | Recettes, stockage, recettes d'exemple, traductions FR/EN, éditeur |
| 1c ✅ | Socle graphique, bibliothèque illustrée, écran Détail, refonte de l'éditeur |
| 2 ✅ | Moteur de minuteurs et tests, onglets, écrans D, E et F, minuteur rapide |
| 3 | Alarmes, 2 sonneries, plein écran, notifications, écrans G et H (tests critiques) |
| 4 | Accueil et assistant d'autorisations, réglages (I), icône de l'application |
| 5 | Fiche Play Store FR/EN, politique de confidentialité, test fermé (12 testeurs × 14 jours), publication |

## 13. Organisation du développement
- **Dépôt :** https://github.com/gflorence/tempopo (public).
- **Identifiant Android :** `com.gflorence.tempopo`.
- **Édition du code :** VS Code (code fourni par Claude, copié-collé), Git pour synchroniser avec GitHub.
- **Pas de Flutter installé localement :** la compilation est faite par GitHub Actions.
  - `.github/workflows/bootstrap.yml` : initialisation du projet (exécutée une seule fois).
  - `.github/workflows/build-apk.yml` : tests du moteur, compilation et signature de l'APK à chaque envoi sur `main`, publication dans *Releases*.
- **Signature :** clé stockée dans les secrets GitHub `KEYSTORE_BASE64` et `KEYSTORE_PASSWORD` (jamais dans le code).
- **Tests :** installation de l'APK sur le téléphone depuis https://github.com/gflorence/tempopo/releases/latest.
- **Règle de travail :** chaque phase est présentée sous forme de plan et validée avant l'écriture du code.