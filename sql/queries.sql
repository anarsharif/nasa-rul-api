-- 1. Raw данные (исходные сенсоры)
CREATE TABLE IF NOT EXISTS raw_layer.train_fd001_raw (
    unit_nr INTEGER,
    time_cycles INTEGER,
    s1 DOUBLE PRECISION, s2 DOUBLE PRECISION, s3 DOUBLE PRECISION,
    -- ... остальные 21 сенсор
    PRIMARY KEY (unit_nr, time_cycles)
);

-- 2. Features Layer (готовые фичи)
CREATE TABLE IF NOT EXISTS features_layer.train_fd001_features (
    unit_nr INTEGER,
    time_cycles INTEGER,
    s_1_z DOUBLE PRECISION, s_2_z DOUBLE PRECISION, -- z-score по двигателю
    s_2_lag1 DOUBLE PRECISION, s_2_lag2 DOUBLE PRECISION,
    s_2_roll_mean DOUBLE PRECISION, s_11_roll_std DOUBLE PRECISION,
    cycle_ratio DOUBLE PRECISION, cycle_norm DOUBLE PRECISION,
    rul INTEGER,
    feature_version VARCHAR(10) DEFAULT 'v1.0',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (unit_nr, time_cycles)
);

-- 3. Materialized View для ML-ready данных (обновляется раз в час)
CREATE MATERIALIZED VIEW features_layer.ml_ready_fd001 AS
WITH engine_stats AS (
    SELECT 
        unit_nr,
        MAX(time_cycles) as max_cycles,
        AVG(s2) as s2_mean,
        STDDEV(s2) as s2_std
    FROM raw_layer.train_fd001_raw 
    GROUP BY unit_nr
),
features AS (
    SELECT 
        r.unit_nr, r.time_cycles,
        (r.s2 - es.s2_mean) / NULLIF(es.s2_std, 0) as s_2_z,
        LAG(r.s2, 1) OVER (PARTITION BY r.unit_nr ORDER BY r.time_cycles) as s_2_lag1,
        LAG(r.s2, 2) OVER (PARTITION BY r.unit_nr ORDER BY r.time_cycles) as s_2_lag2,
        AVG(r.s2) OVER (PARTITION BY r.unit_nr ORDER BY r.time_cycles 
                        ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) as s_2_roll_mean,
        r.time_cycles::DOUBLE PRECISION / es.max_cycles as cycle_ratio
    FROM raw_layer.train_fd001_raw r
    JOIN engine_stats es ON r.unit_nr = es.unit_nr
)
SELECT 
    f.*,
    es.max_cycles - f.time_cycles as rul
FROM features f
JOIN engine_stats es ON f.unit_nr = es.unit_nr;

-- Индексы для скорости
CREATE UNIQUE INDEX ON features_layer.ml_ready_fd001 (unit_nr, time_cycles);
CREATE INDEX ON features_layer.ml_ready_fd001 (feature_version);

-- Автообновление materialized view (каждый час)
SELECT pg_cron.schedule('refresh_features_fd001', 
                       '0 * * * *', 
                       'REFRESH MATERIALIZED VIEW features_layer.ml_ready_fd001');


-- Проверка PK
SELECT conname, contype 
FROM pg_constraint 
WHERE conrelid = 'cleaned_layer.train_fd001'::regclass 
  AND contype = 'p';

-- Проверка индексов  
SELECT indexname, indexdef 
FROM pg_indexes 
WHERE tablename = 'train_fd001' AND schemaname = 'cleaned_layer';
-- 1. ПРОВЕРКА текущего состояния cleaned_layer
SELECT COUNT(*) as строки,
       COUNT(DISTINCT unit_nr) as двигатели,
       column_name 
FROM cleaned_layer.train_fd001, LATERAL (
    SELECT unnest(ARRAY['rul']) as column_name
) c
WHERE cleaned_layer.train_fd001.rul IS NOT NULL
GROUP BY column_name;

