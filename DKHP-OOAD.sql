--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

-- Started on 2025-08-16 22:51:04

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
-- TOC entry 3 (class 3079 OID 19735)
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- TOC entry 5250 (class 0 OID 0)
-- Dependencies: 3
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- TOC entry 2 (class 3079 OID 19204)
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- TOC entry 5251 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- TOC entry 307 (class 1255 OID 19732)
-- Name: log_dang_ky_hoc_phan_action(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.log_dang_ky_hoc_phan_action() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_id_hoc_ky UUID;
BEGIN
    -- Lấy id_hoc_ky từ lop_hoc_phan mà sinh viên vừa đăng ký
    SELECT hp.id_hoc_ky INTO v_id_hoc_ky
    FROM lop_hoc_phan lhp
    JOIN hoc_phan hp ON lhp.hoc_phan_id = hp.id
    WHERE lhp.id = NEW.lop_hoc_phan_id;

    -- Chỉ chèn nếu id_hoc_ky hợp lệ
    IF v_id_hoc_ky IS NOT NULL THEN
        -- Sử dụng cấu trúc bảng mới
        INSERT INTO lich_su_dang_ky (sinh_vien_id, id_hoc_ky)
        VALUES (NEW.sinh_vien_id, v_id_hoc_ky)
        -- Sử dụng ràng buộc UNIQUE mới
        ON CONFLICT (sinh_vien_id, id_hoc_ky) DO NOTHING;
    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.log_dang_ky_hoc_phan_action() OWNER TO postgres;

--
-- TOC entry 306 (class 1255 OID 19723)
-- Name: update_so_luong_hien_tai(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_so_luong_hien_tai() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF TG_OP = 'INSERT' AND NEW.trang_thai = 'da_dang_ky' THEN
        UPDATE lop_hoc_phan 
        SET so_luong_hien_tai = so_luong_hien_tai + 1
        WHERE id = NEW.lop_hoc_phan_id;
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.trang_thai = 'da_dang_ky' AND NEW.trang_thai = 'da_huy' THEN
            UPDATE lop_hoc_phan 
            SET so_luong_hien_tai = so_luong_hien_tai - 1
            WHERE id = NEW.lop_hoc_phan_id;
        ELSIF OLD.trang_thai = 'da_huy' AND NEW.trang_thai = 'da_dang_ky' THEN
            UPDATE lop_hoc_phan 
            SET so_luong_hien_tai = so_luong_hien_tai + 1
            WHERE id = NEW.lop_hoc_phan_id;
        END IF;
    ELSIF TG_OP = 'DELETE' AND OLD.trang_thai = 'da_dang_ky' THEN
        UPDATE lop_hoc_phan 
        SET so_luong_hien_tai = so_luong_hien_tai - 1
        WHERE id = OLD.lop_hoc_phan_id;
    END IF;
    
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    ELSE
        RETURN NEW;
    END IF;
END;
$$;


ALTER FUNCTION public.update_so_luong_hien_tai() OWNER TO postgres;

--
-- TOC entry 248 (class 1255 OID 19725)
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.update_updated_at_column() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 244 (class 1259 OID 19659)
-- Name: chi_tiet_hoc_phi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.chi_tiet_hoc_phi (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    hoc_phi_id uuid NOT NULL,
    lop_hoc_phan_id uuid NOT NULL,
    so_tin_chi integer NOT NULL,
    phi_tin_chi numeric(10,2) NOT NULL,
    thanh_tien numeric(12,2) NOT NULL
);


ALTER TABLE public.chi_tiet_hoc_phi OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 19623)
-- Name: chi_tiet_lich_su_dang_ky; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.chi_tiet_lich_su_dang_ky (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    lich_su_dang_ky_id uuid NOT NULL,
    dang_ky_hoc_phan_id uuid NOT NULL,
    hanh_dong character varying(20) NOT NULL,
    thoi_gian timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chi_tiet_lich_su_dang_ky_hanh_dong_check CHECK (((hanh_dong)::text = ANY ((ARRAY['dang_ky'::character varying, 'huy_dang_ky'::character varying])::text[])))
);


ALTER TABLE public.chi_tiet_lich_su_dang_ky OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 19590)
-- Name: chi_tiet_thoi_khoa_bieu; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.chi_tiet_thoi_khoa_bieu (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    thoi_khoa_bieu_id uuid NOT NULL,
    lop_hoc_phan_id uuid NOT NULL
);


ALTER TABLE public.chi_tiet_thoi_khoa_bieu OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 19553)
-- Name: dang_ky_hoc_phan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.dang_ky_hoc_phan (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    sinh_vien_id uuid NOT NULL,
    lop_hoc_phan_id uuid NOT NULL,
    ngay_dang_ky timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    trang_thai character varying(20) DEFAULT 'da_dang_ky'::character varying,
    co_xung_dot boolean DEFAULT false,
    CONSTRAINT dang_ky_hoc_phan_trang_thai_check CHECK (((trang_thai)::text = ANY ((ARRAY['da_dang_ky'::character varying, 'da_huy'::character varying])::text[])))
);


ALTER TABLE public.dang_ky_hoc_phan OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 19496)
-- Name: de_xuat_hoc_phan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.de_xuat_hoc_phan (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    mon_hoc_id uuid NOT NULL,
    tro_ly_khoa_id uuid NOT NULL,
    truong_khoa_id uuid,
    so_luong_lop integer DEFAULT 1,
    giang_vien_id uuid,
    trang_thai character varying(20) DEFAULT 'cho_duyet'::character varying,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    ngay_duyet timestamp without time zone,
    id_hoc_ky uuid NOT NULL,
    hoc_ky character varying(10),
    nam_hoc character varying(20),
    CONSTRAINT de_xuat_hoc_phan_so_luong_lop_check CHECK ((so_luong_lop > 0)),
    CONSTRAINT de_xuat_hoc_phan_trang_thai_check CHECK (((trang_thai)::text = ANY ((ARRAY['cho_duyet'::character varying, 'truong_khoa_duyet'::character varying, 'pdt_duyet'::character varying, 'tu_choi'::character varying])::text[])))
);


ALTER TABLE public.de_xuat_hoc_phan OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 19532)
-- Name: ghi_danh; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ghi_danh (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    sinh_vien_id uuid NOT NULL,
    hoc_phan_id uuid NOT NULL,
    ngay_ghi_danh timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    trang_thai character varying(20) DEFAULT 'da_ghi_danh'::character varying,
    CONSTRAINT ghi_danh_trang_thai_check CHECK (((trang_thai)::text = ANY ((ARRAY['da_ghi_danh'::character varying, 'da_huy'::character varying])::text[])))
);


ALTER TABLE public.ghi_danh OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 19330)
-- Name: giang_vien; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.giang_vien (
    id uuid NOT NULL,
    khoa_id uuid NOT NULL,
    chuyen_mon text,
    trinh_do character varying(50),
    kinh_nghiem_giang_day integer DEFAULT 0
);


ALTER TABLE public.giang_vien OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 19484)
-- Name: he_thong; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.he_thong (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    trang_thai_phase integer DEFAULT 1,
    ten_phase character varying(100) NOT NULL,
    ngay_bat_dau timestamp without time zone,
    ngay_ket_thuc timestamp without time zone,
    mo_ta text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT he_thong_trang_thai_phase_check CHECK (((trang_thai_phase >= 1) AND (trang_thai_phase <= 5)))
);


ALTER TABLE public.he_thong OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 19399)
-- Name: hoc_ky; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hoc_ky (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    ten_hoc_ky character varying(50) NOT NULL,
    ma_hoc_ky character varying(10) NOT NULL,
    id_nien_khoa uuid NOT NULL,
    trang_thai_hien_tai boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.hoc_ky OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 19417)
-- Name: hoc_phan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hoc_phan (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    mon_hoc_id uuid NOT NULL,
    ten_hoc_phan character varying(255) NOT NULL,
    so_lop integer DEFAULT 1,
    trang_thai_mo boolean DEFAULT false,
    id_hoc_ky uuid NOT NULL,
    hoc_ky character varying(10),
    nam_hoc character varying(20),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT hoc_phan_so_lop_check CHECK ((so_lop > 0))
);


ALTER TABLE public.hoc_phan OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 19641)
-- Name: hoc_phi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hoc_phi (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    sinh_vien_id uuid NOT NULL,
    tong_hoc_phi numeric(15,2) DEFAULT 0,
    hoc_ky character varying(10) NOT NULL,
    nam_hoc character varying(20) NOT NULL,
    trang_thai_thanh_toan character varying(20) DEFAULT 'chua_thanh_toan'::character varying,
    ngay_tinh_toan timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    ngay_thanh_toan timestamp without time zone,
    phi_moi_tin_chi numeric(10,2) DEFAULT 700000,
    CONSTRAINT hoc_phi_trang_thai_thanh_toan_check CHECK (((trang_thai_thanh_toan)::text = ANY ((ARRAY['chua_thanh_toan'::character varying, 'da_thanh_toan'::character varying, 'thanh_toan_mot_phan'::character varying])::text[])))
);


ALTER TABLE public.hoc_phi OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 19215)
-- Name: khoa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.khoa (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    ma_khoa character varying(10) NOT NULL,
    ten_khoa character varying(255) NOT NULL,
    ngay_thanh_lap date,
    trang_thai_hoat_dong boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.khoa OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 19468)
-- Name: lich_day_lop_hoc_phan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lich_day_lop_hoc_phan (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    lop_hoc_phan_id uuid NOT NULL,
    ngay_hoc date NOT NULL,
    thu integer,
    tiet_bat_dau integer NOT NULL,
    tiet_ket_thuc integer NOT NULL,
    phong_hoc character varying(20),
    CONSTRAINT lich_day_lop_hoc_phan_thu_check CHECK (((thu >= 2) AND (thu <= 8))),
    CONSTRAINT lich_day_lop_hoc_phan_tiet_bat_dau_check CHECK (((tiet_bat_dau >= 1) AND (tiet_bat_dau <= 15))),
    CONSTRAINT lich_day_lop_hoc_phan_tiet_ket_thuc_check CHECK (((tiet_ket_thuc >= 1) AND (tiet_ket_thuc <= 15)))
);


