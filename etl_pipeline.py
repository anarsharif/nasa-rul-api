from src.data.raw_loader import load_all_raw, save_raw_to_db
from src.data.processed_loader import load_raw_train, add_rul, save_clean_train
from src.data.features_loader import build_features, save_features
from src.data.feature_store_offline import get_offline_features
from src.models.splits import train_test_split_by_unit
from src.models.xgb_model import train_xgb, save_xgb

def run_full_pipeline():
    # 1. RAW
    raw = load_all_raw("./CMaps")
    save_raw_to_db(raw, schema="raw_data")

    # 2. CLEANED
    train_raw = load_raw_train(schema="raw_data", table="train_fd001")
    train_with_rul = add_rul(train_raw)
    save_clean_train(train_with_rul, schema="cleaned_layer", table="train_fd001")

    # 3. FEATURES
    features = build_features(train_with_rul)
    save_features(features, schema="features_layer", table="train_fd001_features")

    # 4. ML
    feature_cols = [
        "s_1_z", "s_2_z", "s_3_z", "s_4_z", "s_7_z", "s_11_z",
        "s_2_lag1", "s_2_lag2", "s_11_lag1", "s_2_roll_mean", "s_11_roll_std",
        "cycle_ratio", "cycle_norm",
    ]
    X, y = get_offline_features(limit=None)
    # или X_train, X_test, y_train, y_test = train_test_split_by_unit(...)
    X_train, X_test, y_train, y_test = train_test_split_by_unit(
        features, feature_cols
    )
    model, _ = train_xgb(X_train, y_train, X_test)
    save_xgb(model, "models/xgb_model.pkl")
if __name__ == "__main__":
    run_full_pipeline()
