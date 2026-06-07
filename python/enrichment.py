import os
import numpy as np
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine


# --------------------------------------------------
# Load Environment Variables
# --------------------------------------------------

load_dotenv()


# --------------------------------------------------
# Snowflake Credentials
# --------------------------------------------------

SF_USER = os.getenv("SF_USER")
SF_PASSWORD = os.getenv("SF_PASSWORD")
SF_ACCOUNT = os.getenv("SF_ACCOUNT")
SF_WAREHOUSE = os.getenv("SF_WAREHOUSE")
SF_ROLE = os.getenv("SF_ROLE")

DATABASE = "CMS_DW"
SCHEMA = "ANALYTICS"


# --------------------------------------------------
# Snowflake Engine
# --------------------------------------------------

connection_string = (
    f"snowflake://{SF_USER}:{SF_PASSWORD}"
    f"@{SF_ACCOUNT}/{DATABASE}/{SCHEMA}"
    f"?warehouse={SF_WAREHOUSE}"
    f"&role={SF_ROLE}"
)

engine = create_engine(connection_string)


# --------------------------------------------------
# Pull Curated Data From dbt Marts
# --------------------------------------------------

query = """
SELECT *
FROM CMS_DW.ANALYTICS.FCT_CLAIMS_ENRICHED
"""

print("Loading curated warehouse data...")

df = pd.read_sql(query, engine)

print(f"Loaded {len(df):,} rows")


# --------------------------------------------------
# Additional Research Features
# --------------------------------------------------

print("Generating advanced enrichment features...")


# Percentile clipping
p99_cost = np.percentile(
    df["total_drug_cost"],
    99
)

df["clipped_cost"] = np.clip(
    df["total_drug_cost"],
    0,
    p99_cost
)


# Provider-level spending
provider_spend = (
    df.groupby("provider_key")
      ["total_drug_cost"]
      .sum()
)

df["provider_total_spend"] = (
    df["provider_key"]
      .map(provider_spend)
)


# Cost bucketization
df["cost_bucket"] = pd.cut(
    df["total_drug_cost"],
    bins=[
        0,
        1000,
        5000,
        10000,
        50000,
        np.inf
    ],
    labels=[
        "LOW",
        "MEDIUM",
        "HIGH",
        "VERY_HIGH",
        "EXTREME"
    ]
)


# --------------------------------------------------
# Save Research Dataset
# --------------------------------------------------

output_path = (
    "../data/"
    "medicare_research_dataset.parquet"
)

os.makedirs("../data", exist_ok=True)

df.to_parquet(
    output_path,
    index=False
)

print(
    f"Research dataset saved: "
    f"{output_path}"
)