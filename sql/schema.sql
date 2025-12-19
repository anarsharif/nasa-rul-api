--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.0

-- Started on 2025-12-17 23:25:30 MSK

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 9 (class 2615 OID 18026)
-- Name: cleaned_layer; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA cleaned_layer;


ALTER SCHEMA cleaned_layer OWNER TO postgres;

--
-- TOC entry 3685 (class 0 OID 0)
-- Dependencies: 9
-- Name: SCHEMA cleaned_layer; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA cleaned_layer IS 'Cleaned NASA CMAPSS: RUL + базовая очистка';


--
-- TOC entry 10 (class 2615 OID 18027)
-- Name: features_layer; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA features_layer;


ALTER SCHEMA features_layer OWNER TO postgres;

--
-- TOC entry 3686 (class 0 OID 0)
-- Dependencies: 10
-- Name: SCHEMA features_layer; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA features_layer IS 'Features для LSTM: лаги, rolling, нормализация';


--
-- TOC entry 7 (class 2615 OID 18002)
-- Name: processed; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA processed;


ALTER SCHEMA processed OWNER TO postgres;

--
-- TOC entry 6 (class 2615 OID 17959)
-- Name: raw_data; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA raw_data;


ALTER SCHEMA raw_data OWNER TO postgres;

--
-- TOC entry 8 (class 2615 OID 18025)
-- Name: raw_layer; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA raw_layer;


ALTER SCHEMA raw_layer OWNER TO postgres;

--
-- TOC entry 3687 (class 0 OID 0)
-- Dependencies: 8
-- Name: SCHEMA raw_layer; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA raw_layer IS 'Исходные данные NASA CMAPSS без изменений';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 18028)
-- Name: train_fd001; Type: TABLE; Schema: cleaned_layer; Owner: postgres
--

CREATE TABLE cleaned_layer.train_fd001 (
    unit_nr bigint NOT NULL,
    time_cycles bigint NOT NULL,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision,
    rul bigint
);


ALTER TABLE cleaned_layer.train_fd001 OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 18088)
-- Name: train_fd001_features; Type: TABLE; Schema: features_layer; Owner: postgres
--

CREATE TABLE features_layer.train_fd001_features (
    unit_nr bigint NOT NULL,
    time_cycles bigint NOT NULL,
    rul bigint,
    s_1_z double precision,
    s_2_z double precision,
    s_3_z double precision,
    s_4_z double precision,
    s_7_z double precision,
    s_11_z double precision,
    s_2_lag1 double precision,
    s_2_lag2 double precision,
    s_11_lag1 double precision,
    s_2_roll_mean double precision,
    s_11_roll_std double precision,
    cycle_ratio double precision,
    cycle_norm double precision
);


ALTER TABLE features_layer.train_fd001_features OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 18003)
-- Name: train_fd001_clean; Type: TABLE; Schema: processed; Owner: postgres
--

CREATE TABLE processed.train_fd001_clean (
    unit_nr bigint NOT NULL,
    time_cycles bigint NOT NULL,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision,
    rul bigint,
    rul_clipped bigint
);


ALTER TABLE processed.train_fd001_clean OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 18346)
-- Name: train_fd001_features; Type: TABLE; Schema: processed; Owner: postgres
--

CREATE TABLE processed.train_fd001_features (
    unit_nr bigint,
    time_cycles bigint,
    rul bigint,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 double precision,
    s_18 double precision,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision,
    s_2_lag1 double precision,
    s_3_lag1 double precision,
    s_4_lag1 double precision,
    s_7_lag1 double precision,
    s_11_lag1 double precision,
    s_2_lag2 double precision,
    s_3_lag2 double precision,
    s_4_lag2 double precision,
    s_7_lag2 double precision,
    s_11_lag2 double precision,
    s_2_roll_mean double precision,
    s_3_roll_mean double precision,
    s_4_roll_mean double precision,
    s_7_roll_mean double precision,
    s_11_roll_mean double precision,
    cycle_ratio double precision
);


ALTER TABLE processed.train_fd001_features OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 18017)
-- Name: train_fd001_minmax; Type: TABLE; Schema: processed; Owner: postgres
--

CREATE TABLE processed.train_fd001_minmax (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 double precision,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision,
    rul bigint,
    rul_clipped bigint
);


ALTER TABLE processed.train_fd001_minmax OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 18014)
-- Name: train_fd001_standardized; Type: TABLE; Schema: processed; Owner: postgres
--

CREATE TABLE processed.train_fd001_standardized (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 double precision,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision,
    rul bigint,
    rul_clipped bigint
);


