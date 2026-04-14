--
-- PostgreSQL database dump
--

\restrict WmBNhgpnweuaaUEzoYpoX2zZNHZubpCWEZfrecQjkB1rlj8l4Rp13X4acr0XX9I

-- Dumped from database version 17.9
-- Dumped by pg_dump version 17.9

-- Started on 2026-04-14 12:53:23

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 222 (class 1259 OID 16415)
-- Name: categorias; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categorias (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    activa boolean DEFAULT true
);


ALTER TABLE public.categorias OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16414)
-- Name: categorias_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categorias_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categorias_id_seq OWNER TO postgres;

--
-- TOC entry 5012 (class 0 OID 0)
-- Dependencies: 221
-- Name: categorias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categorias_id_seq OWNED BY public.categorias.id;


--
-- TOC entry 230 (class 1259 OID 16466)
-- Name: detalle_pedido; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.detalle_pedido (
    id integer NOT NULL,
    pedido_id integer,
    producto_id integer,
    talla character varying(10),
    color character varying(50),
    cantidad integer,
    precio_unitario numeric(10,2)
);


ALTER TABLE public.detalle_pedido OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16465)
-- Name: detalle_pedido_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.detalle_pedido_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.detalle_pedido_id_seq OWNER TO postgres;

--
-- TOC entry 5013 (class 0 OID 0)
-- Dependencies: 229
-- Name: detalle_pedido_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.detalle_pedido_id_seq OWNED BY public.detalle_pedido.id;


--
-- TOC entry 226 (class 1259 OID 16439)
-- Name: inventario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inventario (
    id integer NOT NULL,
    producto_id integer,
    talla character varying(10),
    color character varying(50),
    stock integer DEFAULT 0,
    codigo_hex character varying(10)
);


ALTER TABLE public.inventario OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16438)
-- Name: inventario_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.inventario_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.inventario_id_seq OWNER TO postgres;

--
-- TOC entry 5014 (class 0 OID 0)
-- Dependencies: 225
-- Name: inventario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.inventario_id_seq OWNED BY public.inventario.id;


--
-- TOC entry 234 (class 1259 OID 16496)
-- Name: notificaciones; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notificaciones (
    id integer NOT NULL,
    usuario_id integer,
    titulo character varying(150),
    mensaje text,
    leida boolean DEFAULT false,
    creado_en timestamp without time zone DEFAULT now()
);


ALTER TABLE public.notificaciones OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16495)
-- Name: notificaciones_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notificaciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notificaciones_id_seq OWNER TO postgres;

--
-- TOC entry 5015 (class 0 OID 0)
-- Dependencies: 233
-- Name: notificaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notificaciones_id_seq OWNED BY public.notificaciones.id;


--
-- TOC entry 232 (class 1259 OID 16483)
-- Name: pagos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pagos (
    id integer NOT NULL,
    pedido_id integer,
    metodo_pago character varying(50),
    monto numeric(10,2),
    fecha timestamp without time zone DEFAULT now()
);


ALTER TABLE public.pagos OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16482)
-- Name: pagos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pagos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pagos_id_seq OWNER TO postgres;

--
-- TOC entry 5016 (class 0 OID 0)
-- Dependencies: 231
-- Name: pagos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pagos_id_seq OWNED BY public.pagos.id;


--
-- TOC entry 228 (class 1259 OID 16452)
-- Name: pedidos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pedidos (
    id integer NOT NULL,
    usuario_id integer,
    estado character varying(50) DEFAULT 'Pendiente'::character varying,
    total numeric(10,2),
    creado_en timestamp without time zone DEFAULT now()
);


ALTER TABLE public.pedidos OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16451)
-- Name: pedidos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pedidos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pedidos_id_seq OWNER TO postgres;

--
-- TOC entry 5017 (class 0 OID 0)
-- Dependencies: 227
-- Name: pedidos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pedidos_id_seq OWNED BY public.pedidos.id;


--
-- TOC entry 236 (class 1259 OID 16512)
-- Name: producto_imagenes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.producto_imagenes (
    id integer NOT NULL,
    producto_id integer,
    url text NOT NULL,
    orden integer DEFAULT 1
);


