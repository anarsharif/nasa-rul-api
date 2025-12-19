import pandas as pd
from .db import get_engine

def load_raw_train(schema: str = "raw_data", table: str = "train_fd001") -> pd.DataFrame:
    engine = get_engine()
    query = f'SELECT * FROM "{schema}"."{table}"'
    return pd.read_sql(query, engine)

def add_rul(df: pd.DataFrame) -> pd.DataFrame:
    """Добавление столбца RUL по unit_nr."""
    rul = df.groupby("unit_nr")["time_cycles"].max().reset_index()
    rul.columns = ["unit_nr", "max_cycle"]
    df = df.merge(rul, on="unit_nr", how="left")
    df["rul"] = df["max_cycle"] - df["time_cycles"]
    return df.drop(columns=["max_cycle"])

def save_clean_train(df: pd.DataFrame,
                     schema: str = "cleaned_layer",
                     table: str = "train_fd001") -> None:
    engine = get_engine()
    with engine.connect() as conn:
        df.to_sql(
            table,
            conn,
            schema=schema,
            if_exists="replace",
            index=False,
            method="multi",
            chunksize=5000,
        )
