# RK RAJA WhatsApp Dashboard — Vercel + Render

This project is split into two services:

- **Vercel:** static dashboard (`public/`).
- **Render:** persistent Node.js + Socket.IO + WhatsApp Baileys backend.
- **Render Persistent Disk:** mounted at `/data`; WhatsApp credentials live in `/data/session` and backups in `/data/session_backups`.

A Vercel Serverless Function is not suitable for a continuously connected Baileys socket or local session files. Render's disk-backed paid web service is used for the long-running backend.

## 1. Deploy the backend to Render

1. Push this project to a GitHub repository. Do not commit `.env`, `session/`, `session_backups/`, or WhatsApp credential files.
2. Sign in to Render and choose **New → Blueprint**.
3. Connect the GitHub repository containing this `render.yaml` at its repository root.
4. Review the Blueprint. It creates one Node web service in Singapore with a 1 GB persistent disk mounted at `/data`.
5. When prompted for `FRONTEND_URL`, enter your exact Vercel site origin, for example `https://your-project.vercel.app` (no trailing slash). If you use a custom domain too, add it comma-separated.
6. Deploy the Blueprint. Wait for the service to become **Live**.
7. Open `https://YOUR-RENDER-SERVICE.onrender.com/health`. It should return JSON indicating the backend is healthy.

The Blueprint uses a paid `starter` service because Render persistent disks are available on paid web services, not free web services. Current published pricing lists Starter compute at about US$7/month and persistent SSD storage at US$0.25/GB/month; confirm the amount shown in your Render dashboard before approving. A 1 GB disk is configured here. See [Render pricing](https://render.com/pricing) and [persistent disk documentation](https://render.com/docs/disks).

## 2. Connect the Vercel frontend

1. Deploy the same GitHub repository to Vercel as a static site using the included `vercel.json`.
2. After Render is live, copy the Render service's public HTTPS URL.
3. Edit `public/config.js` and set:

   ```js
   window.BOT_BACKEND_URL = "https://YOUR-RENDER-SERVICE.onrender.com";
   ```

4. Commit and push the change. Redeploy the Vercel project.
5. Confirm that `FRONTEND_URL` on Render matches the Vercel origin exactly. If you use both the `vercel.app` domain and a custom domain, include both origins separated by commas.

## 3. WhatsApp pairing and session persistence

1. Open the deployed Vercel dashboard.
2. Request the WhatsApp pairing code and pair the account.
3. Baileys credentials are stored under `/data/session` on the Render disk.
4. On a normal backend restart/redeploy, the app attempts to restore the registered session from that directory.
5. Keep the Render disk attached. Do not delete it or change its mount path. The backup folder is `/data/session_backups`.

A persistent disk preserves the local session files; it cannot prevent WhatsApp-side logout, account restrictions, network outages, or provider outages. If WhatsApp invalidates the linked device, pair it again.

## Important Render behavior

- Do not use the Free plan for this backend: free services spin down and do not support persistent disks.
- Keep this disk-backed service at one instance. A single Baileys session must not be shared across multiple backend replicas.
- Render disk-backed services have deployment/restart interruptions and do not receive zero-downtime deploys. The disk preserves data, not uninterrupted connections.
- Render health checks confirm the HTTP process is responding; they do not guarantee WhatsApp is connected.
- Never expose `/data`, session files, pairing codes, or credentials publicly.

## Local Docker run

```bash
cp .env.example .env
# Set FRONTEND_URL in .env
docker compose up -d --build
```

## Checks

```bash
npm install
npm run check
```

Use the bot only for messages to recipients who have explicitly opted in, and comply with WhatsApp terms and applicable law. Avoid unsolicited or repetitive bulk messaging.