ALTER TABLE public.producto_imagenes OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16511)
-- Name: producto_imagenes_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.producto_imagenes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.producto_imagenes_id_seq OWNER TO postgres;

--
-- TOC entry 5018 (class 0 OID 0)
-- Dependencies: 235
-- Name: producto_imagenes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.producto_imagenes_id_seq OWNED BY public.producto_imagenes.id;


--
-- TOC entry 224 (class 1259 OID 16423)
-- Name: productos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.productos (
    id integer NOT NULL,
    nombre character varying(150) NOT NULL,
    descripcion text,
    precio numeric(10,2) NOT NULL,
    imagen_url text,
    categoria_id integer,
    activo boolean DEFAULT true,
    creado_en timestamp without time zone DEFAULT now()
);


ALTER TABLE public.productos OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16422)
-- Name: productos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.productos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.productos_id_seq OWNER TO postgres;

--
-- TOC entry 5019 (class 0 OID 0)
-- Dependencies: 223
-- Name: productos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.productos_id_seq OWNED BY public.productos.id;


--
-- TOC entry 218 (class 1259 OID 16388)
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    nombre character varying(50) NOT NULL
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 16387)
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- TOC entry 5020 (class 0 OID 0)
-- Dependencies: 217
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- TOC entry 220 (class 1259 OID 16395)
-- Name: usuarios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuarios (
    id integer NOT NULL,
    identificacion character varying(20) NOT NULL,
    nombre character varying(100) NOT NULL,
    apellido character varying(100) NOT NULL,
    email character varying(150) NOT NULL,
    telefono character varying(20),
    direccion text,
    contrasena character varying(255) NOT NULL,
    rol_id integer,
    activo boolean DEFAULT true,
    creado_en timestamp without time zone DEFAULT now()
);


ALTER TABLE public.usuarios OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16394)
-- Name: usuarios_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuarios_id_seq OWNER TO postgres;

--
-- TOC entry 5021 (class 0 OID 0)
-- Dependencies: 219
-- Name: usuarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuarios_id_seq OWNED BY public.usuarios.id;


--
-- TOC entry 4791 (class 2604 OID 16418)
-- Name: categorias id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categorias ALTER COLUMN id SET DEFAULT nextval('public.categorias_id_seq'::regclass);


--
-- TOC entry 4801 (class 2604 OID 16469)
-- Name: detalle_pedido id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_pedido ALTER COLUMN id SET DEFAULT nextval('public.detalle_pedido_id_seq'::regclass);


--
-- TOC entry 4796 (class 2604 OID 16442)
-- Name: inventario id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventario ALTER COLUMN id SET DEFAULT nextval('public.inventario_id_seq'::regclass);


--
-- TOC entry 4804 (class 2604 OID 16499)
-- Name: notificaciones id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificaciones ALTER COLUMN id SET DEFAULT nextval('public.notificaciones_id_seq'::regclass);


--
-- TOC entry 4802 (class 2604 OID 16486)
-- Name: pagos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagos ALTER COLUMN id SET DEFAULT nextval('public.pagos_id_seq'::regclass);


--
-- TOC entry 4798 (class 2604 OID 16455)
-- Name: pedidos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pedidos ALTER COLUMN id SET DEFAULT nextval('public.pedidos_id_seq'::regclass);


--
-- TOC entry 4807 (class 2604 OID 16515)
-- Name: producto_imagenes id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto_imagenes ALTER COLUMN id SET DEFAULT nextval('public.producto_imagenes_id_seq'::regclass);


--
-- TOC entry 4793 (class 2604 OID 16426)
-- Name: productos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.productos ALTER COLUMN id SET DEFAULT nextval('public.productos_id_seq'::regclass);


--
-- TOC entry 4787 (class 2604 OID 16391)
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- TOC entry 4788 (class 2604 OID 16398)
-- Name: usuarios id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id SET DEFAULT nextval('public.usuarios_id_seq'::regclass);


--
-- TOC entry 4992 (class 0 OID 16415)
-- Dependencies: 222
-- Data for Name: categorias; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categorias (id, nombre, activa) FROM stdin;
1	Enterizo	t
2	Body	t
3	Leggisn + Top	t
\.


