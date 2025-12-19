import numpy as np
import redis
from .xgb_model import load_xgb
from src.data.feature_store_online import OnlineFeatureStore

_r = redis.Redis(host="localhost", port=6379, db=0)
_online_fs = OnlineFeatureStore(_r)
_xgb_model = load_xgb("models/xgb_model.pkl")

def predict_rul_realtime(unit_nr: int, time_cycle: int, raw_sensors: dict) -> dict:
    """Онлайн-пайплайн: real-time фичи → XGBoost → RUL."""
    features = _online_fs.get_engine_features(unit_nr, time_cycle, raw_sensors)

    feature_vector = np.array([
        features["s_2_z"],
        features["cycle_ratio"],
        features["cycle_norm"],
        features.get("s_2_lag1", 0),
        features.get("s_2_lag2", 0),
    ])

    rul_pred = _xgb_model.predict(feature_vector.reshape(1, -1))[0]
    return {
        "unit_nr": unit_nr,
        "time_cycle": time_cycle,
        "features": features,
        "rul_pred": round(float(rul_pred), 1),
        "status": "CRITICAL" if rul_pred <= 10 else "NORMAL",
    }
