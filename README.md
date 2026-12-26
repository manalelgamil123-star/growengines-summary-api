# growengines-summary-api

A small FastAPI service for the Mini GrowEngines training project. It exposes one endpoint, `GET /summary`, that reads from Supabase and returns the number of leads, campaigns and customers. All data is invented.

## Request path

```mermaid
flowchart LR
    A["Postman / Browser"] --> B["Cloudflare Worker<br/>checks x-api-key"]
    B -- "wrong or missing key" --> X["401 Unauthorized"]
    B -- "correct key" --> C["Railway API<br/>FastAPI /summary"]
    C --> D[("Supabase<br/>leads, campaigns, customers")]
```

The Worker is the public entry point. It lives on Cloudflare and is not part of this repo.

## Endpoint

`GET /summary` returns:

```json
{ "leads": 22, "campaigns": 22, "customers": 22 }
```

## Run locally

1. Create and activate a virtual environment.
2. Install the dependencies:

   ```bash
   pip install -r requirements.txt
   ```

3. Create a `.env` file (never commit it):

   ```
   SUPABASE_URL=https://<your-project>.supabase.co
   SUPABASE_KEY=<your-publishable-key>
   ```

   Use the base project URL only, without `/rest/v1/`.

4. Start the server and open `http://127.0.0.1:8000/summary`:

   ```bash
   uvicorn main:app --reload
   ```

## Deployment

The service runs on Railway with this start command:

```bash
uvicorn main:app --host 0.0.0.0 --port $PORT
```

Set `SUPABASE_URL` and `SUPABASE_KEY` as variables in the Railway service. Free plans can sleep when idle, so the first request after a pause may be slow.
