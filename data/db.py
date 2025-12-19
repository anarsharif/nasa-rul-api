import os
from sqlalchemy import create_engine

def get_engine():
    db_url = os.getenv(
        "DB_URL",
        "postgresql://postgres:265581@localhost:5432/nasa_cmaps"
    )
    return create_engine(db_url)
