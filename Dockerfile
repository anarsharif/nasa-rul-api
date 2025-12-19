# ================= builder =================
FROM python:3.11-slim AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    libgomp1 \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# отдельно зависимости → кэш
COPY requirements.txt .
RUN pip install --upgrade pip \
 && pip wheel --no-cache-dir --wheel-dir /wheels -r requirements.txt


# ================= runtime =================
FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    libgomp1 \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# ставим зависимости из wheels
COPY --from=builder /wheels /wheels
RUN pip install --no-cache-dir /wheels/*

# копируем только нужное
COPY api/main.py .
COPY models/xgb_model.py .
COPY models/xgb_model.pkl .

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