--
-- TOC entry 5000 (class 0 OID 16466)
-- Dependencies: 230
-- Data for Name: detalle_pedido; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.detalle_pedido (id, pedido_id, producto_id, talla, color, cantidad, precio_unitario) FROM stdin;
1	1	1	M	Caf‚	1	130000.00
\.


--
-- TOC entry 4996 (class 0 OID 16439)
-- Dependencies: 226
-- Data for Name: inventario; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.inventario (id, producto_id, talla, color, stock, codigo_hex) FROM stdin;
7	3	M	Negro	3	#1A1A1A
8	3	S	Negro	8	#1A1A1A
9	4	S	Negro	6	#1A1A1A
10	4	M	Negro	4	#1A1A1A
14	6	XL	Negro	12	#1A1A1A
15	6	XS	Negro	16	#1A1A1A
16	7	L	Blanco	9	#F5F5F5
17	7	S	Blanco	5	#F5F5F5
19	8	S	Negro	16	#1A1A1A
20	8	M	Negro	15	#1A1A1A
21	9	M	Negro	7	#1A1A1A
22	9	L	Negro	11	#1A1A1A
23	10	L	Negro	14	#1A1A1A
24	10	M	Negro	14	#1A1A1A
11	5	S	Gris	10	#888888
12	5	XS	Gris	10	#888888
18	7	L	Gris	16	#888888
5	2	S	Rojo	7	#dd2e2b
6	2	XS	Rojo	13	#dd2e2b
13	6	S	Rojo	5	#dd2e2b
1	1	S	Verde Azulado	10	#3a6669
2	1	M	Verde Azulado	16	#3a6669
3	1	S	Caf‚	6	#50352c
4	1	M	Caf‚	3	#50352c
\.


--
-- TOC entry 5004 (class 0 OID 16496)
-- Dependencies: 234
-- Data for Name: notificaciones; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notificaciones (id, usuario_id, titulo, mensaje, leida, creado_en) FROM stdin;
1	2	Pedido confirmado	Tu pedido #1 ha sido recibido. Total: $130000	f	2026-04-13 18:26:05.976419
2	2	Estado de pedido actualizado	Tu pedido #1 ahora está: En preparación	f	2026-04-13 18:38:33.913522
3	2	Estado de pedido actualizado	Tu pedido #1 ahora está: Enviado	f	2026-04-13 18:38:37.997265
4	2	Estado de pedido actualizado	Tu pedido #1 ahora está: Entregado	f	2026-04-13 18:38:40.977179
5	2	Estado de pedido actualizado	Tu pedido #1 ahora está: En preparación	f	2026-04-13 18:38:45.006781
6	2	Estado de pedido actualizado	Tu pedido #1 ahora está: Pendiente	f	2026-04-13 18:39:05.017533
7	2	Estado de pedido actualizado	Tu pedido #1 ahora está: Enviado	f	2026-04-13 18:39:09.252672
8	2	Estado de pedido actualizado	Tu pedido #1 ahora está: Entregado	f	2026-04-13 18:39:13.749928
9	2	Estado de pedido actualizado	Tu pedido #1 ahora está: En preparación	f	2026-04-13 18:39:28.832893
\.


--
-- TOC entry 5002 (class 0 OID 16483)
-- Dependencies: 232
-- Data for Name: pagos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pagos (id, pedido_id, metodo_pago, monto, fecha) FROM stdin;
\.


--
-- TOC entry 4998 (class 0 OID 16452)
-- Dependencies: 228
-- Data for Name: pedidos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pedidos (id, usuario_id, estado, total, creado_en) FROM stdin;
1	2	En preparación	130000.00	2026-04-13 18:26:05.861626
\.


