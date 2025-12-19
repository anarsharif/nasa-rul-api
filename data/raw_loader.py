import os
import pandas as pd
from .db import get_engine


COL_NAMES = ['unit_nr', 'time_cycles'] + \
            [f'setting_{i}' for i in range(1, 4)] + \
            [f's_{i}' for i in range(1, 22)]

def load_cmaps_file(file_path: str) -> pd.DataFrame:
    """Загрузка одного txt C-MAPSS с корректным sep."""
    return pd.read_csv(file_path, sep=r'\s+', header=None, names=COL_NAMES)

def load_all_raw(data_dir: str = "./CMaps") -> dict:
    """Сканирование папки CMaps и чтение всех .txt."""
    raw_data = {}
    if not os.path.exists(data_dir):
        raise FileNotFoundError(f"Папка {data_dir} не найдена")

    for root, _, files in os.walk(data_dir):
        for file in files:
            if file.endswith(".txt"):
                full_path = os.path.join(root, file)
                table_name = os.path.splitext(os.path.basename(file))[0].lower()
                raw_data[table_name] = load_cmaps_file(full_path)
    return raw_data

def save_raw_to_db(raw_data, schema="raw_data"):
    """Заливка сырых таблиц в Postgres."""
    engine = get_engine()
    with engine.connect() as conn:
        for table_name, df in raw_data.items():
            df.to_sql(
                table_name,
                conn,
                schema=schema,
                if_exists="replace",
                index=False,
                method="multi",
                chunksize=5000,
            )