-- 2. ДОБАВЛЯЕМ PK и ИНДЕКСЫ (если нет)
DO $$
BEGIN
    -- Первичный ключ
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint 
        WHERE conname = 'train_fd001_pkey' 
        AND conrelid = 'cleaned_layer.train_fd001'::regclass
    ) THEN
        ALTER TABLE cleaned_layer.train_fd001 
        ADD PRIMARY KEY (unit_nr, time_cycles);
        RAISE NOTICE 'PK добавлен';
    END IF;
    
    -- Индекс по RUL
    IF NOT EXISTS (
        SELECT 1 FROM pg_index 
        WHERE indrelid = 'cleaned_layer.train_fd001'::regclass
        AND indname = 'idx_cleaned_rul'
    ) THEN
        CREATE INDEX CONCURRENTLY idx_cleaned_rul ON cleaned_layer.train_fd001(rul);
        RAISE NOTICE 'Индекс RUL добавлен';
    END IF;
END $$;
-- Статистика z-score (должно быть mean≈0, std≈1)
SELECT 
    ROUND(AVG(s_2_z)::numeric, 3) as s2_z_mean,
    ROUND(STDDEV(s_2_z)::numeric, 3) as s2_z_std,
    ROUND(AVG(s_2_roll_mean)::numeric, 3) as roll_mean,
    COUNT(*) as строки,
    COUNT(DISTINCT unit_nr) as двигатели
FROM features_layer.train_fd001_features;
-- УДАЛЯЕМ неполную таблицу и создаем ПОЛНУЮ
DROP TABLE IF EXISTS features_layer.train_fd001_features;

CREATE TABLE features_layer.train_fd001_features AS
WITH cleaned_data AS (
    -- 1. Базовые данные + RUL
    SELECT * FROM cleaned_layer.train_fd001
),
-- 2. z-SCORE НОРМАЛИЗАЦИЯ ПО ДВИГАТЕЛЯМ (ВСЕ сенсоры)
normalized AS (
    SELECT c.*,
           -- z-score для ВСЕХ сенсоров: (x - mean) / std по двигателю
           (c.s_1 - AVG(c.s_1) OVER w_unit) / NULLIF(STDDEV(c.s_1) OVER w_unit, 0) as s_1_z,
           (c.s_2 - AVG(c.s_2) OVER w_unit) / NULLIF(STDDEV(c.s_2) OVER w_unit, 0) as s_2_z,
           (c.s_3 - AVG(c.s_3) OVER w_unit) / NULLIF(STDDEV(c.s_3) OVER w_unit, 0) as s_3_z,
           (c.s_4 - AVG(c.s_4) OVER w_unit) / NULLIF(STDDEV(c.s_4) OVER w_unit, 0) as s_4_z,
           (c.s_7 - AVG(c.s_7) OVER w_unit) / NULLIF(STDDEV(c.s_7) OVER w_unit, 0) as s_7_z,
           (c.s_11 - AVG(c.s_11) OVER w_unit) / NULLIF(STDDEV(c.s_11) OVER w_unit, 0) as s_11_z
    FROM cleaned_data c
    WINDOW w_unit AS (PARTITION BY c.unit_nr)
),
-- 3. ЛАГИ (топ сенсоры)
lags AS (
    SELECT n.*,
           LAG(n.s_2_z, 1) OVER w_unit_time as s_2_lag1,
           LAG(n.s_11_z, 1) OVER w_unit_time as s_11_lag1,
           LAG(n.s_2_z, 2) OVER w_unit_time as s_2_lag2
    FROM normalized n
    WINDOW w_unit_time AS (PARTITION BY n.unit_nr ORDER BY n.time_cycles)
),
-- 4. ROLLING STATISTICS
rolling AS (
    SELECT l.*,
           AVG(l.s_2_z) OVER w_roll as s_2_roll_mean,
           STDDEV(l.s_11_z) OVER w_roll as s_11_roll_std
    FROM lags l
    WINDOW w_roll AS (PARTITION BY l.unit_nr ORDER BY l.time_cycles 
                      ROWS BETWEEN 4 PRECEDING AND CURRENT ROW)
),
-- 5. БИЗНЕС-ФИЧИ
features AS (
    SELECT r.*,
           r.time_cycles::float / MAX(r.time_cycles) OVER (PARTITION BY r.unit_nr) as cycle_ratio,
           r.time_cycles::float / 362.0 as cycle_norm  -- глобальная нормализация
    FROM rolling r
)
-- 6. ФИНАЛЬНЫЙ SELECT (убираем NULL от лагов)
SELECT 
    unit_nr, time_cycles, rul,
    -- z-score сенсоры
    s_1_z, s_2_z, s_3_z, s_4_z, s_7_z, s_11_z,
    -- Лаги
    s_2_lag1, s_2_lag2, s_11_lag1,
    -- Rolling
    s_2_roll_mean, s_11_roll_std,
    -- Бизнес
    cycle_ratio, cycle_norm