--
-- TOC entry 5006 (class 0 OID 16512)
-- Dependencies: 236
-- Data for Name: producto_imagenes; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.producto_imagenes (id, producto_id, url, orden) FROM stdin;
67	5	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968586/Body_manga_larga-_espalda_descubierta1_tpj8hd.jpg	1
68	5	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968585/Body_manga_larga-_espalda_descubierta2_onmsf0.jpg	2
69	5	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968585/Body_manga_larga-_espalda_descubierta3_x0kp5c.jpg	3
70	5	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968585/Body_manga_larga-_espalda_descubierta4_jpjphe.jpg	4
71	2	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968580/enterizo_corto_con_y_sin_push_up1_zdv4dp.jpg	1
72	2	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968580/enterizo_corto_con_y_sin_push_up2_i0ixph.jpg	2
73	2	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968580/enterizo_corto_con_y_sin_push_up3_ebduek.jpg	3
74	2	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968580/enterizo_corto_con_y_sin_push_up4_xirapi.jpg	4
75	1	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968579/Enterizo_largo_-_Manga_corta_color_3a6669_-1_b0ifne.jpg	1
76	1	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968579/Enterizo_largo_-_Manga_corta_color_3a6669_-2_skv6hv.jpg	2
77	1	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968579/Enterizo_largo_-_Manga_corta_color_3a6669_-3_tro3sf.jpg	3
78	1	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968579/Enterizo_largo_-_Manga_corta_color_3a6669_-4_yyp3ts.jpg	4
79	1	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968579/Enterizo_largo_-_Manga_corta_color_50352c_-1_paoobz.jpg	5
80	1	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968579/Enterizo_largo_-_Manga_corta_color_50352c_-2_wuzqfm.jpg	6
81	1	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968578/Enterizo_largo_-_Manga_corta_color_50352c_-3_hogbci.jpg	7
82	1	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968579/Enterizo_largo_-_Manga_corta_color_50352c_-4_yceh6m.jpg	8
83	3	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968579/Enterizo_largo-_Manga_larga_-_cierre1_k4pvhq.jpg	1
84	3	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968578/Enterizo_largo-_Manga_larga_-_cierre2_zmg4wt.jpg	2
85	3	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968578/Enterizo_largo-_Manga_larga_-_cierre4_sumqjl.jpg	3
86	3	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968578/Enterizo_largo-_Manga_larga_-_cierre3_e6yr7o.jpg	4
87	6	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968585/body_manga_larga1_lndjch.jpg	1
88	6	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968585/body_manga_larga2_mj9b4x.jpg	2
89	6	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968584/body_manga_larga3_uqh13d.jpg	3
90	6	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968583/body_manga_larga4_dak9xu.jpg	4
91	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968583/Body_sin_mangas_blanco1_wwbkdq.jpg	1
92	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968582/Body_sin_mangas_blanco2_mzdyjf.jpg	2
93	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968582/Body_sin_mangas_blanco3_dzviph.jpg	3
94	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968583/Body_sin_mangas_647178_-1_jvrxi4.jpg	4
95	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968583/Body_sin_mangas_647178_-2_v5skiq.jpg	5
96	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968583/Body_sin_mangas_647178_-3_xbzfrk.jpg	6
97	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968583/Body_sin_mangas_6e3929_-1_tseiod.jpg	7
98	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968583/Body_sin_mangas_6e3929_-2_x6nifc.jpg	8
99	7	https://res.cloudinary.com/dpn9qf5zh/image/upload/v1775968583/Body_sin_mangas_6e3929_-3_qqvga6.jpg	9
\.


