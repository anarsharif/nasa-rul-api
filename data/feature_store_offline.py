import pandas as pd
from .db import get_engine

def get_offline_features(limit: int | None = None):
    """Чтение фич и целевой переменной из Offline Feature Store."""
    engine = get_engine()
    query = """
        SELECT
            s_1_z, s_2_z, s_3_z, s_4_z, s_7_z, s_11_z,
            s_2_lag1, s_2_lag2, s_11_lag1, s_2_roll_mean, s_11_roll_std,
            cycle_ratio, cycle_norm, rul
        FROM features_layer.train_fd001_features
    """
    df = pd.read_sql(query, engine)
    if limit:
        df = df.head(limit)
    X = df.drop(columns=["rul"])
    y = df["rul"]
    return X, y
