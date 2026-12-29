# NinjaOne Remote Desktop (Cloud RDP) sous Linux en 1 clic

Contournement communautaire (non officiel) pour lancer **NinjaOne Remote Desktop (Cloud RDP)** depuis Linux (**Ubuntu / Debian**) en un seul clic sur **Connect**, avec :
- **Connexion automatique** via les Credentials NinjaOne (jeton SSO `NJSO_`, sans VPN ni saisie manuelle de mot de passe)
- **Mode fenêtré redimensionnable** (`+dynamic-resolution`)
- **Presse-papier bidirectionnel** (`+clipboard`)
- **Nettoyage automatique** du fichier `.rdp` temporaire (`chmod 600`, aucun fichier qui traîne dans `~/Téléchargements`)
- **Aucun impact** sur votre client `.rdp` habituel (ex. Remmina)

> Ne pas confondre avec *NinjaOne Remote* : ce dépôt concerne uniquement **Remote Desktop (Cloud RDP)**.

---

## Pourquoi ça ne fonctionne pas nativement sous Linux ?

1. Au clic sur **Connect**, NinjaOne passe une URL `rdp://...` non standard à `window.open()` (au lieu de télécharger un `.rdp`), ce qui provoque une `SyntaxError` dans les navigateurs sous Linux.
2. Le tunnel éphémère (`tun-*.ninjarmm.com:<port>`) est **à usage unique**, refuse TLS (`SSL_NOT_ALLOWED_BY_SERVER`) et exige la **sécurité RDP standard** (`/sec:rdp`).
3. Le nom d'utilisateur `NJSO_<jeton>` est un jeton SSO temporaire échangé côté NinjaOne contre le Credential choisi : il suffit de le passer tel quel à `xfreerdp3` avec `/sec:rdp /p:`.

---

## Installation (2 minutes)

### 1. Installer le lanceur Linux
Téléchargez et exécutez [`install.sh`](./install.sh) dans un terminal :

```bash
bash install.sh
```

*(Le script installe `xfreerdp3` si besoin sur Debian/Ubuntu, crée `~/.local/bin/ninjaone-rdp` et enregistre le protocole `ninja-rdp://` via `xdg-mime`.)*

### 2. Installer le userscript dans votre navigateur
1. Installez l'extension **Violentmonkey** (recommandé, open source) ou **Tampermonkey**.
2. **Navigateurs Chromium (Opera, Chrome, Brave, Edge) :** ouvrez les détails de l'extension Violentmonkey et activez **« Autoriser les scripts utilisateur »**.
3. Vérifiez que l'**interrupteur global** dans la popup Violentmonkey est **activé**.
4. Ouvrez [`ninjaone-rdp.user.js`](./ninjaone-rdp.user.js) dans ce dépôt et cliquez sur **Raw** : Violentmonkey propose automatiquement de l'installer.

> **Domaine personnalisé :** si votre portail NinjaOne utilise un domaine autre que `ninjarmm.com`, `ninjaone.com`, `rmmservice.eu` ou `rmmservice.com`, ajoutez `// @match https://votre-domaine/*` dans l'en-tête du script.

### 3. Premier lancement
1. Rechargez (`F5`) votre onglet NinjaOne : l'icône Violentmonkey doit afficher un petit **`1`**.
2. Choisissez un Credential dans **Remote Desktop** puis cliquez sur **Connect**.
3. Dans la popup du navigateur, cochez **« Toujours autoriser… »** → **Ouvrir NinjaOne Cloud RDP**.

---

## Utilisation & raccourcis
- **Mode fenêtré adaptatif :** la fenêtre s'ouvre à 90 % de l'écran et adapte la résolution Windows en direct quand vous la redimensionnez.
- **Plein écran à la demande :** `Ctrl + Alt + Entrée` pour basculer en plein écran ou revenir en fenêtre.
- **Presse-papier :** copier-coller actif dans les deux sens.

---

## Dépannage rapide

| Symptôme | Vérification / Solution |
| --- | --- |
| Pas de badge `1` sur Violentmonkey | Activer l'interrupteur global dans la popup Violentmonkey, activer *« Autoriser les scripts utilisateur »* dans les détails de l'extension, vérifier `@match`, puis recharger (`F5`). |
| Rien ne se passe au clic sur *Connect* | Ouvrir la console (`F12`) et tester `window.location.href = 'ninja-rdp://open?data=dGVzdA'`. Si la popup apparaît, le handler Linux fonctionne : vérifier que `[NinjaOne RDP] Hook window.open actif` s'affiche en console. |
| Erreur ou fermeture immédiate | Consulter les logs : `tail -n 30 ~/.cache/ninjaone-rdp.log`. |

---

## Désinstallation
1. Supprimez le script dans Violentmonkey.
2. Exécutez dans un terminal :
```bash
rm -f ~/.local/bin/ninjaone-rdp \
      ~/.local/share/applications/ninjaone-rdp.desktop \
      ~/.cache/ninjaone-rdp.log
update-desktop-database ~/.local/share/applications
```

---

## Avertissement
Projet communautaire indépendant, non affilié à NinjaOne. Testé sur **Ubuntu 26.04** avec **FreeRDP 3 (`xfreerdp3`)** et **Opera / Chromium + Violentmonkey**.
