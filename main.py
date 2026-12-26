import os
import requests
from dotenv import load_dotenv
from fastapi import FastAPI, Header, HTTPException

load_dotenv()

SUPABASE_URL = os.environ["SUPABASE_URL"]
SUPABASE_KEY = os.environ["SUPABASE_KEY"]
# Key shared only with the Worker, so direct calls to this API are rejected
BACKEND_KEY = os.environ["BACKEND_KEY"]

app = FastAPI()


def count_rows(table):
    r = requests.get(
        f"{SUPABASE_URL}/rest/v1/{table}?select=id",
        headers={"apikey": SUPABASE_KEY},
    )
    r.raise_for_status()
    return len(r.json())


@app.get("/summary")
def summary(x_backend_key: str = Header(None)):
    # Reject any request that does not carry the Worker's key
    if x_backend_key != BACKEND_KEY:
        raise HTTPException(status_code=401, detail="Unauthorized")
    return {
        "leads": count_rows("leads"),
        "campaigns": count_rows("campaigns"),
        "customers": count_rows("customers"),
    }