ALTER TABLE public.lich_day_lop_hoc_phan OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 19772)
-- Name: lich_su_dang_ky; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lich_su_dang_ky (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    sinh_vien_id uuid NOT NULL,
    id_hoc_ky uuid NOT NULL,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.lich_su_dang_ky OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 19608)
-- Name: lich_su_dang_ky_old; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lich_su_dang_ky_old (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    sinh_vien_id uuid NOT NULL,
    nam_hoc character varying(20) NOT NULL,
    hoc_ky integer NOT NULL,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT lich_su_dang_ky_hoc_ky_check CHECK ((hoc_ky = ANY (ARRAY[1, 2, 3])))
);


ALTER TABLE public.lich_su_dang_ky_old OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 19695)
-- Name: lich_su_xoa_lop_hoc_phan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lich_su_xoa_lop_hoc_phan (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    lop_hoc_phan_id uuid NOT NULL,
    ma_lop character varying(50),
    ten_hoc_phan text,
    ten_giang_vien text,
    so_luong_toi_da integer,
    so_luong_hien_tai integer,
    phong_hoc text,
    ngay_hoc text[],
    gio_hoc text,
    ngay_bat_dau date,
    ngay_ket_thuc date,
    tong_so_tiet integer,
    dia_diem text,
    nguoi_xoa uuid,
    thoi_gian_xoa timestamp without time zone DEFAULT now()
);


ALTER TABLE public.lich_su_xoa_lop_hoc_phan OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 19438)
-- Name: lop_hoc_phan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lop_hoc_phan (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    hoc_phan_id uuid NOT NULL,
    ma_lop character varying(20) NOT NULL,
    giang_vien_id uuid,
    so_luong_toi_da integer DEFAULT 50,
    so_luong_hien_tai integer DEFAULT 0,
    phong_hoc character varying(20),
    ngay_hoc text[],
    tiet_bat_dau integer,
    tiet_ket_thuc integer,
    gio_hoc character varying(50),
    tong_so_tiet integer,
    so_tiet_moi_buoi integer,
    ngay_bat_dau date,
    ngay_ket_thuc date,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT lop_hoc_phan_check CHECK ((so_luong_hien_tai <= so_luong_toi_da)),
    CONSTRAINT lop_hoc_phan_check1 CHECK ((tiet_ket_thuc > tiet_bat_dau)),
    CONSTRAINT lop_hoc_phan_so_luong_hien_tai_check CHECK ((so_luong_hien_tai >= 0)),
    CONSTRAINT lop_hoc_phan_so_luong_toi_da_check CHECK ((so_luong_toi_da > 0)),
    CONSTRAINT lop_hoc_phan_so_tiet_moi_buoi_check CHECK ((so_tiet_moi_buoi > 0)),
    CONSTRAINT lop_hoc_phan_tiet_bat_dau_check CHECK (((tiet_bat_dau >= 1) AND (tiet_bat_dau <= 15))),
    CONSTRAINT lop_hoc_phan_tiet_ket_thuc_check CHECK (((tiet_ket_thuc >= 1) AND (tiet_ket_thuc <= 15))),
    CONSTRAINT lop_hoc_phan_tong_so_tiet_check CHECK ((tong_so_tiet > 0))
);


ALTER TABLE public.lop_hoc_phan OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 19348)
-- Name: mon_hoc; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mon_hoc (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    ma_mon character varying(20) NOT NULL,
    ten_mon character varying(255) NOT NULL,
    so_tin_chi integer NOT NULL,
    khoa_id uuid NOT NULL,
    loai_mon character varying(50) DEFAULT 'chuyen_nganh'::character varying,
    la_mon_chung boolean DEFAULT false,
    thu_tu_hoc integer DEFAULT 1,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT mon_hoc_loai_mon_check CHECK (((loai_mon)::text = ANY ((ARRAY['co_so'::character varying, 'chuyen_nganh'::character varying, 'tu_chon'::character varying, 'thuc_tap'::character varying, 'do_an'::character varying])::text[]))),
    CONSTRAINT mon_hoc_so_tin_chi_check CHECK ((so_tin_chi > 0))
);


ALTER TABLE public.mon_hoc OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 19677)
-- Name: mon_hoc_nganh; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mon_hoc_nganh (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    mon_hoc_id uuid NOT NULL,
    nganh_id uuid NOT NULL
);


ALTER TABLE public.mon_hoc_nganh OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 19368)
-- Name: mon_tien_quyet; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mon_tien_quyet (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    mon_hoc_id uuid NOT NULL,
    mon_tien_quyet_id uuid NOT NULL,
    bat_buoc boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT mon_tien_quyet_check CHECK ((mon_hoc_id <> mon_tien_quyet_id))
);


ALTER TABLE public.mon_tien_quyet OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 19293)
-- Name: nganh_hoc; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nganh_hoc (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    ma_nganh character varying(20) NOT NULL,
    ten_nganh character varying(255) NOT NULL,
    khoa_id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.nganh_hoc OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 19389)
-- Name: nien_khoa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.nien_khoa (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    ten_nien_khoa character varying(20) NOT NULL,
    ngay_bat_dau date,
    ngay_ket_thuc date,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.nien_khoa OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 19251)
-- Name: phong_dao_tao; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.phong_dao_tao (
    id uuid NOT NULL,
    chuc_vu character varying(100)
);


ALTER TABLE public.phong_dao_tao OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 19308)
-- Name: sinh_vien; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sinh_vien (
    id uuid NOT NULL,
    ma_so_sinh_vien character varying(20) NOT NULL,
    lop character varying(50),
    khoa_id uuid NOT NULL,
    khoa_hoc character varying(10),
    ngay_nhap_hoc date,
    nganh_id uuid
);


ALTER TABLE public.sinh_vien OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 19226)
-- Name: tai_khoan; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tai_khoan (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    ten_dang_nhap character varying(50) NOT NULL,
    mat_khau character varying(255) NOT NULL,
    loai_tai_khoan character varying(20) NOT NULL,
    trang_thai_hoat_dong boolean DEFAULT true,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT tai_khoan_loai_tai_khoan_check CHECK (((loai_tai_khoan)::text = ANY ((ARRAY['phong_dao_tao'::character varying, 'truong_khoa'::character varying, 'tro_ly_khoa'::character varying, 'sinh_vien'::character varying, 'giang_vien'::character varying])::text[])))
);


ALTER TABLE public.tai_khoan OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 19575)
-- Name: thoi_khoa_bieu; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.thoi_khoa_bieu (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    sinh_vien_id uuid NOT NULL,
    hoc_ky character varying(10) NOT NULL,
    nam_hoc character varying(20) NOT NULL,
    ngay_tao timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.thoi_khoa_bieu OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 19278)
-- Name: tro_ly_khoa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tro_ly_khoa (
    id uuid NOT NULL,
    khoa_id uuid NOT NULL
);


ALTER TABLE public.tro_ly_khoa OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 19261)
-- Name: truong_khoa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.truong_khoa (
    id uuid NOT NULL,
    khoa_id uuid NOT NULL
);


ALTER TABLE public.truong_khoa OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 19238)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    ma_nhan_vien character varying(20),
    ho_ten character varying(255) NOT NULL,
    tai_khoan_id uuid,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 5241 (class 0 OID 19659)
-- Dependencies: 244
-- Data for Name: chi_tiet_hoc_phi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.chi_tiet_hoc_phi (id, hoc_phi_id, lop_hoc_phan_id, so_tin_chi, phi_tin_chi, thanh_tien) FROM stdin;
\.


--
-- TOC entry 5239 (class 0 OID 19623)
-- Dependencies: 242
-- Data for Name: chi_tiet_lich_su_dang_ky; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.chi_tiet_lich_su_dang_ky (id, lich_su_dang_ky_id, dang_ky_hoc_phan_id, hanh_dong, thoi_gian) FROM stdin;
\.


--
-- TOC entry 5237 (class 0 OID 19590)
-- Dependencies: 240
-- Data for Name: chi_tiet_thoi_khoa_bieu; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.chi_tiet_thoi_khoa_bieu (id, thoi_khoa_bieu_id, lop_hoc_phan_id) FROM stdin;
\.


--
-- TOC entry 5235 (class 0 OID 19553)
-- Dependencies: 238
-- Data for Name: dang_ky_hoc_phan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.dang_ky_hoc_phan (id, sinh_vien_id, lop_hoc_phan_id, ngay_dang_ky, trang_thai, co_xung_dot) FROM stdin;
\.


--
-- TOC entry 5233 (class 0 OID 19496)
-- Dependencies: 236
-- Data for Name: de_xuat_hoc_phan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.de_xuat_hoc_phan (id, mon_hoc_id, tro_ly_khoa_id, truong_khoa_id, so_luong_lop, giang_vien_id, trang_thai, ngay_tao, ngay_duyet, id_hoc_ky, hoc_ky, nam_hoc) FROM stdin;
\.


--
-- TOC entry 5234 (class 0 OID 19532)
-- Dependencies: 237
-- Data for Name: ghi_danh; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ghi_danh (id, sinh_vien_id, hoc_phan_id, ngay_ghi_danh, trang_thai) FROM stdin;
\.


--
-- TOC entry 5224 (class 0 OID 19330)
-- Dependencies: 227
-- Data for Name: giang_vien; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.giang_vien (id, khoa_id, chuyen_mon, trinh_do, kinh_nghiem_giang_day) FROM stdin;
71ff8733-1c16-4fa1-aec1-77567a8a3684	9c264c4b-551b-43db-9f1d-848ffe96791b	\N	Thạc sĩ	10
997844b9-64b7-470a-9116-3f95a2ce12aa	9c264c4b-551b-43db-9f1d-848ffe96791b	Lập trình	Thạc sĩ	10
f56f1fd1-bb48-4dd1-ad0d-07148d7d926e	9c264c4b-551b-43db-9f1d-848ffe96791b	\N	Tiến sĩ	10
ca32d2ab-c35b-4fcc-83d4-3ed6076f4c9b	9c264c4b-551b-43db-9f1d-848ffe96791b	\N	Tiến sĩ	20
c1b7a2c9-e11c-45be-b878-f41fbdb134a8	9c264c4b-551b-43db-9f1d-848ffe96791b	\N	Thạc sĩ	10
\.


