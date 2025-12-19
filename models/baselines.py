import numpy as np
from sklearn.tree import DecisionTreeRegressor
from sklearn.ensemble import RandomForestRegressor, GradientBoostingRegressor
from sklearn.model_selection import GridSearchCV, KFold
from sklearn.impute import SimpleImputer
from .metrics import evaluate_regression  # если нужно

def train_decision_tree(X_train, y_train, X_test, params=None):
    params = params or {"max_depth": 13, "min_samples_leaf": 20, "min_samples_split": 50}
    model = DecisionTreeRegressor(**params)
    model.fit(X_train, y_train)
    y_pred = model.predict(X_test)
    return model, y_pred

def train_random_forest(X_train, y_train, X_test):
    rf = RandomForestRegressor(random_state=42, n_jobs=-1)
    param_grid = {
        "n_estimators": [100, 200],
        "max_depth": [6, 10],
        "min_samples_leaf": [5, 10],
    }
    cv = GridSearchCV(
        rf,
        param_grid,
        scoring="neg_mean_absolute_error",
        cv=KFold(n_splits=3, shuffle=True, random_state=42),
        n_jobs=-1,
        verbose=0,
    )
    cv.fit(X_train, y_train)
    best = cv.best_estimator_
    y_pred = best.predict(X_test)
    return best, y_pred, cv.best_params_

def train_gradient_boosting(X_train, y_train, X_test):
    imputer = SimpleImputer(strategy="mean")
    X_train_imp = imputer.fit_transform(X_train)
    X_test_imp = imputer.transform(X_test)

    gb = GradientBoostingRegressor(random_state=42)
    param_grid = {
        "n_estimators": [100, 200],
        "learning_rate": [0.05, 0.1],
        "max_depth": [3, 4],
    }
    cv = GridSearchCV(
        gb,
        param_grid,
        scoring="neg_mean_absolute_error",
        cv=KFold(n_splits=3, shuffle=True, random_state=42),
        n_jobs=-1,
        verbose=0,
    )
    cv.fit(X_train_imp, y_train)
    best = cv.best_estimator_
    y_pred = best.predict(X_test_imp)
    return best, y_pred, cv.best_params_
