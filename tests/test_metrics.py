import numpy as np
from ml_utils import weighted_mae

def test_weighted_mae_basic():
    y_true = np.array([10, 30])
    y_pred = np.array([12, 25])
    wmae = weighted_mae(y_true, y_pred, alpha=3, threshold=20)
    assert abs(wmae - 2.75) < 1e-6

def test_weighted_mae_all_critical():
    y_true = np.array([5, 10])
    y_pred = np.array([10, 20])
    wmae = weighted_mae(y_true, y_pred, alpha=3, threshold=20)
    assert abs(wmae - 7.5) < 1e-6