--
-- TOC entry 4994 (class 0 OID 16423)
-- Dependencies: 224
-- Data for Name: productos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.productos (id, nombre, descripcion, precio, imagen_url, categoria_id, activo, creado_en) FROM stdin;
5	Body Manga Larga - Espalda descubierta	Body de manga larga con espalda completamente descubierta, dise¤o atrevido y moderno perfecto para el gym o una salida casual.	160000.00	\N	2	t	2026-04-10 15:43:44.991719
2	Enterizo Corto - Manga Corta	Enterizo corto de manga corta con y sin push up, ideal para entrenar con comodidad y estilo. Disponible en rojo intenso.	120000.00	\N	1	t	2026-04-10 15:43:44.991719
1	Enterizo Largo - Manga Corta	Enterizo largo de manga corta que realza tu figura. Perfecto para el gym y esos momentos dulces del d¡a. Disponible en verde azulado y caf‚.	130000.00	\N	1	t	2026-04-10 15:43:44.991719
3	Enterizo Largo - Manga Larga - Cierre	Enterizo largo de manga larga con cierre lateral. Elegante, c¢modo y perfecto para cualquier momento. Disponible en negro.	150000.00	\N	1	t	2026-04-10 15:43:44.991719
6	Body Manga Larga	Body manga larga DVNA en rojo intenso. Dise¤o ajustado que resalta tu figura con elegancia y actitud.	155000.00	\N	2	t	2026-04-10 15:43:44.991719
7	Body sin mangas	Body sin mangas ultra c¢modo disponible en blanco, gris azulado y caf‚ oscuro. Perfecto para el d¡a a d¡a o el gym.	100000.00	\N	2	t	2026-04-10 15:43:44.991719
4	Enterizo Corto - Manga Larga - Cierre	Enterizo corto de manga larga con cierre lateral. La combinaci¢n perfecta entre comodidad y estilo deportivo.	140000.00	\N	1	f	2026-04-10 15:43:44.991719
8	Leggisn + Top Siza	Set completo de leggisn con top siza. Conjunto deportivo que combina comodidad y estilo en un solo look.	130000.00	\N	3	f	2026-04-10 15:43:44.991719
9	Leggisn + Top Manga	Set completo de leggisn con top manga larga. Ideal para entrenamientos intensos o looks deportivos casuales.	135000.00	\N	3	f	2026-04-10 15:43:44.991719
10	Leggisn + Buso	Set completo de leggisn con buso. El outfit deportivo m s c¢modo y vers til de la colecci¢n DVNA.	140000.00	\N	3	f	2026-04-10 15:43:44.991719
\.


--
-- TOC entry 4988 (class 0 OID 16388)
-- Dependencies: 218
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, nombre) FROM stdin;
1	admin
2	cliente
\.


--
-- TOC entry 4990 (class 0 OID 16395)
-- Dependencies: 220
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuarios (id, identificacion, nombre, apellido, email, telefono, direccion, contrasena, rol_id, activo, creado_en) FROM stdin;
1	123456	Admin	Sportwear	admin@sportwear.com	3000000000	Calle 1	$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi	1	t	2026-04-09 00:35:19.415297
2	123456789	Cliente 	Prueba	prueba1@gmail.com	3126372538	Cra12 #21-32	$2b$10$4tR1mjU/eoecgfh3H.j59.azPFcslTeAjHCrpL0kiYmwjhbdO5nOO	2	t	2026-04-13 18:25:15.745266
\.


--
-- TOC entry 5022 (class 0 OID 0)
-- Dependencies: 221
-- Name: categorias_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categorias_id_seq', 3, true);


--
-- TOC entry 5023 (class 0 OID 0)
-- Dependencies: 229
-- Name: detalle_pedido_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.detalle_pedido_id_seq', 1, true);


--
-- TOC entry 5024 (class 0 OID 0)
-- Dependencies: 225
-- Name: inventario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.inventario_id_seq', 24, true);


--
-- TOC entry 5025 (class 0 OID 0)
-- Dependencies: 233
-- Name: notificaciones_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notificaciones_id_seq', 9, true);


--
-- TOC entry 5026 (class 0 OID 0)
-- Dependencies: 231
-- Name: pagos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pagos_id_seq', 1, false);


--
-- TOC entry 5027 (class 0 OID 0)
-- Dependencies: 227
-- Name: pedidos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pedidos_id_seq', 1, true);


--
-- TOC entry 5028 (class 0 OID 0)
-- Dependencies: 235
-- Name: producto_imagenes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.producto_imagenes_id_seq', 99, true);


--
-- TOC entry 5029 (class 0 OID 0)
-- Dependencies: 223
-- Name: productos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.productos_id_seq', 10, true);


--
-- TOC entry 5030 (class 0 OID 0)
-- Dependencies: 217
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 2, true);


--
-- TOC entry 5031 (class 0 OID 0)
-- Dependencies: 219
-- Name: usuarios_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuarios_id_seq', 2, true);


--
-- TOC entry 4818 (class 2606 OID 16421)
-- Name: categorias categorias_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categorias
    ADD CONSTRAINT categorias_pkey PRIMARY KEY (id);