--
-- TOC entry 5232 (class 0 OID 19484)
-- Dependencies: 235
-- Data for Name: he_thong; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.he_thong (id, trang_thai_phase, ten_phase, ngay_bat_dau, ngay_ket_thuc, mo_ta, created_at, updated_at) FROM stdin;
4f1a0269-e97b-4313-8fe1-31fcb2fb1442	1	Tiền ghi danh	2025-08-15 12:09:00.258705	\N	\N	2025-08-15 12:09:00.258705	2025-08-15 12:09:00.258705
63ea8ee0-8dcc-46db-a34d-3ca9affcabf0	1	Tiền ghi danh	2025-08-15 15:59:02.01756	\N	\N	2025-08-15 15:59:02.01756	2025-08-15 15:59:02.01756
906da92d-8b70-4210-9fd8-7dd8b286bd3e	2	Ghi danh	2025-08-15 17:01:50.35901	\N	\N	2025-08-15 17:01:50.35901	2025-08-15 17:01:50.35901
6281481f-f3e9-4068-90d3-dd7a1dab26ac	4	Đăng ký học phần	2025-08-15 17:04:45.490917	\N	\N	2025-08-15 17:04:45.490917	2025-08-15 17:04:45.490917
12d77d48-2a85-4fb0-874d-3c62f1e1d461	5	Bình thường	2025-08-15 18:01:54.483174	\N	\N	2025-08-15 18:01:54.483174	2025-08-15 18:01:54.483174
66a33765-9a40-4912-927d-6640c5f79ef7	2	Ghi danh	2025-08-15 18:49:20.561895	\N	\N	2025-08-15 18:49:20.561895	2025-08-15 18:49:20.561895
7f867372-aa8f-4e49-957b-2ba6166be830	4	Đăng ký học phần	2025-08-15 18:50:01.310223	\N	\N	2025-08-15 18:50:01.310223	2025-08-15 18:50:01.310223
ab3d5e6a-78a1-4869-a0a1-8bc6e079aabb	1	Tiền ghi danh	2025-08-15 22:06:28.312409	\N	\N	2025-08-15 22:06:28.312409	2025-08-15 22:06:28.312409
6b438c77-6f2e-49a5-98ea-7e960af286a0	2	Ghi danh	2025-08-15 22:07:49.430299	\N	\N	2025-08-15 22:07:49.430299	2025-08-15 22:07:49.430299
deac3fae-83b5-465f-80a6-dfdde8c94768	4	Đăng ký học phần	2025-08-15 22:18:28.93606	\N	\N	2025-08-15 22:18:28.93606	2025-08-15 22:18:28.93606
07ad0162-9c24-4a15-96b9-71416bef9891	1	Tiền ghi danh	2025-08-15 22:50:09.776256	\N	\N	2025-08-15 22:50:09.776256	2025-08-15 22:50:09.776256
7acf4102-4f8b-4ff3-ac62-c5776c4700b1	2	Ghi danh	2025-08-15 22:51:58.65377	\N	\N	2025-08-15 22:51:58.65377	2025-08-15 22:51:58.65377
263a8a9f-678a-4147-a3d2-7dc1034dc521	3	Sắp xếp thời khóa biểu	2025-08-15 22:52:26.189213	\N	\N	2025-08-15 22:52:26.189213	2025-08-15 22:52:26.189213
c9ed26d4-4568-4841-940f-1b9f66247b49	4	Đăng ký học phần	2025-08-15 22:54:43.448535	\N	\N	2025-08-15 22:54:43.448535	2025-08-15 22:54:43.448535
b57ec0bd-97f4-4c48-b477-8bd2dfe0908d	1	Tiền ghi danh	2025-08-16 11:30:08.152781	\N	\N	2025-08-16 11:30:08.152781	2025-08-16 11:30:08.152781
6dfdbffb-ed37-47a8-ad06-8b44a5e53b3e	5	Bình thường	2025-08-16 19:42:38.583296	\N	\N	2025-08-16 19:42:38.583296	2025-08-16 19:42:38.583296
\.


--
-- TOC entry 5228 (class 0 OID 19399)
-- Dependencies: 231
-- Data for Name: hoc_ky; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.hoc_ky (id, ten_hoc_ky, ma_hoc_ky, id_nien_khoa, trang_thai_hien_tai, created_at, updated_at) FROM stdin;
ad9a895a-403c-4a09-8201-c91e47a61c48	Học kỳ 3	HK3	e508dbe6-a8d0-47df-8209-e6c4d76a34d3	f	2025-08-14 18:16:34.840281	2025-08-14 18:16:34.840281
51203d45-76f3-44eb-aa28-86a3a75a775d	Học kỳ 2	HK2	e508dbe6-a8d0-47df-8209-e6c4d76a34d3	f	2025-08-14 18:16:24.299547	2025-08-14 18:16:24.299547
cfddb0b0-43e1-4f3f-9213-d1aea1549044	Học kỳ 1	HK1	e508dbe6-a8d0-47df-8209-e6c4d76a34d3	t	2025-08-14 18:16:11.161192	2025-08-14 18:16:11.161192
\.