FROM features 
WHERE s_2_lag1 IS NOT NULL  -- убираем первые 2 цикла
ORDER BY unit_nr, time_cycles;

-- Индексы ML
ALTER TABLE features_layer.train_fd001_features ADD PRIMARY KEY (unit_nr, time_cycles);
CREATE INDEX idx_features_rul ON features_layer.train_fd001_features(rul);
-- ПРОСТАЯ СВОДКА ПО СЛОЯМ (БЕЗ format/regclass)
SELECT 
    schemaname as Слой,
    COUNT(*) as Таблицы,
    STRING_AGG(tablename, ', ') as Таблицы_list
FROM pg_tables 
WHERE schemaname IN ('raw_data', 'cleaned_layer', 'features_layer')
GROUP BY schemaname
ORDER BY schemaname;
-- 📊 ИТОГОВАЯ СВОДКА СЛОЕВ
SELECT 
    'raw_data' as layer, COUNT(*) as tables, 
    SUM((SELECT COUNT(*)::int FROM format('%I.%I', 'raw_data', tablename)::regclass)) as rows
FROM pg_tables WHERE schemaname = 'raw_data'

UNION ALL

SELECT 
    'cleaned_layer', COUNT(*), 
    SUM((SELECT COUNT(*)::int FROM format('%I.%I', 'cleaned_layer', tablename)::regclass))
FROM pg_tables WHERE schemaname = 'cleaned_layer'

UNION ALL

SELECT 
    'features_layer', COUNT(*), 
    SUM((SELECT COUNT(*)::int FROM format('%I.%I', 'features_layer', tablename)::regclass))
FROM pg_tables WHERE schemaname = 'features_layer';
-- Топ сенсоры + лаги + rolling
DROP TABLE IF EXISTS features_layer.train_fd001_features;

CREATE TABLE features_layer.train_fd001_features AS
WITH lags AS (
    SELECT c.*,
           -- Лаги ключевых сенсоров [web:27]
           LAG(c.s_2, 1) OVER (PARTITION BY c.unit_nr ORDER BY c.time_cycles) as s_2_lag1,
           LAG(c.s_11, 1) OVER (PARTITION BY c.unit_nr ORDER BY c.time_cycles) as s_11_lag1,
           -- Rolling средние
           AVG(c.s_2) OVER (PARTITION BY c.unit_nr ORDER BY c.time_cycles 
                           ROWS BETWEEN 4 PRECEDING AND CURRENT ROW) as s_2_roll_mean
    FROM cleaned_layer.train_fd001 c
),
features AS (
    SELECT l.*,
           -- Бизнес фичи
           l.time_cycles::float / MAX(l.time_cycles) OVER (PARTITION BY l.unit_nr) as cycle_ratio,
           -- Нормализация (z-score по двигателю)
           (l.s_2 - AVG(l.s_2) OVER (PARTITION BY l.unit_nr)) / 
           NULLIF(STDDEV(l.s_2) OVER (PARTITION BY l.unit_nr), 0) as s_2_normalized
    FROM lags l
)
-- Убираем NULL от лагов
SELECT * FROM features 
WHERE s_2_lag1 IS NOT NULL
ORDER BY unit_nr, time_cycles;

-- Индексы ML
ALTER TABLE features_layer.train_fd001_features ADD PRIMARY KEY (unit_nr, time_cycles);
CREATE INDEX idx_features_rul ON features_layer.train_fd001_features(rul);
-- 1. Создаем только НОВЫЕ схемы
CREATE SCHEMA IF NOT EXISTS cleaned_layer;
CREATE SCHEMA IF NOT EXISTS features_layer;

