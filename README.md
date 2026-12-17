Français

# Nostromo

Une petite application pour macOS qui permet de **réassigner les touches** des pads de jeu Belkin Nostromo et Razer Tartarus, sans pilote à installer et sans logiciel du constructeur.
L'application est en Français et en Anglais.

*Par Slywood. Réalisée avec l'aide de Claude.*


## Pads pris en charge

| Pad | Touches | Molette |
|---|---|---|
| Belkin Nostromo n52 | 14 + pouce, pavé directionnel, barre | oui |
| Belkin Nostromo n52te | 14 + pouce, pavé directionnel, barre | oui |
| Razer Tartarus V1 | 15 + pouce, pavé directionnel, barre | non |
| Razer Tartarus V2 | 20 + pouce, pavé directionnel | oui |

## Fonctionnalités

- Réassignation d'une touche du pad vers **une autre touche du clavier**, y compris le pavé numérique et les touches F1 à F19.
- **Capture au clavier** : cliquez sur une touche du pad, puis appuyez sur la touche voulue.
- **Molette** : haut, bas et clic réassignables.
- **Profils** nommés (créer, renommer, supprimer), avec des réglages séparés pour chaque pad dans un même profil.
- **Export et import** de la configuration au format JSON.
- Application discrète dans la **barre des menus**, avec option d'ouverture à la connexion.
- Les réglages sont réappliqués automatiquement après un rebranchement ou une sortie de veille.
- Thème de couleurs propre à chaque pad.

## Comment ça marche

Les touches sont réassignées avec `hidutil`, l'outil intégré à macOS, pour **un seul appareil à la fois** : aucune extension système ni pilote n'est installé. Quitter l'application rend au pad ses touches d'origine.

La molette est gérée à part, car macOS la considère comme une souris : l'application lit ses mouvements et envoie à la place la touche choisie.

## Installation

Il faut un Mac avec **macOS 13 ou plus récent** et **Apple silicon**.

1. Installez les outils de développement : `xcode-select --install`
2. Téléchargez ce dépôt et décompressez-le.
3. Dans le Terminal, tapez `bash ` (avec une espace), glissez `build.sh` dans la fenêtre, puis validez.
4. Déplacez `Nostromo.app` dans le dossier Applications et ouvrez-la.

### Autorisations

Dans Réglages Système → Confidentialité et sécurité, ajoutez Nostromo à :

- **Surveillance de l'entrée** (obligatoire) ;
- **Accessibilité** (nécessaire pour la molette).

L'application n'est signée que localement. Après **chaque reconstruction**, macOS peut la traiter comme une nouvelle application : supprimez-la des deux listes avec le bouton **−**, puis rajoutez-la avec **+**, et relancez-la.

## Utilisation

1. Choisissez votre modèle dans le menu **Modèle**.
2. Cliquez sur une touche du pad affichée à l'écran.
3. Choisissez son action dans la liste, ou utilisez **Capturer au clavier**.
4. Utilisez **Exporter…** pour garder une copie de vos profils.

Sur un clavier français, les touches de la rangée du haut donnent des symboles sans la touche Maj. Pour obtenir des chiffres, choisissez les entrées **« Pavé »**.

## Limites

- Une touche du pad ne peut être réassignée qu'à **une seule touche** : pas de raccourcis combinés (⌘C…), de macros ni de seconde couche.
- **Karabiner-Elements** doit être désactivé pour le pad concerné, sinon il passe avant l'application.
- Les signaux d'origine des Tartarus (surtout le V1) viennent de sources publiques et n'ont pas tous été vérifiés sur le matériel. Si une touche ne réagit pas comme prévu, ouvrez une *issue* en indiquant son numéro et ce qu'elle tape sans l'application.
- Testé avec un Nostromo n52 sous macOS Golden Gate.

## Installation rapide (sans compiler)

Téléchargez `Nostromo.dmg` depuis la page [Releases](../../releases) (Apple silicon, macOS 13 ou plus récent).

1. Ouvrez le DMG et glissez `Nostromo.app` dans le dossier **Applications**.
2. Ouvrez l'application. macOS affichera un message indiquant qu'elle ne peut pas être vérifiée : c'est normal, elle n'est pas signée par un compte développeur Apple payant.
3. Allez dans **Réglages Système → Confidentialité et sécurité**, descendez jusqu'au message concernant Nostromo, puis cliquez sur **Ouvrir quand même** et confirmez.
4. Ajoutez Nostromo dans **Surveillance de l'entrée** et **Accessibilité** (voir « Autorisations »).

Si vous préférez, vous pouvez retirer le blocage depuis le Terminal :

```
xattr -dr com.apple.quarantine /Applications/Nostromo.app
```

Le code source est entièrement public : vous pouvez le lire et compiler vous-même l'application (voir « Installation »), ce qui évite cet avertissement.

## Dépannage

| Problème | Solution |
|---|---|
| Rien ne change | Supprimez puis rajoutez Nostromo dans **Surveillance de l'entrée**, et relancez l'application. |
| La molette ne répond pas | Faites la même manipulation dans **Accessibilité**. Un message « Molette… » s'affiche en bas de la fenêtre en cas de refus. |
| Les touches d'origine reviennent | L'application est fermée : relancez-la, ou activez « Ouvrir à la connexion ». |
| Effacer toutes les réassignations à la main | `hidutil property --matching '{"VendorID":1293,"ProductID":2069}' --set '{"UserKeyMapping":[]}'` (pour un Tartarus, remplacez par `"VendorID":5426` et le `ProductID` du pad). |

