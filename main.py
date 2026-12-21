# --- Imports ---

import os 
import requests
from fastapi import FastAPI
from dotenv import load_dotenv

# Load variables from the local .env file

load_dotenv()

# Read the Supabase URL and key from environment variables so no secrets are stored in the code

SUPABASE_URL = os.environ["SUPABASE_URL"]
SUPABASE_KEY = os.environ["SUPABASE_KEY"]

# Create the FastAPI application; every endpoint is registered on it

app= FastAPI()

# Count how many rows a Supabase table has

def count_rows(table):
    r=requests.get(
        f"{SUPABASE_URL}/rest/v1/{table}?select=id",headers={"apikey":SUPABASE_KEY},
    )
    r.raise_for_status()
    return len(r.json())

# Endpoint: GET /summary returns the number of leads, campaigns and customers as JSON

@app.get("/summary")
def summary():
    return {
        "leads":count_rows("leads"),
        "campaigns": count_rows("campaigns"),
        "customers": count_rows("customers"),
    }