COMMENT ON SCHEMA cleaned_layer IS 'Cleaned NASA CMAPSS: RUL + базовая очистка';
COMMENT ON SCHEMA features_layer IS 'Features для LSTM: лаги, rolling, нормализация';
-- Какие схемы и таблицы есть?
SELECT schemaname, tablename 
FROM pg_tables 
WHERE schemaname IN ('raw_data', 'raw_layer', 'processed', 'cleaned_layer', 'features_layer')
ORDER BY schemaname, tablename;
-- 2.1 Создание cleaned_layer.train_fd001
DROP TABLE IF EXISTS cleaned_layer.train_fd001;

CREATE TABLE cleaned_layer.train_fd001 AS
WITH rul_calc AS (
    SELECT unit_nr, MAX(time_cycles) as max_cycles
    FROM raw_layer.train_fd001
    GROUP BY unit_nr
),
train_with_rul AS (
    SELECT t.*, 
           LEAST(rc.max_cycles - t.time_cycles, 125) AS rul
    FROM raw_layer.train_fd001 t
    JOIN rul_calc rc ON t.unit_nr = rc.unit_nr
)
SELECT * FROM train_with_rul
ORDER BY unit_nr, time_cycles;

-- Индексы и PK
ALTER TABLE cleaned_layer.train_fd001 ADD PRIMARY KEY (unit_nr, time_cycles);
CREATE INDEX idx_cleaned_rul ON cleaned_layer.train_fd001(rul);
-- Raw данные уже в raw_layer.* (train_fd001.txt → raw_layer.train_fd001)
-- Проверяем структуру
SELECT table_name, 
       (SELECT COUNT(*) FROM information_schema.columns 
        WHERE table_schema = 'raw_layer' AND table_name = t.table_name)::int as columns
FROM information_schema.tables t 
WHERE table_schema = 'raw_layer';
-- 1. RAW LAYER (исходные данные) - 2 балла
CREATE SCHEMA IF NOT EXISTS raw_layer;
COMMENT ON SCHEMA raw_layer IS 'Исходные данные NASA CMAPSS без изменений';

-- 2. CLEANED LAYER (очищенные данные) - 3 балла  
CREATE SCHEMA IF NOT EXISTS cleaned_layer;
COMMENT ON SCHEMA cleaned_layer IS 'Данные после удаления пропусков, дубликатов, RUL расчет';

-- 3. FEATURES LAYER (признаки для ML) - 5 баллов
CREATE SCHEMA IF NOT EXISTS features_layer;
COMMENT ON SCHEMA features_layer IS 'Feature Engineering для LSTM: лаги, rolling, нормализация';

-- Права доступа
GRANT USAGE ON SCHEMA raw_layer TO postgres;
GRANT USAGE ON SCHEMA cleaned_layer TO postgres;
GRANT USAGE ON SCHEMA features_layer TO postgres;
-- Быстрая сводка в pgAdmin
WITH stats_raw AS (
    SELECT 'ДО' as stage, COUNT(*)::int as rows, COUNT(DISTINCT unit_nr)::int as engines,
           ROUND(AVG(rul)::numeric, 1) as rul_avg
    FROM processed.train_fd001_clean
),
stats_clean AS (
    SELECT 'ПОСЛЕ' as stage, COUNT(*)::int, COUNT(DISTINCT unit_nr)::int,
           ROUND(AVG(rul)::numeric, 1)
    FROM processed.train_fd001_features
)
SELECT * FROM stats_raw
UNION ALL
SELECT * FROM stats_clean;
-- Статистика очищенных данных
SELECT 
    COUNT(*) as rows_final,
    COUNT(DISTINCT unit_nr) as engines_final,
    ROUND(AVG(rul)::numeric, 1) as avg_rul,
    MIN(rul) as min_rul,
    COUNT(*) FILTER (WHERE s_2_lag1 IS NOT NULL) as lag_features
FROM processed.train_fd001_features;

