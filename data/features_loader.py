import numpy as np
import pandas as pd
from sklearn.preprocessing import RobustScaler
from .db import get_engine

def minmax_by_engine_chunked(df: pd.DataFrame,
                             sensor_cols: list[str],
                             chunksize: int = 5000) -> pd.DataFrame:
    """MinMax масштабирование по каждому двигателю (чанками)."""
    chunks = []
    for chunk_df in np.array_split(df, np.ceil(len(df) / chunksize)):
        chunk_scaled = chunk_df.copy()
        for unit in chunk_df["unit_nr"].unique():
            mask = chunk_scaled["unit_nr"] == unit
            for col in sensor_cols:
                col_min = chunk_scaled.loc[mask, col].min()
                col_max = chunk_scaled.loc[mask, col].max()
                if col_max > col_min:
                    chunk_scaled.loc[mask, col] = (
                        (chunk_scaled.loc[mask, col] - col_min)
                        / (col_max - col_min)
                    )
        chunks.append(chunk_scaled)
    return pd.concat(chunks, ignore_index=True)

def apply_robust_scaler(df: pd.DataFrame,
                        sensor_cols: list[str]) -> tuple[pd.DataFrame, dict]:
    """RobustScaler по каждому сенсору, возвращает скейлеры."""
    scaler_dict = {}
    df_scaled = df.copy()
    for col in sensor_cols:
        scaler = RobustScaler()
        df_scaled[col] = scaler.fit_transform(df[[col]]).flatten()
        scaler_dict[col] = scaler
    return df_scaled, scaler_dict

def build_features(df: pd.DataFrame) -> pd.DataFrame:
    """Feature engineering: лаги, rolling, cycle_ratio и т.п."""
    sensor_cols = [c for c in df.columns if c.startswith("s_")]
    df_scaled, _ = apply_robust_scaler(df, sensor_cols)

    top_sensors = ["s_2", "s_3", "s_4", "s_7", "s_11"]

    for lag in [1, 2]:
        for col in top_sensors:
            df_scaled[f"{col}_lag{lag}"] = (
                df_scaled.groupby("unit_nr")[col].shift(lag)
            )

    for col in top_sensors:
        df_scaled[f"{col}_roll_mean"] = (
            df_scaled.groupby("unit_nr")[col]
            .rolling(5, min_periods=1)
            .mean()
            .reset_index(0, drop=True)
        )

    df_scaled["cycle_ratio"] = (
        df_scaled["time_cycles"]
        / df_scaled.groupby("unit_nr")["time_cycles"].transform("max")
    )

    feature_cols = (
        ["unit_nr", "time_cycles", "rul"]
        + sensor_cols
        + [c for c in df_scaled.columns
           if any(x in c for x in ["lag", "roll_mean", "cycle_ratio"])]
    )

    train_clean = (
        df_scaled[feature_cols]
        .fillna(method="ffill")
        .fillna(0)
        .drop_duplicates(subset=["unit_nr", "time_cycles"])
    )
    return train_clean

def save_features(df: pd.DataFrame,
                  schema: str = "features_layer",
                  table: str = "train_fd001_features") -> None:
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
