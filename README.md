# Facebook Page MCP — Version distante (Render Free + Supabase)

Serveur MCP HTTP (`StreamableHTTP`) autonome avec :
- persistance des jetons permanents Facebook dans **Supabase** (survit aux redémarrages de Render Free),
- page `/upload` protégée par mot de passe (`MCP_AUTH_TOKEN`) pour déposer temporairement une photo/vidéo dans **Supabase Storage**,
- suppression automatique des photos temporaires juste après publication (et outil `delete_temp_media` pour les vidéos/Reels).

---

## 1. Préparer Supabase (gratuit)

1. Dans **Supabase → SQL Editor**, exécutez le contenu de `supabase.sql`.
2. Dans **Supabase → Storage**, créez un bucket nommé **`fb-temp-media`** et cochez **Public bucket**.
3. Dans **Supabase → Project Settings → API**, notez :
   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`

---

## 2. Déployer sur Render (plan Free)

1. Poussez ce dossier `remote-render/` sur un dépôt GitHub (ou utilisez le `render.yaml` fourni).
2. Créez un **Web Service** sur Render pointant sur ce dossier (`Build Command`: `npm install --omit=dev`, `Start Command`: `node server.js`).
3. Ajoutez les variables d'environnement :
   - `MCP_AUTH_TOKEN` : un secret long de votre choix (sert à protéger `/mcp` et `/upload`)
   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`
   - `SUPABASE_STORAGE_BUCKET` = `fb-temp-media`
   - `FB_APP_ID`
   - `FB_APP_SECRET`
   - `FB_USER_TOKEN` (jeton court du Graph API Explorer ; l'échange vers des jetons permanents est fait automatiquement au premier appel et sauvegardé dans Supabase)
   - `FB_TIMEZONE` = `Europe/Paris` *(optionnel)*

---

## 3. Connecter à Claude (Web, Mobile et Desktop)

### Option A — Claude Web & Mobile (téléphone)
Dans **Claude → Paramètres → Connecteurs → Ajouter un connecteur personnalisé**, collez simplement l'URL secrète :
```text
https://VOTRE-APP.onrender.com/mcp/VOTRE_MCP_AUTH_TOKEN
```

### Option B — Claude Desktop (via `mcp-remote` avec header Bearer)

Dans `claude_desktop_config.json` (via `mcp-remote`, déjà compatible avec le header Bearer) :

```json
{
  "mcpServers": {
    "facebook-remote": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-remote",
        "https://VOTRE-APP.onrender.com/mcp",
        "--header",
        "Authorization: Bearer VOTRE_MCP_AUTH_TOKEN"
      ]
    }
  }
}
```

---

## 4. Publier une photo ou vidéo

1. Ouvrez `https://VOTRE-APP.onrender.com/upload` (sur PC ou téléphone).
2. Entrez votre `MCP_AUTH_TOKEN` (mémorisé localement dans votre navigateur).
3. Déposez la photo ou vidéo → copiez le lien généré et collez-le dans Claude.
4. Pour les **photos**, le serveur supprime automatiquement le fichier de Supabase dès que Facebook l'a publié. Pour les **vidéos / Reels**, demandez à Claude d'appeler `delete_temp_media` une fois la vidéo traitée.
