# Social network integrations

This guide configures the OAuth applications used by the production Postiz
installation at `https://postiz.hvoya.co`. It covers TikTok, Instagram,
Facebook Pages, and YouTube Shorts.

Do not put provider secrets in Git, screenshots, tickets, or chat messages.
Keep them only in `/www/wwwroot/postiz.hvoya.co/.env.production` on the VPS.

## Before configuring a provider

1. Confirm that `https://postiz.hvoya.co` opens successfully with a valid TLS
   certificate.
2. Keep these URLs in `.env.production` exactly as shown:

   ```env
   MAIN_URL=https://postiz.hvoya.co
   FRONTEND_URL=https://postiz.hvoya.co
   NEXT_PUBLIC_BACKEND_URL=https://postiz.hvoya.co/api
   ```

3. Create the provider app under an organization that owns the relevant social
   accounts. Use a production app only after the provider's required review is
   complete; test/development modes usually allow only listed test users.
4. Register every callback URI below exactly: HTTPS, hostname, path, and no
   trailing slash.

## TikTok

Use [TikTok for Developers](https://developers.tiktok.com/) to create an app.
Enable Login Kit and the content-posting permissions required by the app.
Postiz requests `user.info.basic`, `user.info.profile`, `user.info.stats`,
`video.list`, `video.publish`, and `video.upload`; request review/approval for
any permissions TikTok marks as restricted.

Register this redirect URI:

```text
https://postiz.hvoya.co/integrations/social/tiktok
```

Copy the Client key and Client secret to the VPS:

```env
TIKTOK_CLIENT_ID=your_tiktok_client_key
TIKTOK_CLIENT_SECRET=your_tiktok_client_secret
```

The integration needs a TikTok account permitted to publish through the
approved app. A successful Login Kit authorization alone does not guarantee
that content publishing has been approved for the app/account.

## Facebook Pages

In [Meta for Developers](https://developers.facebook.com/apps/), create or use
a Meta app for the organization that owns the Facebook Pages. Add Facebook
Login, configure the OAuth redirect URI, and request the permissions Postiz
uses:

```text
pages_show_list
business_management
pages_manage_posts
pages_manage_engagement
pages_read_engagement
read_insights
```

Register this redirect URI:

```text
https://postiz.hvoya.co/integrations/social/facebook
```

Add the Meta App ID and App Secret:

```env
FACEBOOK_APP_ID=your_meta_app_id
FACEBOOK_APP_SECRET=your_meta_app_secret
```

The authorizing Facebook user must have the necessary role on the target Page.
For real users outside Meta app roles, Meta may require the relevant app review
and the app must be in Live mode.

## Instagram

Postiz exposes two different Instagram integrations. Configure the one shown
in the Postiz channel picker; they have different Meta products and callbacks.

### Instagram (Facebook Business)

This is the normal option for a professional Instagram account attached to a
Facebook Page. The Instagram account must be Business or Creator and connected
to the selected Facebook Page.

Use the same Meta app and the same environment variables as Facebook Pages.
Configure both callbacks in that app, because Facebook and Instagram use the
same credentials:

```text
https://postiz.hvoya.co/integrations/social/facebook
https://postiz.hvoya.co/integrations/social/instagram
```

The app requests these permissions:

```text
instagram_basic
pages_show_list
pages_read_engagement
business_management
instagram_content_publish
instagram_manage_comments
instagram_manage_insights
```

Enable the applicable Instagram Graph API product in Meta and obtain app review
before connecting people who are not app admins, developers, or test users.

### Instagram (Standalone)

Use this only when selecting `Instagram (Standalone)` in Postiz. Create the
appropriate Instagram API with Instagram Login app in Meta, then register:

```text
https://postiz.hvoya.co/integrations/social/instagram-standalone
```

Store its credentials separately:

```env
INSTAGRAM_APP_ID=your_instagram_app_id
INSTAGRAM_APP_SECRET=your_instagram_app_secret
```

This provider requests the `instagram_business_*` permissions for basic
profile access, publishing, comments, and insights. Complete the permission
review required by Meta before production use.

## YouTube and YouTube Shorts

YouTube Shorts has no separate Postiz OAuth configuration. Configure the
YouTube provider; YouTube decides whether an uploaded video is a Short.

In [Google Cloud Console](https://console.cloud.google.com/), create an OAuth
2.0 Client ID of type **Web application**. Configure the OAuth consent screen,
add test users while the app is in Testing, and enable at least **YouTube Data
API v3**. Enable **YouTube Analytics API** too if analytics is required.

Register this Authorized redirect URI:

```text
https://postiz.hvoya.co/integrations/social/youtube
```

Add the OAuth credentials to the VPS:

```env
YOUTUBE_CLIENT_ID=your_google_oauth_client_id
YOUTUBE_CLIENT_SECRET=your_google_oauth_client_secret
```

The Google account used in Postiz must own or manage the selected YouTube
channel. Google may require consent-screen verification before these scopes can
be used by people outside the project's test-user list.

## Apply credentials on the VPS

Edit the server-only environment file:

```bash
ssh -p 225 root@178.105.199.79
cd /www/wwwroot/postiz.hvoya.co
nano .env.production
```

After adding or changing any credentials, recreate only the Postiz service so
it receives the changed environment:

```bash
docker compose -f docker-compose.prod.yml --env-file .env.production \
  up -d --force-recreate postiz
docker compose -f docker-compose.prod.yml --env-file .env.production logs --tail=100 postiz
```

Then connect one test account in Postiz before enabling the provider for other
users. OAuth errors are usually one of these:

| Error | Check |
| --- | --- |
| `Missing required parameter: client_id` | The matching `*_CLIENT_ID` or `*_APP_ID` is empty. |
| `redirect_uri_mismatch` | The callback in the provider console is not exactly the URL in this document. |
| Permission/review error | The app is in development mode, the user is not a test user, or the required permission is not approved. |
| Page/channel not visible | The authorizing account lacks the required Page, Instagram, TikTok, or YouTube role. |

## Official references

- [TikTok Login Kit for Web](https://developers.tiktok.com/doc/login-kit-web)
- [Google OAuth for web-server apps](https://developers.google.com/identity/protocols/oauth2/web-server)
- [YouTube OAuth](https://developers.google.com/youtube/v3/guides/authentication)
- [Meta for Developers](https://developers.facebook.com/docs/)
