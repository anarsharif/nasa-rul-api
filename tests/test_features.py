import pandas as pd
from features import add_cycle_ratio

def test_add_cycle_ratio_simple():
    df = pd.DataFrame({
        'unit_nr': [1,1,1,2,2],
        'time_cycles': [1,2,3,1,2]
    })
    out = add_cycle_ratio(df)
    # для unit 1: max=3 → [1/3,2/3,1]
    # для unit 2: max=2 → [1/2,1]
    expected = [1/3, 2/3, 1.0, 0.5, 1.0]
    assert out['cycle_ratio'].tolist() == expected