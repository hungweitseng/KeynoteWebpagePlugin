<!-- translated-from: 2a61ce67e40d7748 -->
<!-- LANGUAGES:START -->
[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · **Français** · [Deutsch](README.de.md)
<!-- LANGUAGES:END -->

# KeynoteWebpage — des pages web en direct sur vos diapositives Keynote

KeynoteWebpage est une petite app de la barre des menus de macOS qui place des pages web en
direct et cliquables sur vos diapositives Keynote. Vous marquez un emplacement sur une
diapositive avec un élément de substitution portant une adresse web. Pendant le diaporama,
KeynoteWebpage affiche la vraie page exactement à cet endroit, et elle disparaît lorsque vous
quittez la diapositive.

## Installation

**Téléchargement :** ouvrez `Release/KeynoteWebpage.dmg` et faites glisser KeynoteWebpage dans
Applications.

**Ou compilez-la vous-même.** Il faut macOS 13 ou ultérieur et Xcode ou les Command Line
Tools (`xcode-select --install`) :

```bash
git clone https://github.com/hungweitseng/KeynoteWebpagePlugin.git
cd KeynoteWebpagePlugin
./build.sh
open KeynoteWebpage.app
```

L’icône de KeynoteWebpage, un écran avec un globe, apparaît dans la barre des menus. Pour
travailler sur le code dans Xcode, ouvrez `Package.swift`.

**Autorisez-la à contrôler Keynote.** La première fois que KeynoteWebpage communique avec
Keynote, macOS demande si KeynoteWebpage peut contrôler Keynote. Cliquez sur **OK**. Si vous
l’avez manqué, activez-le dans Réglages Système → Confidentialité et sécurité →
Automatisation → KeynoteWebpage → Keynote.

## Placer une page web sur une diapositive

Utilisez l’une de ces méthodes :

- **Menu :** choisissez *Insérer un objet web sur la diapositive actuelle…* dans le menu de
  KeynoteWebpage et saisissez une adresse. Un cadre portant `web: <adresse>` est ajouté.
  Déplacez-le et redimensionnez-le là où la page doit apparaître.
- **Figure ou zone de texte :** créez-en une dont le texte commence par `web:`, par exemple
  `web: https://www.ece.ucr.edu`. Le `https://` est facultatif.
- **Image :** utilisez une capture de la page comme élément de substitution, pour que la
  diapositive reste correcte même sans KeynoteWebpage. Indiquez `web: <adresse>` dans la
  description de l’image (Format → Image → Description).
- **Notes de l’intervenant :** une ligne `web: <adresse>` remplit **toute la diapositive**
  avec la page.

Une diapositive peut contenir plusieurs pages web.

### Arrière-plan transparent

Ajoutez le mot `transparent` après l’adresse, comme dans
`web: https://example.com transparent`, ou cochez *Arrière-plan transparent* dans la zone
d’insertion. L’arrière-plan propre de la page est supprimé pour laisser voir votre
diapositive. Les parties que le site dessine lui-même, comme les panneaux et les barres
d’outils, gardent leurs couleurs : la transparence obtenue dépend donc du site.

Un cadre transparent inséré depuis le menu est rendu invisible (opacité 0) pour ne pas
apparaître à travers la page. Pour le sélectionner plus tard, cliquez à son emplacement ou
appuyez sur ⌘A sur la diapositive. Pour le revoir, augmentez son opacité dans Format → Style.

## Présenter

Lancez le diaporama comme d’habitude, en plein écran ou avec Lecture → Dans une fenêtre. Sur
une diapositive marquée, la page apparaît par-dessus son élément de substitution.

- **Souris :** cliquez sur les liens, faites défiler et remplissez des formulaires
  directement sur la diapositive. Keynote masque le pointeur en lecture plein écran ;
  KeynoteWebpage dessine donc son propre pointeur au-dessus des pages web. Pour voir le
  pointeur sur toutes les diapositives, activez Keynote → Réglages → Diaporama → « Afficher
  le pointeur lors de l’utilisation de la souris ou du trackpad ».
- **Télécommande, Page préc., Page suiv. et Échap** contrôlent toujours Keynote, même après
  avoir cliqué dans une page.
- **Les touches fléchées et la barre d’espace** font défiler la page une fois que vous avez
  cliqué dedans. Utilisez la télécommande ou Page suiv. pour avancer.
- **Les pages restent chargées** pendant la session : en revenant à une diapositive, vous
  retrouvez la page telle que vous l’avez laissée. *Recharger les pages* dans le menu les
  réinitialise.
- **Les connexions sont mémorisées** : un site auquel vous vous connectez une fois le reste.
- **Plusieurs écrans :** KeynoteWebpage détermine quel écran affiche le diaporama. S’il se
  trompe, choisissez l’écran sous *Écran du diaporama* dans le menu.

## Langues

L’app suit la langue de votre Mac : English, 繁體中文, 简体中文, 日本語, 한국어, Español,
Français et Deutsch. Pour l’utiliser dans une autre langue que celle du Mac, choisissez-en
une pour KeynoteWebpage dans Réglages Système → Général → Langue et région → Apps.

Ce README et les textes de l’app sont traduits automatiquement. Lorsque `README.md` ou
`Localization/en.lproj` change sur `main`, une GitHub Action
(`.github/workflows/translate.yml`) exécute `scripts/translate.py`, qui utilise l’API Claude
pour ne mettre à jour que ce qui a changé, puis valide le résultat. Elle nécessite un secret
de dépôt nommé `ANTHROPIC_API_KEY`. Vous pouvez aussi le lancer vous-même :

```bash
ANTHROPIC_API_KEY=... python3 scripts/translate.py
```

Pour ajouter une langue, ajoutez-la à `LANGS` dans `scripts/translate.py` et lancez le script
avec `--force`. `build.sh` inclut dans l’app chaque dossier de `Localization/`. Les
corrections manuelles d’un texte traduit de l’app sont conservées jusqu’à ce que son texte
anglais change.

## Dépannage

- La première ligne du menu indique ce que voit KeynoteWebpage : si un diaporama est en cours
  et combien de pages web se trouvent sur la diapositive actuelle.
- *Tester la superposition* affiche une page d’exemple au centre de l’écran pendant
  5 secondes, pour vérifier que KeynoteWebpage peut dessiner au-dessus des autres apps.
- *Ouvrir le journal* ouvre `~/Library/Logs/KeynoteWebpage.log`, qui consigne chaque étape :
  le diaporama, les éléments de substitution trouvés, la fenêtre du diaporama et
  l’emplacement de chaque page.

## Limites connues

- Les éléments de substitution placés dans un **groupe** ne sont pas détectés.
  Dissociez-les.
- La **rotation** est ignorée. La page est toujours un rectangle droit.
- Les **animations de composition** de l’élément de substitution sont ignorées. La page
  apparaît dès que la diapositive apparaît.
- Avec Lecture → Dans une fenêtre, la page peut être décalée de quelques points selon la
  barre de titre de la fenêtre.
- La page recouvre tout ce qui se trouve au-dessus de l’élément de substitution sur la
  diapositive.

## Fonctionnement

`KeynoteBridge.swift` interroge Keynote via AppleScript, environ trois fois par seconde, pour
savoir si un diaporama est en cours et quelle diapositive est affichée. Quand la diapositive
change, il lit sa taille ainsi que chaque figure, zone de texte, image et ligne de notes de
l’intervenant portant `web:`. `SlideLocator.swift` trouve la fenêtre du diaporama, y ajuste
la diapositive comme le fait Keynote et convertit la position de chaque élément de
substitution en coordonnées d’écran. `WebPanel.swift` est une fenêtre WebKit sans bordure
qui flotte au-dessus du diaporama sans prendre le focus, si bien que Keynote continue de
répondre à votre télécommande.
