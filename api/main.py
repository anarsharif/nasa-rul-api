from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field, validator
from typing import Literal
import numpy as np
import joblib
import os
from sqlalchemy import create_engine

DATABASE_URL = "postgresql+psycopg2://postgres:265581@localhost:5432/nasa_cmaps"

engine = create_engine(DATABASE_URL)
# Загрузка модели
xgb_model = joblib.load("xgb_model.pkl")

app = FastAPI(
    title="ANAR's ENGINE",
    version="1.0.0"
)

class SensorReading(BaseModel):
    s1: float = Field(..., ge=0, description="Sensor 1")
    s2: float = Field(..., ge=0, description="Sensor 2")
    s3: float = Field(..., ge=0, description="Sensor 3")
    s4: float = Field(..., ge=0, description="Sensor 4")
    s7: float = Field(..., ge=0, description="Sensor 7")
    s11: float = Field(..., ge=0, description="Sensor 11")

    @validator("*")
    def check_reasonable_range(cls, v):
        if not np.isfinite(v):
            raise ValueError("Значение сенсора должно быть конечным числом")
        if v > 1e5:
            raise ValueError("Слишком большое значение сенсора")
        return v

class EngineState(BaseModel):
    unit_nr: int = Field(..., ge=1, le=1000, description="ID двигателя")
    time_cycles: int = Field(..., ge=1, le=5000, description="Текущий цикл")
    sensors: SensorReading

class RULResponse(BaseModel):
    unit_nr: int
    time_cycles: int
    rul_pred: float
    status: Literal["Критическое значение", "Опасное значение", "Нормальный режим"]

@app.post("/predict", response_model=RULResponse)
async def predict(engine_state: EngineState):
    # Простейший feature engineering под обученную модель:
    feats = np.array([
        engine_state.sensors.s1,
        engine_state.sensors.s2,
        engine_state.sensors.s3,
        engine_state.sensors.s4,
        engine_state.sensors.s7,
        engine_state.sensors.s11,
        0.0, 0.0, 0.0,  
        engine_state.sensors.s2,  
        1.0                        
    ]).reshape(1, -1)

    try:
        rul_pred = float(xgb_model.predict(feats)[0])
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Ошибка модели: {e}")

    if rul_pred <= 10:
        status = "Критическое значение"
    elif rul_pred <= 30:
        status = "Опасное значение"
    else:
        status = "Нормальный режим"

    return RULResponse(
        unit_nr=engine_state.unit_nr,
        time_cycles=engine_state.time_cycles,
        rul_pred=round(rul_pred, 1),
        status=status
    )

@app.get("/health")
async def health():
    return {"status": "ok", "model": "xgboost_v1.0"}
