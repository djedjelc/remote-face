# Facebook Page MCP — Version distante (Render Free + Supabase)

Serveur MCP HTTP (`StreamableHTTP`) autonome, **100 % hébergé en ligne** (zéro terminal, zéro code à installer) :
- persistance des jetons permanents Facebook dans **Supabase** (survit aux redémarrages de Render Free),
- page `/upload` protégée par mot de passe (`MCP_AUTH_TOKEN`) pour déposer temporairement une photo/vidéo depuis PC ou téléphone dans **Supabase Storage**,
- suppression automatique des photos temporaires juste après publication (et outil `delete_temp_media` pour les vidéos/Reels).

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/djedjelc/remote-face)

---

## 1. Préparer Supabase (gratuit)

1. Créez un projet gratuit sur [Supabase](https://supabase.com/).
2. Dans **Supabase → SQL Editor**, collez et exécutez le contenu de [`supabase.sql`](./supabase.sql).
3. Dans **Supabase → Storage**, créez un bucket nommé **`fb-temp-media`** et cochez **Public bucket**.
4. Dans **Supabase → Project Settings → API**, notez ces 2 informations :
   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`

---

## 2. Déployer sur Render en 1 clic (plan Free)

1. Cliquez sur le bouton **Deploy to Render** ci-dessus (connectez votre compte GitHub si demandé).
2. Render configure automatiquement le serveur grâce à `render.yaml` (et génère tout seul votre `MCP_AUTH_TOKEN` sécurisé).
3. Remplissez uniquement les 5 champs demandés :
   - `SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`
   - `FB_APP_ID`
   - `FB_APP_SECRET`
   - `FB_USER_TOKEN` *(jeton court du Graph API Explorer ; l'échange vers des jetons permanents est fait automatiquement au premier appel et sauvegardé dans Supabase)*
4. Validez le déploiement. Une fois en ligne, récupérez votre `MCP_AUTH_TOKEN` dans **Render → Environment** (il servira pour l'IA et la page `/upload`).

> **Note (Render Free) :** après 15 minutes d'inactivité, le serveur se met en veille. Le premier appel mettra ~50 secondes à le réveiller, puis tout redevient instantané.

---

## 3. Connecter à votre client IA (universel, sans Node.js)

Ce serveur est **distant (Remote MCP)** : la plupart des clients IA modernes (Antigravity, Cursor, Opencode, Windsurf, Cline, n8n, etc.) s'y connectent directement avec l'URL et le token, **sans rien installer sur votre PC**.

- **URL du serveur MCP :** `https://VOTRE-APP.onrender.com/mcp`
- **Header d'authentification :** `Authorization: Bearer VOTRE_MCP_AUTH_TOKEN`

Exemple de configuration JSON générique (pour les clients qui acceptent HTTP / StreamableHTTP directement) :

```json
{
  "mcpServers": {
    "facebook-remote": {
      "url": "https://VOTRE-APP.onrender.com/mcp",
      "headers": {
        "Authorization": "Bearer VOTRE_MCP_AUTH_TOKEN"
      }
    }
  }
}
```

### Plan B : `claude_desktop_config.json` (si votre client exige une commande locale)

Si vous utilisez l'ancien format local de **Claude Desktop** (qui n'accepte pas encore `url` directement dans son JSON), utilisez le pont `mcp-remote` *(nécessite Node.js sur votre PC)* :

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
3. Déposez la photo ou vidéo → copiez le lien généré et collez-le dans votre IA.
4. Pour les **photos**, le serveur supprime automatiquement le fichier de Supabase dès que Facebook l'a publié. Pour les **vidéos / Reels**, demandez à votre IA d'appeler `delete_temp_media` une fois la vidéo traitée.