## Contribuer

Les retours sont les bienvenus, en particulier pour **vérifier les signaux d'origine des Tartarus**. Dans une *issue*, indiquez votre modèle, la version de macOS et, si possible, ce que montre **Karabiner-EventViewer** quand vous appuyez sur la touche.

## Avertissement

Ce projet est indépendant : il n'est ni affilié, ni approuvé, ni soutenu par Belkin ou Razer. Belkin, Nostromo, Razer et Tartarus sont des marques de leurs propriétaires respectifs. Le logiciel est fourni tel quel, sans garantie.

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


English

# Nostromo

A small macOS app that lets you **remap the keys** of Belkin Nostromo and Razer Tartarus gaming keypads, with no driver to install and no manufacturer software.
This application is in French and English.

*By Slywood. Made with the help of Claude.*

## Supported pads

| Pad | Keys | Scroll wheel |
|---|---|---|
| Belkin Nostromo n52 | 14 + thumb button, directional pad, space bar | yes |
| Belkin Nostromo n52te | 14 + thumb button, directional pad, space bar | yes |
| Razer Tartarus V1 | 15 + thumb button, directional pad, space bar | no |
| Razer Tartarus V2 | 20 + thumb button, directional pad | yes |

## Features

- Remap a pad key to **another keyboard key**, including the numeric keypad and F1 to F19.
- **Keyboard capture**: click a key on the pad, then press the key you want.
- **Scroll wheel**: up, down and click can all be remapped.
- Named **profiles** (create, rename, delete), with separate settings for each pad inside the same profile.
- **Export and import** of your configuration as a JSON file.
- Discreet **menu bar** app, with an option to open at login.
- Settings are reapplied automatically after unplugging the pad or waking the Mac.
- A color theme for each pad.

## How it works

Keys are remapped with `hidutil`, the tool built into macOS, for **one device at a time**: no system extension or driver is installed. Quitting the app gives the pad its original keys back.

The scroll wheel is handled separately, because macOS sees it as a mouse: the app reads its movements and sends the key you chose instead.

## Installation

You need a Mac with **macOS 13 or later** and **Apple silicon**.

1. Install the developer tools: `xcode-select --install`
2. Download this repository and unzip it.
3. In Terminal, type `bash ` (with a space), drag `build.sh` into the window, then press Enter.
4. Move `Nostromo.app` to the Applications folder and open it.

### Permissions

In System Settings → Privacy & Security, add Nostromo to:

- **Input Monitoring** (required);
- **Accessibility** (needed for the scroll wheel).

The app is only signed locally. After **every rebuild**, macOS may treat it as a new app: remove it from both lists with the **−** button, add it again with **+**, and relaunch it.

## Usage

1. Choose your pad in the **Modèle** (Model) menu.
2. Click a key of the pad shown on screen.
3. Choose its action from the list, or use **Capturer au clavier** (Capture from keyboard).
4. Use **Exporter…** (Export…) to keep a copy of your profiles.

Note that the app's interface is currently in French. On a French keyboard, the keys of the top row give symbols unless Shift is held. To get digits, choose the **"Pavé"** (numeric keypad) entries.

## Limitations

- A pad key can only be remapped to **a single key**: no key combinations (⌘C…), macros or second layer.
- **Karabiner-Elements** must be disabled for the pad in question, otherwise it takes priority over the app.
- The default signals of the Tartarus pads (especially the V1) come from public sources and have not all been verified on real hardware. If a key does not behave as expected, open an *issue* with its number and what it types without the app.
- Tested with a Nostromo n52 on macOS Golden Gate.

## Quick install (no compiling)

Download `Nostromo.dmg` from the [Releases](../../releases) page (Apple silicon, macOS 13 or later).

1. Open the DMG and drag `Nostromo.app` into the **Applications** folder.
2. Open the app. macOS will say it cannot be verified: this is expected, as it is not signed with a paid Apple developer account.
3. Go to **System Settings → Privacy & Security**, scroll down to the message about Nostromo, click **Open Anyway** and confirm.
4. Add Nostromo to **Input Monitoring** and **Accessibility** (see "Permissions").

If you prefer, you can remove the block from Terminal:

```
xattr -dr com.apple.quarantine /Applications/Nostromo.app
```

The source code is fully public: you can read it and build the app yourself (see "Installation"), which avoids this warning.

## Troubleshooting

| Problem | Solution |
|---|---|
| Nothing changes | Remove and re-add Nostromo in **Input Monitoring**, then relaunch the app. |
| The scroll wheel does not respond | Do the same in **Accessibility**. A message starting with "Molette…" appears at the bottom of the window if access is denied. |
| The original keys come back | The app is closed: relaunch it, or enable "Ouvrir à la connexion" (Open at login). |
| Clearing all remappings by hand | `hidutil property --matching '{"VendorID":1293,"ProductID":2069}' --set '{"UserKeyMapping":[]}'` (for a Tartarus, use `"VendorID":5426` and the pad's `ProductID`). |

## Contributing

Feedback is welcome, especially to **verify the default signals of the Tartarus pads**. In an *issue*, include your model, your macOS version and, if possible, what **Karabiner-EventViewer** shows when you press the key.

## Disclaimer

This project is independent: it is not affiliated with, endorsed by or supported by Belkin or Razer. Belkin, Nostromo, Razer and Tartarus are trademarks of their respective owners. The software is provided as is, without warranty.