--
-- TOC entry 5229 (class 0 OID 19417)
-- Dependencies: 232
-- Data for Name: hoc_phan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.hoc_phan (id, mon_hoc_id, ten_hoc_phan, so_lop, trang_thai_mo, id_hoc_ky, hoc_ky, nam_hoc, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5240 (class 0 OID 19641)
-- Dependencies: 243
-- Data for Name: hoc_phi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.hoc_phi (id, sinh_vien_id, tong_hoc_phi, hoc_ky, nam_hoc, trang_thai_thanh_toan, ngay_tinh_toan, ngay_thanh_toan, phi_moi_tin_chi) FROM stdin;
\.


--
-- TOC entry 5216 (class 0 OID 19215)
-- Dependencies: 219
-- Data for Name: khoa; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.khoa (id, ma_khoa, ten_khoa, ngay_thanh_lap, trang_thai_hoat_dong, created_at, updated_at) FROM stdin;
9c264c4b-551b-43db-9f1d-848ffe96791b	CNTT	Công nghệ thông tin	2010-08-27	t	2025-08-14 15:43:37.742182	2025-08-14 15:43:37.742182
12b06957-0dd8-4681-9587-b9a8c697ca24	GDCT	Giáo dục chính trị	1989-01-01	t	2025-08-16 11:36:03.583698	2025-08-16 11:36:03.583698
dff9c527-68d3-4d22-8a41-3f24c34bfa3c	TLH	Tâm lý học	2015-01-01	t	2025-08-16 11:37:20.407843	2025-08-16 11:37:20.407843
139479a4-6686-4db0-b377-34a3b23dca66	GDQP	Giáo dục quốc phòng	0200-01-01	t	2025-08-16 11:41:54.053816	2025-08-16 11:41:54.053816
\.


--
-- TOC entry 5231 (class 0 OID 19468)
-- Dependencies: 234
-- Data for Name: lich_day_lop_hoc_phan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lich_day_lop_hoc_phan (id, lop_hoc_phan_id, ngay_hoc, thu, tiet_bat_dau, tiet_ket_thuc, phong_hoc) FROM stdin;
\.


--
-- TOC entry 5244 (class 0 OID 19772)
-- Dependencies: 247
-- Data for Name: lich_su_dang_ky; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lich_su_dang_ky (id, sinh_vien_id, id_hoc_ky, ngay_tao) FROM stdin;
\.


--
-- TOC entry 5238 (class 0 OID 19608)
-- Dependencies: 241
-- Data for Name: lich_su_dang_ky_old; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lich_su_dang_ky_old (id, sinh_vien_id, nam_hoc, hoc_ky, ngay_tao) FROM stdin;
\.


--
-- TOC entry 5243 (class 0 OID 19695)
-- Dependencies: 246
-- Data for Name: lich_su_xoa_lop_hoc_phan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lich_su_xoa_lop_hoc_phan (id, lop_hoc_phan_id, ma_lop, ten_hoc_phan, ten_giang_vien, so_luong_toi_da, so_luong_hien_tai, phong_hoc, ngay_hoc, gio_hoc, ngay_bat_dau, ngay_ket_thuc, tong_so_tiet, dia_diem, nguoi_xoa, thoi_gian_xoa) FROM stdin;
\.


--
-- TOC entry 5230 (class 0 OID 19438)
-- Dependencies: 233
-- Data for Name: lop_hoc_phan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.lop_hoc_phan (id, hoc_phan_id, ma_lop, giang_vien_id, so_luong_toi_da, so_luong_hien_tai, phong_hoc, ngay_hoc, tiet_bat_dau, tiet_ket_thuc, gio_hoc, tong_so_tiet, so_tiet_moi_buoi, ngay_bat_dau, ngay_ket_thuc, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 5225 (class 0 OID 19348)
-- Dependencies: 228
-- Data for Name: mon_hoc; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mon_hoc (id, ma_mon, ten_mon, so_tin_chi, khoa_id, loai_mon, la_mon_chung, thu_tu_hoc, created_at, updated_at) FROM stdin;
589d6399-1f03-41eb-a579-3605da575167	COMP1016	Cấu trúc dữ liệu	3	9c264c4b-551b-43db-9f1d-848ffe96791b	chuyen_nganh	f	1	2025-08-14 15:43:37.742182	2025-08-14 15:43:37.742182
dddefe5a-7935-40bb-9e1c-19886ba32186	COMP1010	Lập trình cơ bản	3	9c264c4b-551b-43db-9f1d-848ffe96791b	chuyen_nganh	f	1	2025-08-15 15:39:22.04834	2025-08-15 15:39:22.04834
0179f03e-028e-4964-a8b5-07a98360b981	COMP1800	Cơ sở toán trong Công nghệ thông tin	4	9c264c4b-551b-43db-9f1d-848ffe96791b	chuyen_nganh	f	1	2025-08-15 22:27:15.512308	2025-08-15 22:27:15.512308
30409a5d-9f75-42e0-8586-2a5a03cffcb1	COMP1802	Thiết kế web	2	9c264c4b-551b-43db-9f1d-848ffe96791b	chuyen_nganh	f	1	2025-08-15 22:28:10.519897	2025-08-15 22:28:10.519897
9ce96c58-43ce-4381-b8f3-47a7ef2ae49d	COMP1013	Lập trình nâng cao	3	9c264c4b-551b-43db-9f1d-848ffe96791b	chuyen_nganh	f	1	2025-08-15 22:48:19.140466	2025-08-15 22:48:19.140466
f7fd79a8-1898-43ef-924f-7879f62ae5f0	COMP1017	Lập trình hướng đối tượng	3	9c264c4b-551b-43db-9f1d-848ffe96791b	chuyen_nganh	f	1	2025-08-15 22:49:08.303134	2025-08-15 22:49:08.303134
7c68eb19-f73d-48c1-8110-c0ec5fbfa48e	COMP1018	Cơ sở dữ liệu	3	9c264c4b-551b-43db-9f1d-848ffe96791b	chuyen_nganh	f	1	2025-08-15 23:05:01.629221	2025-08-15 23:05:01.629221
19840f16-c843-4d44-bc78-3f4845ff4640	COMP1701	Lý thuyết đồ thị và ứng dụng	3	9c264c4b-551b-43db-9f1d-848ffe96791b	chuyen_nganh	f	1	2025-08-15 23:06:02.593805	2025-08-15 23:06:02.593805
3751be1e-9100-4017-a3ad-52e2a5589552	POLI1903	Pháp luật đại cương	2	12b06957-0dd8-4681-9587-b9a8c697ca24	chuyen_nganh	t	1	2025-08-15 23:06:41.364511	2025-08-16 11:47:35.730356
\.


--
-- TOC entry 5242 (class 0 OID 19677)
-- Dependencies: 245
-- Data for Name: mon_hoc_nganh; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mon_hoc_nganh (id, mon_hoc_id, nganh_id) FROM stdin;
37148494-8aa7-4226-8952-f74e239ab938	dddefe5a-7935-40bb-9e1c-19886ba32186	f78f4ed9-2393-4fda-beca-61d98ae98da8
5eda9a7a-0ccb-403f-9304-f6989a6f4958	dddefe5a-7935-40bb-9e1c-19886ba32186	327b74d5-0683-4f70-8fe5-08b96b49b669
e94f7917-e032-4b6b-a340-3ec25e49ed9b	dddefe5a-7935-40bb-9e1c-19886ba32186	38ae6138-49da-4013-8325-536c33cd939e
d6369776-0c1e-4d2f-a59e-04cfa58e3bae	0179f03e-028e-4964-a8b5-07a98360b981	f78f4ed9-2393-4fda-beca-61d98ae98da8
b23b68b0-4e49-42d4-bd76-d5fe4551792a	0179f03e-028e-4964-a8b5-07a98360b981	38ae6138-49da-4013-8325-536c33cd939e
d5e0d26c-51c8-4391-b8c6-fdae1cea1239	0179f03e-028e-4964-a8b5-07a98360b981	327b74d5-0683-4f70-8fe5-08b96b49b669
330866a1-79d6-465e-a868-a9a55813c895	30409a5d-9f75-42e0-8586-2a5a03cffcb1	f78f4ed9-2393-4fda-beca-61d98ae98da8
8bc92c12-a825-4711-8c39-fc52afa46d58	30409a5d-9f75-42e0-8586-2a5a03cffcb1	38ae6138-49da-4013-8325-536c33cd939e
a7bf9b87-df42-484c-a0d8-bad415b87ece	9ce96c58-43ce-4381-b8f3-47a7ef2ae49d	f78f4ed9-2393-4fda-beca-61d98ae98da8
26839862-f785-443e-a233-b85b52d26742	9ce96c58-43ce-4381-b8f3-47a7ef2ae49d	327b74d5-0683-4f70-8fe5-08b96b49b669
96e07a97-37fe-493f-9f61-eaf553796489	9ce96c58-43ce-4381-b8f3-47a7ef2ae49d	38ae6138-49da-4013-8325-536c33cd939e
08cc59ca-78a6-4dc5-8e7b-97361f21e8e5	f7fd79a8-1898-43ef-924f-7879f62ae5f0	f78f4ed9-2393-4fda-beca-61d98ae98da8
07b950c1-ae6c-4e72-bee4-26ff8cbc6307	f7fd79a8-1898-43ef-924f-7879f62ae5f0	327b74d5-0683-4f70-8fe5-08b96b49b669
460e74f4-cc08-400c-8970-ab60dd029552	f7fd79a8-1898-43ef-924f-7879f62ae5f0	38ae6138-49da-4013-8325-536c33cd939e
f69bc5f4-7777-4cde-b970-cd5d54929a4a	7c68eb19-f73d-48c1-8110-c0ec5fbfa48e	f78f4ed9-2393-4fda-beca-61d98ae98da8
e380d87b-b884-4e8f-9802-4e766f3dea59	7c68eb19-f73d-48c1-8110-c0ec5fbfa48e	38ae6138-49da-4013-8325-536c33cd939e
3b0d3a94-6501-4bac-ba1f-74a332ca6ffe	7c68eb19-f73d-48c1-8110-c0ec5fbfa48e	327b74d5-0683-4f70-8fe5-08b96b49b669
1eeb9bc4-b586-466a-b33f-b78cfa26a92d	19840f16-c843-4d44-bc78-3f4845ff4640	f78f4ed9-2393-4fda-beca-61d98ae98da8
0dd9ca95-e8e3-4f60-94fa-146c1b6a4456	19840f16-c843-4d44-bc78-3f4845ff4640	327b74d5-0683-4f70-8fe5-08b96b49b669
e85fc7de-c3ba-4211-a053-b1093cc6a1c9	19840f16-c843-4d44-bc78-3f4845ff4640	38ae6138-49da-4013-8325-536c33cd939e
\.


--
-- TOC entry 5226 (class 0 OID 19368)
-- Dependencies: 229
-- Data for Name: mon_tien_quyet; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mon_tien_quyet (id, mon_hoc_id, mon_tien_quyet_id, bat_buoc, created_at) FROM stdin;
\.


--
-- TOC entry 5222 (class 0 OID 19293)
-- Dependencies: 225
-- Data for Name: nganh_hoc; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.nganh_hoc (id, ma_nganh, ten_nganh, khoa_id, created_at, updated_at) FROM stdin;
327b74d5-0683-4f70-8fe5-08b96b49b669	CNTT	Công nghệ thông tin	9c264c4b-551b-43db-9f1d-848ffe96791b	2025-08-14 15:43:37.742182	2025-08-14 15:43:37.742182
38ae6138-49da-4013-8325-536c33cd939e	SPTIN	Sư phạm tin	9c264c4b-551b-43db-9f1d-848ffe96791b	2025-08-14 15:43:37.742182	2025-08-14 15:43:37.742182
f78f4ed9-2393-4fda-beca-61d98ae98da8	CNGD	Công nghệ giáo dục	9c264c4b-551b-43db-9f1d-848ffe96791b	2025-08-14 15:43:37.742182	2025-08-14 15:43:37.742182
\.


--
-- TOC entry 5227 (class 0 OID 19389)
-- Dependencies: 230
-- Data for Name: nien_khoa; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.nien_khoa (id, ten_nien_khoa, ngay_bat_dau, ngay_ket_thuc, created_at, updated_at) FROM stdin;
e508dbe6-a8d0-47df-8209-e6c4d76a34d3	2025-2026	\N	\N	2025-08-14 18:15:33.236227	2025-08-14 18:15:33.236227
26d0b242-3a9a-4119-96ea-62307755ef4e	2026-2027	\N	\N	2025-08-14 18:45:43.994879	2025-08-14 18:45:43.994879
\.


--
-- TOC entry 5219 (class 0 OID 19251)
-- Dependencies: 222
-- Data for Name: phong_dao_tao; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.phong_dao_tao (id, chuc_vu) FROM stdin;
e6d723f5-8ba1-4025-aa5e-6923a385fe21	Trưởng phòng
\.


--
-- TOC entry 5223 (class 0 OID 19308)
-- Dependencies: 226
-- Data for Name: sinh_vien; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sinh_vien (id, ma_so_sinh_vien, lop, khoa_id, khoa_hoc, ngay_nhap_hoc, nganh_id) FROM stdin;
f281be80-afe3-4eee-9aa2-bbdea817d0c8	49.01.104.109	CNTT.C	9c264c4b-551b-43db-9f1d-848ffe96791b	2023-2027	2023-09-05	327b74d5-0683-4f70-8fe5-08b96b49b669
1d9ff367-06f8-405c-a8dd-20f4e6a988bb	49.01.104.116	CNTT.C	9c264c4b-551b-43db-9f1d-848ffe96791b	2023-2027	2023-09-05	327b74d5-0683-4f70-8fe5-08b96b49b669
46c10cae-f200-4282-97be-d12a7ae39d5f	49.01.104.125	CNTT.C	9c264c4b-551b-43db-9f1d-848ffe96791b	2023-2027	2023-09-05	327b74d5-0683-4f70-8fe5-08b96b49b669
e3379271-1e09-402b-b942-2076af88c418	49.01.103.122	CNTT.C	9c264c4b-551b-43db-9f1d-848ffe96791b	2023-2027	2023-09-05	38ae6138-49da-4013-8325-536c33cd939e
\.


--
-- TOC entry 5217 (class 0 OID 19226)
-- Dependencies: 220
-- Data for Name: tai_khoan; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tai_khoan (id, ten_dang_nhap, mat_khau, loai_tai_khoan, trang_thai_hoat_dong, ngay_tao, updated_at) FROM stdin;
8ba0c7f6-3069-4628-804d-ccbccc9fc1d1	pdt01	$2a$06$hgiEKp2bVsIHa4VGKMbkJOnT61IYfttuRRkswA7Buz8U8tw4w5YK6	phong_dao_tao	t	2025-08-14 15:43:37.742182	2025-08-14 15:49:06.401239
8831807f-e1f4-47dc-a054-be6668c42f82	truongkhoa01	$2a$06$qgPjQcv7cMnIxmBKd8pjLelBqwGBPn1F8bHIjhNWzmywx2IfKfTAi	truong_khoa	t	2025-08-14 15:43:37.742182	2025-08-14 15:49:06.401239
fdbf9d61-1ea1-447a-b008-0c15131fe32a	trolykhoa01	$2a$06$48vY4otxLbBc13fGCQMoXuf/lTVd3lo/yhmufLH6UlxfgIH0KPAnG	tro_ly_khoa	t	2025-08-14 15:43:37.742182	2025-08-14 15:49:06.401239
47ba967c-797b-49b6-b716-b40a486d740f	giangvien01	$2a$06$VkYVm9CDBb2hv2fhR8dIg.nxjT0n4B60O88n8iOAaRWjg5i.IC/hK	giang_vien	t	2025-08-14 15:43:37.742182	2025-08-14 15:49:06.401239
e51257cf-b4bd-450f-baa3-75cfeb122b5c	49.01.104.109	$2b$10$dELxltTK4kZHZDPayAxRIOKih4tujRgxtsO5mt66A1el8yIOOtPPy	sinh_vien	t	2025-08-14 15:50:02.487521	2025-08-14 15:50:02.487521
3d719eee-2f7a-4aa7-93e2-847003a8b742	49.01.104.116	$2b$10$N.atfiCRwj96yubNjnSxUu6epjLNeVqWFd18Ycn2hByUcyb0CPaTS	sinh_vien	t	2025-08-15 22:47:42.063179	2025-08-15 22:47:42.063179
f3b2c4f7-6fab-4ec4-b2ce-8d8c99bb9734	49.01.104.125	$2b$10$WUaaP5BM2.NhpMLJxY3g3exAkaocEQY.W6UNJ.7GT40hSrrF9yTZC	sinh_vien	t	2025-08-14 15:43:37.742182	2025-08-15 22:58:13.461372
866f0d60-76c4-4051-9ee6-0859436de151	49.01.103.122	$2b$10$1zqB4Zwot.BOQfyVxeAfkeyJ59BFm5m0tWkSvem6/yvi4Yt6ggrfu	sinh_vien	t	2025-08-16 10:55:23.771674	2025-08-16 10:55:23.771674
\.


--
-- TOC entry 5236 (class 0 OID 19575)
-- Dependencies: 239
-- Data for Name: thoi_khoa_bieu; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.thoi_khoa_bieu (id, sinh_vien_id, hoc_ky, nam_hoc, ngay_tao, updated_at) FROM stdin;
\.


--
-- TOC entry 5221 (class 0 OID 19278)
-- Dependencies: 224
-- Data for Name: tro_ly_khoa; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tro_ly_khoa (id, khoa_id) FROM stdin;
c043fd48-eb3e-4e2b-8072-a59d3d4c3ea1	9c264c4b-551b-43db-9f1d-848ffe96791b
\.


--
-- TOC entry 5220 (class 0 OID 19261)
-- Dependencies: 223
-- Data for Name: truong_khoa; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.truong_khoa (id, khoa_id) FROM stdin;
c5053a83-cf7d-46c8-a9fe-e2576f591020	9c264c4b-551b-43db-9f1d-848ffe96791b
\.


--
-- TOC entry 5218 (class 0 OID 19238)
-- Dependencies: 221
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, ma_nhan_vien, ho_ten, tai_khoan_id, created_at, updated_at) FROM stdin;
e6d723f5-8ba1-4025-aa5e-6923a385fe21	\N	Dương Thành Tài	8ba0c7f6-3069-4628-804d-ccbccc9fc1d1	2025-08-14 15:43:37.742182	2025-08-14 15:43:37.742182
c5053a83-cf7d-46c8-a9fe-e2576f591020	\N	Nguyễn Viết Hưng	8831807f-e1f4-47dc-a054-be6668c42f82	2025-08-14 15:43:37.742182	2025-08-14 15:43:37.742182
c043fd48-eb3e-4e2b-8072-a59d3d4c3ea1	\N	Nguyễn Xuân Đặng Phước	fdbf9d61-1ea1-447a-b008-0c15131fe32a	2025-08-14 15:43:37.742182	2025-08-14 15:43:37.742182
f281be80-afe3-4eee-9aa2-bbdea817d0c8	\N	Nguyễn Anh Phi	e51257cf-b4bd-450f-baa3-75cfeb122b5c	2025-08-14 15:50:02.49681	2025-08-14 15:50:02.49681
71ff8733-1c16-4fa1-aec1-77567a8a3684	GV001	Trần Hữu Quốc Thư	\N	2025-08-15 15:40:01.967961	2025-08-15 15:40:01.967961
1d9ff367-06f8-405c-a8dd-20f4e6a988bb	\N	Nguyễn Xuân Đặng Phước	3d719eee-2f7a-4aa7-93e2-847003a8b742	2025-08-15 22:47:42.07155	2025-08-15 22:47:42.07155
997844b9-64b7-470a-9116-3f95a2ce12aa	GV002	Nguyễn Văn Thịnh	47ba967c-797b-49b6-b716-b40a486d740f	2025-08-14 15:43:37.742182	2025-08-15 23:04:13.880249
f56f1fd1-bb48-4dd1-ad0d-07148d7d926e	GV003	Nguyễn Viết Hưng	\N	2025-08-15 23:08:17.907924	2025-08-15 23:08:17.907924
46c10cae-f200-4282-97be-d12a7ae39d5f	\N	Dương Thành Tài	f3b2c4f7-6fab-4ec4-b2ce-8d8c99bb9734	2025-08-14 15:43:37.742182	2025-08-16 10:50:15.154799
e3379271-1e09-402b-b942-2076af88c418	\N	Nguyễn Thị Thanh Trà	866f0d60-76c4-4051-9ee6-0859436de151	2025-08-16 10:55:23.781138	2025-08-16 10:55:23.781138
ca32d2ab-c35b-4fcc-83d4-3ed6076f4c9b	GV004	Ngô Quốc Việt	\N	2025-08-16 11:49:09.762961	2025-08-16 11:49:09.762961
c1b7a2c9-e11c-45be-b878-f41fbdb134a8	GV005	Nguyễn Phương Nam	\N	2025-08-16 11:49:43.528892	2025-08-16 11:49:43.528892
\.


--
-- TOC entry 5007 (class 2606 OID 19666)
-- Name: chi_tiet_hoc_phi chi_tiet_hoc_phi_hoc_phi_id_lop_hoc_phan_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_hoc_phi
    ADD CONSTRAINT chi_tiet_hoc_phi_hoc_phi_id_lop_hoc_phan_id_key UNIQUE (hoc_phi_id, lop_hoc_phan_id);


--
-- TOC entry 5009 (class 2606 OID 19664)
-- Name: chi_tiet_hoc_phi chi_tiet_hoc_phi_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_hoc_phi
    ADD CONSTRAINT chi_tiet_hoc_phi_pkey PRIMARY KEY (id);


--
-- TOC entry 5001 (class 2606 OID 19630)
-- Name: chi_tiet_lich_su_dang_ky chi_tiet_lich_su_dang_ky_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_lich_su_dang_ky
    ADD CONSTRAINT chi_tiet_lich_su_dang_ky_pkey PRIMARY KEY (id);


--
-- TOC entry 4993 (class 2606 OID 19595)
-- Name: chi_tiet_thoi_khoa_bieu chi_tiet_thoi_khoa_bieu_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_thoi_khoa_bieu
    ADD CONSTRAINT chi_tiet_thoi_khoa_bieu_pkey PRIMARY KEY (id);


--
-- TOC entry 4995 (class 2606 OID 19597)
-- Name: chi_tiet_thoi_khoa_bieu chi_tiet_thoi_khoa_bieu_thoi_khoa_bieu_id_lop_hoc_phan_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_thoi_khoa_bieu
    ADD CONSTRAINT chi_tiet_thoi_khoa_bieu_thoi_khoa_bieu_id_lop_hoc_phan_id_key UNIQUE (thoi_khoa_bieu_id, lop_hoc_phan_id);


--
-- TOC entry 4983 (class 2606 OID 19562)
-- Name: dang_ky_hoc_phan dang_ky_hoc_phan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_hoc_phan
    ADD CONSTRAINT dang_ky_hoc_phan_pkey PRIMARY KEY (id);


--
-- TOC entry 4985 (class 2606 OID 19564)
-- Name: dang_ky_hoc_phan dang_ky_hoc_phan_sinh_vien_id_lop_hoc_phan_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_hoc_phan
    ADD CONSTRAINT dang_ky_hoc_phan_sinh_vien_id_lop_hoc_phan_id_key UNIQUE (sinh_vien_id, lop_hoc_phan_id);


--
-- TOC entry 4975 (class 2606 OID 19506)
-- Name: de_xuat_hoc_phan de_xuat_hoc_phan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.de_xuat_hoc_phan
    ADD CONSTRAINT de_xuat_hoc_phan_pkey PRIMARY KEY (id);


--
-- TOC entry 4978 (class 2606 OID 19540)
-- Name: ghi_danh ghi_danh_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ghi_danh
    ADD CONSTRAINT ghi_danh_pkey PRIMARY KEY (id);


--
-- TOC entry 4980 (class 2606 OID 19542)
-- Name: ghi_danh ghi_danh_sinh_vien_id_hoc_phan_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ghi_danh
    ADD CONSTRAINT ghi_danh_sinh_vien_id_hoc_phan_id_key UNIQUE (sinh_vien_id, hoc_phan_id);


--
-- TOC entry 4933 (class 2606 OID 19337)
-- Name: giang_vien giang_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_pkey PRIMARY KEY (id);


--
-- TOC entry 4973 (class 2606 OID 19495)
-- Name: he_thong he_thong_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.he_thong
    ADD CONSTRAINT he_thong_pkey PRIMARY KEY (id);


--
-- TOC entry 4950 (class 2606 OID 19411)
-- Name: hoc_ky hoc_ky_ma_hoc_ky_id_nien_khoa_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_ky
    ADD CONSTRAINT hoc_ky_ma_hoc_ky_id_nien_khoa_key UNIQUE (ma_hoc_ky, id_nien_khoa);


--
-- TOC entry 4952 (class 2606 OID 19409)
-- Name: hoc_ky hoc_ky_ma_hoc_ky_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_ky
    ADD CONSTRAINT hoc_ky_ma_hoc_ky_key UNIQUE (ma_hoc_ky);


--
-- TOC entry 4954 (class 2606 OID 19407)
-- Name: hoc_ky hoc_ky_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_ky
    ADD CONSTRAINT hoc_ky_pkey PRIMARY KEY (id);


--
-- TOC entry 4958 (class 2606 OID 19427)
-- Name: hoc_phan hoc_phan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_phan
    ADD CONSTRAINT hoc_phan_pkey PRIMARY KEY (id);


--
-- TOC entry 5003 (class 2606 OID 19651)
-- Name: hoc_phi hoc_phi_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_phi
    ADD CONSTRAINT hoc_phi_pkey PRIMARY KEY (id);


--
-- TOC entry 5005 (class 2606 OID 19653)
-- Name: hoc_phi hoc_phi_sinh_vien_id_hoc_ky_nam_hoc_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_phi
    ADD CONSTRAINT hoc_phi_sinh_vien_id_hoc_ky_nam_hoc_key UNIQUE (sinh_vien_id, hoc_ky, nam_hoc);


--
-- TOC entry 4904 (class 2606 OID 19225)
-- Name: khoa khoa_ma_khoa_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.khoa
    ADD CONSTRAINT khoa_ma_khoa_key UNIQUE (ma_khoa);


--
-- TOC entry 4906 (class 2606 OID 19223)
-- Name: khoa khoa_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.khoa
    ADD CONSTRAINT khoa_pkey PRIMARY KEY (id);


--
-- TOC entry 4969 (class 2606 OID 19478)
-- Name: lich_day_lop_hoc_phan lich_day_lop_hoc_phan_lop_hoc_phan_id_ngay_hoc_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_day_lop_hoc_phan
    ADD CONSTRAINT lich_day_lop_hoc_phan_lop_hoc_phan_id_ngay_hoc_key UNIQUE (lop_hoc_phan_id, ngay_hoc);


--
-- TOC entry 4971 (class 2606 OID 19476)
-- Name: lich_day_lop_hoc_phan lich_day_lop_hoc_phan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_day_lop_hoc_phan
    ADD CONSTRAINT lich_day_lop_hoc_phan_pkey PRIMARY KEY (id);


--
-- TOC entry 4997 (class 2606 OID 19615)
-- Name: lich_su_dang_ky_old lich_su_dang_ky_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_su_dang_ky_old
    ADD CONSTRAINT lich_su_dang_ky_pkey PRIMARY KEY (id);


--
-- TOC entry 5017 (class 2606 OID 19778)
-- Name: lich_su_dang_ky lich_su_dang_ky_pkey1; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_su_dang_ky
    ADD CONSTRAINT lich_su_dang_ky_pkey1 PRIMARY KEY (id);


--
-- TOC entry 5019 (class 2606 OID 19780)
-- Name: lich_su_dang_ky lich_su_dang_ky_sinh_vien_id_id_hoc_ky_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_su_dang_ky
    ADD CONSTRAINT lich_su_dang_ky_sinh_vien_id_id_hoc_ky_key UNIQUE (sinh_vien_id, id_hoc_ky);


--
-- TOC entry 4999 (class 2606 OID 19617)
-- Name: lich_su_dang_ky_old lich_su_dang_ky_sinh_vien_id_nam_hoc_hoc_ky_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_su_dang_ky_old
    ADD CONSTRAINT lich_su_dang_ky_sinh_vien_id_nam_hoc_hoc_ky_key UNIQUE (sinh_vien_id, nam_hoc, hoc_ky);


--
-- TOC entry 5015 (class 2606 OID 19703)
-- Name: lich_su_xoa_lop_hoc_phan lich_su_xoa_lop_hoc_phan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_su_xoa_lop_hoc_phan
    ADD CONSTRAINT lich_su_xoa_lop_hoc_phan_pkey PRIMARY KEY (id);


--
-- TOC entry 4965 (class 2606 OID 19457)
-- Name: lop_hoc_phan lop_hoc_phan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lop_hoc_phan
    ADD CONSTRAINT lop_hoc_phan_pkey PRIMARY KEY (id);


--
-- TOC entry 4938 (class 2606 OID 19362)
-- Name: mon_hoc mon_hoc_ma_mon_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_hoc
    ADD CONSTRAINT mon_hoc_ma_mon_key UNIQUE (ma_mon);


--
-- TOC entry 5011 (class 2606 OID 19684)
-- Name: mon_hoc_nganh mon_hoc_nganh_mon_hoc_id_nganh_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_hoc_nganh
    ADD CONSTRAINT mon_hoc_nganh_mon_hoc_id_nganh_id_key UNIQUE (mon_hoc_id, nganh_id);


--
-- TOC entry 5013 (class 2606 OID 19682)
-- Name: mon_hoc_nganh mon_hoc_nganh_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_hoc_nganh
    ADD CONSTRAINT mon_hoc_nganh_pkey PRIMARY KEY (id);


--
-- TOC entry 4940 (class 2606 OID 19360)
-- Name: mon_hoc mon_hoc_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_hoc
    ADD CONSTRAINT mon_hoc_pkey PRIMARY KEY (id);


--
-- TOC entry 4942 (class 2606 OID 19378)
-- Name: mon_tien_quyet mon_tien_quyet_mon_hoc_id_mon_tien_quyet_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_tien_quyet
    ADD CONSTRAINT mon_tien_quyet_mon_hoc_id_mon_tien_quyet_id_key UNIQUE (mon_hoc_id, mon_tien_quyet_id);


--
-- TOC entry 4944 (class 2606 OID 19376)
-- Name: mon_tien_quyet mon_tien_quyet_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_tien_quyet
    ADD CONSTRAINT mon_tien_quyet_pkey PRIMARY KEY (id);


--
-- TOC entry 4923 (class 2606 OID 19302)
-- Name: nganh_hoc nganh_hoc_ma_nganh_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nganh_hoc
    ADD CONSTRAINT nganh_hoc_ma_nganh_key UNIQUE (ma_nganh);


--
-- TOC entry 4925 (class 2606 OID 19300)
-- Name: nganh_hoc nganh_hoc_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nganh_hoc
    ADD CONSTRAINT nganh_hoc_pkey PRIMARY KEY (id);


--
-- TOC entry 4946 (class 2606 OID 19396)
-- Name: nien_khoa nien_khoa_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nien_khoa
    ADD CONSTRAINT nien_khoa_pkey PRIMARY KEY (id);


--
-- TOC entry 4948 (class 2606 OID 19398)
-- Name: nien_khoa nien_khoa_ten_nien_khoa_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nien_khoa
    ADD CONSTRAINT nien_khoa_ten_nien_khoa_key UNIQUE (ten_nien_khoa);


--
-- TOC entry 4915 (class 2606 OID 19255)
-- Name: phong_dao_tao phong_dao_tao_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phong_dao_tao
    ADD CONSTRAINT phong_dao_tao_pkey PRIMARY KEY (id);


--
-- TOC entry 4929 (class 2606 OID 19314)
-- Name: sinh_vien sinh_vien_ma_so_sinh_vien_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_ma_so_sinh_vien_key UNIQUE (ma_so_sinh_vien);


--
-- TOC entry 4931 (class 2606 OID 19312)
-- Name: sinh_vien sinh_vien_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_pkey PRIMARY KEY (id);


--
-- TOC entry 4908 (class 2606 OID 19235)
-- Name: tai_khoan tai_khoan_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tai_khoan
    ADD CONSTRAINT tai_khoan_pkey PRIMARY KEY (id);


--
-- TOC entry 4910 (class 2606 OID 19237)
-- Name: tai_khoan tai_khoan_ten_dang_nhap_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tai_khoan
    ADD CONSTRAINT tai_khoan_ten_dang_nhap_key UNIQUE (ten_dang_nhap);


--
-- TOC entry 4989 (class 2606 OID 19582)
-- Name: thoi_khoa_bieu thoi_khoa_bieu_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thoi_khoa_bieu
    ADD CONSTRAINT thoi_khoa_bieu_pkey PRIMARY KEY (id);


--
-- TOC entry 4991 (class 2606 OID 19584)
-- Name: thoi_khoa_bieu thoi_khoa_bieu_sinh_vien_id_hoc_ky_nam_hoc_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thoi_khoa_bieu
    ADD CONSTRAINT thoi_khoa_bieu_sinh_vien_id_hoc_ky_nam_hoc_key UNIQUE (sinh_vien_id, hoc_ky, nam_hoc);


--
-- TOC entry 4921 (class 2606 OID 19282)
-- Name: tro_ly_khoa tro_ly_khoa_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tro_ly_khoa
    ADD CONSTRAINT tro_ly_khoa_pkey PRIMARY KEY (id);


--
-- TOC entry 4917 (class 2606 OID 19267)
-- Name: truong_khoa truong_khoa_khoa_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.truong_khoa
    ADD CONSTRAINT truong_khoa_khoa_id_key UNIQUE (khoa_id);


--
-- TOC entry 4919 (class 2606 OID 19265)
-- Name: truong_khoa truong_khoa_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.truong_khoa
    ADD CONSTRAINT truong_khoa_pkey PRIMARY KEY (id);


--
-- TOC entry 4913 (class 2606 OID 19245)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4986 (class 1259 OID 19720)
-- Name: idx_dang_ky_lop_hoc_phan_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dang_ky_lop_hoc_phan_id ON public.dang_ky_hoc_phan USING btree (lop_hoc_phan_id);


--
-- TOC entry 4987 (class 1259 OID 19719)
-- Name: idx_dang_ky_sinh_vien_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_dang_ky_sinh_vien_id ON public.dang_ky_hoc_phan USING btree (sinh_vien_id);


--
-- TOC entry 4976 (class 1259 OID 19711)
-- Name: idx_de_xuat_hoc_phan_id_hoc_ky; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_de_xuat_hoc_phan_id_hoc_ky ON public.de_xuat_hoc_phan USING btree (id_hoc_ky);


--
-- TOC entry 4981 (class 1259 OID 19718)
-- Name: idx_ghi_danh_sinh_vien_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ghi_danh_sinh_vien_id ON public.ghi_danh USING btree (sinh_vien_id);


--
-- TOC entry 4934 (class 1259 OID 19707)
-- Name: idx_giang_vien_khoa_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_giang_vien_khoa_id ON public.giang_vien USING btree (khoa_id);


--
-- TOC entry 4955 (class 1259 OID 19713)
-- Name: idx_hoc_ky_hien_tai; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hoc_ky_hien_tai ON public.hoc_ky USING btree (trang_thai_hien_tai) WHERE (trang_thai_hien_tai = true);


--
-- TOC entry 4956 (class 1259 OID 19712)
-- Name: idx_hoc_ky_id_nien_khoa; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hoc_ky_id_nien_khoa ON public.hoc_ky USING btree (id_nien_khoa);


--
-- TOC entry 4959 (class 1259 OID 19715)
-- Name: idx_hoc_phan_hoc_ky_nam; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hoc_phan_hoc_ky_nam ON public.hoc_phan USING btree (hoc_ky, nam_hoc);


--
-- TOC entry 4960 (class 1259 OID 19710)
-- Name: idx_hoc_phan_id_hoc_ky; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hoc_phan_id_hoc_ky ON public.hoc_phan USING btree (id_hoc_ky);


--
-- TOC entry 4961 (class 1259 OID 19714)
-- Name: idx_hoc_phan_mon_hoc_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_hoc_phan_mon_hoc_id ON public.hoc_phan USING btree (mon_hoc_id);


--
-- TOC entry 4966 (class 1259 OID 19721)
-- Name: idx_lich_day_lhp_lhp_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_lich_day_lhp_lhp_id ON public.lich_day_lop_hoc_phan USING btree (lop_hoc_phan_id);


--
-- TOC entry 4967 (class 1259 OID 19722)
-- Name: idx_lich_day_lhp_ngay_hoc; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_lich_day_lhp_ngay_hoc ON public.lich_day_lop_hoc_phan USING btree (ngay_hoc);


--
-- TOC entry 4962 (class 1259 OID 19717)
-- Name: idx_lop_hoc_phan_giang_vien_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_lop_hoc_phan_giang_vien_id ON public.lop_hoc_phan USING btree (giang_vien_id);


--
-- TOC entry 4963 (class 1259 OID 19716)
-- Name: idx_lop_hoc_phan_hoc_phan_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_lop_hoc_phan_hoc_phan_id ON public.lop_hoc_phan USING btree (hoc_phan_id);


--
-- TOC entry 4935 (class 1259 OID 19708)
-- Name: idx_mon_hoc_khoa_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mon_hoc_khoa_id ON public.mon_hoc USING btree (khoa_id);


--
-- TOC entry 4936 (class 1259 OID 19709)
-- Name: idx_mon_hoc_ma_mon; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_mon_hoc_ma_mon ON public.mon_hoc USING btree (ma_mon);


--
-- TOC entry 4926 (class 1259 OID 19706)
-- Name: idx_sinh_vien_khoa_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sinh_vien_khoa_id ON public.sinh_vien USING btree (khoa_id);


--
-- TOC entry 4927 (class 1259 OID 19705)
-- Name: idx_sinh_vien_ma_so; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_sinh_vien_ma_so ON public.sinh_vien USING btree (ma_so_sinh_vien);


--
-- TOC entry 4911 (class 1259 OID 19704)
-- Name: idx_users_tai_khoan_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_users_tai_khoan_id ON public.users USING btree (tai_khoan_id);


--
-- TOC entry 5069 (class 2620 OID 19733)
-- Name: dang_ky_hoc_phan log_dang_ky_hoc_phan_trigger; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER log_dang_ky_hoc_phan_trigger AFTER INSERT OR UPDATE ON public.dang_ky_hoc_phan FOR EACH ROW EXECUTE FUNCTION public.log_dang_ky_hoc_phan_action();


--
-- TOC entry 5070 (class 2620 OID 19724)
-- Name: dang_ky_hoc_phan trigger_update_so_luong_hien_tai; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trigger_update_so_luong_hien_tai AFTER INSERT OR DELETE OR UPDATE ON public.dang_ky_hoc_phan FOR EACH ROW EXECUTE FUNCTION public.update_so_luong_hien_tai();


--
-- TOC entry 5067 (class 2620 OID 19730)
-- Name: hoc_phan update_hoc_phan_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_hoc_phan_updated_at BEFORE UPDATE ON public.hoc_phan FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5063 (class 2620 OID 19726)
-- Name: khoa update_khoa_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_khoa_updated_at BEFORE UPDATE ON public.khoa FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5068 (class 2620 OID 19731)
-- Name: lop_hoc_phan update_lop_hoc_phan_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_lop_hoc_phan_updated_at BEFORE UPDATE ON public.lop_hoc_phan FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5066 (class 2620 OID 19729)
-- Name: mon_hoc update_mon_hoc_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_mon_hoc_updated_at BEFORE UPDATE ON public.mon_hoc FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5064 (class 2620 OID 19727)
-- Name: tai_khoan update_tai_khoan_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_tai_khoan_updated_at BEFORE UPDATE ON public.tai_khoan FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5065 (class 2620 OID 19728)
-- Name: users update_users_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- TOC entry 5057 (class 2606 OID 19667)
-- Name: chi_tiet_hoc_phi chi_tiet_hoc_phi_hoc_phi_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_hoc_phi
    ADD CONSTRAINT chi_tiet_hoc_phi_hoc_phi_id_fkey FOREIGN KEY (hoc_phi_id) REFERENCES public.hoc_phi(id) ON DELETE CASCADE;


--
-- TOC entry 5058 (class 2606 OID 19672)
-- Name: chi_tiet_hoc_phi chi_tiet_hoc_phi_lop_hoc_phan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_hoc_phi
    ADD CONSTRAINT chi_tiet_hoc_phi_lop_hoc_phan_id_fkey FOREIGN KEY (lop_hoc_phan_id) REFERENCES public.lop_hoc_phan(id) ON DELETE CASCADE;


--
-- TOC entry 5054 (class 2606 OID 19636)
-- Name: chi_tiet_lich_su_dang_ky chi_tiet_lich_su_dang_ky_dang_ky_hoc_phan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_lich_su_dang_ky
    ADD CONSTRAINT chi_tiet_lich_su_dang_ky_dang_ky_hoc_phan_id_fkey FOREIGN KEY (dang_ky_hoc_phan_id) REFERENCES public.dang_ky_hoc_phan(id) ON DELETE CASCADE;


--
-- TOC entry 5055 (class 2606 OID 19631)
-- Name: chi_tiet_lich_su_dang_ky chi_tiet_lich_su_dang_ky_lich_su_dang_ky_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_lich_su_dang_ky
    ADD CONSTRAINT chi_tiet_lich_su_dang_ky_lich_su_dang_ky_id_fkey FOREIGN KEY (lich_su_dang_ky_id) REFERENCES public.lich_su_dang_ky_old(id) ON DELETE CASCADE;


--
-- TOC entry 5051 (class 2606 OID 19603)
-- Name: chi_tiet_thoi_khoa_bieu chi_tiet_thoi_khoa_bieu_lop_hoc_phan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_thoi_khoa_bieu
    ADD CONSTRAINT chi_tiet_thoi_khoa_bieu_lop_hoc_phan_id_fkey FOREIGN KEY (lop_hoc_phan_id) REFERENCES public.lop_hoc_phan(id) ON DELETE CASCADE;


--
-- TOC entry 5052 (class 2606 OID 19598)
-- Name: chi_tiet_thoi_khoa_bieu chi_tiet_thoi_khoa_bieu_thoi_khoa_bieu_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chi_tiet_thoi_khoa_bieu
    ADD CONSTRAINT chi_tiet_thoi_khoa_bieu_thoi_khoa_bieu_id_fkey FOREIGN KEY (thoi_khoa_bieu_id) REFERENCES public.thoi_khoa_bieu(id) ON DELETE CASCADE;


--
-- TOC entry 5048 (class 2606 OID 19570)
-- Name: dang_ky_hoc_phan dang_ky_hoc_phan_lop_hoc_phan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_hoc_phan
    ADD CONSTRAINT dang_ky_hoc_phan_lop_hoc_phan_id_fkey FOREIGN KEY (lop_hoc_phan_id) REFERENCES public.lop_hoc_phan(id) ON DELETE CASCADE;


--
-- TOC entry 5049 (class 2606 OID 19565)
-- Name: dang_ky_hoc_phan dang_ky_hoc_phan_sinh_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.dang_ky_hoc_phan
    ADD CONSTRAINT dang_ky_hoc_phan_sinh_vien_id_fkey FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE CASCADE;


--
-- TOC entry 5041 (class 2606 OID 19522)
-- Name: de_xuat_hoc_phan de_xuat_hoc_phan_giang_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.de_xuat_hoc_phan
    ADD CONSTRAINT de_xuat_hoc_phan_giang_vien_id_fkey FOREIGN KEY (giang_vien_id) REFERENCES public.giang_vien(id) ON DELETE SET NULL;


--
-- TOC entry 5042 (class 2606 OID 19527)
-- Name: de_xuat_hoc_phan de_xuat_hoc_phan_id_hoc_ky_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.de_xuat_hoc_phan
    ADD CONSTRAINT de_xuat_hoc_phan_id_hoc_ky_fkey FOREIGN KEY (id_hoc_ky) REFERENCES public.hoc_ky(id) ON DELETE CASCADE;


--
-- TOC entry 5043 (class 2606 OID 19507)
-- Name: de_xuat_hoc_phan de_xuat_hoc_phan_mon_hoc_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.de_xuat_hoc_phan
    ADD CONSTRAINT de_xuat_hoc_phan_mon_hoc_id_fkey FOREIGN KEY (mon_hoc_id) REFERENCES public.mon_hoc(id) ON DELETE CASCADE;


--
-- TOC entry 5044 (class 2606 OID 19512)
-- Name: de_xuat_hoc_phan de_xuat_hoc_phan_tro_ly_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.de_xuat_hoc_phan
    ADD CONSTRAINT de_xuat_hoc_phan_tro_ly_khoa_id_fkey FOREIGN KEY (tro_ly_khoa_id) REFERENCES public.tro_ly_khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5045 (class 2606 OID 19517)
-- Name: de_xuat_hoc_phan de_xuat_hoc_phan_truong_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.de_xuat_hoc_phan
    ADD CONSTRAINT de_xuat_hoc_phan_truong_khoa_id_fkey FOREIGN KEY (truong_khoa_id) REFERENCES public.truong_khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5046 (class 2606 OID 19548)
-- Name: ghi_danh ghi_danh_hoc_phan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ghi_danh
    ADD CONSTRAINT ghi_danh_hoc_phan_id_fkey FOREIGN KEY (hoc_phan_id) REFERENCES public.hoc_phan(id) ON DELETE CASCADE;


--
-- TOC entry 5047 (class 2606 OID 19543)
-- Name: ghi_danh ghi_danh_sinh_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ghi_danh
    ADD CONSTRAINT ghi_danh_sinh_vien_id_fkey FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE CASCADE;


--
-- TOC entry 5030 (class 2606 OID 19338)
-- Name: giang_vien giang_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_id_fkey FOREIGN KEY (id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5031 (class 2606 OID 19343)
-- Name: giang_vien giang_vien_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.giang_vien
    ADD CONSTRAINT giang_vien_khoa_id_fkey FOREIGN KEY (khoa_id) REFERENCES public.khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5035 (class 2606 OID 19412)
-- Name: hoc_ky hoc_ky_id_nien_khoa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_ky
    ADD CONSTRAINT hoc_ky_id_nien_khoa_fkey FOREIGN KEY (id_nien_khoa) REFERENCES public.nien_khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5036 (class 2606 OID 19433)
-- Name: hoc_phan hoc_phan_id_hoc_ky_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_phan
    ADD CONSTRAINT hoc_phan_id_hoc_ky_fkey FOREIGN KEY (id_hoc_ky) REFERENCES public.hoc_ky(id) ON DELETE CASCADE;


--
-- TOC entry 5037 (class 2606 OID 19428)
-- Name: hoc_phan hoc_phan_mon_hoc_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_phan
    ADD CONSTRAINT hoc_phan_mon_hoc_id_fkey FOREIGN KEY (mon_hoc_id) REFERENCES public.mon_hoc(id) ON DELETE CASCADE;


--
-- TOC entry 5056 (class 2606 OID 19654)
-- Name: hoc_phi hoc_phi_sinh_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hoc_phi
    ADD CONSTRAINT hoc_phi_sinh_vien_id_fkey FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE CASCADE;


--
-- TOC entry 5040 (class 2606 OID 19479)
-- Name: lich_day_lop_hoc_phan lich_day_lop_hoc_phan_lop_hoc_phan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_day_lop_hoc_phan
    ADD CONSTRAINT lich_day_lop_hoc_phan_lop_hoc_phan_id_fkey FOREIGN KEY (lop_hoc_phan_id) REFERENCES public.lop_hoc_phan(id) ON DELETE CASCADE;


--
-- TOC entry 5061 (class 2606 OID 19786)
-- Name: lich_su_dang_ky lich_su_dang_ky_id_hoc_ky_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_su_dang_ky
    ADD CONSTRAINT lich_su_dang_ky_id_hoc_ky_fkey FOREIGN KEY (id_hoc_ky) REFERENCES public.hoc_ky(id) ON DELETE CASCADE;


--
-- TOC entry 5053 (class 2606 OID 19618)
-- Name: lich_su_dang_ky_old lich_su_dang_ky_sinh_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_su_dang_ky_old
    ADD CONSTRAINT lich_su_dang_ky_sinh_vien_id_fkey FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE CASCADE;


--
-- TOC entry 5062 (class 2606 OID 19781)
-- Name: lich_su_dang_ky lich_su_dang_ky_sinh_vien_id_fkey1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lich_su_dang_ky
    ADD CONSTRAINT lich_su_dang_ky_sinh_vien_id_fkey1 FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE CASCADE;


--
-- TOC entry 5038 (class 2606 OID 19463)
-- Name: lop_hoc_phan lop_hoc_phan_giang_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lop_hoc_phan
    ADD CONSTRAINT lop_hoc_phan_giang_vien_id_fkey FOREIGN KEY (giang_vien_id) REFERENCES public.giang_vien(id) ON DELETE SET NULL;


--
-- TOC entry 5039 (class 2606 OID 19458)
-- Name: lop_hoc_phan lop_hoc_phan_hoc_phan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lop_hoc_phan
    ADD CONSTRAINT lop_hoc_phan_hoc_phan_id_fkey FOREIGN KEY (hoc_phan_id) REFERENCES public.hoc_phan(id) ON DELETE CASCADE;


--
-- TOC entry 5032 (class 2606 OID 19363)
-- Name: mon_hoc mon_hoc_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_hoc
    ADD CONSTRAINT mon_hoc_khoa_id_fkey FOREIGN KEY (khoa_id) REFERENCES public.khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5059 (class 2606 OID 19685)
-- Name: mon_hoc_nganh mon_hoc_nganh_mon_hoc_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_hoc_nganh
    ADD CONSTRAINT mon_hoc_nganh_mon_hoc_id_fkey FOREIGN KEY (mon_hoc_id) REFERENCES public.mon_hoc(id) ON DELETE CASCADE;


--
-- TOC entry 5060 (class 2606 OID 19690)
-- Name: mon_hoc_nganh mon_hoc_nganh_nganh_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_hoc_nganh
    ADD CONSTRAINT mon_hoc_nganh_nganh_id_fkey FOREIGN KEY (nganh_id) REFERENCES public.nganh_hoc(id) ON DELETE CASCADE;


--
-- TOC entry 5033 (class 2606 OID 19379)
-- Name: mon_tien_quyet mon_tien_quyet_mon_hoc_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_tien_quyet
    ADD CONSTRAINT mon_tien_quyet_mon_hoc_id_fkey FOREIGN KEY (mon_hoc_id) REFERENCES public.mon_hoc(id) ON DELETE CASCADE;


--
-- TOC entry 5034 (class 2606 OID 19384)
-- Name: mon_tien_quyet mon_tien_quyet_mon_tien_quyet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mon_tien_quyet
    ADD CONSTRAINT mon_tien_quyet_mon_tien_quyet_id_fkey FOREIGN KEY (mon_tien_quyet_id) REFERENCES public.mon_hoc(id) ON DELETE CASCADE;


--
-- TOC entry 5026 (class 2606 OID 19303)
-- Name: nganh_hoc nganh_hoc_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.nganh_hoc
    ADD CONSTRAINT nganh_hoc_khoa_id_fkey FOREIGN KEY (khoa_id) REFERENCES public.khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5021 (class 2606 OID 19256)
-- Name: phong_dao_tao phong_dao_tao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.phong_dao_tao
    ADD CONSTRAINT phong_dao_tao_id_fkey FOREIGN KEY (id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5027 (class 2606 OID 19315)
-- Name: sinh_vien sinh_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_id_fkey FOREIGN KEY (id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5028 (class 2606 OID 19320)
-- Name: sinh_vien sinh_vien_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_khoa_id_fkey FOREIGN KEY (khoa_id) REFERENCES public.khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5029 (class 2606 OID 19325)
-- Name: sinh_vien sinh_vien_nganh_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sinh_vien
    ADD CONSTRAINT sinh_vien_nganh_id_fkey FOREIGN KEY (nganh_id) REFERENCES public.nganh_hoc(id) ON DELETE SET NULL;


--
-- TOC entry 5050 (class 2606 OID 19585)
-- Name: thoi_khoa_bieu thoi_khoa_bieu_sinh_vien_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.thoi_khoa_bieu
    ADD CONSTRAINT thoi_khoa_bieu_sinh_vien_id_fkey FOREIGN KEY (sinh_vien_id) REFERENCES public.sinh_vien(id) ON DELETE CASCADE;


--
-- TOC entry 5024 (class 2606 OID 19283)
-- Name: tro_ly_khoa tro_ly_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tro_ly_khoa
    ADD CONSTRAINT tro_ly_khoa_id_fkey FOREIGN KEY (id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5025 (class 2606 OID 19288)
-- Name: tro_ly_khoa tro_ly_khoa_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tro_ly_khoa
    ADD CONSTRAINT tro_ly_khoa_khoa_id_fkey FOREIGN KEY (khoa_id) REFERENCES public.khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5022 (class 2606 OID 19268)
-- Name: truong_khoa truong_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.truong_khoa
    ADD CONSTRAINT truong_khoa_id_fkey FOREIGN KEY (id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 5023 (class 2606 OID 19273)
-- Name: truong_khoa truong_khoa_khoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.truong_khoa
    ADD CONSTRAINT truong_khoa_khoa_id_fkey FOREIGN KEY (khoa_id) REFERENCES public.khoa(id) ON DELETE CASCADE;


--
-- TOC entry 5020 (class 2606 OID 19246)
-- Name: users users_tai_khoan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_tai_khoan_id_fkey FOREIGN KEY (tai_khoan_id) REFERENCES public.tai_khoan(id) ON DELETE CASCADE;


-- Completed on 2025-08-16 22:51:05

--
-- PostgreSQL database dump complete
--

