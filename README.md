# growengines-summary-api

A small training project that mirrors the GrowEngines stack with invented data. It has three parts:

- **Supabase** stores the data, one table per engine.
- **A FastAPI service** (this repo) exposes `GET /summary`, which returns the number of leads, campaigns and customers.
- **A Cloudflare Worker** (`worker/`) is the public entry point. It checks a secret key before forwarding the request to the API.

## Architecture

```mermaid
flowchart LR
    A["Postman / Browser"] --> B["Cloudflare Worker<br/>checks x-api-key"]
    B -- "wrong or missing key" --> X["401 Unauthorized"]
    B -- "correct key" --> C["Railway API<br/>FastAPI /summary"]
    C --> D[("Supabase<br/>leads, campaigns, customers")]
```

| Table | Engine it represents |
|---|---|
| `leads` | GrowBD (pipeline) |
| `campaigns` | GrowDigital (demand) |
| `customers` | GrowCX (retention) |
| `scores` | GrowAI (scoring) |

## Repository structure

```
.
├── main.py            FastAPI app with the /summary endpoint
├── requirements.txt   Python dependencies
├── schema.sql         Supabase tables and optional sample data
├── worker/index.js    Cloudflare Worker code
└── README.md
```

## Prerequisites

- Python 3.10 or newer
- A free Supabase project
- Free Railway and Cloudflare accounts (only needed to deploy)

## 1. Set up the database (Supabase)

1. Create a Supabase project.
2. Open **SQL Editor**, paste the contents of `schema.sql` and run it. This creates the four tables and a few sample rows.
3. Open **Project Settings > API Keys** and copy:
   - the **Project URL** (for example `https://abcd1234.supabase.co`)
   - the **publishable key**

   Never use or share the secret key.

## 2. Run the API locally

```bash
python -m venv venv
source venv/bin/activate        # Windows PowerShell: venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

Create a `.env` file in the project root (it is git-ignored, never commit it):

```
SUPABASE_URL=https://<your-project>.supabase.co
SUPABASE_KEY=<your-publishable-key>
```

Use the base project URL only, without `/rest/v1/` and without a trailing slash.

Start the server:

```bash
uvicorn main:app --reload
```

Open `http://127.0.0.1:8000/summary`. You should see:

```json
{ "leads": 2, "campaigns": 2, "customers": 2 }
```

## 3. Deploy the API (Railway)

1. Create a Railway project from this GitHub repo.
2. In the service **Variables**, add `SUPABASE_URL` and `SUPABASE_KEY`.
3. In **Settings**, set the start command:

   ```bash
   uvicorn main:app --host 0.0.0.0 --port $PORT
   ```

4. Under **Networking**, generate a public domain. Enter the port shown in the deploy logs (the line `Uvicorn running on http://0.0.0.0:<port>`).
5. Open `https://<your-railway-domain>/summary` to check it.

## 4. Deploy the Worker (Cloudflare)

1. In the Cloudflare dashboard, go to **Workers & Pages** and create a Worker.
2. Replace its code with `worker/index.js` and deploy.
3. In **Settings > Variables and Secrets**, add:
   - `GATEWAY_KEY` as a **Secret**. Use a long random value, for example `python -c "import secrets; print(secrets.token_urlsafe(24))"`.
   - `API_URL` as **Text**: the Railway URL without a trailing slash and without `/summary`.

## 5. Test the full path

A browser cannot send custom headers from the address bar, so use Postman or curl:

```bash
# No key: 401 Unauthorized
curl https://<your-worker>.workers.dev/summary

# Correct key: 200 with the counts
curl -H "x-api-key: <your-gateway-key>" https://<your-worker>.workers.dev/summary
```

## Troubleshooting

| Symptom | Likely cause |
|---|---|
| `KeyError: 'SUPABASE_URL'` | The variable is missing: check `.env` locally or Variables on Railway |
| `MissingSchema` or a request to a URL with no host | `SUPABASE_URL` is empty |
| 404 from Supabase with `/rest/v1/` twice in the URL | `SUPABASE_URL` includes `/rest/v1/`: use the base URL only |
| Counts are all 0 | Row Level Security is on without a read policy (see the end of `schema.sql`) |
| 502 on the Railway domain | The domain port does not match the port Uvicorn listens on |
| 401 from the Worker | The `x-api-key` header is missing or wrong |
| First request after a pause is slow | Free plans can sleep when idle |

## Known limitations

- The Railway URL is still public. Anyone who knows it can call the API without going through the Worker. A next step is a second shared key that only the Worker sends.
- The data is invented and Row Level Security is off. This is a training project, not production.