--
-- TOC entry 4826 (class 2606 OID 16471)
-- Name: detalle_pedido detalle_pedido_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_pedido
    ADD CONSTRAINT detalle_pedido_pkey PRIMARY KEY (id);


--
-- TOC entry 4822 (class 2606 OID 16445)
-- Name: inventario inventario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventario
    ADD CONSTRAINT inventario_pkey PRIMARY KEY (id);


--
-- TOC entry 4830 (class 2606 OID 16505)
-- Name: notificaciones notificaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_pkey PRIMARY KEY (id);


--
-- TOC entry 4828 (class 2606 OID 16489)
-- Name: pagos pagos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagos
    ADD CONSTRAINT pagos_pkey PRIMARY KEY (id);


--
-- TOC entry 4824 (class 2606 OID 16459)
-- Name: pedidos pedidos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pedidos
    ADD CONSTRAINT pedidos_pkey PRIMARY KEY (id);


--
-- TOC entry 4832 (class 2606 OID 16520)
-- Name: producto_imagenes producto_imagenes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto_imagenes
    ADD CONSTRAINT producto_imagenes_pkey PRIMARY KEY (id);


--
-- TOC entry 4820 (class 2606 OID 16432)
-- Name: productos productos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.productos
    ADD CONSTRAINT productos_pkey PRIMARY KEY (id);


--
-- TOC entry 4810 (class 2606 OID 16393)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 4812 (class 2606 OID 16408)
-- Name: usuarios usuarios_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_email_key UNIQUE (email);


--
-- TOC entry 4814 (class 2606 OID 16406)
-- Name: usuarios usuarios_identificacion_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_identificacion_key UNIQUE (identificacion);


--
-- TOC entry 4816 (class 2606 OID 16404)
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- TOC entry 4837 (class 2606 OID 16472)
-- Name: detalle_pedido detalle_pedido_pedido_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_pedido
    ADD CONSTRAINT detalle_pedido_pedido_id_fkey FOREIGN KEY (pedido_id) REFERENCES public.pedidos(id);


--
-- TOC entry 4838 (class 2606 OID 16477)
-- Name: detalle_pedido detalle_pedido_producto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_pedido
    ADD CONSTRAINT detalle_pedido_producto_id_fkey FOREIGN KEY (producto_id) REFERENCES public.productos(id);


--
-- TOC entry 4835 (class 2606 OID 16446)
-- Name: inventario inventario_producto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventario
    ADD CONSTRAINT inventario_producto_id_fkey FOREIGN KEY (producto_id) REFERENCES public.productos(id);


--
-- TOC entry 4840 (class 2606 OID 16506)
-- Name: notificaciones notificaciones_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id);


--
-- TOC entry 4839 (class 2606 OID 16490)
-- Name: pagos pagos_pedido_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagos
    ADD CONSTRAINT pagos_pedido_id_fkey FOREIGN KEY (pedido_id) REFERENCES public.pedidos(id);


--
-- TOC entry 4836 (class 2606 OID 16460)
-- Name: pedidos pedidos_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pedidos
    ADD CONSTRAINT pedidos_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id);


--
-- TOC entry 4841 (class 2606 OID 16521)
-- Name: producto_imagenes producto_imagenes_producto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto_imagenes
    ADD CONSTRAINT producto_imagenes_producto_id_fkey FOREIGN KEY (producto_id) REFERENCES public.productos(id);


--
-- TOC entry 4834 (class 2606 OID 16433)
-- Name: productos productos_categoria_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.productos
    ADD CONSTRAINT productos_categoria_id_fkey FOREIGN KEY (categoria_id) REFERENCES public.categorias(id);


--
-- TOC entry 4833 (class 2606 OID 16409)
-- Name: usuarios usuarios_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_rol_id_fkey FOREIGN KEY (rol_id) REFERENCES public.roles(id);


-- Completed on 2026-04-14 12:53:26

--
-- PostgreSQL database dump complete
--

\unrestrict WmBNhgpnweuaaUEzoYpoX2zZNHZubpCWEZfrecQjkB1rlj8l4Rp13X4acr0XX9I

