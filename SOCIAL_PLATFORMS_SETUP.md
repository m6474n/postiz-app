# Complete Social Media Platform Setup Guide for Postiz (`mosen.dev`)

Complete configuration reference for all social media channels supported by Postiz. Pre-configured with your domain `mosen.dev`.

---

## Your Active Domain URLs

- **Frontend (Web App)**: `https://postiz.mosen.dev`
- **Backend (API)**: `https://api-postiz.mosen.dev`

> **Note on OAuth Redirect URLs:**
> In Postiz, **all** OAuth callbacks route to the Frontend at:
> `https://postiz.mosen.dev/integrations/social/<platform>`
>
> *(Postiz frontend receives the OAuth `code` and `state` parameters and relays them to the backend API automatically).*

---

## Summary Matrix of Platform Env Variables

| Platform | Required `.env` Variables | Redirect / Callback URI |
| :--- | :--- | :--- |
| **X (Twitter)** | `X_URL`, `X_API_KEY`, `X_API_SECRET` | `https://postiz.mosen.dev/integrations/social/x` |
| **LinkedIn (Profiles & Pages)**| `LINKEDIN_CLIENT_ID`, `LINKEDIN_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/linkedin` |
| **Facebook & Instagram** | `FACEBOOK_APP_ID`, `FACEBOOK_APP_SECRET` | `https://postiz.mosen.dev/integrations/social/facebook` |
| **Instagram Standalone** | `INSTAGRAM_APP_ID`, `INSTAGRAM_APP_SECRET` | `https://postiz.mosen.dev/integrations/social/instagram` |
| **YouTube** | `YOUTUBE_CLIENT_ID`, `YOUTUBE_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/youtube` |
| **Google My Business (GMB)** | `GOOGLE_GMB_CLIENT_ID`, `GOOGLE_GMB_CLIENT_SECRET` *(or fallback to YouTube keys)* | `https://postiz.mosen.dev/integrations/social/gmb` |
| **Threads** | `THREADS_APP_ID`, `THREADS_APP_SECRET` | `https://postiz.mosen.dev/integrations/social/threads` |
| **Reddit** | `REDDIT_CLIENT_ID`, `REDDIT_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/reddit` |
| **TikTok** | `TIKTOK_CLIENT_ID`, `TIKTOK_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/tiktok` |
| **TikTok Business** | `TIKTOK_BUSINESS_CLIENT_ID`, `TIKTOK_BUSINESS_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/tiktok` |
| **Pinterest** | `PINTEREST_CLIENT_ID`, `PINTEREST_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/pinterest` |
| **Discord** | `DISCORD_CLIENT_ID`, `DISCORD_CLIENT_SECRET`, `DISCORD_BOT_TOKEN_ID` | `https://postiz.mosen.dev/integrations/social/discord` |
| **Slack** | `SLACK_ID`, `SLACK_SECRET`, `SLACK_SIGNING_SECRET` | `https://postiz.mosen.dev/integrations/social/slack` |
| **Telegram** | `TELEGRAM_TOKEN` | *None (Bot Token)* |
| **Twitch** | `TWITCH_CLIENT_ID`, `TWITCH_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/twitch` |
| **Kick** | `KICK_CLIENT_ID`, `KICK_SECRET` | `https://postiz.mosen.dev/integrations/social/kick` |
| **Dribbble** | `DRIBBBLE_CLIENT_ID`, `DRIBBBLE_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/dribbble` |
| **Tumblr** | `TUMBLR_CLIENT_ID`, `TUMBLR_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/tumblr` |
| **Mastodon** | `MASTODON_URL`, `MASTODON_CLIENT_ID`, `MASTODON_CLIENT_SECRET` | `https://postiz.mosen.dev/integrations/social/mastodon` |
| **Farcaster (Neynar)** | `NEYNAR_CLIENT_ID`, `NEYNAR_SECRET_KEY`, `NEYNAR_APP_FID`, `NEYNAR_APP_MNEMONIC` | *Managed by Neynar* |
| **VK (VKontakte)** | `VK_ID` | `https://postiz.mosen.dev/integrations/social/vk` |
| **Whop** | `WHOP_CLIENT_ID` | `https://postiz.mosen.dev/integrations/social/whop` |
| **MeWe** | `MEWE_APP_ID`, `MEWE_API_KEY`, `MEWE_HOST` | `https://postiz.mosen.dev/integrations/social/mewe` |
| **Bluesky** | *None required in `.env`* | *Handled directly via app password in UI* |
| **WordPress** | *None required in `.env`* | *Handled directly via Application Password in UI* |
| **Medium / Dev.to / Hashnode** | *None required in `.env`* | *Handled directly via personal API token in UI* |

