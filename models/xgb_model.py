import joblib
from xgboost import XGBRegressor

def train_xgb(X_train, y_train, X_test, params=None):
    params = params or {
        "n_estimators": 300,
        "max_depth": 5,
        "learning_rate": 0.05,
        "subsample": 0.8,
        "colsample_bytree": 0.8,
        "objective": "reg:squarederror",
        "random_state": 42,
    }
    model = XGBRegressor(**params)
    model.fit(X_train, y_train)
    y_pred = model.predict(X_test)
    return model, y_pred

def save_xgb(model, path: str):
    joblib.dump(model, path)

def load_xgb(path: str):
    return joblib.load(path)
