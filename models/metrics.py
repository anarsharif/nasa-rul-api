import numpy as np
from sklearn.metrics import mean_squared_error, mean_absolute_error, r2_score

def weighted_mae(y_true, y_pred, alpha: float = 3.0, threshold: float = 20.0):
    w = np.ones_like(y_true, dtype=float)
    w[y_true <= threshold] = alpha
    return (w * np.abs(y_true - y_pred)).sum() / w.sum()

def evaluate_dt_separated(y_true, y_pred):
    """Метрики отдельно для RUL=0 и RUL>0."""
    rmse_all = np.sqrt(mean_squared_error(y_true, y_pred))
    mae_all = mean_absolute_error(y_true, y_pred)
    r2_all = r2_score(y_true, y_pred)

    mask_rul0 = y_true == 0
    mask_rul_gt0 = y_true > 0

    n_rul0 = mask_rul0.sum()
    mae_rul0 = (
        mean_absolute_error(y_true[mask_rul0], y_pred[mask_rul0])
        if n_rul0 > 0
        else 0
    )
    acc_rul0 = (
        (np.abs(y_pred[mask_rul0]) <= 5).mean() * 100 if n_rul0 > 0 else 0
    )

    n_rul_gt0 = mask_rul_gt0.sum()
    rmse_gt0 = np.sqrt(mean_squared_error(y_true[mask_rul_gt0], y_pred[mask_rul_gt0]))
    mae_gt0 = mean_absolute_error(y_true[mask_rul_gt0], y_pred[mask_rul_gt0])
    r2_gt0 = r2_score(y_true[mask_rul_gt0], y_pred[mask_rul_gt0])
    mape_gt0 = (
        np.mean(
            np.abs(
                (y_true[mask_rul_gt0] - y_pred[mask_rul_gt0]) / y_true[mask_rul_gt0]
            )
        )
        * 100
    )

    return {
        "Всего": {"n": len(y_true), "RMSE": rmse_all, "MAE": mae_all, "R²": r2_all},
        "RUL=0": {"n": n_rul0, "%": n_rul0 / len(y_true) * 100,
                  "MAE": mae_rul0, "Acc±5": acc_rul0},
        "RUL>0": {"n": n_rul_gt0, "%": n_rul_gt0 / len(y_true) * 100,
                  "RMSE": rmse_gt0, "MAE": mae_gt0, "R²": r2_gt0, "MAPE": mape_gt0},
    }

def eval_model(name: str, y_true, y_pred):
    return {
        "Модель": name,
        "RMSE ↓": round(np.sqrt(mean_squared_error(y_true, y_pred)), 2),
        "MAE ↓": round(mean_absolute_error(y_true, y_pred), 2),
        "R² ↑": round(r2_score(y_true, y_pred), 3),
        "Weighted MAE (RUL≤10) ↓": round(
            weighted_mae(y_true, y_pred, alpha=3, threshold=20), 2
        ),
    }