-- Новые признаки
SELECT unit_nr, time_cycles, rul, cycle_ratio, s_2, s_2_lag1, s_2_roll_mean
FROM processed.train_fd001_features 
WHERE unit_nr IN (1, 2) 
ORDER BY unit_nr, time_cycles 
LIMIT 20;
SELECT 
    ROUND(MIN(s_2)::numeric, 3) as s2_min,
    ROUND(MAX(s_2)::numeric, 3) as s2_max,
    COUNT(*) as rows
FROM processed.train_fd001_minmax;

-- Создаем схему processed
CREATE SCHEMA IF NOT EXISTS processed;

-- Создаем таблицу с RUL из raw данных
DROP TABLE IF EXISTS processed.train_fd001_clean;

CREATE TABLE processed.train_fd001_clean AS
WITH rul_calc AS (
    SELECT unit_nr, MAX(time_cycles) as max_cycles
    FROM raw_data.train_fd001
    GROUP BY unit_nr
)
SELECT 
    t.*,
    rc.max_cycles - t.time_cycles AS rul,
    LEAST(rc.max_cycles - t.time_cycles, 125) AS rul_clipped
FROM raw_data.train_fd001 t
JOIN rul_calc rc ON t.unit_nr = rc.unit_nr
ORDER BY t.unit_nr, t.time_cycles;

-- Индексы
ALTER TABLE processed.train_fd001_clean 
ADD PRIMARY KEY (unit_nr, time_cycles);

CREATE INDEX idx_train_rul ON processed.train_fd001_clean(rul);

-- Проверка
SELECT COUNT(*) as rows, COUNT(DISTINCT unit_nr) as engines 
FROM processed.train_fd001_clean;
-- Очищаем предыдущие таблицы
DROP TABLE IF EXISTS processed.engine_stats;
DROP TABLE IF EXISTS processed.train_fd001_standardized;

-- 1. Создаем статистику для ВСЕХ 21 сенсоров
CREATE TABLE processed.engine_stats AS
SELECT 
    unit_nr,
    -- Средние и стандартные отклонения для каждого сенсора
    AVG(setting_1) as setting_1_mean, STDDEV(setting_1) as setting_1_std,
    AVG(setting_2) as setting_2_mean, STDDEV(setting_2) as setting_2_std,
    AVG(setting_3) as setting_3_mean, STDDEV(setting_3) as setting_3_std,
    AVG(s_1) as s_1_mean, STDDEV(s_1) as s_1_std,
    AVG(s_2) as s_2_mean, STDDEV(s_2) as s_2_std,
    AVG(s_3) as s_3_mean, STDDEV(s_3) as s_3_std,
    AVG(s_4) as s_4_mean, STDDEV(s_4) as s_4_std,
    AVG(s_5) as s_5_mean, STDDEV(s_5) as s_5_std,
    AVG(s_6) as s_6_mean, STDDEV(s_6) as s_6_std,
    AVG(s_7) as s_7_mean, STDDEV(s_7) as s_7_std,
    AVG(s_8) as s_8_mean, STDDEV(s_8) as s_8_std,
    AVG(s_9) as s_9_mean, STDDEV(s_9) as s_9_std,
    AVG(s_10) as s_10_mean, STDDEV(s_10) as s_10_std,
    AVG(s_11) as s_11_mean, STDDEV(s_11) as s_11_std,
    AVG(s_12) as s_12_mean, STDDEV(s_12) as s_12_std,
    AVG(s_13) as s_13_mean, STDDEV(s_13) as s_13_std,
    AVG(s_14) as s_14_mean, STDDEV(s_14) as s_14_std,
    AVG(s_15) as s_15_mean, STDDEV(s_15) as s_15_std,
    AVG(s_16) as s_16_mean, STDDEV(s_16) as s_16_std,
    AVG(s_17) as s_17_mean, STDDEV(s_17) as s_17_std,
    AVG(s_18) as s_18_mean, STDDEV(s_18) as s_18_std,
    AVG(s_19) as s_19_mean, STDDEV(s_19) as s_19_std,
    AVG(s_20) as s_20_mean, STDDEV(s_20) as s_20_std,
    AVG(s_21) as s_21_mean, STDDEV(s_21) as s_21_std
FROM processed.train_fd001_clean 
GROUP BY unit_nr;

-- Проверка: должно быть 100 строк (двигатели)
SELECT COUNT(*) FROM processed.engine_stats;
