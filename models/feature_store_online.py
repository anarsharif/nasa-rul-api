import json
from datetime import datetime
import numpy as np
import pandas as pd
import redis
from src.data.db import get_engine

class OnlineFeatureStore:
    def __init__(self, redis_client: redis.Redis, feature_ttl: int = 3600):
        self.r = redis_client
        self.feature_ttl = feature_ttl

    def _load_engine_stats(self, unit_nr: int) -> dict:
        """Загрузка статистики двигателя из offline-слоя."""
        engine = get_engine()
        query = (
            "SELECT max_cycles, AVG(s2) AS s2_mean, STDDEV(s2) AS s2_std "
            "FROM raw_layer.train_fd001_raw "
            f"WHERE unit_nr = {unit_nr} "
            "GROUP BY unit_nr"
        )
        stats = pd.read_sql(query, engine).iloc[0].to_dict()
        return stats

    def get_engine_features(self, unit_nr: int, time_cycle: int, raw_sensors: dict) -> dict:
        key = f"engine:{unit_nr}:stats"
        cached = self.r.get(key)
        if cached:
            stats = json.loads(cached)
        else:
            stats = self._load_engine_stats(unit_nr)
            self.r.setex(key, self.feature_ttl, json.dumps(stats))

        features = {
            "s_2_z": (raw_sensors["s2"] - stats["s2_mean"]) / stats["s2_std"],
            "cycle_ratio": time_cycle / stats["max_cycles"],
            "cycle_norm": time_cycle / 300.0,
            "time_cycle": time_cycle,
            "unit_nr": unit_nr,
            "timestamp": datetime.now().isoformat(),
        }

        # сохраняем историю сенсоров для лагов
        hist_key = f"engine:{unit_nr}:sensors"
        self.r.lpush(hist_key, json.dumps(raw_sensors))
        self.r.ltrim(hist_key, 0, 9)

        recent = self.r.lrange(hist_key, 0, 1)
        if len(recent) >= 2:
            lag1 = json.loads(recent[0])["s2"]
            lag2 = json.loads(recent[1])["s2"]
            features["s_2_lag1"] = lag1
            features["s_2_lag2"] = lag2

        feat_key = f"features:{unit_nr}:{time_cycle}"
        self.r.setex(feat_key, self.feature_ttl, json.dumps(features))
        return features
