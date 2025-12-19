from matplotlib.pylab import RandomState
import pandas as pd
from sklearn.model_selection import train_test_split


def train_test_split_by_unit (
    data,
    feature_cols: list[str],
    test_size: float = 0.2,
    random_state: int = 42,
):
    """Разделить данные по двигателям: целые unit_nr в train и test."""
    # список уникальных двигателей
    units = data["unit_nr"].unique()

    # делаем сплит по списку двигателей
    train_units, test_units = train_test_split(
        units, test_size=test_size, random_state=random_state
    )

    # формируем датафреймы по целым двигателям
    train_df = data[data["unit_nr"].isin(train_units)].reset_index(drop=True)
    test_df = data[data["unit_nr"].isin(test_units)].reset_index(drop=True)

    # X и y
    X_train = train_df[feature_cols]
    y_train = train_df["rul"]
    X_test = test_df[feature_cols]
    y_test = test_df["rul"]

    return X_train, X_test, y_train, y_test
