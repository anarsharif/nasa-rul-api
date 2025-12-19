import pytest
from fastapi.testclient import TestClient
from src.final_model import app  

client = TestClient(app)

valid_payload = {
    "unit_nr": 123,
    "time_cycles": 145,
    "sensors": {
        "s1": 42.1,
        "s2": 14.62,
        "s3": 140.0,
        "s4": 130.5,
        "s7": 250.0,
        "s11": 42.3
    }
}
#сервер работает или нет
def test_health_ok():
    resp = client.get("/health")
    assert resp.status_code == 200
    data = resp.json()
    assert data["status"] == "ok"
    assert "model" in data
#Проверка работы предсказания
def test_predict_ok():
    resp = client.post("/predict", json=valid_payload)
    assert resp.status_code == 200
    data = resp.json()
    assert data["unit_nr"] == valid_payload["unit_nr"]
    assert data["time_cycles"] == valid_payload["time_cycles"]
    assert isinstance(data["rul_pred"], float)
    assert data["status"] in ["Критическое значение", "Опасное значение", "Нормальный режим"]
#валидация по диапазону цикла действительно работает.
def test_validation_negative_cycle():
    bad_payload = valid_payload.copy()
    bad_payload["time_cycles"] = -1
    resp = client.post("/predict", json=bad_payload)
    assert resp.status_code == 422  
#API корректно обрабатывает неполные запросы.
def test_validation_missing_field():
    bad_payload = {
        "unit_nr": 400,
        "time_cycles": 300,
      
    }
    resp = client.post("/predict", json=bad_payload)
    assert resp.status_code == 422
#Отработка Nan в данных сенсоров
def test_validation_nan_sensor():
    bad_payload = valid_payload.copy()
    bad_payload["sensors"] = bad_payload["sensors"].copy()
    bad_payload["sensors"]["s2"] = float("nan")
    resp = client.post("/predict", json=bad_payload)
  
    assert resp.status_code == 422