---

## Detailed Step-by-Step Instructions

---

### 1. X (formerly Twitter)
- **Developer Portal**: [https://developer.x.com/en/portal/dashboard](https://developer.x.com/en/portal/dashboard)
- **App Settings**:
  - **User authentication settings** -> **Edit**:
    - **App Permissions**: `Read and write and Direct message`
    - **Type of App**: `Web app, automated app or bot`
    - **Callback URI / Redirect URL**:
      ```text
      https://postiz.mosen.dev/integrations/social/x
      ```
    - **Website URL**: `https://postiz.mosen.dev`
- **Keys to copy** (From **Keys and Tokens** tab under **Consumer Keys** / **OAuth 1.0a**):
  - API Key ➔ `X_API_KEY`
  - API Secret Key ➔ `X_API_SECRET`
- **`.env` Configuration**:
  ```env
  X_URL="https://postiz.mosen.dev"
  X_API_KEY="your-consumer-key"
  X_API_SECRET="your-consumer-secret"
  # Optional:
  # STRIP_LINKS_FROM_X_POSTS=false
  # DISABLE_X_ANALYTICS=false
  ```

---

### 2. LinkedIn (Personal Profiles & Company Pages)
- **Developer Portal**: [https://www.linkedin.com/developers/apps](https://www.linkedin.com/developers/apps)
- **App Settings**:
  - Create App and associate with your LinkedIn Company Page.
  - In **Products** tab, request access to:
    - **Share on LinkedIn**
    - **Sign In with LinkedIn using OpenID Connect**
    - **Community Management API** (required for posting to company pages)
  - In **Auth** tab:
    - **Authorized redirect URLs**:
      ```text
      https://postiz.mosen.dev/integrations/social/linkedin
      ```
- **Keys to copy** (From **Auth** tab):
  - Client ID ➔ `LINKEDIN_CLIENT_ID`
  - Primary Client Secret ➔ `LINKEDIN_CLIENT_SECRET`
- **`.env` Configuration**:
  ```env
  LINKEDIN_CLIENT_ID="your-linkedin-client-id"
  LINKEDIN_CLIENT_SECRET="your-linkedin-client-secret"
  ```

---
<!-- configuration id "2167214494185718" -->
### 3. Facebook & Instagram (Meta Graph API)
- **Developer Portal**: [https://developers.facebook.com/apps](https://developers.facebook.com/apps)
- **App Settings**:
  - App Type: **Business**
  - Add Products:
    - **Facebook Login for Business**
    - **Instagram Graph API**
  - In **Facebook Login -> Settings -> Valid OAuth Redirect URIs**:
    ```text
    https://postiz.mosen.dev/integrations/social/facebook
    ```
  - Required Scopes/Permissions (under App Review / Permissions):
    - `pages_show_list`, `pages_read_engagement`, `pages_manage_posts`
    - `instagram_basic`, `instagram_content_publish`
- **Keys to copy** (From **App Settings -> Basic**):
  - App ID ➔ `FACEBOOK_APP_ID`
  - App Secret ➔ `FACEBOOK_APP_SECRET`
- **`.env` Configuration**:
  ```env
  FACEBOOK_APP_ID="your-facebook-app-id"
  FACEBOOK_APP_SECRET="your-facebook-app-secret"
  ```

---

### 4. Instagram Standalone (Instagram Basic Display / Login)
*(Used if you connect Instagram directly without a Facebook Business Page)*
- **Developer Portal**: [https://developers.facebook.com/apps](https://developers.facebook.com/apps)
- **App Settings**:
  - In **Instagram -> Basic Display -> User Token Generator / OAuth**:
    - **Valid OAuth Redirect URIs**:
      ```text
      https://postiz.mosen.dev/integrations/social/instagram
      ```
- **`.env` Configuration**:
  ```env
  INSTAGRAM_APP_ID="your-instagram-app-id"
  INSTAGRAM_APP_SECRET="your-instagram-app-secret"
  ```

---

### 5. YouTube (Google Cloud Console)
- **Developer Portal**: [https://console.cloud.google.com/apis/dashboard](https://console.cloud.google.com/apis/dashboard)
- **Settings**:
  - Create or select project.
  - Go to **Enabled APIs & Services** -> click **+ Enable APIs and Services** -> search for **YouTube Data API v3** -> Enable.
  - Go to **OAuth consent screen**:
    - User Type: **External**
    - Fill in App name, User support email, Developer email.
    - Add Scopes: `../auth/youtube.upload`, `../auth/youtube.readonly`.
  - Go to **Credentials** -> **Create Credentials** -> **OAuth Client ID**:
    - Application Type: **Web application**
    - Name: `Postiz YouTube Client`
    - Authorized JavaScript origins: `https://postiz.mosen.dev`
    - Authorized redirect URIs:
      ```text
      https://postiz.mosen.dev/integrations/social/youtube
      ```
- **Keys to copy**:
  - Client ID ➔ `YOUTUBE_CLIENT_ID`
  - Client Secret ➔ `YOUTUBE_CLIENT_SECRET`
- **`.env` Configuration**:
  ```env
  YOUTUBE_CLIENT_ID="xxxx.apps.googleusercontent.com"
  YOUTUBE_CLIENT_SECRET="your-youtube-client-secret"
  ```

---

### 6. Google My Business (GMB)
- **Developer Portal**: [https://console.cloud.google.com/apis/dashboard](https://console.cloud.google.com/apis/dashboard)
- **Settings**:
  - Enable **Google My Business API** / **Business Profile Performance API**.
  - Authorized redirect URIs:
    ```text
    https://postiz.mosen.dev/integrations/social/gmb
    ```
- **`.env` Configuration**:
  ```env
  GOOGLE_GMB_CLIENT_ID="xxxx.apps.googleusercontent.com"
  GOOGLE_GMB_CLIENT_SECRET="your-gmb-client-secret"
  ```
  *(Note: If omitted, Postiz automatically falls back to `YOUTUBE_CLIENT_ID` and `YOUTUBE_CLIENT_SECRET`).*

---

### 7. Threads (Meta)
- **Developer Portal**: [https://developers.facebook.com/apps](https://developers.facebook.com/apps)
- **Settings**:
  - In your Meta developer dashboard, add the **Threads API** product.
  - In **Threads -> Redirect Callback URLs**:
    ```text
    https://postiz.mosen.dev/integrations/social/threads
    ```
- **`.env` Configuration**:
  ```env
  THREADS_APP_ID="your-threads-app-id"
  THREADS_APP_SECRET="your-threads-app-secret"
  ```

---

### 8. Reddit
- **Developer Portal**: [https://www.reddit.com/prefs/apps](https://www.reddit.com/prefs/apps)
- **Settings**:
  - Scroll down to bottom and click **create another app...** (or **create app**).
  - Name: `Postiz`
  - Select radio button: **web app**
  - Description: `Social post scheduler`
  - About URL: `https://postiz.mosen.dev`
  - Redirect URI:
    ```text
    https://postiz.mosen.dev/integrations/social/reddit
    ```
- **Keys to copy**:
  - Client ID (string shown right under "web app"): ➔ `REDDIT_CLIENT_ID`
  - Secret: ➔ `REDDIT_CLIENT_SECRET`
- **`.env` Configuration**:
  ```env
  REDDIT_CLIENT_ID="your-reddit-client-id"
  REDDIT_CLIENT_SECRET="your-reddit-client-secret"
  ```

---

### 9. TikTok & TikTok Business
- **Developer Portal**: [https://developers.tiktok.com/](https://developers.tiktok.com/) (Personal) and [https://business-api.tiktok.com/portal](https://business-api.tiktok.com/portal) (Business)
- **Settings**:
  - Enable **Share to TikTok** and **Content Posting API**.
  - Redirect URIs:
    ```text
    https://postiz.mosen.dev/integrations/social/tiktok
    ```
- **`.env` Configuration**:
  ```env
  TIKTOK_CLIENT_ID="your-tiktok-client-id"
  TIKTOK_CLIENT_SECRET="your-tiktok-client-secret"
  TIKTOK_BUSINESS_CLIENT_ID="your-tiktok-business-client-id"
  TIKTOK_BUSINESS_CLIENT_SECRET="your-tiktok-business-client-secret"
  ```

---

### 10. Pinterest
- **Developer Portal**: [https://developers.pinterest.com/apps/](https://developers.pinterest.com/apps/)
- **Settings**:
  - Create App -> In **App Details**:
  - Redirect URIs:
    ```text
    https://postiz.mosen.dev/integrations/social/pinterest
    ```
  - Scopes: `boards:read`, `boards:write`, `pins:read`, `pins:write`, `user_accounts:read`
- **`.env` Configuration**:
  ```env
  PINTEREST_CLIENT_ID="your-pinterest-app-id"
  PINTEREST_CLIENT_SECRET="your-pinterest-app-secret"
  ```

---

### 11. Discord
- **Developer Portal**: [https://discord.com/developers/applications](https://discord.com/developers/applications)
- **Settings**:
  - Click **New Application** -> name it `Postiz`.
  - In **OAuth2 -> General**:
    - Redirects:
      ```text
      https://postiz.mosen.dev/integrations/social/discord
      ```
    - Client ID ➔ `DISCORD_CLIENT_ID`
    - Client Secret ➔ `DISCORD_CLIENT_SECRET`
  - In **Bot** tab:
    - Click **Reset Token** to copy bot token ➔ `DISCORD_BOT_TOKEN_ID`
    - Enable **Privileged Gateway Intents** (Message Content Intent).
- **`.env` Configuration**:
  ```env
  DISCORD_CLIENT_ID="your-discord-client-id"
  DISCORD_CLIENT_SECRET="your-discord-client-secret"
  DISCORD_BOT_TOKEN_ID="your-discord-bot-token"
  ```

---

### 12. Slack
- **Developer Portal**: [https://api.slack.com/apps](https://api.slack.com/apps)
- **Settings**:
  - Click **Create New App** -> **From scratch**.
  - In **OAuth & Permissions -> Redirect URLs**:
    ```text
    https://postiz.mosen.dev/integrations/social/slack
    ```
  - In **OAuth & Permissions -> Scopes -> Bot Token Scopes**:
    - Add `chat:write`, `channels:read`, `groups:read`, `files:write`.
  - In **Basic Information -> App Credentials**:
    - App ID / Client ID ➔ `SLACK_ID`
    - Client Secret ➔ `SLACK_SECRET`
    - Signing Secret ➔ `SLACK_SIGNING_SECRET`
- **`.env` Configuration**:
  ```env
  SLACK_ID="your-slack-app-id"
  SLACK_SECRET="your-slack-secret"
  SLACK_SIGNING_SECRET="your-signing-secret"
  ```

---

### 13. Telegram
- **Setup via BotFather**:
  1. Open Telegram and search for `@BotFather`.
  2. Send `/newbot` and follow prompts to pick name and username.
  3. Copy the HTTP API token provided by BotFather.
- **`.env` Configuration**:
  ```env
  TELEGRAM_TOKEN="123456789:ABCdefGhIJKlmNoPQRsTUVwxyZ"
  ```

---

### 14. Twitch
- **Developer Portal**: [https://dev.twitch.tv/console/apps](https://dev.twitch.tv/console/apps)
- **Settings**:
  - Register Your Application:
  - OAuth Redirect URLs:
    ```text
    https://postiz.mosen.dev/integrations/social/twitch
    ```
  - Category: `Application Integration` or `Website Integration`
- **`.env` Configuration**:
  ```env
  TWITCH_CLIENT_ID="your-twitch-client-id"
  TWITCH_CLIENT_SECRET="your-twitch-client-secret"
  ```

---

### 15. Kick
- **Developer Portal**: [https://kick.com/settings/developer](https://kick.com/settings/developer)
- **Settings**:
  - Redirect URI:
    ```text
    https://postiz.mosen.dev/integrations/social/kick
    ```
- **`.env` Configuration**:
  ```env
  KICK_CLIENT_ID="your-kick-client-id"
  KICK_SECRET="your-kick-secret"
  ```

---

### 16. Dribbble
- **Developer Portal**: [https://dribbble.com/account/applications/new](https://dribbble.com/account/applications/new)
- **Settings**:
  - Callback URL:
    ```text
    https://postiz.mosen.dev/integrations/social/dribbble
    ```
- **`.env` Configuration**:
  ```env
  DRIBBBLE_CLIENT_ID="your-dribbble-client-id"
  DRIBBBLE_CLIENT_SECRET="your-dribbble-client-secret"
  ```

---

### 17. Tumblr
- **Developer Portal**: [https://www.tumblr.com/oauth/apps](https://www.tumblr.com/oauth/apps)
- **Settings**:
  - Default Callback URL:
    ```text
    https://postiz.mosen.dev/integrations/social/tumblr
    ```
- **`.env` Configuration**:
  ```env
  TUMBLR_CLIENT_ID="your-tumblr-client-id"
  TUMBLR_CLIENT_SECRET="your-tumblr-client-secret"
  ```

---

### 18. Mastodon
- **URL**: [https://mastodon.social/settings/applications](https://mastodon.social/settings/applications) (or your self-hosted Mastodon instance)
- **Settings**:
  - Redirect URI:
    ```text
    https://postiz.mosen.dev/integrations/social/mastodon
    ```
  - Scopes: `read write follow`
- **`.env` Configuration**:
  ```env
  MASTODON_URL="https://mastodon.social"
  MASTODON_CLIENT_ID="your-mastodon-client-id"
  MASTODON_CLIENT_SECRET="your-mastodon-client-secret"
  ```

---

### 19. Farcaster (via Neynar)
- **Developer Portal**: [https://neynar.com/](https://neynar.com/)
- **Settings**:
  - Create account and project on Neynar.
  - Obtain API credentials and your app signer custody mnemonic.
- **`.env` Configuration**:
  ```env
  NEYNAR_CLIENT_ID="your-neynar-client-id"
  NEYNAR_SECRET_KEY="your-neynar-secret-key"
  NEYNAR_APP_FID="12345"
  NEYNAR_APP_MNEMONIC="twelve word custody mnemonic phrase here"
  NEYNAR_SPONSOR_SIGNERS="false"
  ```

---

### 20. VK (VKontakte)
- **Developer Portal**: [https://id.vk.com/about/business/go/docs/ru/vkid/latest/vk-id/intro](https://id.vk.com/about/business/go/docs/ru/vkid/latest/vk-id/intro)
- **Settings**:
  - Authorized Redirect URI:
    ```text
    https://postiz.mosen.dev/integrations/social/vk
    ```
- **`.env` Configuration**:
  ```env
  VK_ID="your-vk-app-id"
  ```

---

### 21. Whop
- **Developer Portal**: [https://whop.com/developers](https://whop.com/developers)
- **Settings**:
  - Authorized Redirect URI:
    ```text
    https://postiz.mosen.dev/integrations/social/whop
    ```
- **`.env` Configuration**:
  ```env
  WHOP_CLIENT_ID="your-whop-client-id"
  ```

---

### 22. MeWe
- **Developer Portal**: Contact MeWe developer support or configure custom enterprise instance.
- **`.env` Configuration**:
  ```env
  MEWE_HOST="https://mewe.com"
  MEWE_APP_ID="your-mewe-app-id"
  MEWE_API_KEY="your-mewe-api-key"
  ```

---

### 23. Newsletters & Publishing (Direct API / Token Providers)
These channels do not use OAuth redirect flows; credentials are entered in `.env` or in the Postiz UI directly:

- **Beehiiv**:
  - Portal: [https://app.beehiiv.com/settings/integrations/api](https://app.beehiiv.com/settings/integrations/api)
  - `.env`:
    ```env
    BEEHIIVE_API_KEY="your-beehiiv-api-key"
    BEEHIIVE_PUBLICATION_ID="your-pub-id"
    ```
- **Listmonk**:
  - `.env`:
    ```env
    LISTMONK_API_KEY="your-api-key"
    LISTMONK_LIST_ID="your-list-id"
    ```
- **WordPress**:
  - In your WordPress Admin: **Users -> Profile -> Application Passwords** -> create new password.
  - Connect directly from Postiz UI with Site URL, Username, and Application Password.
- **Bluesky**:
  - In Bluesky: **Settings -> Privacy and Security -> App Passwords** -> create App Password.
  - Connect directly in Postiz UI with Handle and App Password.
- **Medium / Dev.to / Hashnode**:
  - Generate an API Key / Personal Access Token in your account settings.
  - Connect directly in Postiz UI.

---

## How to Apply Any Changes

Every time you add or edit credentials in [`.env`](file:///D:/next_js/postiz-app/.env):

```powershell
postiz
```

Script automatically kills stale processes on ports 3000 & 4200, checks Docker containers, compiles TypeScript libraries, and boots backend, frontend, and Cloudflare Tunnel cleanly.