ALTER TABLE processed.train_fd001_standardized OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 18306)
-- Name: rul_fd001; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.rul_fd001 (
    unit_nr bigint,
    time_cycles double precision,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 double precision,
    s_18 double precision,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.rul_fd001 OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 18315)
-- Name: rul_fd002; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.rul_fd002 (
    unit_nr bigint,
    time_cycles double precision,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 double precision,
    s_18 double precision,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.rul_fd002 OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 18312)
-- Name: rul_fd003; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.rul_fd003 (
    unit_nr bigint,
    time_cycles double precision,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 double precision,
    s_18 double precision,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.rul_fd003 OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 18300)
-- Name: rul_fd004; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.rul_fd004 (
    unit_nr bigint,
    time_cycles double precision,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 double precision,
    s_18 double precision,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.rul_fd004 OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 18327)
-- Name: test_fd001; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.test_fd001 (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.test_fd001 OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 18324)
-- Name: test_fd002; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.test_fd002 (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.test_fd002 OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 18321)
-- Name: test_fd003; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.test_fd003 (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.test_fd003 OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 18333)
-- Name: test_fd004; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.test_fd004 (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.test_fd004 OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 18294)
-- Name: train_fd001; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.train_fd001 (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.train_fd001 OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 18303)
-- Name: train_fd002; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.train_fd002 (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.train_fd002 OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 18297)
-- Name: train_fd003; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.train_fd003 (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.train_fd003 OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 18318)
-- Name: train_fd004; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.train_fd004 (
    unit_nr bigint,
    time_cycles bigint,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 bigint,
    s_18 bigint,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.train_fd004 OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 18309)
-- Name: x; Type: TABLE; Schema: raw_data; Owner: postgres
--

CREATE TABLE raw_data.x (
    unit_nr bigint,
    time_cycles double precision,
    setting_1 double precision,
    setting_2 double precision,
    setting_3 double precision,
    s_1 double precision,
    s_2 double precision,
    s_3 double precision,
    s_4 double precision,
    s_5 double precision,
    s_6 double precision,
    s_7 double precision,
    s_8 double precision,
    s_9 double precision,
    s_10 double precision,
    s_11 double precision,
    s_12 double precision,
    s_13 double precision,
    s_14 double precision,
    s_15 double precision,
    s_16 double precision,
    s_17 double precision,
    s_18 double precision,
    s_19 double precision,
    s_20 double precision,
    s_21 double precision
);


ALTER TABLE raw_data.x OWNER TO postgres;

--
-- TOC entry 3531 (class 2606 OID 18032)
-- Name: train_fd001 train_fd001_pkey; Type: CONSTRAINT; Schema: cleaned_layer; Owner: postgres
--

ALTER TABLE ONLY cleaned_layer.train_fd001
    ADD CONSTRAINT train_fd001_pkey PRIMARY KEY (unit_nr, time_cycles);


--
-- TOC entry 3534 (class 2606 OID 18092)
-- Name: train_fd001_features train_fd001_features_pkey; Type: CONSTRAINT; Schema: features_layer; Owner: postgres
--

ALTER TABLE ONLY features_layer.train_fd001_features
    ADD CONSTRAINT train_fd001_features_pkey PRIMARY KEY (unit_nr, time_cycles);


--
-- TOC entry 3528 (class 2606 OID 18007)
-- Name: train_fd001_clean train_fd001_clean_pkey; Type: CONSTRAINT; Schema: processed; Owner: postgres
--

ALTER TABLE ONLY processed.train_fd001_clean
    ADD CONSTRAINT train_fd001_clean_pkey PRIMARY KEY (unit_nr, time_cycles);


--
-- TOC entry 3529 (class 1259 OID 18033)
-- Name: idx_cleaned_rul; Type: INDEX; Schema: cleaned_layer; Owner: postgres
--

CREATE INDEX idx_cleaned_rul ON cleaned_layer.train_fd001 USING btree (rul);


--
-- TOC entry 3532 (class 1259 OID 18093)
-- Name: idx_features_rul; Type: INDEX; Schema: features_layer; Owner: postgres
--

CREATE INDEX idx_features_rul ON features_layer.train_fd001_features USING btree (rul);


--
-- TOC entry 3526 (class 1259 OID 18008)
-- Name: idx_train_rul; Type: INDEX; Schema: processed; Owner: postgres
--

CREATE INDEX idx_train_rul ON processed.train_fd001_clean USING btree (rul);


-- Completed on 2025-12-17 23:25:30 MSK

--
-- PostgreSQL database dump complete
--

