--
-- PostgreSQL database dump
--

\restrict b5AtudtupKyDpoomK7PuChHgtqVfzAvIrKrAdCpXjqZbQOUtmPMvb2G93a7YZqL

-- Dumped from database version 16.14 (Debian 16.14-1.pgdg13+1)
-- Dumped by pg_dump version 16.14 (Debian 16.14-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: venomscope
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO venomscope;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: venomscope
--

COMMENT ON SCHEMA public IS '';


--
-- Name: filetype; Type: TYPE; Schema: public; Owner: venomscope
--

CREATE TYPE public.filetype AS ENUM (
    'CSV',
    'JSON',
    'FASTA',
    'PDB'
);


ALTER TYPE public.filetype OWNER TO venomscope;

--
-- Name: structuresource; Type: TYPE; Schema: public; Owner: venomscope
--

CREATE TYPE public.structuresource AS ENUM (
    'EXPERIMENTAL',
    'ALPHAFOLD'
);


ALTER TYPE public.structuresource OWNER TO venomscope;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO venomscope;

--
-- Name: downloads; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.downloads (
    id integer NOT NULL,
    protein_id integer,
    file_type public.filetype NOT NULL,
    file_path character varying(500) NOT NULL,
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.downloads OWNER TO venomscope;

--
-- Name: downloads_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.downloads_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.downloads_id_seq OWNER TO venomscope;

--
-- Name: downloads_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.downloads_id_seq OWNED BY public.downloads.id;


--
-- Name: families; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.families (
    id integer NOT NULL,
    name character varying(150) NOT NULL,
    code character varying(20) NOT NULL,
    description text,
    mechanism text
);


ALTER TABLE public.families OWNER TO venomscope;

--
-- Name: families_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.families_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.families_id_seq OWNER TO venomscope;

--
-- Name: families_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.families_id_seq OWNED BY public.families.id;


--
-- Name: go_terms; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.go_terms (
    id integer NOT NULL,
    protein_id integer NOT NULL,
    go_id character varying(20) NOT NULL,
    term character varying(255) NOT NULL,
    category character varying(50)
);


ALTER TABLE public.go_terms OWNER TO venomscope;

--
-- Name: go_terms_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.go_terms_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.go_terms_id_seq OWNER TO venomscope;

--
-- Name: go_terms_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.go_terms_id_seq OWNED BY public.go_terms.id;


--
-- Name: properties; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.properties (
    id integer NOT NULL,
    protein_id integer NOT NULL,
    molecular_weight double precision,
    isoelectric_point double precision,
    charge double precision,
    gravy double precision,
    instability_index double precision,
    aliphatic_index double precision,
    aromaticity double precision,
    extinction_coefficient double precision
);


ALTER TABLE public.properties OWNER TO venomscope;

--
-- Name: properties_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.properties_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.properties_id_seq OWNER TO venomscope;

--
-- Name: properties_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.properties_id_seq OWNED BY public.properties.id;


--
-- Name: protein_references; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.protein_references (
    protein_id integer NOT NULL,
    reference_id integer NOT NULL
);


ALTER TABLE public.protein_references OWNER TO venomscope;

--
-- Name: protein_similarities; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.protein_similarities (
    id integer NOT NULL,
    protein_a_id integer NOT NULL,
    protein_b_id integer NOT NULL,
    sequence_identity double precision NOT NULL
);


ALTER TABLE public.protein_similarities OWNER TO venomscope;

--
-- Name: protein_similarities_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.protein_similarities_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.protein_similarities_id_seq OWNER TO venomscope;

--
-- Name: protein_similarities_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.protein_similarities_id_seq OWNED BY public.protein_similarities.id;


--
-- Name: proteins; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.proteins (
    id integer NOT NULL,
    uniprot_id character varying(20) NOT NULL,
    name character varying(255) NOT NULL,
    subfamily character varying(150),
    reviewed boolean NOT NULL,
    species_id integer NOT NULL,
    family_id integer NOT NULL,
    sequence text NOT NULL,
    length integer NOT NULL,
    signal_peptide character varying(50),
    domains text,
    function text,
    mechanism text,
    target text,
    disease_association text,
    keywords text,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone
);


ALTER TABLE public.proteins OWNER TO venomscope;

--
-- Name: proteins_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.proteins_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.proteins_id_seq OWNER TO venomscope;

--
-- Name: proteins_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.proteins_id_seq OWNED BY public.proteins.id;


--
-- Name: references; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public."references" (
    id integer NOT NULL,
    title text NOT NULL,
    authors text,
    journal character varying(255),
    year integer,
    doi character varying(100),
    pubmed_id character varying(20)
);


ALTER TABLE public."references" OWNER TO venomscope;

--
-- Name: references_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.references_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.references_id_seq OWNER TO venomscope;

--
-- Name: references_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.references_id_seq OWNED BY public."references".id;


--
-- Name: species; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.species (
    id integer NOT NULL,
    scientific_name character varying(150) NOT NULL,
    common_name character varying(150),
    taxonomy_id character varying(20),
    genus character varying(100),
    taxonomic_family character varying(100),
    habitat text,
    image_url character varying(500),
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone
);


ALTER TABLE public.species OWNER TO venomscope;

--
-- Name: species_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.species_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.species_id_seq OWNER TO venomscope;

--
-- Name: species_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.species_id_seq OWNED BY public.species.id;


--
-- Name: structures; Type: TABLE; Schema: public; Owner: venomscope
--

CREATE TABLE public.structures (
    id integer NOT NULL,
    protein_id integer NOT NULL,
    source public.structuresource NOT NULL,
    pdb_id character varying(10),
    method character varying(100),
    resolution double precision,
    chains character varying(50),
    ligands character varying(255),
    plddt double precision,
    ptm double precision,
    iptm double precision,
    file_path character varying(500),
    created_at timestamp with time zone DEFAULT now()
);


ALTER TABLE public.structures OWNER TO venomscope;

--
-- Name: structures_id_seq; Type: SEQUENCE; Schema: public; Owner: venomscope
--

CREATE SEQUENCE public.structures_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.structures_id_seq OWNER TO venomscope;

--
-- Name: structures_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: venomscope
--

ALTER SEQUENCE public.structures_id_seq OWNED BY public.structures.id;


--
-- Name: downloads id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.downloads ALTER COLUMN id SET DEFAULT nextval('public.downloads_id_seq'::regclass);


--
-- Name: families id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.families ALTER COLUMN id SET DEFAULT nextval('public.families_id_seq'::regclass);


--
-- Name: go_terms id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.go_terms ALTER COLUMN id SET DEFAULT nextval('public.go_terms_id_seq'::regclass);


--
-- Name: properties id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.properties ALTER COLUMN id SET DEFAULT nextval('public.properties_id_seq'::regclass);


--
-- Name: protein_similarities id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.protein_similarities ALTER COLUMN id SET DEFAULT nextval('public.protein_similarities_id_seq'::regclass);


--
-- Name: proteins id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.proteins ALTER COLUMN id SET DEFAULT nextval('public.proteins_id_seq'::regclass);


--
-- Name: references id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public."references" ALTER COLUMN id SET DEFAULT nextval('public.references_id_seq'::regclass);


--
-- Name: species id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.species ALTER COLUMN id SET DEFAULT nextval('public.species_id_seq'::regclass);


--
-- Name: structures id; Type: DEFAULT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.structures ALTER COLUMN id SET DEFAULT nextval('public.structures_id_seq'::regclass);


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.alembic_version (version_num) FROM stdin;
95aa3a27d0fa
\.


--
-- Data for Name: downloads; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.downloads (id, protein_id, file_type, file_path, created_at) FROM stdin;
\.


--
-- Data for Name: families; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.families (id, name, code, description, mechanism) FROM stdin;
1	Kunitz-type Inhibitor	KUN	\N	\N
2	Three-Finger Toxin	3FTx	\N	\N
3	Phospholipase A2	PLA2	\N	\N
4	Unclassified	UNK	\N	\N
5	Snake Venom Serine Protease	SVSP	\N	\N
6	Natriuretic Peptide	NP	\N	\N
7	Disintegrin	DIS	\N	\N
8	Snake Venom Metalloprotease	SVMP	\N	\N
9	C-type Lectin / Snaclec	CTL	\N	\N
10	Cysteine-Rich Secretory Protein	CRISP	\N	\N
11	L-Amino Acid Oxidase	LAAO	\N	\N
\.


--
-- Data for Name: go_terms; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.go_terms (id, protein_id, go_id, term, category) FROM stdin;
1	1	GO:0005615	extracellular space	cellular_component
2	1	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
3	1	GO:0090729	toxin activity	molecular_function
4	2	GO:0005576	extracellular region	cellular_component
5	2	GO:0090729	toxin activity	molecular_function
6	3	GO:0005576	extracellular region	cellular_component
7	3	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
8	3	GO:0099106	ion channel regulator activity	molecular_function
9	3	GO:0090729	toxin activity	molecular_function
10	4	GO:0005576	extracellular region	cellular_component
11	4	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
12	4	GO:0099106	ion channel regulator activity	molecular_function
13	4	GO:0090729	toxin activity	molecular_function
14	4	GO:0044616	venom-mediated paralysis	biological_process
15	5	GO:0005576	extracellular region	cellular_component
16	5	GO:0004623	A2-type glycerophospholipase activity	molecular_function
17	5	GO:0005509	calcium ion binding	molecular_function
18	5	GO:0005543	phospholipid binding	molecular_function
19	5	GO:0015459	potassium channel regulator activity	molecular_function
20	5	GO:0090729	toxin activity	molecular_function
21	5	GO:0050482	arachidonate secretion	biological_process
22	5	GO:0016042	lipid catabolic process	biological_process
23	5	GO:0006644	phospholipid metabolic process	biological_process
24	6	GO:0005576	extracellular region	cellular_component
25	6	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
26	6	GO:0099106	ion channel regulator activity	molecular_function
27	6	GO:0090729	toxin activity	molecular_function
28	7	GO:0005576	extracellular region	cellular_component
29	7	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
30	7	GO:0099106	ion channel regulator activity	molecular_function
31	7	GO:0090729	toxin activity	molecular_function
32	8	GO:0005576	extracellular region	cellular_component
33	8	GO:0001716	L-amino-acid oxidase activity	molecular_function
34	8	GO:0090729	toxin activity	molecular_function
35	8	GO:0009063	amino acid catabolic process	biological_process
36	8	GO:0006915	apoptotic process	biological_process
37	8	GO:0042742	defense response to bacterium	biological_process
38	8	GO:0031640	killing of cells of another organism	biological_process
39	9	GO:0005576	extracellular region	cellular_component
40	9	GO:0090729	toxin activity	molecular_function
41	9	GO:0031640	killing of cells of another organism	biological_process
42	9	GO:0008217	regulation of blood pressure	biological_process
43	10	GO:0005576	extracellular region	cellular_component
44	10	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
45	10	GO:0099106	ion channel regulator activity	molecular_function
46	10	GO:0090729	toxin activity	molecular_function
47	11	GO:0005576	extracellular region	cellular_component
48	11	GO:0090729	toxin activity	molecular_function
49	11	GO:0044470	venom-mediated suppression of blood coagulation	biological_process
50	12	GO:0005615	extracellular space	cellular_component
51	12	GO:0015459	potassium channel regulator activity	molecular_function
52	12	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
53	12	GO:0090729	toxin activity	molecular_function
54	12	GO:0044483	venom-mediated perturbation of hemostasis	biological_process
55	13	GO:0005576	extracellular region	cellular_component
56	13	GO:0004623	A2-type glycerophospholipase activity	molecular_function
57	13	GO:0005509	calcium ion binding	molecular_function
58	13	GO:0099106	ion channel regulator activity	molecular_function
59	13	GO:0005543	phospholipid binding	molecular_function
60	13	GO:0090729	toxin activity	molecular_function
61	13	GO:0050482	arachidonate secretion	biological_process
62	13	GO:0016042	lipid catabolic process	biological_process
63	13	GO:0042130	negative regulation of T cell proliferation	biological_process
64	13	GO:0006644	phospholipid metabolic process	biological_process
65	14	GO:0005576	extracellular region	cellular_component
66	14	GO:0099106	ion channel regulator activity	molecular_function
67	14	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
68	14	GO:0090729	toxin activity	molecular_function
69	15	GO:0005576	extracellular region	cellular_component
70	15	GO:0004623	A2-type glycerophospholipase activity	molecular_function
71	15	GO:0005509	calcium ion binding	molecular_function
72	15	GO:0099106	ion channel regulator activity	molecular_function
73	15	GO:0005543	phospholipid binding	molecular_function
74	15	GO:0090729	toxin activity	molecular_function
75	15	GO:0050482	arachidonate secretion	biological_process
76	15	GO:0016042	lipid catabolic process	biological_process
77	15	GO:0006644	phospholipid metabolic process	biological_process
78	16	GO:0005576	extracellular region	cellular_component
79	16	GO:0030141	secretory granule	cellular_component
80	16	GO:0004252	serine-type endopeptidase activity	molecular_function
81	16	GO:0090729	toxin activity	molecular_function
82	16	GO:0006508	proteolysis	biological_process
83	17	GO:0005576	extracellular region	cellular_component
84	17	GO:0004623	A2-type glycerophospholipase activity	molecular_function
85	17	GO:0005509	calcium ion binding	molecular_function
86	17	GO:0005543	phospholipid binding	molecular_function
87	17	GO:0090729	toxin activity	molecular_function
88	17	GO:0050482	arachidonate secretion	biological_process
89	17	GO:0042742	defense response to bacterium	biological_process
90	17	GO:0016042	lipid catabolic process	biological_process
91	17	GO:0042130	negative regulation of T cell proliferation	biological_process
92	17	GO:0006644	phospholipid metabolic process	biological_process
93	18	GO:0005576	extracellular region	cellular_component
94	18	GO:0004623	A2-type glycerophospholipase activity	molecular_function
95	18	GO:0005509	calcium ion binding	molecular_function
96	18	GO:0005543	phospholipid binding	molecular_function
97	18	GO:0090729	toxin activity	molecular_function
98	18	GO:0050482	arachidonate secretion	biological_process
99	18	GO:0016042	lipid catabolic process	biological_process
100	18	GO:0042130	negative regulation of T cell proliferation	biological_process
101	18	GO:0006644	phospholipid metabolic process	biological_process
102	19	GO:0005576	extracellular region	cellular_component
103	19	GO:0004623	A2-type glycerophospholipase activity	molecular_function
104	19	GO:0005509	calcium ion binding	molecular_function
105	19	GO:0005543	phospholipid binding	molecular_function
106	19	GO:0050482	arachidonate secretion	biological_process
107	19	GO:0016042	lipid catabolic process	biological_process
108	19	GO:0006644	phospholipid metabolic process	biological_process
109	20	GO:0005576	extracellular region	cellular_component
110	20	GO:0004623	A2-type glycerophospholipase activity	molecular_function
111	20	GO:0005509	calcium ion binding	molecular_function
112	20	GO:0005543	phospholipid binding	molecular_function
113	20	GO:0090729	toxin activity	molecular_function
114	20	GO:0050482	arachidonate secretion	biological_process
115	20	GO:0016042	lipid catabolic process	biological_process
116	20	GO:0042130	negative regulation of T cell proliferation	biological_process
117	20	GO:0006644	phospholipid metabolic process	biological_process
118	21	GO:0005576	extracellular region	cellular_component
119	21	GO:0004623	A2-type glycerophospholipase activity	molecular_function
120	21	GO:0005509	calcium ion binding	molecular_function
121	21	GO:0005543	phospholipid binding	molecular_function
122	21	GO:0005102	signaling receptor binding	molecular_function
123	21	GO:0090729	toxin activity	molecular_function
124	21	GO:0050482	arachidonate secretion	biological_process
125	21	GO:0006633	fatty acid biosynthetic process	biological_process
126	21	GO:0016042	lipid catabolic process	biological_process
127	21	GO:0006644	phospholipid metabolic process	biological_process
128	21	GO:0048146	positive regulation of fibroblast proliferation	biological_process
129	22	GO:0005576	extracellular region	cellular_component
130	22	GO:0004623	A2-type glycerophospholipase activity	molecular_function
131	22	GO:0005509	calcium ion binding	molecular_function
132	22	GO:0005543	phospholipid binding	molecular_function
133	22	GO:0090729	toxin activity	molecular_function
134	22	GO:0050482	arachidonate secretion	biological_process
135	22	GO:0016042	lipid catabolic process	biological_process
136	22	GO:0006644	phospholipid metabolic process	biological_process
137	23	GO:0005576	extracellular region	cellular_component
138	23	GO:0004623	A2-type glycerophospholipase activity	molecular_function
139	23	GO:0005509	calcium ion binding	molecular_function
140	23	GO:0005543	phospholipid binding	molecular_function
141	23	GO:0090729	toxin activity	molecular_function
142	23	GO:0050482	arachidonate secretion	biological_process
143	23	GO:0016042	lipid catabolic process	biological_process
144	23	GO:0006644	phospholipid metabolic process	biological_process
145	24	GO:0005576	extracellular region	cellular_component
146	24	GO:0004623	A2-type glycerophospholipase activity	molecular_function
147	24	GO:0005509	calcium ion binding	molecular_function
148	24	GO:0005543	phospholipid binding	molecular_function
149	24	GO:0050482	arachidonate secretion	biological_process
150	24	GO:0016042	lipid catabolic process	biological_process
151	24	GO:0006644	phospholipid metabolic process	biological_process
152	25	GO:0005576	extracellular region	cellular_component
153	25	GO:0004623	A2-type glycerophospholipase activity	molecular_function
154	25	GO:0005509	calcium ion binding	molecular_function
155	25	GO:0005543	phospholipid binding	molecular_function
156	25	GO:0090729	toxin activity	molecular_function
157	25	GO:0050482	arachidonate secretion	biological_process
158	25	GO:0016042	lipid catabolic process	biological_process
159	25	GO:0006644	phospholipid metabolic process	biological_process
160	26	GO:0005576	extracellular region	cellular_component
161	26	GO:0004623	A2-type glycerophospholipase activity	molecular_function
162	26	GO:0005509	calcium ion binding	molecular_function
163	26	GO:0005543	phospholipid binding	molecular_function
164	26	GO:0090729	toxin activity	molecular_function
165	26	GO:0050482	arachidonate secretion	biological_process
166	26	GO:0016042	lipid catabolic process	biological_process
167	26	GO:0042130	negative regulation of T cell proliferation	biological_process
168	26	GO:0006644	phospholipid metabolic process	biological_process
169	27	GO:0005576	extracellular region	cellular_component
170	27	GO:0004623	A2-type glycerophospholipase activity	molecular_function
171	27	GO:0005509	calcium ion binding	molecular_function
172	27	GO:0005543	phospholipid binding	molecular_function
173	27	GO:0090729	toxin activity	molecular_function
174	27	GO:0050482	arachidonate secretion	biological_process
175	27	GO:0016042	lipid catabolic process	biological_process
176	27	GO:0042130	negative regulation of T cell proliferation	biological_process
177	27	GO:0006644	phospholipid metabolic process	biological_process
178	28	GO:0005615	extracellular space	cellular_component
179	28	GO:0015459	potassium channel regulator activity	molecular_function
180	28	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
181	28	GO:0090729	toxin activity	molecular_function
182	29	GO:0005615	extracellular space	cellular_component
183	29	GO:0015459	potassium channel regulator activity	molecular_function
184	29	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
185	29	GO:0090729	toxin activity	molecular_function
186	30	GO:0005615	extracellular space	cellular_component
187	30	GO:0015459	potassium channel regulator activity	molecular_function
188	30	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
189	30	GO:0090729	toxin activity	molecular_function
190	31	GO:0005615	extracellular space	cellular_component
191	31	GO:0015459	potassium channel regulator activity	molecular_function
192	31	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
193	31	GO:0090729	toxin activity	molecular_function
194	32	GO:0005576	extracellular region	cellular_component
195	32	GO:0005179	hormone activity	molecular_function
196	32	GO:0030414	peptidase inhibitor activity	molecular_function
197	32	GO:0090729	toxin activity	molecular_function
198	32	GO:0006182	cGMP biosynthetic process	biological_process
199	32	GO:0007168	receptor guanylyl cyclase signaling pathway	biological_process
200	32	GO:0008217	regulation of blood pressure	biological_process
201	32	GO:0042311	vasodilation	biological_process
202	33	GO:0005576	extracellular region	cellular_component
203	33	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
204	33	GO:0099106	ion channel regulator activity	molecular_function
205	33	GO:0090729	toxin activity	molecular_function
206	34	GO:0005576	extracellular region	cellular_component
207	34	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
208	34	GO:0099106	ion channel regulator activity	molecular_function
209	34	GO:0090729	toxin activity	molecular_function
210	35	GO:0005576	extracellular region	cellular_component
211	35	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
212	35	GO:0099106	ion channel regulator activity	molecular_function
213	35	GO:0090729	toxin activity	molecular_function
214	36	GO:0005576	extracellular region	cellular_component
215	36	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
216	36	GO:0099106	ion channel regulator activity	molecular_function
217	36	GO:0090729	toxin activity	molecular_function
218	37	GO:0005576	extracellular region	cellular_component
219	37	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
220	37	GO:0099106	ion channel regulator activity	molecular_function
221	37	GO:0090729	toxin activity	molecular_function
222	38	GO:0005576	extracellular region	cellular_component
223	38	GO:0005246	calcium channel regulator activity	molecular_function
224	38	GO:0090729	toxin activity	molecular_function
225	39	GO:0005576	extracellular region	cellular_component
226	39	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
227	39	GO:0099106	ion channel regulator activity	molecular_function
228	39	GO:0090729	toxin activity	molecular_function
229	40	GO:0005576	extracellular region	cellular_component
230	40	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
231	40	GO:0099106	ion channel regulator activity	molecular_function
232	40	GO:0090729	toxin activity	molecular_function
233	41	GO:0005576	extracellular region	cellular_component
234	41	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
235	41	GO:0099106	ion channel regulator activity	molecular_function
236	41	GO:0090729	toxin activity	molecular_function
237	42	GO:0005576	extracellular region	cellular_component
238	42	GO:0044218	other organism cell membrane	cellular_component
239	42	GO:0090729	toxin activity	molecular_function
240	42	GO:0031640	killing of cells of another organism	biological_process
241	43	GO:0005576	extracellular region	cellular_component
242	43	GO:0044218	other organism cell membrane	cellular_component
243	43	GO:0090729	toxin activity	molecular_function
244	43	GO:0031640	killing of cells of another organism	biological_process
245	44	GO:0005576	extracellular region	cellular_component
246	44	GO:0044218	other organism cell membrane	cellular_component
247	44	GO:0004860	protein kinase inhibitor activity	molecular_function
248	44	GO:0090729	toxin activity	molecular_function
249	44	GO:0031640	killing of cells of another organism	biological_process
250	45	GO:0005576	extracellular region	cellular_component
251	45	GO:0044218	other organism cell membrane	cellular_component
252	45	GO:0090729	toxin activity	molecular_function
253	45	GO:0031640	killing of cells of another organism	biological_process
254	46	GO:0005576	extracellular region	cellular_component
255	46	GO:0044218	other organism cell membrane	cellular_component
256	46	GO:0090729	toxin activity	molecular_function
257	46	GO:0031640	killing of cells of another organism	biological_process
258	47	GO:0005576	extracellular region	cellular_component
259	47	GO:0044218	other organism cell membrane	cellular_component
260	47	GO:0090729	toxin activity	molecular_function
261	47	GO:0031640	killing of cells of another organism	biological_process
262	48	GO:0005576	extracellular region	cellular_component
263	48	GO:0044218	other organism cell membrane	cellular_component
264	48	GO:0090729	toxin activity	molecular_function
265	48	GO:0031640	killing of cells of another organism	biological_process
266	49	GO:0005576	extracellular region	cellular_component
267	49	GO:0044218	other organism cell membrane	cellular_component
268	49	GO:0090729	toxin activity	molecular_function
269	49	GO:0031640	killing of cells of another organism	biological_process
270	50	GO:0005576	extracellular region	cellular_component
271	50	GO:0044218	other organism cell membrane	cellular_component
272	50	GO:0090729	toxin activity	molecular_function
273	50	GO:0031640	killing of cells of another organism	biological_process
274	51	GO:0005576	extracellular region	cellular_component
275	51	GO:0004623	A2-type glycerophospholipase activity	molecular_function
276	51	GO:0005509	calcium ion binding	molecular_function
277	51	GO:0005543	phospholipid binding	molecular_function
278	51	GO:0050482	arachidonate secretion	biological_process
279	51	GO:0016042	lipid catabolic process	biological_process
280	51	GO:0006644	phospholipid metabolic process	biological_process
281	52	GO:0005576	extracellular region	cellular_component
282	52	GO:0004623	A2-type glycerophospholipase activity	molecular_function
283	52	GO:0005509	calcium ion binding	molecular_function
284	52	GO:0005543	phospholipid binding	molecular_function
285	52	GO:0090729	toxin activity	molecular_function
286	52	GO:0050482	arachidonate secretion	biological_process
287	52	GO:0016042	lipid catabolic process	biological_process
288	52	GO:0042130	negative regulation of T cell proliferation	biological_process
289	52	GO:0006644	phospholipid metabolic process	biological_process
290	53	GO:0005576	extracellular region	cellular_component
291	53	GO:0004623	A2-type glycerophospholipase activity	molecular_function
292	53	GO:0005509	calcium ion binding	molecular_function
293	53	GO:0005543	phospholipid binding	molecular_function
294	53	GO:0090729	toxin activity	molecular_function
295	53	GO:0050482	arachidonate secretion	biological_process
296	53	GO:0016042	lipid catabolic process	biological_process
297	53	GO:0042130	negative regulation of T cell proliferation	biological_process
298	53	GO:0006644	phospholipid metabolic process	biological_process
299	54	GO:0005576	extracellular region	cellular_component
300	54	GO:0044218	other organism cell membrane	cellular_component
301	54	GO:0099106	ion channel regulator activity	molecular_function
302	54	GO:0090729	toxin activity	molecular_function
303	54	GO:0031640	killing of cells of another organism	biological_process
304	55	GO:0005576	extracellular region	cellular_component
305	55	GO:0004623	A2-type glycerophospholipase activity	molecular_function
306	55	GO:0005509	calcium ion binding	molecular_function
307	55	GO:0005543	phospholipid binding	molecular_function
308	55	GO:0090729	toxin activity	molecular_function
309	55	GO:0050482	arachidonate secretion	biological_process
310	55	GO:0016042	lipid catabolic process	biological_process
311	55	GO:0042130	negative regulation of T cell proliferation	biological_process
312	55	GO:0006644	phospholipid metabolic process	biological_process
313	56	GO:0005576	extracellular region	cellular_component
314	56	GO:0030141	secretory granule	cellular_component
315	56	GO:0004252	serine-type endopeptidase activity	molecular_function
316	56	GO:0090729	toxin activity	molecular_function
317	56	GO:0006508	proteolysis	biological_process
318	57	GO:0005576	extracellular region	cellular_component
319	57	GO:0090729	toxin activity	molecular_function
320	58	GO:0005576	extracellular region	cellular_component
321	58	GO:0090729	toxin activity	molecular_function
322	59	GO:0005576	extracellular region	cellular_component
323	59	GO:0090729	toxin activity	molecular_function
324	60	GO:0005576	extracellular region	cellular_component
325	60	GO:0090729	toxin activity	molecular_function
326	61	GO:0005576	extracellular region	cellular_component
327	61	GO:0004623	A2-type glycerophospholipase activity	molecular_function
328	61	GO:0005509	calcium ion binding	molecular_function
329	61	GO:0099106	ion channel regulator activity	molecular_function
330	61	GO:0005543	phospholipid binding	molecular_function
331	61	GO:0090729	toxin activity	molecular_function
332	61	GO:0050482	arachidonate secretion	biological_process
333	61	GO:0016042	lipid catabolic process	biological_process
334	61	GO:0042130	negative regulation of T cell proliferation	biological_process
335	61	GO:0006644	phospholipid metabolic process	biological_process
336	62	GO:0005576	extracellular region	cellular_component
337	62	GO:0004623	A2-type glycerophospholipase activity	molecular_function
338	62	GO:0005509	calcium ion binding	molecular_function
339	62	GO:0005543	phospholipid binding	molecular_function
340	62	GO:0050482	arachidonate secretion	biological_process
341	62	GO:0016042	lipid catabolic process	biological_process
342	62	GO:0006644	phospholipid metabolic process	biological_process
343	63	GO:0005576	extracellular region	cellular_component
344	63	GO:0001716	L-amino-acid oxidase activity	molecular_function
345	63	GO:0046872	metal ion binding	molecular_function
346	63	GO:0090729	toxin activity	molecular_function
347	63	GO:0009063	amino acid catabolic process	biological_process
348	63	GO:0006915	apoptotic process	biological_process
349	63	GO:0042742	defense response to bacterium	biological_process
350	63	GO:0031640	killing of cells of another organism	biological_process
351	63	GO:0044477	venom-mediated suppression of platelet aggregation	biological_process
352	64	GO:0005576	extracellular region	cellular_component
353	64	GO:0004623	A2-type glycerophospholipase activity	molecular_function
354	64	GO:0005509	calcium ion binding	molecular_function
355	64	GO:0005543	phospholipid binding	molecular_function
356	64	GO:0090729	toxin activity	molecular_function
357	64	GO:0050482	arachidonate secretion	biological_process
358	64	GO:0016042	lipid catabolic process	biological_process
359	64	GO:0042130	negative regulation of T cell proliferation	biological_process
360	64	GO:0006644	phospholipid metabolic process	biological_process
361	65	GO:0005576	extracellular region	cellular_component
362	65	GO:0099106	ion channel regulator activity	molecular_function
363	65	GO:0090729	toxin activity	molecular_function
364	66	GO:0005576	extracellular region	cellular_component
365	66	GO:0099106	ion channel regulator activity	molecular_function
366	66	GO:0090729	toxin activity	molecular_function
367	67	GO:0005576	extracellular region	cellular_component
368	67	GO:0090729	toxin activity	molecular_function
369	68	GO:0005576	extracellular region	cellular_component
370	68	GO:0005886	plasma membrane	cellular_component
371	68	GO:0046872	metal ion binding	molecular_function
372	68	GO:0004222	metalloendopeptidase activity	molecular_function
373	68	GO:0006508	proteolysis	biological_process
374	69	GO:0005576	extracellular region	cellular_component
375	69	GO:0004623	A2-type glycerophospholipase activity	molecular_function
376	69	GO:0005509	calcium ion binding	molecular_function
377	69	GO:0005543	phospholipid binding	molecular_function
378	69	GO:0090729	toxin activity	molecular_function
379	69	GO:0050482	arachidonate secretion	biological_process
380	69	GO:0016042	lipid catabolic process	biological_process
381	69	GO:0042130	negative regulation of T cell proliferation	biological_process
382	69	GO:0006644	phospholipid metabolic process	biological_process
383	70	GO:0005576	extracellular region	cellular_component
384	70	GO:0004623	A2-type glycerophospholipase activity	molecular_function
385	70	GO:0005509	calcium ion binding	molecular_function
386	70	GO:0005543	phospholipid binding	molecular_function
387	70	GO:0090729	toxin activity	molecular_function
388	70	GO:0050482	arachidonate secretion	biological_process
389	70	GO:0016042	lipid catabolic process	biological_process
390	70	GO:0042130	negative regulation of T cell proliferation	biological_process
391	70	GO:0006644	phospholipid metabolic process	biological_process
392	71	GO:0005576	extracellular region	cellular_component
393	71	GO:0004623	A2-type glycerophospholipase activity	molecular_function
394	71	GO:0005509	calcium ion binding	molecular_function
395	71	GO:0005543	phospholipid binding	molecular_function
396	71	GO:0090729	toxin activity	molecular_function
397	71	GO:0050482	arachidonate secretion	biological_process
398	71	GO:0031640	killing of cells of another organism	biological_process
399	71	GO:0016042	lipid catabolic process	biological_process
400	71	GO:0042130	negative regulation of T cell proliferation	biological_process
401	71	GO:0006644	phospholipid metabolic process	biological_process
402	72	GO:0005576	extracellular region	cellular_component
403	72	GO:0004623	A2-type glycerophospholipase activity	molecular_function
404	72	GO:0005509	calcium ion binding	molecular_function
405	72	GO:0005543	phospholipid binding	molecular_function
406	72	GO:0090729	toxin activity	molecular_function
407	72	GO:0050482	arachidonate secretion	biological_process
408	72	GO:0016042	lipid catabolic process	biological_process
409	72	GO:0042130	negative regulation of T cell proliferation	biological_process
410	72	GO:0006644	phospholipid metabolic process	biological_process
411	73	GO:0005576	extracellular region	cellular_component
412	73	GO:0005886	plasma membrane	cellular_component
413	73	GO:0046872	metal ion binding	molecular_function
414	73	GO:0004222	metalloendopeptidase activity	molecular_function
415	73	GO:0090729	toxin activity	molecular_function
416	73	GO:0030574	collagen catabolic process	biological_process
417	73	GO:0006508	proteolysis	biological_process
418	74	GO:0005576	extracellular region	cellular_component
419	74	GO:0004623	A2-type glycerophospholipase activity	molecular_function
420	74	GO:0005509	calcium ion binding	molecular_function
421	74	GO:0005543	phospholipid binding	molecular_function
422	74	GO:0050482	arachidonate secretion	biological_process
423	74	GO:0016042	lipid catabolic process	biological_process
424	74	GO:0006644	phospholipid metabolic process	biological_process
425	75	GO:0005576	extracellular region	cellular_component
426	75	GO:0005886	plasma membrane	cellular_component
427	75	GO:0046872	metal ion binding	molecular_function
428	75	GO:0004222	metalloendopeptidase activity	molecular_function
429	75	GO:0090729	toxin activity	molecular_function
430	75	GO:0006508	proteolysis	biological_process
431	76	GO:0005576	extracellular region	cellular_component
432	76	GO:0005886	plasma membrane	cellular_component
433	76	GO:0090729	toxin activity	molecular_function
434	77	GO:0005576	extracellular region	cellular_component
435	77	GO:0004623	A2-type glycerophospholipase activity	molecular_function
436	77	GO:0005509	calcium ion binding	molecular_function
437	77	GO:0005543	phospholipid binding	molecular_function
438	77	GO:0090729	toxin activity	molecular_function
439	77	GO:0050482	arachidonate secretion	biological_process
440	77	GO:0016042	lipid catabolic process	biological_process
441	77	GO:0042130	negative regulation of T cell proliferation	biological_process
442	77	GO:0006644	phospholipid metabolic process	biological_process
443	78	GO:0005576	extracellular region	cellular_component
444	78	GO:0090729	toxin activity	molecular_function
445	79	GO:0005576	extracellular region	cellular_component
446	79	GO:0005886	plasma membrane	cellular_component
447	79	GO:0046872	metal ion binding	molecular_function
448	79	GO:0004222	metalloendopeptidase activity	molecular_function
449	79	GO:0090729	toxin activity	molecular_function
450	79	GO:0006508	proteolysis	biological_process
451	80	GO:0005576	extracellular region	cellular_component
452	80	GO:0030141	secretory granule	cellular_component
453	80	GO:0004252	serine-type endopeptidase activity	molecular_function
454	80	GO:0090729	toxin activity	molecular_function
455	80	GO:0006508	proteolysis	biological_process
456	81	GO:0005576	extracellular region	cellular_component
457	81	GO:0005886	plasma membrane	cellular_component
458	81	GO:0046872	metal ion binding	molecular_function
459	81	GO:0004222	metalloendopeptidase activity	molecular_function
460	81	GO:0006508	proteolysis	biological_process
461	82	GO:0005576	extracellular region	cellular_component
462	82	GO:0004623	A2-type glycerophospholipase activity	molecular_function
463	82	GO:0005509	calcium ion binding	molecular_function
464	82	GO:0005543	phospholipid binding	molecular_function
465	82	GO:0090729	toxin activity	molecular_function
466	82	GO:0050482	arachidonate secretion	biological_process
467	82	GO:0042742	defense response to bacterium	biological_process
468	82	GO:0016042	lipid catabolic process	biological_process
469	82	GO:0042130	negative regulation of T cell proliferation	biological_process
470	82	GO:0006644	phospholipid metabolic process	biological_process
471	83	GO:0005576	extracellular region	cellular_component
472	83	GO:0090729	toxin activity	molecular_function
473	84	GO:0005576	extracellular region	cellular_component
474	84	GO:0030246	carbohydrate binding	molecular_function
475	84	GO:0046872	metal ion binding	molecular_function
476	85	GO:0005576	extracellular region	cellular_component
477	85	GO:0005246	calcium channel regulator activity	molecular_function
478	85	GO:0090729	toxin activity	molecular_function
479	85	GO:0044473	venom-mediated inhibition of calcium channel activity	biological_process
480	85	GO:0140134	venom-mediated perturbation of blood circulation	biological_process
481	86	GO:0005576	extracellular region	cellular_component
482	86	GO:0004623	A2-type glycerophospholipase activity	molecular_function
483	86	GO:0005509	calcium ion binding	molecular_function
484	86	GO:0099106	ion channel regulator activity	molecular_function
485	86	GO:0005543	phospholipid binding	molecular_function
486	86	GO:0090729	toxin activity	molecular_function
487	86	GO:0050482	arachidonate secretion	biological_process
488	86	GO:0016042	lipid catabolic process	biological_process
489	86	GO:0042130	negative regulation of T cell proliferation	biological_process
490	86	GO:0006644	phospholipid metabolic process	biological_process
491	87	GO:0005576	extracellular region	cellular_component
492	87	GO:0004623	A2-type glycerophospholipase activity	molecular_function
493	87	GO:0005509	calcium ion binding	molecular_function
494	87	GO:0008201	heparin binding	molecular_function
495	87	GO:0005543	phospholipid binding	molecular_function
496	87	GO:0090729	toxin activity	molecular_function
497	87	GO:0050482	arachidonate secretion	biological_process
498	87	GO:0042742	defense response to bacterium	biological_process
499	87	GO:0016042	lipid catabolic process	biological_process
500	87	GO:0042130	negative regulation of T cell proliferation	biological_process
501	87	GO:0006644	phospholipid metabolic process	biological_process
502	88	GO:0005615	extracellular space	cellular_component
503	88	GO:0015459	potassium channel regulator activity	molecular_function
504	88	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
505	88	GO:0090729	toxin activity	molecular_function
506	88	GO:0044483	venom-mediated perturbation of hemostasis	biological_process
507	89	GO:0005576	extracellular region	cellular_component
508	89	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
509	89	GO:0099106	ion channel regulator activity	molecular_function
510	89	GO:0090729	toxin activity	molecular_function
511	90	GO:0005576	extracellular region	cellular_component
512	90	GO:0005179	hormone activity	molecular_function
513	90	GO:0015459	potassium channel regulator activity	molecular_function
514	90	GO:0090729	toxin activity	molecular_function
515	90	GO:0008217	regulation of blood pressure	biological_process
516	90	GO:0042311	vasodilation	biological_process
517	91	GO:0005576	extracellular region	cellular_component
518	91	GO:0090729	toxin activity	molecular_function
519	92	GO:0005576	extracellular region	cellular_component
520	92	GO:0005886	plasma membrane	cellular_component
521	92	GO:0046872	metal ion binding	molecular_function
522	92	GO:0004222	metalloendopeptidase activity	molecular_function
523	92	GO:0090729	toxin activity	molecular_function
524	92	GO:0006508	proteolysis	biological_process
525	93	GO:0005576	extracellular region	cellular_component
526	93	GO:0004623	A2-type glycerophospholipase activity	molecular_function
527	93	GO:0005509	calcium ion binding	molecular_function
528	93	GO:0019834	phospholipase A2 inhibitor activity	molecular_function
529	93	GO:0005543	phospholipid binding	molecular_function
530	93	GO:0090729	toxin activity	molecular_function
531	93	GO:0050482	arachidonate secretion	biological_process
532	93	GO:0016042	lipid catabolic process	biological_process
533	93	GO:0042130	negative regulation of T cell proliferation	biological_process
534	93	GO:0006644	phospholipid metabolic process	biological_process
535	94	GO:0005576	extracellular region	cellular_component
536	94	GO:0005886	plasma membrane	cellular_component
537	94	GO:0046872	metal ion binding	molecular_function
538	94	GO:0004222	metalloendopeptidase activity	molecular_function
539	94	GO:0006508	proteolysis	biological_process
540	95	GO:0005576	extracellular region	cellular_component
541	95	GO:0004623	A2-type glycerophospholipase activity	molecular_function
542	95	GO:0005509	calcium ion binding	molecular_function
543	95	GO:0005543	phospholipid binding	molecular_function
544	95	GO:0090729	toxin activity	molecular_function
545	95	GO:0050482	arachidonate secretion	biological_process
546	95	GO:0016042	lipid catabolic process	biological_process
547	95	GO:0042130	negative regulation of T cell proliferation	biological_process
548	95	GO:0006644	phospholipid metabolic process	biological_process
549	96	GO:0005576	extracellular region	cellular_component
550	96	GO:0004623	A2-type glycerophospholipase activity	molecular_function
551	96	GO:0005509	calcium ion binding	molecular_function
552	96	GO:0005543	phospholipid binding	molecular_function
553	96	GO:0050482	arachidonate secretion	biological_process
554	96	GO:0016042	lipid catabolic process	biological_process
555	96	GO:0042130	negative regulation of T cell proliferation	biological_process
556	96	GO:0006644	phospholipid metabolic process	biological_process
557	97	GO:0005576	extracellular region	cellular_component
558	97	GO:0004623	A2-type glycerophospholipase activity	molecular_function
559	97	GO:0005509	calcium ion binding	molecular_function
560	97	GO:0008201	heparin binding	molecular_function
561	97	GO:0005543	phospholipid binding	molecular_function
562	97	GO:0090729	toxin activity	molecular_function
563	97	GO:0050482	arachidonate secretion	biological_process
564	97	GO:0016042	lipid catabolic process	biological_process
565	97	GO:0042130	negative regulation of T cell proliferation	biological_process
566	97	GO:0006644	phospholipid metabolic process	biological_process
567	98	GO:0005576	extracellular region	cellular_component
568	98	GO:0004623	A2-type glycerophospholipase activity	molecular_function
569	98	GO:0005509	calcium ion binding	molecular_function
570	98	GO:0005543	phospholipid binding	molecular_function
571	98	GO:0050482	arachidonate secretion	biological_process
572	98	GO:0016042	lipid catabolic process	biological_process
573	98	GO:0042130	negative regulation of T cell proliferation	biological_process
574	98	GO:0006644	phospholipid metabolic process	biological_process
575	99	GO:0005576	extracellular region	cellular_component
576	99	GO:0004623	A2-type glycerophospholipase activity	molecular_function
577	99	GO:0005509	calcium ion binding	molecular_function
578	99	GO:0005543	phospholipid binding	molecular_function
579	99	GO:0090729	toxin activity	molecular_function
580	99	GO:0050482	arachidonate secretion	biological_process
581	99	GO:0016042	lipid catabolic process	biological_process
582	99	GO:0042130	negative regulation of T cell proliferation	biological_process
583	99	GO:0006644	phospholipid metabolic process	biological_process
584	100	GO:0005576	extracellular region	cellular_component
585	100	GO:0004623	A2-type glycerophospholipase activity	molecular_function
586	100	GO:0005509	calcium ion binding	molecular_function
587	100	GO:0005543	phospholipid binding	molecular_function
588	100	GO:0090729	toxin activity	molecular_function
589	100	GO:0050482	arachidonate secretion	biological_process
590	100	GO:0016042	lipid catabolic process	biological_process
591	100	GO:0006644	phospholipid metabolic process	biological_process
592	101	GO:0005576	extracellular region	cellular_component
593	101	GO:0004623	A2-type glycerophospholipase activity	molecular_function
594	101	GO:0005509	calcium ion binding	molecular_function
595	101	GO:0005543	phospholipid binding	molecular_function
596	101	GO:0090729	toxin activity	molecular_function
597	101	GO:0050482	arachidonate secretion	biological_process
598	101	GO:0016042	lipid catabolic process	biological_process
599	101	GO:0042130	negative regulation of T cell proliferation	biological_process
600	101	GO:0006644	phospholipid metabolic process	biological_process
601	102	GO:0005576	extracellular region	cellular_component
602	102	GO:0099106	ion channel regulator activity	molecular_function
603	102	GO:0090729	toxin activity	molecular_function
604	103	GO:0005576	extracellular region	cellular_component
605	103	GO:0004623	A2-type glycerophospholipase activity	molecular_function
606	103	GO:0005509	calcium ion binding	molecular_function
607	103	GO:0005543	phospholipid binding	molecular_function
608	103	GO:0050482	arachidonate secretion	biological_process
609	103	GO:0016042	lipid catabolic process	biological_process
610	103	GO:0006644	phospholipid metabolic process	biological_process
611	104	GO:0005576	extracellular region	cellular_component
612	104	GO:0004623	A2-type glycerophospholipase activity	molecular_function
613	104	GO:0005509	calcium ion binding	molecular_function
614	104	GO:0005543	phospholipid binding	molecular_function
615	104	GO:0005102	signaling receptor binding	molecular_function
616	104	GO:0050482	arachidonate secretion	biological_process
617	104	GO:0006633	fatty acid biosynthetic process	biological_process
618	104	GO:0016042	lipid catabolic process	biological_process
619	104	GO:0006644	phospholipid metabolic process	biological_process
620	104	GO:0048146	positive regulation of fibroblast proliferation	biological_process
621	105	GO:0005576	extracellular region	cellular_component
622	105	GO:0004623	A2-type glycerophospholipase activity	molecular_function
623	105	GO:0005509	calcium ion binding	molecular_function
624	105	GO:0005543	phospholipid binding	molecular_function
625	105	GO:0005102	signaling receptor binding	molecular_function
626	105	GO:0050482	arachidonate secretion	biological_process
627	105	GO:0006633	fatty acid biosynthetic process	biological_process
628	105	GO:0016042	lipid catabolic process	biological_process
629	105	GO:0006644	phospholipid metabolic process	biological_process
630	105	GO:0048146	positive regulation of fibroblast proliferation	biological_process
631	106	GO:0005576	extracellular region	cellular_component
632	106	GO:0005886	plasma membrane	cellular_component
633	106	GO:0005509	calcium ion binding	molecular_function
634	106	GO:0004222	metalloendopeptidase activity	molecular_function
635	106	GO:0090729	toxin activity	molecular_function
636	106	GO:0008270	zinc ion binding	molecular_function
637	106	GO:0006508	proteolysis	biological_process
638	107	GO:0005576	extracellular region	cellular_component
639	107	GO:0044218	other organism cell membrane	cellular_component
640	107	GO:0090729	toxin activity	molecular_function
641	107	GO:0031640	killing of cells of another organism	biological_process
642	108	GO:0005576	extracellular region	cellular_component
643	108	GO:0044218	other organism cell membrane	cellular_component
644	108	GO:0090729	toxin activity	molecular_function
645	108	GO:0031640	killing of cells of another organism	biological_process
646	109	GO:0005576	extracellular region	cellular_component
647	109	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
648	109	GO:0099106	ion channel regulator activity	molecular_function
649	109	GO:0090729	toxin activity	molecular_function
650	110	GO:0005576	extracellular region	cellular_component
651	110	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
652	110	GO:0099106	ion channel regulator activity	molecular_function
653	110	GO:0090729	toxin activity	molecular_function
654	111	GO:0005576	extracellular region	cellular_component
655	111	GO:0005246	calcium channel regulator activity	molecular_function
656	111	GO:0090729	toxin activity	molecular_function
657	111	GO:0006952	defense response	biological_process
658	112	GO:0005576	extracellular region	cellular_component
659	112	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
660	112	GO:0099106	ion channel regulator activity	molecular_function
661	112	GO:0090729	toxin activity	molecular_function
662	113	GO:0005576	extracellular region	cellular_component
663	113	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
664	113	GO:0099106	ion channel regulator activity	molecular_function
665	113	GO:0090729	toxin activity	molecular_function
666	114	GO:0005576	extracellular region	cellular_component
667	114	GO:0004623	A2-type glycerophospholipase activity	molecular_function
668	114	GO:0005509	calcium ion binding	molecular_function
669	114	GO:0099106	ion channel regulator activity	molecular_function
670	114	GO:0005543	phospholipid binding	molecular_function
671	114	GO:0090729	toxin activity	molecular_function
672	114	GO:0050482	arachidonate secretion	biological_process
673	114	GO:0016042	lipid catabolic process	biological_process
674	114	GO:0042130	negative regulation of T cell proliferation	biological_process
675	114	GO:0006644	phospholipid metabolic process	biological_process
676	114	GO:0044398	venom-mediated edema	biological_process
677	114	GO:0044521	venom-mediated muscle damage in another organism	biological_process
678	114	GO:0044522	venom-mediated myocyte killing in another organism	biological_process
679	114	GO:0044478	venom-mediated platelet aggregation	biological_process
680	115	GO:0005576	extracellular region	cellular_component
681	115	GO:0044218	other organism cell membrane	cellular_component
682	115	GO:0090729	toxin activity	molecular_function
683	116	GO:0005576	extracellular region	cellular_component
684	116	GO:0044218	other organism cell membrane	cellular_component
685	116	GO:0090729	toxin activity	molecular_function
686	116	GO:0031640	killing of cells of another organism	biological_process
687	117	GO:0005576	extracellular region	cellular_component
688	117	GO:0090729	toxin activity	molecular_function
689	118	GO:0005576	extracellular region	cellular_component
690	118	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
691	118	GO:0099106	ion channel regulator activity	molecular_function
692	118	GO:0090729	toxin activity	molecular_function
693	119	GO:0005576	extracellular region	cellular_component
694	119	GO:0004623	A2-type glycerophospholipase activity	molecular_function
695	119	GO:0005509	calcium ion binding	molecular_function
696	119	GO:0005543	phospholipid binding	molecular_function
697	119	GO:0005102	signaling receptor binding	molecular_function
698	119	GO:0090729	toxin activity	molecular_function
699	119	GO:0050482	arachidonate secretion	biological_process
700	119	GO:0006633	fatty acid biosynthetic process	biological_process
701	119	GO:0016042	lipid catabolic process	biological_process
702	119	GO:0006644	phospholipid metabolic process	biological_process
703	119	GO:0048146	positive regulation of fibroblast proliferation	biological_process
704	120	GO:0005576	extracellular region	cellular_component
705	120	GO:0090729	toxin activity	molecular_function
706	121	GO:0005576	extracellular region	cellular_component
707	121	GO:0090729	toxin activity	molecular_function
708	122	GO:0005576	extracellular region	cellular_component
709	122	GO:0004623	A2-type glycerophospholipase activity	molecular_function
710	122	GO:0005509	calcium ion binding	molecular_function
711	122	GO:0005543	phospholipid binding	molecular_function
712	122	GO:0090729	toxin activity	molecular_function
713	122	GO:0050482	arachidonate secretion	biological_process
714	122	GO:0016042	lipid catabolic process	biological_process
715	122	GO:0042130	negative regulation of T cell proliferation	biological_process
716	122	GO:0006644	phospholipid metabolic process	biological_process
717	123	GO:0005576	extracellular region	cellular_component
718	123	GO:0106329	L-phenylalaine oxidase activity	molecular_function
719	123	GO:0090729	toxin activity	molecular_function
720	123	GO:0009063	amino acid catabolic process	biological_process
721	123	GO:0006915	apoptotic process	biological_process
722	123	GO:0042742	defense response to bacterium	biological_process
723	123	GO:0031640	killing of cells of another organism	biological_process
724	124	GO:0005576	extracellular region	cellular_component
725	124	GO:0004623	A2-type glycerophospholipase activity	molecular_function
726	124	GO:0005509	calcium ion binding	molecular_function
727	124	GO:0005543	phospholipid binding	molecular_function
728	124	GO:0090729	toxin activity	molecular_function
729	124	GO:0050482	arachidonate secretion	biological_process
730	124	GO:0016042	lipid catabolic process	biological_process
731	124	GO:0042130	negative regulation of T cell proliferation	biological_process
732	124	GO:0006644	phospholipid metabolic process	biological_process
733	125	GO:0005615	extracellular space	cellular_component
734	125	GO:0005246	calcium channel regulator activity	molecular_function
735	125	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
736	125	GO:0090729	toxin activity	molecular_function
737	126	GO:0005576	extracellular region	cellular_component
738	126	GO:0090729	toxin activity	molecular_function
739	127	GO:0005576	extracellular region	cellular_component
740	127	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
741	127	GO:0099106	ion channel regulator activity	molecular_function
742	127	GO:0090729	toxin activity	molecular_function
743	128	GO:0005576	extracellular region	cellular_component
744	128	GO:0004623	A2-type glycerophospholipase activity	molecular_function
745	128	GO:0005509	calcium ion binding	molecular_function
746	128	GO:0005543	phospholipid binding	molecular_function
747	128	GO:0090729	toxin activity	molecular_function
748	128	GO:0050482	arachidonate secretion	biological_process
749	128	GO:0016042	lipid catabolic process	biological_process
750	128	GO:0042130	negative regulation of T cell proliferation	biological_process
751	128	GO:0006644	phospholipid metabolic process	biological_process
752	129	GO:0005576	extracellular region	cellular_component
753	129	GO:0004623	A2-type glycerophospholipase activity	molecular_function
754	129	GO:0005509	calcium ion binding	molecular_function
755	129	GO:0005543	phospholipid binding	molecular_function
756	129	GO:0090729	toxin activity	molecular_function
757	129	GO:0050482	arachidonate secretion	biological_process
758	129	GO:0016042	lipid catabolic process	biological_process
759	129	GO:0042130	negative regulation of T cell proliferation	biological_process
760	129	GO:0006644	phospholipid metabolic process	biological_process
761	130	GO:0005576	extracellular region	cellular_component
762	130	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
763	130	GO:0099106	ion channel regulator activity	molecular_function
764	130	GO:0090729	toxin activity	molecular_function
765	131	GO:0005576	extracellular region	cellular_component
766	131	GO:0004623	A2-type glycerophospholipase activity	molecular_function
767	131	GO:0005509	calcium ion binding	molecular_function
768	131	GO:0042802	identical protein binding	molecular_function
769	131	GO:0005543	phospholipid binding	molecular_function
770	131	GO:0090729	toxin activity	molecular_function
771	131	GO:0050482	arachidonate secretion	biological_process
772	131	GO:0016042	lipid catabolic process	biological_process
773	131	GO:0042130	negative regulation of T cell proliferation	biological_process
774	131	GO:0006644	phospholipid metabolic process	biological_process
775	132	GO:0005576	extracellular region	cellular_component
776	132	GO:0090729	toxin activity	molecular_function
777	133	GO:0005576	extracellular region	cellular_component
778	133	GO:0004623	A2-type glycerophospholipase activity	molecular_function
779	133	GO:0005509	calcium ion binding	molecular_function
780	133	GO:0005543	phospholipid binding	molecular_function
781	133	GO:0090729	toxin activity	molecular_function
782	133	GO:0050482	arachidonate secretion	biological_process
783	133	GO:0031640	killing of cells of another organism	biological_process
784	133	GO:0016042	lipid catabolic process	biological_process
785	133	GO:0042130	negative regulation of T cell proliferation	biological_process
786	133	GO:0006644	phospholipid metabolic process	biological_process
787	134	GO:0005576	extracellular region	cellular_component
788	134	GO:0005179	hormone activity	molecular_function
789	134	GO:0090729	toxin activity	molecular_function
790	134	GO:0008217	regulation of blood pressure	biological_process
791	134	GO:0042311	vasodilation	biological_process
792	135	GO:0005576	extracellular region	cellular_component
793	135	GO:0090729	toxin activity	molecular_function
794	136	GO:0005576	extracellular region	cellular_component
795	136	GO:0090729	toxin activity	molecular_function
796	136	GO:0001525	angiogenesis	biological_process
797	136	GO:0030154	cell differentiation	biological_process
798	137	GO:0005576	extracellular region	cellular_component
799	137	GO:0005886	plasma membrane	cellular_component
800	137	GO:0046872	metal ion binding	molecular_function
801	137	GO:0004222	metalloendopeptidase activity	molecular_function
802	137	GO:0090729	toxin activity	molecular_function
803	137	GO:0006935	chemotaxis	biological_process
804	137	GO:0006508	proteolysis	biological_process
805	138	GO:0005576	extracellular region	cellular_component
806	138	GO:0030246	carbohydrate binding	molecular_function
807	138	GO:0046872	metal ion binding	molecular_function
808	138	GO:0030308	negative regulation of cell growth	biological_process
809	139	GO:0005576	extracellular region	cellular_component
810	139	GO:0090729	toxin activity	molecular_function
811	140	GO:0005576	extracellular region	cellular_component
812	140	GO:0004623	A2-type glycerophospholipase activity	molecular_function
813	140	GO:0005509	calcium ion binding	molecular_function
814	140	GO:0005543	phospholipid binding	molecular_function
815	140	GO:0090729	toxin activity	molecular_function
816	140	GO:0050482	arachidonate secretion	biological_process
817	140	GO:0016042	lipid catabolic process	biological_process
818	140	GO:0042130	negative regulation of T cell proliferation	biological_process
819	140	GO:0006644	phospholipid metabolic process	biological_process
820	141	GO:0005576	extracellular region	cellular_component
821	141	GO:0005886	plasma membrane	cellular_component
822	141	GO:0004222	metalloendopeptidase activity	molecular_function
823	141	GO:0090729	toxin activity	molecular_function
824	141	GO:0008270	zinc ion binding	molecular_function
825	141	GO:0042730	fibrinolysis	biological_process
826	141	GO:0006508	proteolysis	biological_process
827	142	GO:0005576	extracellular region	cellular_component
828	142	GO:0090729	toxin activity	molecular_function
829	143	GO:0005576	extracellular region	cellular_component
830	143	GO:0005886	plasma membrane	cellular_component
831	143	GO:0046872	metal ion binding	molecular_function
832	143	GO:0004222	metalloendopeptidase activity	molecular_function
833	143	GO:0090729	toxin activity	molecular_function
834	143	GO:0006508	proteolysis	biological_process
835	144	GO:0005576	extracellular region	cellular_component
836	144	GO:0004623	A2-type glycerophospholipase activity	molecular_function
837	144	GO:0005509	calcium ion binding	molecular_function
838	144	GO:0005543	phospholipid binding	molecular_function
839	144	GO:0090729	toxin activity	molecular_function
840	144	GO:0050482	arachidonate secretion	biological_process
841	144	GO:0016042	lipid catabolic process	biological_process
842	144	GO:0042130	negative regulation of T cell proliferation	biological_process
843	144	GO:0006644	phospholipid metabolic process	biological_process
844	145	GO:0005576	extracellular region	cellular_component
845	145	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
846	145	GO:0099106	ion channel regulator activity	molecular_function
847	145	GO:0090729	toxin activity	molecular_function
848	146	GO:0005576	extracellular region	cellular_component
849	146	GO:0005886	plasma membrane	cellular_component
850	146	GO:0046872	metal ion binding	molecular_function
851	146	GO:0004222	metalloendopeptidase activity	molecular_function
852	146	GO:0090729	toxin activity	molecular_function
853	146	GO:0006915	apoptotic process	biological_process
854	146	GO:0006935	chemotaxis	biological_process
855	146	GO:0006508	proteolysis	biological_process
856	147	GO:0005576	extracellular region	cellular_component
857	147	GO:0004623	A2-type glycerophospholipase activity	molecular_function
858	147	GO:0005509	calcium ion binding	molecular_function
859	147	GO:0005543	phospholipid binding	molecular_function
860	147	GO:0090729	toxin activity	molecular_function
861	147	GO:0050482	arachidonate secretion	biological_process
862	147	GO:0016042	lipid catabolic process	biological_process
863	147	GO:0042130	negative regulation of T cell proliferation	biological_process
864	147	GO:0006644	phospholipid metabolic process	biological_process
865	148	GO:0005576	extracellular region	cellular_component
866	148	GO:0030141	secretory granule	cellular_component
867	148	GO:0004252	serine-type endopeptidase activity	molecular_function
868	148	GO:0090729	toxin activity	molecular_function
869	148	GO:0006508	proteolysis	biological_process
870	149	GO:0005576	extracellular region	cellular_component
871	149	GO:0004623	A2-type glycerophospholipase activity	molecular_function
872	149	GO:0005509	calcium ion binding	molecular_function
873	149	GO:0005543	phospholipid binding	molecular_function
874	149	GO:0005102	signaling receptor binding	molecular_function
875	149	GO:0090729	toxin activity	molecular_function
876	149	GO:0050482	arachidonate secretion	biological_process
877	149	GO:0006633	fatty acid biosynthetic process	biological_process
878	149	GO:0016042	lipid catabolic process	biological_process
879	149	GO:0006644	phospholipid metabolic process	biological_process
880	149	GO:0048146	positive regulation of fibroblast proliferation	biological_process
881	150	GO:0005615	extracellular space	cellular_component
882	150	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
883	150	GO:0008200	ion channel inhibitor activity	molecular_function
884	150	GO:0090729	toxin activity	molecular_function
885	150	GO:0044509	venom-mediated perturbation of signal transduction	biological_process
886	151	GO:0005576	extracellular region	cellular_component
887	151	GO:0005615	extracellular space	cellular_component
888	151	GO:0032991	protein-containing complex	cellular_component
889	151	GO:0005509	calcium ion binding	molecular_function
890	151	GO:0016504	peptidase activator activity	molecular_function
891	151	GO:0004252	serine-type endopeptidase activity	molecular_function
892	151	GO:0090729	toxin activity	molecular_function
893	151	GO:0007596	blood coagulation	biological_process
894	151	GO:0006508	proteolysis	biological_process
895	151	GO:0044469	venom-mediated blood coagulation	biological_process
896	152	GO:0005576	extracellular region	cellular_component
897	152	GO:0090729	toxin activity	molecular_function
898	153	GO:0005576	extracellular region	cellular_component
899	153	GO:0004623	A2-type glycerophospholipase activity	molecular_function
900	153	GO:0005509	calcium ion binding	molecular_function
901	153	GO:0005543	phospholipid binding	molecular_function
902	153	GO:0050482	arachidonate secretion	biological_process
903	153	GO:0016042	lipid catabolic process	biological_process
904	153	GO:0006644	phospholipid metabolic process	biological_process
905	154	GO:0005576	extracellular region	cellular_component
906	154	GO:0004623	A2-type glycerophospholipase activity	molecular_function
907	154	GO:0005509	calcium ion binding	molecular_function
908	154	GO:0005543	phospholipid binding	molecular_function
909	154	GO:0005102	signaling receptor binding	molecular_function
910	154	GO:0050482	arachidonate secretion	biological_process
911	154	GO:0006633	fatty acid biosynthetic process	biological_process
912	154	GO:0016042	lipid catabolic process	biological_process
913	154	GO:0006644	phospholipid metabolic process	biological_process
914	154	GO:0048146	positive regulation of fibroblast proliferation	biological_process
915	155	GO:0005576	extracellular region	cellular_component
916	155	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
917	155	GO:0090729	toxin activity	molecular_function
918	156	GO:0005576	extracellular region	cellular_component
919	156	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
920	156	GO:0099106	ion channel regulator activity	molecular_function
921	156	GO:0090729	toxin activity	molecular_function
922	157	GO:0005576	extracellular region	cellular_component
923	157	GO:0090729	toxin activity	molecular_function
924	158	GO:0005576	extracellular region	cellular_component
925	158	GO:0004623	A2-type glycerophospholipase activity	molecular_function
926	158	GO:0005509	calcium ion binding	molecular_function
927	158	GO:0005543	phospholipid binding	molecular_function
928	158	GO:0090729	toxin activity	molecular_function
929	158	GO:0050482	arachidonate secretion	biological_process
930	158	GO:0016042	lipid catabolic process	biological_process
931	158	GO:0042130	negative regulation of T cell proliferation	biological_process
932	158	GO:0006644	phospholipid metabolic process	biological_process
933	159	GO:0005576	extracellular region	cellular_component
934	159	GO:0004623	A2-type glycerophospholipase activity	molecular_function
935	159	GO:0005509	calcium ion binding	molecular_function
936	159	GO:0005543	phospholipid binding	molecular_function
937	159	GO:0090729	toxin activity	molecular_function
938	159	GO:0050482	arachidonate secretion	biological_process
939	159	GO:0016042	lipid catabolic process	biological_process
940	159	GO:0006644	phospholipid metabolic process	biological_process
941	160	GO:0005576	extracellular region	cellular_component
942	160	GO:0004623	A2-type glycerophospholipase activity	molecular_function
943	160	GO:0005509	calcium ion binding	molecular_function
944	160	GO:0005543	phospholipid binding	molecular_function
945	160	GO:0090729	toxin activity	molecular_function
946	160	GO:0050482	arachidonate secretion	biological_process
947	160	GO:0016042	lipid catabolic process	biological_process
948	160	GO:0006644	phospholipid metabolic process	biological_process
949	161	GO:0005576	extracellular region	cellular_component
950	161	GO:0004623	A2-type glycerophospholipase activity	molecular_function
951	161	GO:0005509	calcium ion binding	molecular_function
952	161	GO:0005543	phospholipid binding	molecular_function
953	161	GO:0090729	toxin activity	molecular_function
954	161	GO:0050482	arachidonate secretion	biological_process
955	161	GO:0016042	lipid catabolic process	biological_process
956	161	GO:0006644	phospholipid metabolic process	biological_process
957	162	GO:0005576	extracellular region	cellular_component
958	162	GO:0001716	L-amino-acid oxidase activity	molecular_function
959	162	GO:0090729	toxin activity	molecular_function
960	162	GO:0009063	amino acid catabolic process	biological_process
961	162	GO:0006915	apoptotic process	biological_process
962	162	GO:0042742	defense response to bacterium	biological_process
963	162	GO:0031640	killing of cells of another organism	biological_process
964	163	GO:0005576	extracellular region	cellular_component
965	163	GO:0004623	A2-type glycerophospholipase activity	molecular_function
966	163	GO:0005509	calcium ion binding	molecular_function
967	163	GO:0005543	phospholipid binding	molecular_function
968	163	GO:0005102	signaling receptor binding	molecular_function
969	163	GO:0090729	toxin activity	molecular_function
970	163	GO:0050482	arachidonate secretion	biological_process
971	163	GO:0006633	fatty acid biosynthetic process	biological_process
972	163	GO:0016042	lipid catabolic process	biological_process
973	163	GO:0006644	phospholipid metabolic process	biological_process
974	163	GO:0048146	positive regulation of fibroblast proliferation	biological_process
975	164	GO:0005576	extracellular region	cellular_component
976	164	GO:0106329	L-phenylalaine oxidase activity	molecular_function
977	164	GO:0000166	nucleotide binding	molecular_function
978	164	GO:0090729	toxin activity	molecular_function
979	164	GO:0009063	amino acid catabolic process	biological_process
980	164	GO:0006915	apoptotic process	biological_process
981	164	GO:0050829	defense response to Gram-negative bacterium	biological_process
982	164	GO:0050830	defense response to Gram-positive bacterium	biological_process
983	164	GO:0031640	killing of cells of another organism	biological_process
984	165	GO:0005576	extracellular region	cellular_component
985	165	GO:0005179	hormone activity	molecular_function
986	165	GO:0090729	toxin activity	molecular_function
987	165	GO:0008217	regulation of blood pressure	biological_process
988	166	GO:0005576	extracellular region	cellular_component
989	166	GO:0004623	A2-type glycerophospholipase activity	molecular_function
990	166	GO:0005509	calcium ion binding	molecular_function
991	166	GO:0005543	phospholipid binding	molecular_function
992	166	GO:0090729	toxin activity	molecular_function
993	166	GO:0050482	arachidonate secretion	biological_process
994	166	GO:0016042	lipid catabolic process	biological_process
995	166	GO:0042130	negative regulation of T cell proliferation	biological_process
996	166	GO:0006644	phospholipid metabolic process	biological_process
997	167	GO:0005576	extracellular region	cellular_component
998	167	GO:0030141	secretory granule	cellular_component
999	167	GO:0004252	serine-type endopeptidase activity	molecular_function
1000	167	GO:0090729	toxin activity	molecular_function
1001	167	GO:0006508	proteolysis	biological_process
1002	168	GO:0005576	extracellular region	cellular_component
1003	168	GO:0005246	calcium channel regulator activity	molecular_function
1004	168	GO:0015459	potassium channel regulator activity	molecular_function
1005	168	GO:0090729	toxin activity	molecular_function
1006	168	GO:0006952	defense response	biological_process
1007	169	GO:0005576	extracellular region	cellular_component
1008	169	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
1009	169	GO:0099106	ion channel regulator activity	molecular_function
1010	169	GO:0090729	toxin activity	molecular_function
1011	170	GO:0005576	extracellular region	cellular_component
1012	170	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1013	170	GO:0005509	calcium ion binding	molecular_function
1014	170	GO:0019834	phospholipase A2 inhibitor activity	molecular_function
1015	170	GO:0005543	phospholipid binding	molecular_function
1016	170	GO:0090729	toxin activity	molecular_function
1017	170	GO:0050482	arachidonate secretion	biological_process
1018	170	GO:0016042	lipid catabolic process	biological_process
1019	170	GO:0042130	negative regulation of T cell proliferation	biological_process
1020	170	GO:0006644	phospholipid metabolic process	biological_process
1021	171	GO:0005576	extracellular region	cellular_component
1022	171	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1023	171	GO:0005509	calcium ion binding	molecular_function
1024	171	GO:0005543	phospholipid binding	molecular_function
1025	171	GO:0090729	toxin activity	molecular_function
1026	171	GO:0050482	arachidonate secretion	biological_process
1027	171	GO:0016042	lipid catabolic process	biological_process
1028	171	GO:0042130	negative regulation of T cell proliferation	biological_process
1029	171	GO:0006644	phospholipid metabolic process	biological_process
1030	172	GO:0005576	extracellular region	cellular_component
1031	172	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1032	172	GO:0005509	calcium ion binding	molecular_function
1033	172	GO:0005543	phospholipid binding	molecular_function
1034	172	GO:0090729	toxin activity	molecular_function
1035	172	GO:0050482	arachidonate secretion	biological_process
1036	172	GO:0006954	inflammatory response	biological_process
1037	172	GO:0016042	lipid catabolic process	biological_process
1038	172	GO:0042130	negative regulation of T cell proliferation	biological_process
1039	172	GO:0006644	phospholipid metabolic process	biological_process
1040	173	GO:0005576	extracellular region	cellular_component
1041	173	GO:0090729	toxin activity	molecular_function
1042	174	GO:0005576	extracellular region	cellular_component
1043	174	GO:0005886	plasma membrane	cellular_component
1044	174	GO:0090729	toxin activity	molecular_function
1045	174	GO:0007155	cell adhesion	biological_process
1046	174	GO:0030195	negative regulation of blood coagulation	biological_process
1047	175	GO:0005576	extracellular region	cellular_component
1048	175	GO:0099106	ion channel regulator activity	molecular_function
1049	175	GO:0046872	metal ion binding	molecular_function
1050	175	GO:0090729	toxin activity	molecular_function
1051	175	GO:0006952	defense response	biological_process
1052	176	GO:0005576	extracellular region	cellular_component
1053	176	GO:0099106	ion channel regulator activity	molecular_function
1054	176	GO:0046872	metal ion binding	molecular_function
1055	176	GO:0090729	toxin activity	molecular_function
1056	176	GO:0006952	defense response	biological_process
1057	177	GO:0005576	extracellular region	cellular_component
1058	177	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1059	177	GO:0005509	calcium ion binding	molecular_function
1060	177	GO:0005543	phospholipid binding	molecular_function
1061	177	GO:0090729	toxin activity	molecular_function
1062	177	GO:0050482	arachidonate secretion	biological_process
1063	177	GO:0042742	defense response to bacterium	biological_process
1064	177	GO:0016042	lipid catabolic process	biological_process
1065	177	GO:0042130	negative regulation of T cell proliferation	biological_process
1066	177	GO:0006644	phospholipid metabolic process	biological_process
1067	177	GO:0008217	regulation of blood pressure	biological_process
1068	178	GO:0005576	extracellular region	cellular_component
1069	178	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
1070	178	GO:0099106	ion channel regulator activity	molecular_function
1071	178	GO:0090729	toxin activity	molecular_function
1072	179	GO:0005576	extracellular region	cellular_component
1073	179	GO:0005246	calcium channel regulator activity	molecular_function
1074	179	GO:0090729	toxin activity	molecular_function
1075	179	GO:0006952	defense response	biological_process
1076	180	GO:0005576	extracellular region	cellular_component
1077	180	GO:0048019	receptor antagonist activity	molecular_function
1078	180	GO:0090729	toxin activity	molecular_function
1079	181	GO:0005576	extracellular region	cellular_component
1080	181	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1081	181	GO:0005509	calcium ion binding	molecular_function
1082	181	GO:0008201	heparin binding	molecular_function
1083	181	GO:0005543	phospholipid binding	molecular_function
1084	181	GO:0090729	toxin activity	molecular_function
1085	181	GO:0050482	arachidonate secretion	biological_process
1086	181	GO:0042742	defense response to bacterium	biological_process
1087	181	GO:0016042	lipid catabolic process	biological_process
1088	181	GO:0042130	negative regulation of T cell proliferation	biological_process
1089	181	GO:0006644	phospholipid metabolic process	biological_process
1090	182	GO:0005576	extracellular region	cellular_component
1091	182	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
1092	182	GO:0099106	ion channel regulator activity	molecular_function
1093	182	GO:0090729	toxin activity	molecular_function
1094	183	GO:0005615	extracellular space	cellular_component
1095	183	GO:0004867	serine-type endopeptidase inhibitor activity	molecular_function
1096	183	GO:0090729	toxin activity	molecular_function
1097	183	GO:0044469	venom-mediated blood coagulation	biological_process
1098	184	GO:0005576	extracellular region	cellular_component
1099	184	GO:0005886	plasma membrane	cellular_component
1100	184	GO:0046872	metal ion binding	molecular_function
1101	184	GO:0004222	metalloendopeptidase activity	molecular_function
1102	184	GO:0090729	toxin activity	molecular_function
1103	184	GO:0006508	proteolysis	biological_process
1104	185	GO:0005576	extracellular region	cellular_component
1105	185	GO:0030141	secretory granule	cellular_component
1106	185	GO:0004252	serine-type endopeptidase activity	molecular_function
1107	185	GO:0090729	toxin activity	molecular_function
1108	185	GO:0006508	proteolysis	biological_process
1109	186	GO:0005576	extracellular region	cellular_component
1110	186	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1111	186	GO:0005509	calcium ion binding	molecular_function
1112	186	GO:0005543	phospholipid binding	molecular_function
1113	186	GO:0005102	signaling receptor binding	molecular_function
1114	186	GO:0090729	toxin activity	molecular_function
1115	186	GO:0050482	arachidonate secretion	biological_process
1116	186	GO:0006633	fatty acid biosynthetic process	biological_process
1117	186	GO:0016042	lipid catabolic process	biological_process
1118	186	GO:0006644	phospholipid metabolic process	biological_process
1119	186	GO:0048146	positive regulation of fibroblast proliferation	biological_process
1120	187	GO:0005576	extracellular region	cellular_component
1121	187	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1122	187	GO:0005509	calcium ion binding	molecular_function
1123	187	GO:0005543	phospholipid binding	molecular_function
1124	187	GO:0090729	toxin activity	molecular_function
1125	187	GO:0050482	arachidonate secretion	biological_process
1126	187	GO:0016042	lipid catabolic process	biological_process
1127	187	GO:0006644	phospholipid metabolic process	biological_process
1128	188	GO:0005576	extracellular region	cellular_component
1129	188	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1130	188	GO:0005509	calcium ion binding	molecular_function
1131	188	GO:0005543	phospholipid binding	molecular_function
1132	188	GO:0090729	toxin activity	molecular_function
1133	188	GO:0050482	arachidonate secretion	biological_process
1134	188	GO:0042742	defense response to bacterium	biological_process
1135	188	GO:0050832	defense response to fungus	biological_process
1136	188	GO:0031640	killing of cells of another organism	biological_process
1137	188	GO:0016042	lipid catabolic process	biological_process
1138	188	GO:0042130	negative regulation of T cell proliferation	biological_process
1139	188	GO:0006644	phospholipid metabolic process	biological_process
1140	189	GO:0005576	extracellular region	cellular_component
1141	189	GO:0030141	secretory granule	cellular_component
1142	189	GO:0004252	serine-type endopeptidase activity	molecular_function
1143	189	GO:0090729	toxin activity	molecular_function
1144	189	GO:0006508	proteolysis	biological_process
1145	190	GO:0005576	extracellular region	cellular_component
1146	190	GO:0004623	A2-type glycerophospholipase activity	molecular_function
1147	190	GO:0005509	calcium ion binding	molecular_function
1148	190	GO:0005543	phospholipid binding	molecular_function
1149	190	GO:0090729	toxin activity	molecular_function
1150	190	GO:0050482	arachidonate secretion	biological_process
1151	190	GO:0042742	defense response to bacterium	biological_process
1152	190	GO:0016042	lipid catabolic process	biological_process
1153	190	GO:0042130	negative regulation of T cell proliferation	biological_process
1154	190	GO:0006644	phospholipid metabolic process	biological_process
1155	191	GO:0005576	extracellular region	cellular_component
1156	191	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
1157	191	GO:0099106	ion channel regulator activity	molecular_function
1158	191	GO:0090729	toxin activity	molecular_function
1159	192	GO:0005576	extracellular region	cellular_component
1160	192	GO:0005886	plasma membrane	cellular_component
1161	192	GO:0005509	calcium ion binding	molecular_function
1162	192	GO:0004222	metalloendopeptidase activity	molecular_function
1163	192	GO:0090729	toxin activity	molecular_function
1164	192	GO:0008270	zinc ion binding	molecular_function
1165	192	GO:0006508	proteolysis	biological_process
1166	192	GO:0044358	venom-mediated hemorrhage	biological_process
1167	193	GO:0005576	extracellular region	cellular_component
1168	193	GO:0090729	toxin activity	molecular_function
1169	194	GO:0005576	extracellular region	cellular_component
1170	194	GO:0030550	acetylcholine receptor inhibitor activity	molecular_function
1171	194	GO:0046872	metal ion binding	molecular_function
1172	194	GO:0090729	toxin activity	molecular_function
1173	195	GO:0005576	extracellular region	cellular_component
1174	195	GO:0046872	metal ion binding	molecular_function
1175	195	GO:0004222	metalloendopeptidase activity	molecular_function
1176	195	GO:0006508	proteolysis	biological_process
\.


--
-- Data for Name: properties; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.properties (id, protein_id, molecular_weight, isoelectric_point, charge, gravy, instability_index, aliphatic_index, aromaticity, extinction_coefficient) FROM stdin;
1	1	6377.24	9.5865	7.7826	-0.5719	48.6949	27.3684	0.157895	4470
2	2	6364.39	8.9045	4.494	-0.2877	59.6632	64.9123	0.052632	8480
3	3	11937.6	7.3833	0.3974	-0.2202	25.8028	66.2385	0.073394	16960
4	4	12235.98	8.4574	3.4725	-0.4216	15.6919	54.5045	0.09009	18450
5	5	13187.63	4.8965	-3.2867	-0.3857	26.142	49.3277	0.134454	29910
6	6	10182.87	9.0821	6.4996	-0.212	30.3913	70.8696	0.065217	13980
7	7	9893.25	7.4932	0.5148	-0.3663	36.3151	66.7442	0.116279	15930
8	30	8851.44	9.5707	8.4854	-0.0722	55.9634	87.7215	0.113924	16960
9	8	57962.53	8.6691	6.7124	-0.3389	38.2217	82.9389	0.116371	74720
10	9	6844.43	9.478	9.7601	-0.1787	68.6951	78.1967	0.032787	1490
11	10	8002.2	9.0151	6.6629	-0.6014	35.6056	39.3056	0.083333	6990
12	11	7445.63	8.4817	2.7746	-0.2554	31.26	67.5385	0.107692	9970
13	12	7667.58	9.042	4.9545	-0.9588	51.8575	33.0882	0.117647	5960
14	13	14258.3	8.8359	7.7983	-0.5516	50.5232	44.8361	0.163934	32890
15	14	9497.81	6.2265	-1.3007	0.1155	60.2073	71.9048	0.142857	5960
16	15	16793.18	7.4015	0.6205	-0.1745	19.4343	76.5772	0.080537	14440
17	16	26386.85	6.407	-1.7164	-0.3378	51.0038	75	0.084034	36440
18	17	13690.89	9.1127	11.4908	-0.6967	18.5488	57.2727	0.090909	17420
19	18	15614.12	8.7104	6.451	-0.3442	33.2312	61.4493	0.115942	29910
20	19	13926.59	4.8154	-5.5735	-0.55	31.6476	44.8387	0.120968	26930
21	20	15777.31	8.8161	7.5424	-0.4609	30.6558	63.5507	0.101449	26930
22	21	16013.01	6.0309	-1.4693	-0.2075	33.2226	62.2603	0.109589	29910
23	22	13593.33	7.9394	1.8844	-0.6286	45.0286	43.5294	0.142857	25900
24	23	13676.38	8.1912	2.8854	-0.7202	50.384	42.6891	0.134454	25900
25	24	16008.21	5.6586	-4.1939	-0.1366	42.2572	70	0.089655	15930
26	25	16219.49	7.4503	0.8054	-0.183	21.0796	71.7687	0.095238	20400
27	26	15346.36	4.6815	-7.4426	-0.158	38.5406	69.2754	0.115942	33920
28	27	15530.82	8.3253	3.5355	-0.2993	17.1943	62.1739	0.115942	20400
29	28	7155.29	9.9269	10.7862	-1.02	55.1152	47.1667	0.116667	9970
30	29	7071.09	9.6939	8.7895	-1.1593	68.2595	41.3559	0.118644	9970
31	31	9568.04	9.0147	5.6855	-0.3682	33.7636	72.2353	0.082353	5960
32	32	27338.57	10.9458	18.8055	-0.2586	49.9156	82.7376	0.034221	38500
33	33	9551.01	6.5012	-0.5158	0.0954	23.7874	77.2414	0.08046	16960
34	34	8031.15	7.632	0.7522	-0.4781	35.6356	50.8219	0.068493	15470
35	35	8053.16	8.561	3.3842	-0.6301	25.1027	37.3973	0.082192	13980
36	36	7831.01	8.5995	3.7489	-0.2873	18.7268	53.5211	0.070423	6990
37	37	9566.16	8.0209	1.4809	0.2437	46.9667	89.5402	0.057471	2980
38	38	7026.12	9.1818	6.8557	-0.7683	37.2617	35.8333	0.1	11460
39	39	6914.81	9.018	5.943	-1.005	38.7433	37.3333	0.083333	11460
40	40	6794.7	8.7114	3.8589	-0.9623	49.3951	41.4754	0.032787	6990
41	41	6884.7	8.7212	3.8599	-1.0951	45.2246	35.082	0.04918	12490
42	42	6636.15	9.3853	8.7583	0.2017	36.93	84.3333	0.066667	2980
43	43	9041.03	9.1651	7.4016	0.5346	30.4433	109.2593	0.074074	5960
44	44	9084.06	9.2819	8.4016	0.4321	31.4915	104.4444	0.074074	5960
45	45	6745.19	9.3849	8.6711	0.005	34.8717	84.3333	0.066667	4470
46	46	6717.14	9.3849	8.6711	-0.035	42.195	81.1667	0.066667	4470
47	47	6821.26	9.0043	5.6761	0.0183	37.455	84.3333	0.066667	4470
48	48	6715.23	9.4776	9.6718	-0.0467	36.98	81.1667	0.05	4470
49	144	15554.76	8.9171	8.5258	-0.2362	26.7587	61.4493	0.130435	28420
50	49	6826.39	9.5351	9.671	-0.1183	41.445	69.8333	0.066667	8480
51	50	6827.38	9.4098	8.6721	-0.1183	38.5883	69.8333	0.066667	8480
52	51	12965.74	8.7396	6.7039	-0.5602	28.3449	44.7458	0.110169	21430
53	52	13638.93	4.4397	-9.1845	-0.4648	34.2246	52.0492	0.122951	20400
54	53	13961.11	8.8858	8.5836	-0.7455	25.105	54.0496	0.099174	22920
55	54	6810.32	9.3849	8.6711	0.105	52.6385	81	0.083333	4470
56	55	15273	4.2105	-12.5247	-0.2449	33.2986	57.971	0.115942	25900
57	152	7127.08	7.6789	1.0177	-0.6219	22.3484	47.1875	0.046875	2980
58	56	25105.62	8.4498	4.0626	-0.1238	39.1195	88.2684	0.069264	32430
59	57	6806.75	8.6923	3.4943	-0.7541	51.4197	36.7213	0.065574	5960
60	58	6757.68	8.702	3.4953	-0.7902	51.4197	36.7213	0.04918	4470
61	59	6794.57	7.4625	0.5399	-0.7113	7.6855	42.4194	0.048387	2980
62	60	6960.75	7.6423	0.7533	-0.8175	25.7746	37.1429	0.063492	4470
63	61	14167.14	8.7448	6.7994	-0.5639	52.4978	44.0164	0.155738	31400
64	62	13312.92	5.2625	-4.0967	-0.3941	45.0347	55.4237	0.101695	14440
65	63	54747.1	7.713	1.7269	-0.5105	37.1614	74.1736	0.11157	64750
66	153	13500.88	4.8267	-3.5855	-0.4168	42.2272	48.48	0.096	21430
67	64	15522.2	9.1049	11.4417	-0.3246	32.45	66.3768	0.101449	29910
68	65	8853.41	8.7909	4.6717	-0.0462	43.3308	83.5897	0.064103	4470
69	66	6546.55	8.897	4.9433	-0.6246	56.7	44.386	0.070175	1490
70	67	9100.72	8.5416	3.2985	0.0833	25.1988	83.4524	0.059524	8480
71	68	22545.22	7.2669	0.5416	-0.3705	39.9056	77.95	0.08	25440
72	69	15497.75	7.8579	1.5393	-0.2841	21.4986	65	0.108696	20400
73	70	13973.69	4.8154	-5.5735	-0.4968	29.7032	45.6452	0.129032	26930
74	154	13857.4	6.4649	-0.6063	-0.5104	37.0432	43.04	0.112	22920
75	71	13827.66	9.0333	9.789	-0.4959	24.3811	48.7705	0.139344	22920
76	72	13868.45	5.4328	-2.2744	-0.6631	52.4642	42.377	0.131148	14900
77	73	46844.35	4.9588	-24.2584	-0.4336	38.4942	88.285	0.074879	43320
78	74	13345.75	4.9256	-3.2856	-0.5101	27.1655	47.6471	0.134454	29910
79	75	20363.82	6.1603	-2.7646	-0.6441	31.1882	52.957	0.048387	10430
80	76	9003.94	5.1365	-2.5809	-0.7807	47.2229	31.8072	0.060241	13980
81	77	15636.11	8.8675	8.6202	-0.3645	35.5363	64.2754	0.101449	17420
82	78	9374.88	7.4715	0.5022	0.0953	29.6047	88.2558	0.05814	9970
83	79	54513.28	5.8341	-10.2637	-0.4499	43.4812	79.1097	0.078675	54780
84	80	28823.06	9.0085	9.2726	-0.1546	51.1858	89.9615	0.069231	39420
85	81	23014.25	8.6174	4.3092	-0.4318	26.1746	84.8259	0.074627	22920
86	82	15751.35	8.7201	6.4569	-0.329	38.9384	63.6232	0.115942	25900
87	83	7575.53	7.5819	0.6518	-0.7	54.0171	36.4286	0.042857	5500
88	84	16291.2	5.5463	-3.9599	-0.783	25.2	57.7778	0.162963	50420
89	85	7044.18	9.0322	5.7714	-0.685	36.1083	42.3333	0.1	11460
90	86	15968.38	8.7355	6.457	-0.3225	48.8625	60.0725	0.144928	36900
91	87	15509.14	9.097	11.4463	-0.4131	22.8854	71.8978	0.094891	25900
92	88	7294.17	9.218	5.8728	-0.7323	41.5325	43.6923	0.123077	5960
93	89	7832.98	8.1055	1.7512	-0.2873	22.2507	53.5211	0.070423	6990
94	90	4192.65	8.137	0.9917	-0.7842	43.6658	61.5789	0.052632	1490
95	91	6753.62	6.7091	-0.2251	-0.7186	59.039	39.661	0.101695	9970
96	92	54005.44	5.6019	-16.8247	-0.4427	42.4197	73.8075	0.089958	57760
97	93	15421.15	4.507	-10.3625	-0.1841	28.9928	66.3768	0.115942	25900
98	94	23075.3	8.776	4.1647	-0.3261	45.4961	95.0246	0.073892	22920
99	110	10313.12	8.3078	2.5704	0.1358	30.1579	79.8947	0.052632	9970
100	95	15765.25	8.4952	4.4562	-0.387	25.1978	59.3478	0.123188	31400
101	96	13818.71	8.3497	3.417	-0.641	47.9197	51.1475	0.106557	18910
102	97	15775.35	8.8859	8.6283	-0.4818	26.338	66.9343	0.10219	28420
103	98	13988.97	8.6191	5.7077	-0.6577	24.4878	42.0325	0.130081	29910
104	99	13728.9	8.9656	9.4936	-0.6488	16.6405	59.6694	0.099174	18910
105	100	13833.85	8.3538	3.7972	-0.6333	18.3267	54.4167	0.133333	27390
106	111	26294.19	5.5298	-4.7429	-0.5412	56.7107	52.7897	0.120172	51340
107	101	13610.6	8.3497	3.4142	-0.4455	21	57.2727	0.115702	18910
108	102	6858.66	8.7212	3.8599	-1.0393	42.0672	36.7213	0.04918	12490
109	103	14002.51	7.8886	1.4115	-0.6865	35.9579	42.6984	0.103175	22920
110	104	14072.52	5.6859	-1.5807	-0.5571	45.4079	45.7937	0.111111	26930
111	105	13968.44	4.9239	-3.5846	-0.527	36.4286	48.8889	0.111111	18910
112	106	21436.4	8.3747	2.5135	0.0279	35.7264	91.6751	0.06599	19940
113	107	9038.11	9.2643	8.4006	0.5531	31.773	109.2593	0.074074	5960
114	108	8992.02	9.0549	6.4037	0.5407	26.021	112.963	0.049383	4470
115	109	10285.06	8.3078	2.5704	0.1105	30.1579	77.8947	0.052632	9970
116	112	9261.48	8.4173	2.5931	-0.5145	48.7181	65.6627	0.048193	9970
117	113	9136.52	8.0952	1.5049	-0.0711	49.2217	77.3494	0.060241	8480
118	114	15907.35	8.7357	6.5414	-0.2601	48.4299	60.7971	0.152174	38390
119	115	9323.26	9.2477	8.4896	0.1554	24.5349	90.3614	0.084337	4470
120	116	8979.99	9.1651	7.4016	0.5679	28.6112	108.1481	0.074074	5960
121	117	7553.5	6.8707	-0.1329	-0.5121	5.0742	53.1818	0.106061	15470
122	118	9138.5	8.4109	2.5894	-0.3159	33.689	74.7561	0.04878	13980
123	119	16443.59	5.666	-3.2967	-0.0152	31.2424	73.0464	0.092715	18910
124	120	7517.56	7.6789	0.6927	-0.3803	3.6939	57.5758	0.106061	15470
125	121	7387.42	7.7072	0.8669	-0.3538	48.0754	61.5385	0.092308	9970
126	122	13713.79	8.609	5.405	-0.5917	41.919	55.6198	0.099174	24410
127	123	58220.23	6.0471	-6.3725	-0.3502	28.445	82.0349	0.114341	67730
128	124	13626.31	8.1912	2.8832	-0.624	31.7975	41.0744	0.123967	18910
129	125	6986.18	9.7416	9.6953	-0.53	52.0768	40.6667	0.183333	19480
130	126	7285.35	7.4529	0.4957	-0.3032	51.6444	55.7143	0.111111	20970
131	127	9635.33	8.3007	2.3989	0.1782	7.2494	82.8736	0.08046	11460
132	135	7215.45	9.2604	7.6812	-0.64	34.8092	63.0769	0.046154	12490
133	128	15618.18	8.8798	8.4495	-0.4507	20.8609	71.3043	0.086957	24410
134	129	13743.91	9.0338	10.4926	-0.7124	17.3421	56.4463	0.099174	18910
135	130	6861.49	8.4967	2.7755	-1.2629	39.1984	23.5484	0.048387	8480
136	131	13879.51	4.7244	-7.1816	-0.5861	41.8681	45.5738	0.114754	21430
137	132	9914.87	8.8223	5.4832	0.0663	22.7244	86.0465	0.081395	9970
138	133	13711.69	8.7144	6.7023	-0.6744	41.2141	54.0496	0.107438	24410
139	134	4114.64	8.8393	1.4476	-0.4154	9.8128	57.4359	0.076923	0
140	136	4401.12	8.7211	3.7632	-0.3878	53.961	30.9756	0.073171	8480
141	137	45935.11	5.6388	-13.9524	-0.4458	32.3939	80.7108	0.088235	53290
142	138	18653	6.0715	-2.2426	-0.4836	37.6805	60.1258	0.163522	55920
143	139	7082.87	5.4817	-2.1529	-0.6516	18.8703	45.625	0.0625	4470
144	140	13985.26	8.9789	9.4112	-0.619	26.0124	56.3636	0.107438	17420
145	141	23019.04	6.8533	-0.4041	-0.3376	26.3074	82.4752	0.079208	23950
146	142	7291.24	6.87	-0.1335	-0.4477	54.3908	58.4615	0.076923	4470
147	143	23279.08	6.3067	-3.1537	-0.4171	30.0425	78.878	0.078049	26930
148	145	12075.97	8.6811	4.659	-0.1054	14.0874	68.5586	0.072072	20970
149	146	53373.84	5.304	-18.252	-0.4199	37.7209	73.6611	0.079498	53290
150	147	15565.82	8.9104	8.5232	-0.1978	24.8978	65	0.130435	28420
151	148	25162.24	5.0088	-8.839	-0.2112	24.4711	78.9655	0.081897	29910
152	149	16890.96	5.4594	-4.2873	-0.4099	40.5457	58.2781	0.10596	23380
153	150	10209.93	8.3055	2.3954	0.0441	33.7258	78.4946	0.064516	15470
154	151	52214.06	7.0325	0.1017	-0.3152	41.2296	74.9036	0.094218	56840
155	155	8814.91	7.5764	0.5326	0.0679	45.7136	69.8765	0.135802	12950
156	156	9386.86	4.75	-4.4874	-0.0663	56.2578	79.759	0.084337	11460
157	157	9311.24	8.7633	4.4078	0.3179	28.8679	112.381	0.035714	4470
158	158	15300.71	8.5084	4.6274	-0.2606	32.6102	68.2482	0.072993	19940
159	159	14830.79	7.9323	1.7808	-0.1	36.1701	67.0803	0.087591	17420
160	160	14826.79	7.531	0.7826	-0.0409	31.9182	68.4672	0.094891	18910
161	161	15057.94	6.8139	-0.2151	-0.3022	27.0818	59.1241	0.087591	18910
162	162	57124.12	6.5259	-2.357	-0.4103	35.6427	77.4008	0.111111	66240
163	163	14197.82	7.3411	0.4125	-0.604	37.7984	48.0952	0.111111	28420
164	164	56287.99	5.788	-8.5106	-0.4501	38.8233	78.0885	0.108652	67730
165	165	3945.36	9.1899	2.9131	-1.2816	23.9842	38.4211	0.026316	0
166	166	14031.6	4.6834	-7.4859	-0.613	25.9846	41.9512	0.130081	29910
167	167	28171.96	5.4601	-6.9792	-0.0322	33.0539	92.1318	0.077519	28420
168	168	26882.15	8.2623	3.7782	-0.3895	55.6348	62.4686	0.117155	57870
169	169	9145.48	7.5069	0.5931	-0.0627	52.7542	77.3494	0.060241	8480
170	170	15395.31	4.6527	-8.3674	-0.1616	32.1949	60.0725	0.115942	24410
171	171	15522.6	5.1738	-3.5336	-0.3934	38.7059	64.4853	0.117647	36900
172	172	14827.89	5.8066	-1.5492	-0.2215	23.5569	57.7692	0.146154	20400
173	173	11848.74	9.1502	7.5856	-0.2655	41.9527	68.0909	0.054545	11460
174	174	12092.97	8.6603	4.4807	-0.1577	28.9659	75.5856	0.072072	7450
175	175	26452.24	9.4568	19.8537	-0.3508	50.5403	65.2101	0.10084	47900
176	176	26474.42	9.6534	24.6752	-0.3845	57.5458	64.4118	0.10084	47900
177	177	15455.53	5.3265	-2.5446	-0.329	26.5696	57.8261	0.123188	31400
178	178	9712.48	8.8062	5.4823	-0.1337	30.9094	86.0465	0.046512	8480
179	179	26752.03	6.9001	-0.2079	-0.3604	58.7992	64.2917	0.1125	51340
180	180	9771.35	8.0769	1.4136	-0.014	31.464	78.1395	0.104651	16960
181	181	15497.13	9.0339	10.5356	-0.4423	19.0095	68.3212	0.094891	24410
182	182	9159.55	8.0983	1.5921	-0.0675	50.7084	77.3494	0.060241	8480
183	183	9173.37	4.4871	-5.5391	-0.1096	46.2387	76.3855	0.108434	9970
184	184	35109.35	5.3995	-12.1813	-0.3596	35.5852	70.4732	0.072555	43890
185	185	28334.01	5.7245	-5.8902	-0.136	40.5306	88.7597	0.077519	34950
186	186	15900.76	4.5294	-8.3713	-0.1315	36.3089	68.8356	0.089041	22920
187	187	15764.81	5.1272	-3.4678	-0.0786	23.5338	68.6897	0.089655	18910
188	188	13887	8.9527	9.4055	-0.7377	20.8508	54.3443	0.106557	20400
189	189	28032.73	5.476	-6.0688	-0.1031	28.512	86.5116	0.077519	26930
190	190	13726.88	8.9656	9.4936	-0.6934	21.4653	56.4463	0.099174	18910
191	191	9262.43	7.5078	0.597	-0.5096	48.7181	65.6627	0.048193	9970
192	192	46564.28	5.3617	-15.3212	-0.3157	34.2521	84.6973	0.09201	60740
193	193	9825.49	8.5271	3.4835	-0.0067	49.7428	74.382	0.05618	8480
194	194	9182.57	6.0286	-1.407	0.1476	37.6583	74.1667	0.083333	5960
195	195	21790.46	5.8291	-4.5998	0.0005	40.1079	79.6535	0.069307	18450
\.


--
-- Data for Name: protein_references; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.protein_references (protein_id, reference_id) FROM stdin;
\.


--
-- Data for Name: protein_similarities; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.protein_similarities (id, protein_a_id, protein_b_id, sequence_identity) FROM stdin;
1	1	30	51.93
2	1	12	52.11
3	1	14	37.37
4	1	28	50.7
5	1	29	51.58
6	1	31	36.84
7	1	88	52.63
8	1	125	46.14
9	1	155	54.74
10	1	165	31.84
11	1	183	47.37
12	2	4	31.23
13	2	7	35.26
14	2	9	40.7
15	2	10	30.35
16	2	11	36.49
17	2	33	31.58
18	2	34	31.93
19	2	35	32.28
20	2	36	31.23
21	2	37	35.09
22	2	38	46.84
23	2	39	56.32
24	2	40	50.18
25	2	41	47.72
26	2	42	34.56
27	2	43	34.39
28	2	44	34.39
29	2	45	33.16
30	2	46	33.16
31	2	47	35.26
32	2	48	37.02
33	2	49	31.4
34	2	50	33.16
35	2	54	32.81
36	2	57	50.18
37	2	58	50.18
38	2	67	32.11
39	2	85	47.89
40	2	91	42.11
41	2	110	37.19
42	2	102	47.72
43	2	107	32.28
44	2	108	33.68
45	2	109	37.19
46	2	112	39.65
47	2	113	43.51
48	2	115	34.04
49	2	116	32.28
50	2	117	33.16
51	2	118	47.89
52	2	120	34.56
53	2	121	33.33
54	2	126	30.88
55	2	127	40.35
56	2	135	35.44
57	2	130	42.28
58	2	142	32.63
59	2	156	33.33
60	2	157	32.46
61	2	169	43.51
62	2	178	38.07
63	2	180	33.86
64	2	182	43.51
65	2	191	39.65
66	2	193	35.79
67	3	4	77.43
68	3	6	35.98
69	3	7	35.47
70	3	33	36.09
71	3	37	34.94
72	3	43	38.02
73	3	44	36.79
74	3	58	30.82
75	3	65	39.36
76	3	67	35.6
77	3	78	36.86
78	3	110	35.16
79	3	107	37.04
80	3	108	37.78
81	3	109	35.16
82	3	112	36.63
83	3	113	38.55
84	3	115	36.87
85	3	116	37.04
86	3	118	37.93
87	3	127	35.17
88	3	132	38.26
89	3	145	73.76
90	3	150	34.62
91	3	156	34.46
92	3	157	33.93
93	3	169	38.55
94	3	178	42.67
95	3	180	37.33
96	3	182	38.55
97	3	191	35.42
98	3	193	34.61
99	3	194	30.83
100	4	6	39.46
101	4	7	35.93
102	4	9	30.16
103	4	11	31.38
104	4	33	36.78
105	4	37	34.71
106	4	40	34.75
107	4	41	31.48
108	4	43	37.78
109	4	44	38.77
110	4	49	32.17
111	4	50	32.17
112	4	57	30.49
113	4	58	30.49
114	4	65	37.82
115	4	67	39.17
116	4	78	39.19
117	4	110	36
118	4	102	31.48
119	4	107	38.02
120	4	108	36.79
121	4	109	36
122	4	112	39.04
123	4	113	38.07
124	4	115	39.52
125	4	116	37.78
126	4	117	30.45
127	4	118	39.15
128	4	121	30.77
129	4	127	37.24
130	4	135	32.62
131	4	132	40.35
132	4	142	30.15
133	4	145	72.97
134	4	150	35.05
135	4	156	35.18
136	4	157	37.26
137	4	169	38.07
138	4	178	45.7
139	4	180	38.95
140	4	182	38.07
141	4	191	37.83
142	4	193	40.9
143	4	194	31.31
144	5	13	37.9
145	5	15	48.07
146	5	17	37.48
147	5	18	41.6
148	5	19	40.42
149	5	20	32.52
150	5	21	94.03
151	5	22	54.62
152	5	23	53.78
153	5	24	51.76
154	5	25	49.75
155	5	26	38.91
156	5	27	39.08
157	5	144	42.44
158	5	51	60.25
159	5	52	40.92
160	5	53	32.44
161	5	55	34.87
162	5	61	39.08
163	5	62	50.59
164	5	153	78.66
165	5	64	33.03
166	5	69	39.08
167	5	70	40.08
168	5	154	82.86
169	5	71	43.61
170	5	72	40.76
171	5	74	94.96
172	5	77	36.05
173	5	82	37.06
174	5	86	37.39
175	5	87	36.3
176	5	93	40.08
177	5	95	36.39
178	5	96	30.17
179	5	97	31.09
180	5	98	42.69
181	5	99	37.65
182	5	100	36.72
183	5	101	37.98
184	5	103	81.6
185	5	104	85.8
186	5	105	92.35
187	5	114	36.22
188	5	119	61.85
189	5	122	39.16
190	5	124	44.54
191	5	128	35.38
192	5	129	37.65
193	5	131	41.93
194	5	133	40.17
195	5	140	34.12
196	5	147	41.09
197	5	149	63.19
198	5	158	30.08
199	5	159	58.66
200	5	160	56.13
201	5	161	58.32
202	5	163	87.48
203	5	166	42.18
204	5	170	41.09
205	5	171	39.92
206	5	172	43.61
207	5	177	37.9
208	5	181	36.3
209	5	186	65.13
210	5	187	60.17
211	5	188	38.24
212	5	190	37.65
213	6	7	50.47
214	6	10	52.78
215	6	11	34.62
216	6	33	60.11
217	6	34	54.11
218	6	35	57.67
219	6	36	60.42
220	6	37	52.99
221	6	39	34.33
222	6	40	35.9
223	6	41	30.33
224	6	42	32.33
225	6	43	47.78
226	6	44	49.01
227	6	45	31.67
228	6	46	31.67
229	6	47	31.67
230	6	48	31.67
231	6	50	31.33
232	6	54	31.67
233	6	65	46.15
234	6	67	50.95
235	6	78	56.74
236	6	89	57.61
237	6	91	31.36
238	6	110	62.5
239	6	102	30.33
240	6	107	47.78
241	6	108	49.01
242	6	109	62.5
243	6	112	50.96
244	6	113	52.65
245	6	115	48.31
246	6	116	46.54
247	6	117	39.09
248	6	118	47.8
249	6	120	38.18
250	6	121	41.38
251	6	127	47.93
252	6	135	41.08
253	6	130	35.81
254	6	132	47.91
255	6	142	39.23
256	6	145	35.76
257	6	150	69.89
258	6	156	46.14
259	6	157	50
260	6	169	51.45
261	6	178	46.28
262	6	180	53.26
263	6	182	52.65
264	6	191	49.76
265	6	193	53.37
266	6	194	44.76
267	7	9	34.59
268	7	11	39.23
269	7	33	50.81
270	7	35	32.47
271	7	37	49.65
272	7	38	32.67
273	7	39	48
274	7	40	44.1
275	7	41	44.1
276	7	42	34
277	7	43	49.26
278	7	44	49.26
279	7	45	32.67
280	7	46	32.67
281	7	47	34.67
282	7	48	32.33
283	7	49	30
284	7	50	31.67
285	7	54	32.67
286	7	57	31.31
287	7	58	30.98
288	7	65	48.72
289	7	66	31.4
290	7	67	48.1
291	7	78	48.14
292	7	85	33
293	7	91	44.24
294	7	110	49.88
295	7	102	42.46
296	7	107	49.26
297	7	108	49.75
298	7	109	49.88
299	7	112	56.27
300	7	113	55.78
301	7	115	48.07
302	7	116	49.26
303	7	117	37.27
304	7	118	57.07
305	7	120	38.79
306	7	121	38.31
307	7	126	31.9
308	7	127	55.23
309	7	135	35.54
310	7	130	40
311	7	132	47.21
312	7	142	35.85
313	7	145	31.28
314	7	150	50.35
315	7	156	50.72
316	7	157	47.62
317	7	169	55.78
318	7	178	45.35
319	7	180	50.23
320	7	182	55.78
321	7	191	55.06
322	7	193	52.67
323	7	194	45.24
324	30	12	42.5
325	30	14	45.7
326	30	28	54.5
327	30	29	59.66
328	30	31	50.63
329	30	88	40.31
330	30	125	58.83
331	30	155	63.8
332	30	183	58.23
333	8	63	76.76
334	8	123	75.4
335	8	162	78.35
336	8	164	74.16
337	9	10	36.23
338	9	11	42.95
339	9	34	33.11
340	9	35	34.1
341	9	36	31.15
342	9	37	33.11
343	9	38	33.83
344	9	39	34.5
345	9	40	39.02
346	9	41	37.38
347	9	42	72.5
348	9	43	60.66
349	9	44	60
350	9	45	67.5
351	9	46	69.17
352	9	47	72.5
353	9	48	65.5
354	9	49	65.83
355	9	50	67.5
356	9	54	71.17
357	9	57	31.8
358	9	58	31.8
359	9	65	30
360	9	66	34.04
361	9	67	38.52
362	9	78	35.25
363	9	85	33.83
364	9	91	32.2
365	9	110	34.1
366	9	102	36.39
367	9	107	67.21
368	9	108	65.57
369	9	109	34.1
370	9	115	63.93
371	9	116	62.3
372	9	117	35.57
373	9	118	32.3
374	9	120	37.21
375	9	121	38.36
376	9	127	32.79
377	9	135	42.3
378	9	130	33.28
379	9	132	33.93
380	9	142	38.36
381	9	145	31.8
382	9	150	30.49
383	9	156	31.8
384	9	157	46.07
385	9	178	35.9
386	9	180	33.93
387	9	193	39.02
388	10	11	41.08
389	10	33	47.36
390	10	34	57.92
391	10	35	65.14
392	10	36	65.49
393	10	37	37.36
394	10	38	30.67
395	10	39	44.67
396	10	40	42.79
397	10	41	43.11
398	10	42	39.33
399	10	43	30.69
400	10	44	31.25
401	10	45	38.33
402	10	46	38.33
403	10	47	38.33
404	10	48	42
405	10	49	35.67
406	10	50	37.33
407	10	54	38.33
408	10	57	33.93
409	10	58	33.93
410	10	66	30.7
411	10	67	31.11
412	10	78	31.39
413	10	85	32
414	10	89	62.68
415	10	110	54.58
416	10	102	43.11
417	10	107	30.14
418	10	108	30.69
419	10	109	55.97
420	10	112	35.42
421	10	113	34.03
422	10	117	36.97
423	10	118	34.72
424	10	120	36.97
425	10	121	35.85
426	10	126	30.63
427	10	127	33.47
428	10	135	39.85
429	10	130	43.23
430	10	132	34.17
431	10	142	34.31
432	10	150	61.53
433	10	165	31.58
434	10	169	32.92
435	10	178	31.67
436	10	180	34.44
437	10	182	34.03
438	10	191	35.42
439	10	193	35.97
440	11	33	30.46
441	11	34	36.62
442	11	35	33.23
443	11	36	34.46
444	11	37	37.23
445	11	38	34.17
446	11	39	37.17
447	11	40	33.11
448	11	41	31.8
449	11	42	42.17
450	11	43	36.92
451	11	44	36.92
452	11	45	37.5
453	11	46	37.5
454	11	47	40.5
455	11	48	40.5
456	11	49	33.83
457	11	50	35.5
458	11	54	38.83
459	11	57	32.79
460	11	58	32.13
461	11	67	42
462	11	78	42
463	11	85	32.5
464	11	89	32.92
465	11	91	31.86
466	11	110	39.38
467	11	102	31.8
468	11	107	36
469	11	108	36.92
470	11	109	39.38
471	11	115	43.08
472	11	116	35.38
473	11	117	46
474	11	120	46.31
475	11	121	46.46
476	11	127	39.08
477	11	135	46.15
478	11	130	30.48
479	11	132	40.77
480	11	142	46.46
481	11	150	34.15
482	11	156	31.08
483	11	157	38
484	11	178	37.69
485	11	180	45.08
486	11	193	36.62
487	12	28	46
488	12	29	46.61
489	12	31	31.62
490	12	88	55.23
491	12	125	39
492	12	155	41.62
493	12	183	49.26
494	13	15	30.25
495	13	17	49.34
496	13	18	59.02
497	13	19	51.64
498	13	20	50.16
499	13	21	35.57
500	13	22	33.7
501	13	23	33.53
502	13	24	35.49
503	13	25	41.89
504	13	26	49.34
505	13	27	59.02
506	13	144	52.13
507	13	51	39.66
508	13	52	51.97
509	13	53	53.31
510	13	55	48.2
511	13	61	97.54
512	13	62	37.63
513	13	153	35.82
514	13	64	49.67
515	13	69	59.02
516	13	70	50.33
517	13	154	33.85
518	13	71	56.89
519	13	72	79.51
520	13	74	38.57
521	13	77	52.62
522	13	82	62.3
523	13	86	92.62
524	13	87	48.77
525	13	93	51.31
526	13	95	61.15
527	13	96	48.2
528	13	97	52.87
529	13	98	59.75
530	13	99	49.5
531	13	100	46.67
532	13	101	61.9
533	13	103	35.25
534	13	104	35.57
535	13	105	35.08
536	13	114	97.54
537	13	119	38.77
538	13	122	51.65
539	13	124	54.13
540	13	128	47.7
541	13	129	49.83
542	13	131	50
543	13	133	54.13
544	13	140	49.17
545	13	147	55.41
546	13	149	36.31
547	13	158	47.95
548	13	159	34.18
549	13	160	36.15
550	13	161	35.66
551	13	163	36.23
552	13	166	52.38
553	13	170	51.8
554	13	171	45.57
555	13	172	50.16
556	13	177	51.31
557	13	181	48.28
558	13	186	38.2
559	13	187	34.34
560	13	188	49.67
561	13	190	49.34
562	14	28	33.33
563	14	29	34.07
564	14	31	51.55
565	14	88	30
566	14	155	61.6
567	14	183	51.2
568	15	18	31.96
569	15	19	30.08
570	15	21	56.1
571	15	22	43.19
572	15	23	41.01
573	15	24	51.72
574	15	25	47.89
575	15	27	30.94
576	15	144	33.7
577	15	51	40.93
578	15	52	31.56
579	15	61	31.07
580	15	62	42.46
581	15	153	47.52
582	15	65	30.13
583	15	69	31.38
584	15	154	45.92
585	15	71	32.38
586	15	74	50.59
587	15	86	32.54
588	15	87	30.22
589	15	93	32.68
590	15	103	48.17
591	15	104	48.97
592	15	105	47.38
593	15	114	31.23
594	15	119	51.28
595	15	124	34.05
596	15	128	30.8
597	15	131	30.41
598	15	147	34.28
599	15	149	51.28
600	15	158	31.82
601	15	159	47.45
602	15	160	48.76
603	15	161	48.47
604	15	163	46.75
605	15	170	33.41
606	15	171	31.25
607	15	172	31.46
608	15	177	30.22
609	15	181	31.24
610	15	186	52.95
611	15	187	52.55
612	16	56	73.46
613	16	80	65.38
614	16	148	69.4
615	16	167	68.07
616	16	185	66.3
617	16	189	67.56
618	17	18	61.9
619	17	19	52.81
620	17	20	73.97
621	17	21	35.62
622	17	22	34.45
623	17	23	33.61
624	17	24	30.91
625	17	25	34.05
626	17	26	46.53
627	17	27	54.79
628	17	144	47.36
629	17	51	38.56
630	17	52	50
631	17	53	73.88
632	17	55	46.53
633	17	61	47.69
634	17	62	35
635	17	153	37.36
636	17	64	75.62
637	17	69	53.47
638	17	70	51.16
639	17	154	35.7
640	17	71	50.5
641	17	72	48.68
642	17	74	37.14
643	17	77	55.95
644	17	82	56.94
645	17	86	47.69
646	17	87	91.74
647	17	93	49.17
648	17	95	58.6
649	17	96	57.27
650	17	97	71.9
651	17	98	55.37
652	17	99	94.21
653	17	100	70.75
654	17	101	55.7
655	17	103	37.77
656	17	104	35.29
657	17	105	35.95
658	17	114	47.69
659	17	119	32.4
660	17	122	78.51
661	17	124	52.73
662	17	128	88.35
663	17	129	95.04
664	17	131	50.17
665	17	133	77.69
666	17	140	73.55
667	17	147	48.02
668	17	149	32.56
669	17	158	54.88
670	17	159	32.56
671	17	160	32.23
672	17	161	34.38
673	17	163	36.94
674	17	166	51.24
675	17	170	49.67
676	17	171	47.52
677	17	172	50
678	17	177	50
679	17	181	95.04
680	17	186	33.31
681	17	187	31.9
682	17	188	92.98
683	17	190	95.87
684	18	19	62.42
685	18	20	64.49
686	18	21	41.3
687	18	22	38.24
688	18	23	37.73
689	18	24	38.04
690	18	25	39.49
691	18	26	62.32
692	18	27	65.22
693	18	144	56.09
694	18	51	45.42
695	18	52	54.92
696	18	53	57.93
697	18	55	58.99
698	18	61	59.02
699	18	62	36.27
700	18	153	40.72
701	18	64	62.32
702	18	69	65.94
703	18	70	60
704	18	154	38.16
705	18	71	51.97
706	18	72	57.38
707	18	74	42.1
708	18	77	63.77
709	18	82	65.94
710	18	86	65.94
711	18	87	64.89
712	18	93	60.14
713	18	95	68.12
714	18	96	53.93
715	18	97	62.41
716	18	98	66.26
717	18	99	60.74
718	18	100	59.83
719	18	101	61.07
720	18	103	39.05
721	18	104	38.25
722	18	105	39.52
723	18	114	64.49
724	18	119	38.62
725	18	122	61.9
726	18	124	60.74
727	18	128	63.19
728	18	129	61.24
729	18	131	57.54
730	18	133	61.57
731	18	140	62.73
732	18	147	56.81
733	18	149	39.78
734	18	158	66.35
735	18	159	37.59
736	18	160	38.61
737	18	161	39.05
738	18	163	41.11
739	18	166	59.76
740	18	170	61.59
741	18	171	55.59
742	18	172	56.62
743	18	177	65.94
744	18	181	65.62
745	18	186	42.03
746	18	187	40.22
747	18	188	61.64
748	18	190	61.24
749	19	20	49.19
750	19	21	37.74
751	19	22	39.75
752	19	23	39.24
753	19	24	33.79
754	19	25	37.5
755	19	26	70.16
756	19	27	54.52
757	19	144	54.84
758	19	51	41.36
759	19	52	57.7
760	19	53	52.64
761	19	55	62.9
762	19	61	52.13
763	19	62	34.75
764	19	153	38.31
765	19	64	49.68
766	19	69	54.84
767	19	70	96.77
768	19	154	36.69
769	19	71	56.89
770	19	72	52.79
771	19	74	41.76
772	19	77	53.06
773	19	82	54.35
774	19	86	51.94
775	19	87	49.11
776	19	93	57.74
777	19	95	57.42
778	19	96	46.89
779	19	97	50.89
780	19	98	76.02
781	19	99	51.16
782	19	100	52.33
783	19	101	55.79
784	19	103	39.19
785	19	104	37.42
786	19	105	37.42
787	19	114	49.19
788	19	119	37.82
789	19	122	50
790	19	124	59.92
791	19	128	48.55
792	19	129	51.98
793	19	131	73.77
794	19	133	49.5
795	19	140	55.29
796	19	147	54.35
797	19	149	38.15
798	19	158	51.53
799	19	159	36.85
800	19	160	37.34
801	19	161	36.37
802	19	163	38.39
803	19	166	82.52
804	19	170	59.19
805	19	171	52.9
806	19	172	59.03
807	19	177	68.55
808	19	181	50.73
809	19	186	38.23
810	19	187	37.02
811	19	188	53.61
812	19	190	53.64
813	20	21	33.33
814	20	22	31.68
815	20	23	30.84
816	20	24	34.28
817	20	25	33.84
818	20	26	53.19
819	20	27	62.46
820	20	144	51.74
821	20	51	35.76
822	20	52	49.18
823	20	53	70.83
824	20	55	53.48
825	20	61	50.16
826	20	62	34.24
827	20	153	30.8
828	20	64	70.43
829	20	69	61.74
830	20	70	48.06
831	20	71	49.51
832	20	72	50.82
833	20	74	31.68
834	20	77	60.87
835	20	82	60
836	20	86	57.25
837	20	87	77.01
838	20	93	55.07
839	20	95	60.72
840	20	96	55.08
841	20	97	74.82
842	20	98	50.49
843	20	99	75.62
844	20	100	58.33
845	20	101	55.95
846	20	103	33.02
847	20	105	30.63
848	20	114	56.52
849	20	119	34.28
850	20	122	71.82
851	20	124	51.32
852	20	128	75.65
853	20	129	75.62
854	20	131	51.64
855	20	133	67.36
856	20	140	69.83
857	20	147	53.91
858	20	149	34.28
859	20	158	56.57
860	20	159	30.29
861	20	160	31.9
862	20	161	32.63
863	20	163	32.06
864	20	166	49.02
865	20	170	53.19
866	20	171	52.21
867	20	172	48.15
868	20	177	55.07
869	20	181	79.2
870	20	186	35.36
871	20	187	32.83
872	20	188	75.41
873	20	190	76.45
874	21	22	52.86
875	21	23	52.02
876	21	24	57.03
877	21	25	55
878	21	26	38.99
879	21	27	39.28
880	21	144	42.46
881	21	51	57.63
882	21	52	37.05
883	21	53	32.98
884	21	55	34.35
885	21	61	36.39
886	21	62	47.97
887	21	153	80.08
888	21	64	33.91
889	21	69	39.28
890	21	70	36.77
891	21	154	84.08
892	21	71	40.82
893	21	72	37.54
894	21	74	94.03
895	21	77	35.8
896	21	82	36.52
897	21	86	37.25
898	21	87	37.15
899	21	93	39.42
900	21	95	35.51
901	21	97	33.36
902	21	98	38.29
903	21	99	36.28
904	21	100	34.17
905	21	101	36.94
906	21	103	83.02
907	21	104	86.98
908	21	105	90.16
909	21	114	36.09
910	21	119	67.88
911	21	122	37.27
912	21	124	41.4
913	21	128	36.52
914	21	129	36.28
915	21	131	37.05
916	21	133	37.27
917	21	140	32.15
918	21	147	41.01
919	21	149	64.59
920	21	158	32.19
921	21	159	60.95
922	21	160	59.49
923	21	161	60.22
924	21	163	88.57
925	21	166	38.78
926	21	170	40.58
927	21	171	40.44
928	21	172	41.54
929	21	177	37.68
930	21	181	37.01
931	21	186	69.18
932	21	187	64.62
933	21	188	36.39
934	21	190	36.28
935	22	23	94.12
936	22	24	53.28
937	22	25	47.06
938	22	26	38.4
939	22	27	39.08
940	22	144	41.76
941	22	51	65.68
942	22	52	38.07
943	22	53	30.92
944	22	55	34.71
945	22	61	34.2
946	22	62	51.27
947	22	153	50.42
948	22	64	34.2
949	22	69	38.91
950	22	70	39.41
951	22	154	49.58
952	22	71	41.93
953	22	72	37.23
954	22	74	53.78
955	22	77	33.03
956	22	82	37.23
957	22	86	33.53
958	22	87	33.78
959	22	93	36.89
960	22	95	37.56
961	22	96	35.38
962	22	97	31.76
963	22	98	41.01
964	22	99	34.62
965	22	100	35.04
966	22	101	35.8
967	22	103	52.35
968	22	104	51.18
969	22	105	52.02
970	22	114	32.69
971	22	119	50.42
972	22	122	32.94
973	22	124	42.52
974	22	128	33.7
975	22	129	34.62
976	22	131	41.93
977	22	133	34.12
978	22	140	33.78
979	22	147	39.75
980	22	149	61.18
981	22	158	34.45
982	22	159	49.24
983	22	160	50.92
984	22	161	53.95
985	22	163	52.86
986	22	166	41.34
987	22	170	38.07
988	22	171	41.93
989	22	172	41.26
990	22	177	36.22
991	22	181	34.29
992	22	186	52.52
993	22	187	52.77
994	22	188	35.38
995	22	190	34.62
996	23	24	54.12
997	23	25	47.06
998	23	26	39.41
999	23	27	38.74
1000	23	144	40.59
1001	23	51	64.83
1002	23	52	37.73
1003	23	53	30.92
1004	23	55	34.71
1005	23	61	34.03
1006	23	62	52.97
1007	23	153	48.74
1008	23	64	33.36
1009	23	69	38.57
1010	23	70	38.91
1011	23	154	48.74
1012	23	71	41.26
1013	23	72	36.05
1014	23	74	52.94
1015	23	77	33.03
1016	23	82	36.72
1017	23	86	33.7
1018	23	87	32.94
1019	23	93	36.55
1020	23	95	36.72
1021	23	96	35.04
1022	23	97	31.76
1023	23	98	40.17
1024	23	99	33.78
1025	23	100	34.2
1026	23	101	35.46
1027	23	103	51.34
1028	23	104	50.34
1029	23	105	52.02
1030	23	114	32.86
1031	23	119	50.42
1032	23	122	32.94
1033	23	124	42.86
1034	23	128	32.86
1035	23	129	33.78
1036	23	131	41.6
1037	23	133	34.12
1038	23	140	32.94
1039	23	147	39.08
1040	23	149	62.86
1041	23	158	33.61
1042	23	159	48.4
1043	23	160	50.08
1044	23	161	53.95
1045	23	163	52.86
1046	23	166	40.67
1047	23	170	38.24
1048	23	171	42.27
1049	23	172	41.76
1050	23	177	35.38
1051	23	181	33.45
1052	23	186	52.52
1053	23	187	52.77
1054	23	188	34.54
1055	23	190	33.78
1056	24	25	51.45
1057	24	26	37.46
1058	24	27	37.32
1059	24	144	37.03
1060	24	51	60.08
1061	24	52	32.38
1062	24	55	37.61
1063	24	61	35.98
1064	24	62	88.05
1065	24	153	48.32
1066	24	64	33.12
1067	24	65	31.41
1068	24	69	37.75
1069	24	70	33.47
1070	24	154	46.72
1071	24	71	35.82
1072	24	72	36.8
1073	24	74	50.92
1074	24	77	36.3
1075	24	82	36.16
1076	24	86	36.45
1077	24	87	33.14
1078	24	93	35.43
1079	24	95	36.01
1080	24	97	32.12
1081	24	98	33.5
1082	24	99	31.07
1083	24	100	31.75
1084	24	101	37.36
1085	24	103	48.17
1086	24	104	49.92
1087	24	105	52.3
1088	24	114	36.88
1089	24	119	53.52
1090	24	124	37.02
1091	24	128	33.26
1092	24	129	31.07
1093	24	131	33.52
1094	24	133	31.9
1095	24	140	30.25
1096	24	147	37.32
1097	24	149	60.41
1098	24	158	34.01
1099	24	159	51.24
1100	24	160	50.07
1101	24	161	54.74
1102	24	163	49.92
1103	24	166	32.36
1104	24	170	35.58
1105	24	171	37.13
1106	24	172	36.38
1107	24	177	35.29
1108	24	181	32.55
1109	24	186	55.66
1110	24	187	56.14
1111	24	188	32.87
1112	24	190	31.07
1113	25	26	40.22
1114	25	27	39.2
1115	25	144	40.65
1116	25	51	46.69
1117	25	52	39.75
1118	25	53	34.71
1119	25	55	37.17
1120	25	61	41.07
1121	25	62	39.58
1122	25	153	45.44
1123	25	64	36.3
1124	25	69	39.06
1125	25	70	37.34
1126	25	154	44.64
1127	25	71	39.75
1128	25	72	39.43
1129	25	74	49.75
1130	25	77	36.16
1131	25	82	39.35
1132	25	86	40.94
1133	25	87	36.79
1134	25	93	44.42
1135	25	95	38.62
1136	25	96	32.7
1137	25	97	34.89
1138	25	98	38.54
1139	25	99	36.86
1140	25	100	34.08
1141	25	101	38.68
1142	25	103	49.76
1143	25	104	50.24
1144	25	105	50.08
1145	25	114	41.52
1146	25	119	56.87
1147	25	122	34.38
1148	25	124	40.66
1149	25	128	37.03
1150	25	129	36.86
1151	25	131	37.79
1152	25	133	34.71
1153	25	140	33.72
1154	25	147	39.93
1155	25	149	51.7
1156	25	158	33.28
1157	25	159	53.72
1158	25	160	54.45
1159	25	161	55.47
1160	25	163	48.17
1161	25	166	40
1162	25	170	40.94
1163	25	171	39.78
1164	25	172	39.77
1165	25	177	38.04
1166	25	181	36.5
1167	25	186	57.19
1168	25	187	58.9
1169	25	188	35.33
1170	25	190	36.03
1171	26	27	59.13
1172	26	144	55.65
1173	26	51	38.31
1174	26	52	52.95
1175	26	53	52.48
1176	26	55	71.88
1177	26	61	49.84
1178	26	62	35.76
1179	26	153	38.16
1180	26	64	52.61
1181	26	69	59.86
1182	26	70	70.16
1183	26	154	36.56
1184	26	71	49.02
1185	26	72	48.36
1186	26	74	40.25
1187	26	77	55.65
1188	26	82	58.7
1189	26	86	56.52
1190	26	87	51.75
1191	26	93	58.7
1192	26	95	61.59
1193	26	96	47.54
1194	26	97	55.84
1195	26	98	69.51
1196	26	99	47.36
1197	26	100	47.5
1198	26	101	55.12
1199	26	103	37.3
1200	26	104	36.83
1201	26	105	37.14
1202	26	114	54.64
1203	26	119	37.61
1204	26	122	50.33
1205	26	124	54.13
1206	26	128	52.46
1207	26	129	47.36
1208	26	131	67.21
1209	26	133	50.83
1210	26	140	49.17
1211	26	147	54.2
1212	26	149	41.52
1213	26	158	53.65
1214	26	159	37.59
1215	26	160	39.05
1216	26	161	37.45
1217	26	163	38.73
1218	26	166	71.46
1219	26	170	57.25
1220	26	171	55.29
1221	26	172	56.92
1222	26	177	66.67
1223	26	181	52.48
1224	26	186	42.17
1225	26	187	39.64
1226	26	188	45.74
1227	26	190	47.36
1228	27	144	58.26
1229	27	51	40.34
1230	27	52	54.75
1231	27	53	56.94
1232	27	55	56.96
1233	27	61	58.2
1234	27	62	36.44
1235	27	153	37.2
1236	27	64	55.07
1237	27	69	98.55
1238	27	70	53.39
1239	27	154	36.4
1240	27	71	52.46
1241	27	72	59.84
1242	27	74	39.08
1243	27	77	76.81
1244	27	82	68.12
1245	27	86	62.32
1246	27	87	62.41
1247	27	93	62.9
1248	27	95	70.29
1249	27	96	62.95
1250	27	97	63.14
1251	27	98	59.11
1252	27	99	56.45
1253	27	100	53.5
1254	27	101	78.93
1255	27	103	37.94
1256	27	104	36.03
1257	27	105	38.73
1258	27	114	63.04
1259	27	119	39.06
1260	27	122	57.77
1261	27	124	57.6
1262	27	128	62.61
1263	27	129	56.45
1264	27	131	53.11
1265	27	133	58.6
1266	27	140	59.09
1267	27	147	58.7
1268	27	149	40.65
1269	27	158	53.5
1270	27	159	37.45
1271	27	160	40.07
1272	27	161	38.03
1273	27	163	38.1
1274	27	166	54.07
1275	27	170	60.14
1276	27	171	57.65
1277	27	172	54.15
1278	27	177	56.67
1279	27	181	60.8
1280	27	186	40.14
1281	27	187	38.33
1282	27	188	58.52
1283	27	190	56.45
1284	27	193	30.22
1285	28	29	90.68
1286	28	31	34.83
1287	28	88	48.5
1288	28	125	42
1289	28	155	45.5
1290	28	183	37.5
1291	29	31	34.24
1292	29	88	50.17
1293	29	125	41.86
1294	29	155	46.1
1295	29	183	38.64
1296	31	88	31.69
1297	31	125	33.83
1298	31	155	49.14
1299	31	183	54.7
1300	33	34	49.04
1301	33	35	50.68
1302	33	36	46.2
1303	33	37	58.85
1304	33	39	37.5
1305	33	40	37.7
1306	33	41	35.74
1307	33	42	30.83
1308	33	43	48.64
1309	33	44	49.88
1310	33	48	31.17
1311	33	144	31.84
1312	33	49	30.83
1313	33	50	32.5
1314	33	57	34.1
1315	33	58	34.1
1316	33	64	31.15
1317	33	65	47.82
1318	33	66	31.23
1319	33	67	47.02
1320	33	78	49.88
1321	33	82	30.23
1322	33	89	44.79
1323	33	91	31.19
1324	33	110	63.68
1325	33	97	30.8
1326	33	102	34.75
1327	33	107	49.63
1328	33	108	48.15
1329	33	109	64.83
1330	33	112	54.94
1331	33	113	52.77
1332	33	115	48.92
1333	33	116	48.4
1334	33	117	38.33
1335	33	118	52.56
1336	33	120	38.03
1337	33	121	39.08
1338	33	126	33.65
1339	33	127	52.18
1340	33	135	38.77
1341	33	130	37.26
1342	33	132	52.21
1343	33	136	31.22
1344	33	142	37.54
1345	33	145	36.55
1346	33	150	68.97
1347	33	156	48.67
1348	33	157	51.07
1349	33	158	33.56
1350	33	169	51.81
1351	33	178	47.56
1352	33	180	51.28
1353	33	182	52.77
1354	33	191	53.73
1355	33	193	51.72
1356	33	194	46.31
1357	34	35	63.01
1358	34	36	63.38
1359	34	37	40.55
1360	34	38	32.5
1361	34	39	36.83
1362	34	40	41.31
1363	34	41	36.72
1364	34	42	36.5
1365	34	45	34.83
1366	34	46	34.83
1367	34	47	34.17
1368	34	48	39.17
1369	34	49	34.83
1370	34	50	36.5
1371	34	54	33.83
1372	34	57	33.44
1373	34	58	31.8
1374	34	66	31.58
1375	34	67	30.55
1376	34	78	33.01
1377	34	85	32.5
1378	34	89	63.38
1379	34	110	59.45
1380	34	102	35.74
1381	34	109	60.82
1382	34	113	33.15
1383	34	116	30.41
1384	34	117	42.27
1385	34	120	42.27
1386	34	121	45.85
1387	34	127	33.7
1388	34	135	34.77
1389	34	130	36.94
1390	34	132	31.64
1391	34	142	41.85
1392	34	150	61.92
1393	34	156	30.96
1394	34	169	32.05
1395	34	180	38.77
1396	34	182	33.15
1397	34	193	33.7
1398	35	36	73.24
1399	35	37	44.66
1400	35	39	43.5
1401	35	40	41.64
1402	35	41	41.97
1403	35	42	36.5
1404	35	45	36.5
1405	35	46	36.5
1406	35	47	37.17
1407	35	48	37.5
1408	35	49	32.17
1409	35	50	33.83
1410	35	54	35.5
1411	35	57	34.1
1412	35	58	34.1
1413	35	66	32.63
1414	35	67	33.84
1415	35	78	33.84
1416	35	89	70.42
1417	35	91	30.51
1418	35	110	54.79
1419	35	102	42.3
1420	35	109	54.79
1421	35	112	34.25
1422	35	113	33.42
1423	35	117	38.94
1424	35	118	36.3
1425	35	120	38.94
1426	35	121	36.62
1427	35	126	31.11
1428	35	127	34.52
1429	35	135	40
1430	35	130	38.55
1431	35	132	34.38
1432	35	142	35.69
1433	35	150	75.34
1434	35	156	30.41
1435	35	169	32.33
1436	35	178	31.92
1437	35	180	35.21
1438	35	182	33.42
1439	35	191	34.25
1440	35	193	38.08
1441	36	37	38.87
1442	36	39	37.83
1443	36	40	38.03
1444	36	41	36.39
1445	36	42	33.5
1446	36	45	31.5
1447	36	46	31.5
1448	36	47	33.5
1449	36	48	35.17
1450	36	49	31.17
1451	36	50	32.83
1452	36	54	30.83
1453	36	78	32.25
1454	36	89	97.18
1455	36	110	51.27
1456	36	102	36.07
1457	36	109	52.68
1458	36	112	30.99
1459	36	117	33.79
1460	36	118	30.28
1461	36	120	34.09
1462	36	121	33.23
1463	36	126	30.16
1464	36	127	30.99
1465	36	135	36.31
1466	36	130	37.9
1467	36	132	32.25
1468	36	142	32.92
1469	36	150	68.45
1470	36	178	31.69
1471	36	180	32.82
1472	36	191	30.99
1473	36	193	32.68
1474	37	40	36.07
1475	37	41	33.11
1476	37	42	34.17
1477	37	43	50.37
1478	37	44	51.6
1479	37	45	35.17
1480	37	46	35.17
1481	37	47	35.5
1482	37	48	31.83
1483	37	49	32.17
1484	37	50	33.83
1485	37	54	35.17
1486	37	65	44.74
1487	37	67	49.64
1488	37	78	51.74
1489	37	89	36.06
1490	37	110	58.62
1491	37	102	33.11
1492	37	107	50.86
1493	37	108	53.58
1494	37	109	58.62
1495	37	112	52.05
1496	37	113	53.01
1497	37	115	51.33
1498	37	116	51.36
1499	37	117	37.12
1500	37	118	53.29
1501	37	120	38.33
1502	37	121	41.23
1503	37	127	54.48
1504	37	135	37.23
1505	37	130	32.74
1506	37	132	53.14
1507	37	142	38.46
1508	37	145	35.17
1509	37	150	54.48
1510	37	156	50.6
1511	37	157	54.4
1512	37	169	53.25
1513	37	178	50.81
1514	37	180	54.07
1515	37	182	53.01
1516	37	191	50.84
1517	37	193	53.56
1518	37	194	43.69
1519	38	39	51.67
1520	38	40	45.83
1521	38	41	44.17
1522	38	42	32.67
1523	38	43	35.5
1524	38	44	35.5
1525	38	45	36
1526	38	46	36
1527	38	47	37.67
1528	38	48	37.33
1529	38	49	30
1530	38	50	31.67
1531	38	54	34.33
1532	38	57	39.5
1533	38	58	38.83
1534	38	66	31.75
1535	38	85	95
1536	38	91	45.93
1537	38	110	33.17
1538	38	102	42.83
1539	38	107	34.17
1540	38	108	35.83
1541	38	109	33.17
1542	38	112	39.83
1543	38	113	39.83
1544	38	115	30.17
1545	38	116	34.17
1546	38	117	30.67
1547	38	118	40.67
1548	38	121	30.5
1549	38	126	30.5
1550	38	135	30.5
1551	38	130	41.33
1552	38	132	31
1553	38	142	33.17
1554	38	156	39.5
1555	38	169	39.83
1556	38	178	31
1557	38	180	32.67
1558	38	182	39.83
1559	38	191	39.83
1560	39	40	64.83
1561	39	41	64.83
1562	39	42	30.67
1563	39	47	33.67
1564	39	48	31.33
1565	39	50	31.33
1566	39	57	47.17
1567	39	58	47.17
1568	39	67	32.33
1569	39	78	38.33
1570	39	85	50
1571	39	89	36.17
1572	39	91	52.71
1573	39	110	38.5
1574	39	102	64.83
1575	39	108	30.17
1576	39	109	38.5
1577	39	112	53.83
1578	39	113	59.83
1579	39	117	41
1580	39	118	62
1581	39	120	37.67
1582	39	121	37.5
1583	39	126	30.5
1584	39	127	40.5
1585	39	135	34.83
1586	39	130	58.33
1587	39	132	32.67
1588	39	142	34.83
1589	39	150	36.83
1590	39	156	40.17
1591	39	169	59.83
1592	39	178	34.33
1593	39	180	30.67
1594	39	182	59.83
1595	39	191	53.83
1596	39	193	32.5
1597	40	41	86.89
1598	40	42	37.5
1599	40	43	31.15
1600	40	44	30.82
1601	40	45	35.83
1602	40	46	35.83
1603	40	47	37.83
1604	40	48	35.5
1605	40	49	42.17
1606	40	50	43.83
1607	40	54	35.5
1608	40	57	37.7
1609	40	58	37.7
1610	40	78	35.25
1611	40	85	44.17
1612	40	89	36.39
1613	40	91	45.76
1614	40	110	40.33
1615	40	102	85.25
1616	40	107	31.15
1617	40	108	33.11
1618	40	109	40.33
1619	40	112	73.77
1620	40	113	69.84
1621	40	115	34.43
1622	40	116	32.79
1623	40	117	41.15
1624	40	118	82.79
1625	40	120	39.51
1626	40	121	38.69
1627	40	126	33.44
1628	40	127	39.02
1629	40	135	36.72
1630	40	130	74.59
1631	40	132	34.26
1632	40	142	36.39
1633	40	150	37.38
1634	40	156	45.25
1635	40	169	68.2
1636	40	178	34.59
1637	40	180	33.28
1638	40	182	69.84
1639	40	191	73.77
1640	40	193	37.05
1641	40	194	30.66
1642	41	42	34.5
1643	41	43	33.11
1644	41	44	32.79
1645	41	45	37.83
1646	41	46	37.83
1647	41	47	41.17
1648	41	48	37.17
1649	41	49	35.5
1650	41	50	37.17
1651	41	54	37.17
1652	41	57	34.1
1653	41	58	35.74
1654	41	78	33.28
1655	41	85	42.5
1656	41	89	34.75
1657	41	91	43.39
1658	41	110	37.05
1659	41	102	98.36
1660	41	107	32.46
1661	41	108	36.39
1662	41	109	37.05
1663	41	112	72.13
1664	41	113	66.56
1665	41	115	31.15
1666	41	116	35.74
1667	41	117	38.85
1668	41	118	92.62
1669	41	120	37.21
1670	41	121	35.41
1671	41	126	34.43
1672	41	127	39.67
1673	41	135	36.39
1674	41	130	72.95
1675	41	132	30.98
1676	41	142	31.48
1677	41	150	36.07
1678	41	156	48.52
1679	41	169	68.2
1680	41	178	32.3
1681	41	180	33.28
1682	41	182	66.56
1683	41	191	72.13
1684	41	193	35.08
1685	42	43	80.83
1686	42	44	80.17
1687	42	45	83.33
1688	42	46	81.67
1689	42	47	78.33
1690	42	48	71.67
1691	42	49	80
1692	42	50	81.67
1693	42	54	88.33
1694	42	57	31.5
1695	42	58	31.5
1696	42	66	30.35
1697	42	67	39.33
1698	42	78	35.67
1699	42	85	32.67
1700	42	89	31.83
1701	42	110	39.5
1702	42	102	33.5
1703	42	107	87.5
1704	42	108	75.83
1705	42	109	39.5
1706	42	112	30.5
1707	42	115	56.83
1708	42	116	82.5
1709	42	117	36
1710	42	118	33
1711	42	120	37.33
1712	42	121	38.83
1713	42	127	38.17
1714	42	135	41.5
1715	42	130	32.33
1716	42	132	34.33
1717	42	142	38.5
1718	42	150	34.83
1719	42	156	30.5
1720	42	157	46
1721	42	178	32
1722	42	180	37.33
1723	42	193	39.17
1724	43	44	98.77
1725	43	45	89.17
1726	43	46	87.5
1727	43	47	84.17
1728	43	48	75.83
1729	43	49	67.5
1730	43	50	69.17
1731	43	54	89.17
1732	43	65	48.59
1733	43	66	30.53
1734	43	67	52.47
1735	43	78	51.48
1736	43	85	35.5
1737	43	87	30.37
1738	43	110	55.06
1739	43	102	32.13
1740	43	107	92.59
1741	43	108	90.12
1742	43	109	55.06
1743	43	112	49.14
1744	43	113	47.9
1745	43	115	72.84
1746	43	116	87.65
1747	43	117	32.27
1748	43	118	51.98
1749	43	120	32.88
1750	43	121	35.38
1751	43	127	54.81
1752	43	135	34.77
1753	43	128	30.49
1754	43	130	31.13
1755	43	132	50.25
1756	43	142	33.54
1757	43	145	37.28
1758	43	150	52.35
1759	43	156	47.41
1760	43	157	61.85
1761	43	158	31.85
1762	43	169	47.16
1763	43	178	50.99
1764	43	180	54.44
1765	43	182	47.9
1766	43	191	47.9
1767	43	193	54.07
1768	43	194	45.31
1769	44	45	88.5
1770	44	46	86.83
1771	44	47	83.5
1772	44	48	75.17
1773	44	49	66.83
1774	44	50	68.5
1775	44	54	88.5
1776	44	65	47.31
1777	44	66	30.53
1778	44	67	51.23
1779	44	78	50.25
1780	44	85	35.5
1781	44	87	30.37
1782	44	110	55.06
1783	44	102	31.8
1784	44	107	91.36
1785	44	108	88.89
1786	44	109	55.06
1787	44	112	47.9
1788	44	113	49.14
1789	44	115	71.6
1790	44	116	86.42
1791	44	117	32.27
1792	44	118	50.74
1793	44	120	32.88
1794	44	121	35.38
1795	44	127	54.81
1796	44	135	34.77
1797	44	128	30.49
1798	44	130	30.81
1799	44	132	49.01
1800	44	136	30.73
1801	44	142	33.54
1802	44	145	38.27
1803	44	150	52.35
1804	44	156	48.64
1805	44	157	63.09
1806	44	158	31.85
1807	44	169	48.4
1808	44	178	49.75
1809	44	180	53.21
1810	44	182	49.14
1811	44	191	46.67
1812	44	193	54.07
1813	44	194	44.07
1814	45	46	98.33
1815	45	47	88.33
1816	45	48	83.33
1817	45	49	73.33
1818	45	50	75
1819	45	51	30
1820	45	54	93.33
1821	45	57	31.5
1822	45	58	32.17
1823	45	65	31.67
1824	45	66	30.7
1825	45	67	39
1826	45	78	36
1827	45	85	36
1828	45	110	39.5
1829	45	102	37.83
1830	45	107	84.17
1831	45	108	85.83
1832	45	109	39.5
1833	45	112	31.5
1834	45	115	58.5
1835	45	116	80.83
1836	45	117	35.67
1837	45	118	35.33
1838	45	120	36.33
1839	45	121	36.5
1840	45	127	39.17
1841	45	135	40.5
1842	45	130	36.33
1843	45	132	33
1844	45	142	37.17
1845	45	150	34.83
1846	45	156	31.17
1847	45	157	44.33
1848	45	178	33.33
1849	45	180	36
1850	45	191	30.83
1851	45	193	37.83
1852	46	47	86.67
1853	46	48	81.67
1854	46	49	71.67
1855	46	50	73.33
1856	46	51	30.33
1857	46	54	91.67
1858	46	57	31.5
1859	46	58	32.17
1860	46	65	31.67
1861	46	66	30.7
1862	46	67	39
1863	46	78	36
1864	46	85	36
1865	46	110	39.5
1866	46	102	37.83
1867	46	107	82.5
1868	46	108	84.17
1869	46	109	39.5
1870	46	112	31.5
1871	46	115	58.5
1872	46	116	79.17
1873	46	117	35.67
1874	46	118	35.33
1875	46	120	36.33
1876	46	121	36.5
1877	46	127	39.17
1878	46	135	40.5
1879	46	130	36.33
1880	46	132	33
1881	46	142	37.17
1882	46	150	34.83
1883	46	156	31.17
1884	46	157	44.33
1885	46	178	33.33
1886	46	180	36
1887	46	191	30.83
1888	46	193	37.83
1889	47	48	81.67
1890	47	49	70
1891	47	50	71.67
1892	47	54	85
1893	47	57	30.83
1894	47	58	31.5
1895	47	65	30
1896	47	66	33.16
1897	47	67	37.33
1898	47	78	32.67
1899	47	85	37.67
1900	47	89	31.83
1901	47	91	31.69
1902	47	110	39.5
1903	47	100	30
1904	47	102	41.17
1905	47	107	79.17
1906	47	108	90.83
1907	47	109	39.5
1908	47	112	31.5
1909	47	113	31.83
1910	47	115	60.83
1911	47	116	74.17
1912	47	117	37
1913	47	118	38.67
1914	47	120	37
1915	47	121	35.5
1916	47	127	38.17
1917	47	135	38.17
1918	47	130	34.67
1919	47	132	35.33
1920	47	142	35.5
1921	47	150	33.83
1922	47	156	35.5
1923	47	157	42.67
1924	47	169	30.83
1925	47	178	35.33
1926	47	180	37.33
1927	47	182	31.83
1928	47	191	30.83
1929	47	193	37.17
1930	48	49	70
1931	48	50	71.67
1932	48	54	80
1933	48	57	33.5
1934	48	58	33.83
1935	48	66	31.75
1936	48	67	36.67
1937	48	78	31.67
1938	48	85	37.33
1939	48	89	33.5
1940	48	110	41.17
1941	48	102	37.17
1942	48	107	74.17
1943	48	108	75.83
1944	48	109	42.17
1945	48	115	64.5
1946	48	116	72.5
1947	48	117	36
1948	48	118	33
1949	48	120	37.67
1950	48	121	34.83
1951	48	127	35.17
1952	48	135	40.5
1953	48	130	34.67
1954	48	132	33.33
1955	48	142	37.17
1956	48	150	32.83
1957	48	156	30.83
1958	48	157	44.67
1959	48	178	34.33
1960	48	180	37.67
1961	48	193	36.5
1962	48	194	31
1963	144	51	45.08
1964	144	52	59.84
1965	144	53	46.86
1966	144	55	51.16
1967	144	61	53.61
1968	144	62	36.78
1969	144	153	42.8
1970	144	64	50.43
1971	144	69	57.97
1972	144	70	53.87
1973	144	154	39.6
1974	144	71	90.16
1975	144	72	56.07
1976	144	74	43.28
1977	144	77	54.06
1978	144	82	55.65
1979	144	86	58.84
1980	144	87	53.65
1981	144	93	69.57
1982	144	95	56.67
1983	144	96	42.13
1984	144	97	51.9
1985	144	98	58.62
1986	144	99	47.36
1987	144	100	44.5
1988	144	101	53.47
1989	144	103	42.38
1990	144	104	42.06
1991	144	105	39.68
1992	144	114	56.81
1993	144	119	39.78
1994	144	122	47.85
1995	144	124	61.24
1996	144	128	51.16
1997	144	129	47.36
1998	144	131	51.97
1999	144	133	48.02
2000	144	140	47.36
2001	144	147	90.58
2002	144	149	39.78
2003	144	158	47.08
2004	144	159	40.51
2005	144	160	41.97
2006	144	161	39.34
2007	144	163	42.54
2008	144	166	52.6
2009	144	170	68.26
2010	144	171	60.29
2011	144	172	69.85
2012	144	177	59.42
2013	144	181	52.04
2014	144	186	39.13
2015	144	187	40.65
2016	144	188	46.89
2017	144	190	46.53
2018	49	50	98.33
2019	49	54	76.67
2020	49	66	30.7
2021	49	67	34
2022	49	78	30.67
2023	49	85	30
2024	49	110	35.5
2025	49	102	33.83
2026	49	107	74.17
2027	49	108	67.5
2028	49	109	36.83
2029	49	115	58.17
2030	49	116	79.17
2031	49	117	33.33
2032	49	120	35.33
2033	49	121	35.83
2034	49	127	34.5
2035	49	135	39.17
2036	49	130	34.67
2037	49	132	31.67
2038	49	142	37.83
2039	49	145	30.5
2040	49	150	33.5
2041	49	157	46
2042	49	178	31.33
2043	49	180	35.67
2044	49	193	34.5
2045	50	54	78.33
2046	50	57	31.5
2047	50	58	31.5
2048	50	66	32.46
2049	50	67	35.67
2050	50	78	32.33
2051	50	85	31.67
2052	50	89	31.17
2053	50	91	30.34
2054	50	110	37.17
2055	50	102	35.5
2056	50	107	75.83
2057	50	108	69.17
2058	50	109	38.5
2059	50	112	30.5
2060	50	115	59.83
2061	50	116	80.83
2062	50	117	35
2063	50	118	31.33
2064	50	120	37
2065	50	121	37.5
2066	50	127	36.17
2067	50	135	40.83
2068	50	130	36.33
2069	50	132	33.33
2070	50	142	39.5
2071	50	145	30.5
2072	50	150	35.17
2073	50	157	44.33
2074	50	178	33
2075	50	180	37.33
2076	50	191	30.5
2077	50	193	36.17
2078	51	52	40.85
2079	51	53	36.86
2080	51	55	34.07
2081	51	61	40
2082	51	62	60
2083	51	153	55.34
2084	51	64	37.63
2085	51	69	40
2086	51	70	42.2
2087	51	154	56.53
2088	51	71	45.59
2089	51	72	38.98
2090	51	74	58.9
2091	51	77	37.63
2092	51	82	41.69
2093	51	86	39.83
2094	51	87	37.54
2095	51	93	40
2096	51	95	41.86
2097	51	96	36.27
2098	51	97	36.19
2099	51	98	44.83
2100	51	99	38.05
2101	51	100	40.17
2102	51	101	41.78
2103	51	103	56.61
2104	51	104	56.61
2105	51	105	58.81
2106	51	114	38.14
2107	51	119	55.51
2108	51	122	39.24
2109	51	124	47.03
2110	51	128	36.44
2111	51	129	38.39
2112	51	131	39.66
2113	51	133	40.42
2114	51	140	38.05
2115	51	147	43.22
2116	51	149	57.54
2117	51	158	37.37
2118	51	159	50.42
2119	51	160	51.61
2120	51	161	54.15
2121	51	163	58.31
2122	51	166	41.44
2123	51	170	40.85
2124	51	171	43.73
2125	51	172	45.08
2126	51	177	41.19
2127	51	181	37.37
2128	51	186	57.12
2129	51	187	53.14
2130	51	188	40.17
2131	51	190	38.39
2132	52	53	50
2133	52	55	47.54
2134	52	61	54.1
2135	52	62	35.76
2136	52	153	40.74
2137	52	64	48.36
2138	52	69	55.57
2139	52	70	56.07
2140	52	154	38.11
2141	52	71	63.11
2142	52	72	54.92
2143	52	74	40.76
2144	52	77	49.67
2145	52	82	48.36
2146	52	86	53.61
2147	52	87	49.59
2148	52	93	90.98
2149	52	95	53.28
2150	52	96	48.36
2151	52	97	49.59
2152	52	98	60.25
2153	52	99	50
2154	52	100	45
2155	52	101	54.96
2156	52	103	39.34
2157	52	104	37.54
2158	52	105	39.34
2159	52	114	50.33
2160	52	119	35.33
2161	52	122	53.31
2162	52	124	63.22
2163	52	128	48.36
2164	52	129	50
2165	52	131	53.93
2166	52	133	52.48
2167	52	140	48.35
2168	52	147	61.48
2169	52	149	37.62
2170	52	158	43.85
2171	52	159	37.3
2172	52	160	40.25
2173	52	161	39.59
2174	52	163	39.51
2175	52	166	54.84
2176	52	170	82.79
2177	52	171	64.26
2178	52	172	63.11
2179	52	177	52.46
2180	52	181	47.13
2181	52	186	36.07
2182	52	187	36.64
2183	52	188	50
2184	52	190	49.17
2185	53	55	46.36
2186	53	61	51.65
2187	53	62	31.95
2188	53	153	30.74
2189	53	64	72.81
2190	53	69	55.79
2191	53	70	51.49
2192	53	154	30.25
2193	53	71	47.52
2194	53	72	52.98
2195	53	74	31.93
2196	53	77	60.74
2197	53	82	61.4
2198	53	86	52.31
2199	53	87	74.88
2200	53	93	50.33
2201	53	95	63.06
2202	53	96	61.9
2203	53	97	95.87
2204	53	98	53.22
2205	53	99	75.54
2206	53	100	57.58
2207	53	101	63.14
2208	53	103	32.64
2209	53	104	31.98
2210	53	105	31.98
2211	53	114	53.14
2212	53	119	32.4
2213	53	122	77.69
2214	53	124	47.93
2215	53	128	77.77
2216	53	129	76.36
2217	53	131	50.33
2218	53	133	74.38
2219	53	140	71.07
2220	53	147	47.02
2221	53	149	32.4
2222	53	158	54.55
2223	53	159	32.73
2224	53	160	33.22
2225	53	161	33.72
2226	53	163	32.48
2227	53	166	48.93
2228	53	170	50.99
2229	53	171	53.14
2230	53	172	49.5
2231	53	177	49.83
2232	53	181	74.38
2233	53	186	34.3
2234	53	187	30.91
2235	53	188	76.78
2236	53	190	76.36
2237	54	57	31.5
2238	54	58	31.5
2239	54	65	31.67
2240	54	66	32.11
2241	54	67	40.33
2242	54	78	36
2243	54	85	34.33
2244	54	110	39.5
2245	54	102	36.17
2246	54	107	89.17
2247	54	108	79.17
2248	54	109	39.5
2249	54	112	31.5
2250	54	115	56.83
2251	54	116	82.5
2252	54	117	35.33
2253	54	118	34.67
2254	54	120	35.67
2255	54	121	37.17
2256	54	127	38.5
2257	54	135	38.5
2258	54	130	36.33
2259	54	132	33
2260	54	142	37.17
2261	54	150	33.5
2262	54	156	30.83
2263	54	157	46
2264	54	178	33
2265	54	180	37.67
2266	54	191	31.5
2267	54	193	39.17
2268	55	61	47.38
2269	55	62	35.59
2270	55	153	34.64
2271	55	64	48.7
2272	55	69	56.96
2273	55	70	62.42
2274	55	154	30.48
2275	55	71	45.57
2276	55	72	45.57
2277	55	74	35.04
2278	55	77	55.65
2279	55	82	56.23
2280	55	86	53.62
2281	55	87	51.31
2282	55	93	52.17
2283	55	95	56.52
2284	55	96	45.25
2285	55	97	51.61
2286	55	98	57.32
2287	55	99	45.37
2288	55	100	47.83
2289	55	101	51.65
2290	55	103	32.7
2291	55	104	32.7
2292	55	105	32.22
2293	55	114	54.35
2294	55	119	36.59
2295	55	122	47.69
2296	55	124	48.18
2297	55	128	52.32
2298	55	129	45.7
2299	55	131	60.66
2300	55	133	46.86
2301	55	140	49.01
2302	55	147	51.16
2303	55	149	37.9
2304	55	158	49.42
2305	55	159	35.55
2306	55	160	36.28
2307	55	161	36.13
2308	55	163	34.29
2309	55	166	59.43
2310	55	170	50
2311	55	171	52.06
2312	55	172	54.15
2313	55	177	61.74
2314	55	181	53.5
2315	55	186	37.83
2316	55	187	36.88
2317	55	188	47.7
2318	55	190	47.36
2319	152	59	79.03
2320	152	60	72.22
2321	152	75	46.88
2322	152	76	41.09
2323	152	83	39.69
2324	152	136	44.15
2325	152	139	82.81
2326	152	173	34.06
2327	152	174	37.66
2328	56	80	60.82
2329	56	148	70.78
2330	56	167	66.97
2331	56	185	67.49
2332	56	189	67.66
2333	57	58	98.36
2334	57	67	35.57
2335	57	78	32.95
2336	57	85	37.17
2337	57	91	38.64
2338	57	110	42.62
2339	57	102	35.08
2340	57	107	30.49
2341	57	109	42.62
2342	57	112	35.08
2343	57	113	32.46
2344	57	115	33.11
2345	57	116	30.49
2346	57	117	30.33
2347	57	118	33.93
2348	57	120	31.31
2349	57	121	35.08
2350	57	127	35.08
2351	57	135	30.82
2352	57	130	37.21
2353	57	132	34.92
2354	57	142	36.07
2355	57	157	30
2356	57	169	32.46
2357	57	178	34.59
2358	57	180	31.64
2359	57	182	32.46
2360	57	191	35.08
2361	57	193	33.77
2362	58	67	37.21
2363	58	78	34.59
2364	58	85	36.5
2365	58	91	38.64
2366	58	110	40.98
2367	58	102	36.72
2368	58	107	30.49
2369	58	108	30.49
2370	58	109	40.98
2371	58	112	35.08
2372	58	113	32.46
2373	58	115	33.11
2374	58	116	30.49
2375	58	117	30.98
2376	58	118	35.57
2377	58	120	31.97
2378	58	121	34.1
2379	58	127	33.44
2380	58	135	31.8
2381	58	130	37.21
2382	58	132	33.28
2383	58	142	35.08
2384	58	157	30
2385	58	169	34.1
2386	58	178	36.23
2387	58	180	30.33
2388	58	182	32.46
2389	58	191	35.08
2390	58	193	33.77
2391	59	60	83.06
2392	59	75	45.81
2393	59	76	44.35
2394	59	83	47.42
2395	59	136	35.85
2396	59	139	85.48
2397	59	173	30.32
2398	59	174	45.97
2399	60	75	44.6
2400	60	76	44.76
2401	60	83	46.83
2402	60	136	32.68
2403	60	139	84.92
2404	60	174	45.4
2405	61	62	37.63
2406	61	153	36.8
2407	61	64	48.85
2408	61	69	58.2
2409	61	70	50.82
2410	61	154	34.67
2411	61	71	59.18
2412	61	72	80.33
2413	61	74	39.41
2414	61	77	52.62
2415	61	82	63.11
2416	61	86	95.08
2417	61	87	47.3
2418	61	93	53.44
2419	61	95	61.97
2420	61	96	46.72
2421	61	97	51.23
2422	61	98	60.57
2423	61	99	47.85
2424	61	100	45
2425	61	101	61.07
2426	61	103	35.9
2427	61	104	36.39
2428	61	105	35.57
2429	61	114	95.08
2430	61	119	39.75
2431	61	122	52.48
2432	61	124	54.13
2433	61	128	48.03
2434	61	129	48.18
2435	61	131	50.82
2436	61	133	54.13
2437	61	140	50
2438	61	147	57.7
2439	61	149	36.97
2440	61	158	46.31
2441	61	159	35
2442	61	160	36.97
2443	61	161	35.66
2444	61	163	37.05
2445	61	166	52.7
2446	61	170	54.26
2447	61	171	45.57
2448	61	172	50.98
2449	61	177	52.95
2450	61	181	46.64
2451	61	186	37.87
2452	61	187	35.16
2453	61	188	48.03
2454	61	190	47.69
2455	62	153	47.2
2456	62	64	34.07
2457	62	69	36.78
2458	62	70	34.75
2459	62	154	45.17
2460	62	71	37.97
2461	62	72	37.97
2462	62	74	50.59
2463	62	77	34.58
2464	62	82	35.93
2465	62	86	35.59
2466	62	87	35.17
2467	62	93	36.61
2468	62	95	35.42
2469	62	96	33.73
2470	62	97	32.12
2471	62	98	36.02
2472	62	99	34.66
2473	62	100	33.73
2474	62	101	37.37
2475	62	103	47.12
2476	62	104	48.14
2477	62	105	49.66
2478	62	114	37.29
2479	62	119	42.12
2480	62	122	33.98
2481	62	124	39.07
2482	62	128	35.08
2483	62	129	34.66
2484	62	131	34.92
2485	62	133	36.86
2486	62	140	33.47
2487	62	147	36.27
2488	62	149	49.07
2489	62	158	32.63
2490	62	159	41.95
2491	62	160	41.44
2492	62	161	45.34
2493	62	163	48.14
2494	62	166	33.47
2495	62	170	37.12
2496	62	171	37.97
2497	62	172	36.44
2498	62	177	33.39
2499	62	181	33.98
2500	62	186	44.24
2501	62	187	42.97
2502	62	188	36.44
2503	62	190	34.66
2504	63	123	85.74
2505	63	162	88.76
2506	63	164	85.76
2507	153	64	34.32
2508	153	69	37.2
2509	153	70	38.47
2510	153	154	81.6
2511	153	71	42.21
2512	153	72	39.92
2513	153	74	79.5
2514	153	77	34.8
2515	153	82	33.68
2516	153	86	36.56
2517	153	87	36.48
2518	153	93	40.88
2519	153	95	34.32
2520	153	96	31.39
2521	153	98	39.67
2522	153	99	37.69
2523	153	100	33.92
2524	153	101	36.2
2525	153	103	81.52
2526	153	104	78
2527	153	105	79.6
2528	153	114	35.6
2529	153	119	56.96
2530	153	122	36.53
2531	153	124	40
2532	153	128	34.8
2533	153	129	37.69
2534	153	131	39.43
2535	153	133	37.36
2536	153	140	33.06
2537	153	147	41.68
2538	153	149	53.28
2539	153	158	31.68
2540	153	159	54.24
2541	153	160	53.6
2542	153	161	53.6
2543	153	163	86.8
2544	153	166	40.98
2545	153	170	42.48
2546	153	171	36.88
2547	153	172	39.44
2548	153	177	38
2549	153	181	36.32
2550	153	186	62.8
2551	153	187	53.6
2552	153	188	36.97
2553	153	190	37.69
2554	64	69	54.35
2555	64	70	48.87
2556	64	154	30.8
2557	64	71	48.2
2558	64	72	49.02
2559	64	74	32.52
2560	64	77	55.8
2561	64	82	60.14
2562	64	86	54.35
2563	64	87	79.93
2564	64	93	52.9
2565	64	95	61.59
2566	64	96	53.61
2567	64	97	74.82
2568	64	98	55.69
2569	64	99	77.27
2570	64	100	59.33
2571	64	101	54.3
2572	64	103	34.13
2573	64	104	31.75
2574	64	105	32.54
2575	64	114	54.35
2576	64	119	33.26
2577	64	122	76.45
2578	64	124	50.17
2579	64	128	78.26
2580	64	129	78.1
2581	64	131	50.33
2582	64	133	77.27
2583	64	140	70.66
2584	64	147	51.3
2585	64	149	32.39
2586	64	158	62.41
2587	64	159	31.75
2588	64	160	32.77
2589	64	161	32.48
2590	64	163	32.54
2591	64	166	49.35
2592	64	170	56.52
2593	64	171	51.76
2594	64	172	51.23
2595	64	177	56.52
2596	64	181	80.66
2597	64	186	34.2
2598	64	187	32.25
2599	64	188	76.23
2600	64	190	76.45
2601	65	66	93.86
2602	65	67	47.44
2603	65	78	47.69
2604	65	110	46.54
2605	65	107	47.82
2606	65	108	47.56
2607	65	109	46.54
2608	65	112	48.33
2609	65	113	42.95
2610	65	115	47.31
2611	65	116	48.08
2612	65	118	47.18
2613	65	126	35.08
2614	65	127	44.23
2615	65	132	47.18
2616	65	145	37.05
2617	65	149	30.64
2618	65	150	49.1
2619	65	156	44.74
2620	65	157	44.36
2621	65	169	44.74
2622	65	178	50.51
2623	65	180	44.1
2624	65	182	44.23
2625	65	191	47.05
2626	65	193	44.74
2627	65	194	50.77
2628	66	67	34.21
2629	66	78	30
2630	66	85	31.75
2631	66	110	31.58
2632	66	108	30.53
2633	66	109	31.58
2634	66	112	31.23
2635	66	115	35.79
2636	66	126	35.09
2637	66	130	30
2638	66	132	31.75
2639	66	150	30.88
2640	66	156	32.28
2641	66	178	34.91
2642	66	180	30.7
2643	66	194	35.26
2644	67	78	69.52
2645	67	85	30
2646	67	91	31.69
2647	67	110	47.98
2648	67	97	31.07
2649	67	107	52.72
2650	67	108	52.47
2651	67	109	47.98
2652	67	112	46.14
2653	67	113	41.81
2654	67	115	51.93
2655	67	116	53.7
2656	67	117	45.76
2657	67	118	45.61
2658	67	120	47.27
2659	67	121	45.38
2660	67	127	50.83
2661	67	135	39.23
2662	67	130	30
2663	67	132	52.14
2664	67	142	49.38
2665	67	145	34.17
2666	67	150	51.79
2667	67	156	40.36
2668	67	157	53.57
2669	67	169	42.05
2670	67	178	53.1
2671	67	180	62.14
2672	67	182	41.81
2673	67	191	46.14
2674	67	193	51.07
2675	67	194	40.48
2676	68	73	46.3
2677	68	79	39.05
2678	68	81	55.15
2679	68	92	33.8
2680	68	94	54.45
2681	68	106	48.78
2682	68	137	70
2683	68	141	74
2684	68	143	74.65
2685	68	146	40.8
2686	68	184	50.35
2687	68	192	41.35
2688	68	195	53
2689	69	70	53.71
2690	69	154	36.4
2691	69	71	51.64
2692	69	72	60.66
2693	69	74	39.08
2694	69	77	76.09
2695	69	78	30.23
2696	69	82	67.39
2697	69	86	63.04
2698	69	87	61.68
2699	69	93	63.62
2700	69	95	69.57
2701	69	96	62.13
2702	69	97	61.68
2703	69	98	59.92
2704	69	99	55.12
2705	69	100	52.67
2706	69	101	78.1
2707	69	103	37.94
2708	69	104	36.03
2709	69	105	38.73
2710	69	114	63.04
2711	69	119	39.2
2712	69	122	56.94
2713	69	124	57.6
2714	69	128	61.59
2715	69	129	55.12
2716	69	131	53.93
2717	69	133	57.77
2718	69	140	57.77
2719	69	147	57.97
2720	69	149	40.94
2721	69	158	52.77
2722	69	159	38.18
2723	69	160	40.8
2724	69	161	38.03
2725	69	163	38.1
2726	69	166	54.88
2727	69	170	60.87
2728	69	171	58.38
2729	69	172	54.15
2730	69	177	57.39
2731	69	181	59.64
2732	69	186	40.14
2733	69	187	39.06
2734	69	188	57.38
2735	69	190	55.12
2736	70	154	36.05
2737	70	71	55.08
2738	70	72	51.48
2739	70	74	41.09
2740	70	77	53.06
2741	70	82	54.19
2742	70	86	50.65
2743	70	87	47.18
2744	70	93	56.29
2745	70	95	56.29
2746	70	96	45.9
2747	70	97	49.76
2748	70	98	75.2
2749	70	99	50
2750	70	100	52.33
2751	70	101	53.31
2752	70	103	38.55
2753	70	104	37.42
2754	70	105	37.42
2755	70	114	48.06
2756	70	119	37.66
2757	70	122	48.84
2758	70	124	58.26
2759	70	128	47.26
2760	70	129	50.83
2761	70	131	72.13
2762	70	133	48.35
2763	70	140	54.79
2764	70	147	53.55
2765	70	149	37.82
2766	70	158	49.92
2767	70	159	36.53
2768	70	160	37.18
2769	70	161	35.4
2770	70	163	38.23
2771	70	166	83.33
2772	70	170	57.74
2773	70	171	51.77
2774	70	172	58.55
2775	70	177	67.74
2776	70	181	49.6
2777	70	186	37.9
2778	70	187	36.69
2779	70	188	52.46
2780	70	190	52.48
2781	154	71	40.08
2782	154	72	36.97
2783	154	74	85.38
2784	154	77	34.16
2785	154	82	33.04
2786	154	86	34
2787	154	87	34.88
2788	154	93	37.36
2789	154	95	32.4
2790	154	98	38.05
2791	154	99	35.7
2792	154	100	32.08
2793	154	101	36.53
2794	154	103	82.8
2795	154	104	83.6
2796	154	105	87.6
2797	154	114	33.2
2798	154	119	60.16
2799	154	122	39.01
2800	154	124	37.69
2801	154	128	34
2802	154	129	35.7
2803	154	131	36.64
2804	154	133	38.02
2805	154	140	32.23
2806	154	147	39.6
2807	154	149	56.8
2808	154	159	54.24
2809	154	160	52.64
2810	154	161	53.6
2811	154	163	89.2
2812	154	166	38.54
2813	154	170	39.92
2814	154	171	35.76
2815	154	172	37.36
2816	154	177	35.6
2817	154	181	34.72
2818	154	186	62.48
2819	154	187	53.92
2820	154	188	35
2821	154	190	35.7
2822	71	72	60.98
2823	71	74	44.45
2824	71	77	48.03
2825	71	82	52.3
2826	71	86	57.54
2827	71	87	49.59
2828	71	93	63.93
2829	71	95	51.8
2830	71	96	42.3
2831	71	97	47.3
2832	71	98	61.23
2833	71	99	50.5
2834	71	100	45.33
2835	71	101	56.12
2836	71	103	44.26
2837	71	104	41.8
2838	71	105	40.66
2839	71	114	55.25
2840	71	119	38.77
2841	71	122	50.17
2842	71	124	62.07
2843	71	128	47.54
2844	71	129	50.5
2845	71	131	53.61
2846	71	133	52.98
2847	71	140	48.68
2848	71	147	96.72
2849	71	149	38.28
2850	71	158	43.03
2851	71	159	40.25
2852	71	160	44.18
2853	71	161	39.1
2854	71	163	41.8
2855	71	166	54.18
2856	71	170	63.28
2857	71	171	55.74
2858	71	172	67.05
2859	71	177	56.56
2860	71	181	47.62
2861	71	186	38.52
2862	71	187	39.59
2863	71	188	50.33
2864	71	190	49.67
2865	72	74	41.93
2866	72	77	55.08
2867	72	82	61.48
2868	72	86	77.87
2869	72	87	48.93
2870	72	93	54.92
2871	72	95	61.15
2872	72	96	47.05
2873	72	97	52.54
2874	72	98	61.07
2875	72	99	49.5
2876	72	100	48.5
2877	72	101	62.73
2878	72	103	39.18
2879	72	104	37.38
2880	72	105	39.18
2881	72	114	77.87
2882	72	119	42.05
2883	72	122	52.48
2884	72	124	56.61
2885	72	128	48.85
2886	72	129	49.5
2887	72	131	50.82
2888	72	133	56.61
2889	72	140	48.68
2890	72	147	58.52
2891	72	149	39.43
2892	72	158	47.13
2893	72	159	36.64
2894	72	160	38.44
2895	72	161	38.28
2896	72	163	38.2
2897	72	166	52.38
2898	72	170	55.9
2899	72	171	50.33
2900	72	172	53.93
2901	72	177	54.59
2902	72	181	47.62
2903	72	186	41.8
2904	72	187	35.98
2905	72	188	50.33
2906	72	190	47.85
2907	73	79	68.96
2908	73	81	43.73
2909	73	92	61.4
2910	73	94	69.01
2911	73	106	45.63
2912	73	137	74.9
2913	73	141	49.21
2914	73	143	51.17
2915	73	146	71.45
2916	73	173	34.91
2917	73	174	40.09
2918	73	184	41.17
2919	73	192	67.24
2920	73	195	41.09
2921	74	77	35.21
2922	74	82	36.39
2923	74	86	37.73
2924	74	87	35.97
2925	74	93	41.6
2926	74	95	36.55
2927	74	97	30.59
2928	74	98	42.18
2929	74	99	37.14
2930	74	100	37.9
2931	74	101	38.66
2932	74	103	83.28
2933	74	104	89.16
2934	74	105	92.35
2935	74	114	36.89
2936	74	119	63.53
2937	74	122	39.83
2938	74	124	45.55
2939	74	128	35.04
2940	74	129	37.14
2941	74	131	41.76
2942	74	133	40
2943	74	140	33.11
2944	74	147	41.93
2945	74	149	62.35
2946	74	158	30.92
2947	74	159	58.32
2948	74	160	56.64
2949	74	161	57.65
2950	74	163	89.16
2951	74	166	42.35
2952	74	170	43.11
2953	74	171	40.59
2954	74	172	42.27
2955	74	177	38.07
2956	74	181	35.8
2957	74	186	66.81
2958	74	187	60.5
2959	74	188	37.56
2960	74	190	37.14
2961	75	76	36.51
2962	75	79	36.94
2963	75	83	37.71
2964	75	92	33.98
2965	75	139	47.5
2966	75	146	39.89
2967	75	173	31.09
2968	75	174	36.31
2969	75	184	49.73
2970	76	83	66.71
2971	76	99	31.33
2972	76	100	30.24
2973	76	129	31.33
2974	76	136	37.07
2975	76	139	41.09
2976	76	140	30.12
2977	76	149	30.36
2978	76	173	31.45
2979	76	174	54.22
2980	76	184	35.42
2981	77	82	64.49
2982	77	86	57.25
2983	77	87	60.95
2984	77	93	57.25
2985	77	95	63.77
2986	77	96	63.93
2987	77	97	64.6
2988	77	98	57.15
2989	77	99	56.61
2990	77	100	50.33
2991	77	101	65.37
2992	77	103	34.92
2993	77	104	33.33
2994	77	105	34.29
2995	77	114	56.52
2996	77	119	36.74
2997	77	122	57.77
2998	77	124	57.27
2999	77	128	62.32
3000	77	129	57.44
3001	77	131	50.33
3002	77	133	57.77
3003	77	140	58.6
3004	77	147	54.93
3005	77	149	38.04
3006	77	158	52.34
3007	77	159	34.09
3008	77	160	35.55
3009	77	161	35.84
3010	77	163	34.76
3011	77	166	50.81
3012	77	170	56.52
3013	77	171	56.91
3014	77	172	53.69
3015	77	177	55.94
3016	77	181	60.95
3017	77	186	35.94
3018	77	187	36.45
3019	77	188	56.56
3020	77	190	56.61
3021	78	89	31.41
3022	78	91	35.08
3023	78	110	53.84
3024	78	102	33.28
3025	78	107	53.95
3026	78	108	52.22
3027	78	109	52.67
3028	78	112	52.65
3029	78	113	47.11
3030	78	115	53.37
3031	78	116	51.48
3032	78	117	57.88
3033	78	118	52.2
3034	78	120	60.61
3035	78	121	62.31
3036	78	126	30.32
3037	78	127	50.58
3038	78	135	39.23
3039	78	130	32.26
3040	78	132	53.72
3041	78	142	66.92
3042	78	145	34.07
3043	78	150	53.14
3044	78	156	45.18
3045	78	157	54.05
3046	78	169	47.11
3047	78	178	51.16
3048	78	180	72.09
3049	78	182	47.11
3050	78	191	51.45
3051	78	193	54.07
3052	78	194	42.62
3053	79	81	67.76
3054	79	83	36.14
3055	79	92	65.96
3056	79	94	37.54
3057	79	106	44.16
3058	79	137	70.02
3059	79	141	38.07
3060	79	143	41.37
3061	79	146	72.24
3062	79	174	47.03
3063	79	184	58.3
3064	79	192	69.06
3065	79	195	54.6
3066	80	148	57.84
3067	80	167	64.65
3068	80	185	63.88
3069	80	189	61.47
3070	81	92	34.98
3071	81	94	53.33
3072	81	106	57.26
3073	81	137	44.13
3074	81	141	54.68
3075	81	143	56.12
3076	81	146	41.44
3077	81	184	48.36
3078	81	192	42.09
3079	81	195	70.9
3080	82	86	66.96
3081	82	87	64.89
3082	82	93	55.8
3083	82	95	91.3
3084	82	96	58.03
3085	82	97	66.06
3086	82	98	58.94
3087	82	99	58.1
3088	82	100	60.67
3089	82	101	67.69
3090	82	103	35.71
3091	82	104	34.29
3092	82	105	35.71
3093	82	114	66.23
3094	82	119	35.14
3095	82	122	58.6
3096	82	124	53.31
3097	82	128	63.04
3098	82	129	58.6
3099	82	131	51.48
3100	82	133	57.77
3101	82	140	59.09
3102	82	147	55.65
3103	82	149	36.45
3104	82	157	31.9
3105	82	158	55.84
3106	82	159	32.63
3107	82	160	33.65
3108	82	161	32.77
3109	82	163	33.49
3110	82	166	52.6
3111	82	170	55.8
3112	82	171	53.97
3113	82	172	54.62
3114	82	177	60.58
3115	82	181	64.89
3116	82	186	35.22
3117	82	187	33.7
3118	82	188	58.2
3119	82	190	59.42
3120	83	136	38.78
3121	83	139	42.81
3122	83	174	60.71
3123	83	184	39.86
3124	84	138	88.3
3125	85	91	45.93
3126	85	110	34.17
3127	85	102	40.83
3128	85	107	34.17
3129	85	108	35.83
3130	85	109	34.17
3131	85	112	38.17
3132	85	113	39.83
3133	85	115	30.17
3134	85	116	34.17
3135	85	118	39
3136	85	121	30.17
3137	85	126	30.5
3138	85	135	32.17
3139	85	130	41.33
3140	85	132	32.67
3141	85	142	32.83
3142	85	156	39.5
3143	85	169	39.83
3144	85	178	32
3145	85	180	33.67
3146	85	182	39.83
3147	85	191	38.17
3148	86	87	54.38
3149	86	93	58.99
3150	86	95	65.22
3151	86	96	47.38
3152	86	97	58.76
3153	86	98	60.08
3154	86	99	47.85
3155	86	100	44.67
3156	86	101	58.6
3157	86	103	34.92
3158	86	104	35.4
3159	86	105	34.92
3160	86	114	94.2
3161	86	119	40.07
3162	86	122	51.98
3163	86	124	52.48
3164	86	128	55.07
3165	86	129	48.18
3166	86	131	51.15
3167	86	133	52.48
3168	86	140	50.33
3169	86	147	61.74
3170	86	149	38.62
3171	86	158	52.92
3172	86	159	35.11
3173	86	160	36.86
3174	86	161	35.55
3175	86	163	36.51
3176	86	166	53.09
3177	86	170	57.97
3178	86	171	51.76
3179	86	172	53.23
3180	86	177	60.14
3181	86	181	53.8
3182	86	186	38.41
3183	86	187	36.45
3184	86	188	48.03
3185	86	190	47.69
3186	87	93	55.84
3187	87	95	64.89
3188	87	96	58.28
3189	87	97	77.37
3190	87	98	53.01
3191	87	99	93.39
3192	87	100	67.58
3193	87	101	57.85
3194	87	103	37.7
3195	87	104	35.32
3196	87	105	35.32
3197	87	108	30.12
3198	87	114	54.23
3199	87	119	33.14
3200	87	122	78.84
3201	87	124	52.23
3202	87	128	93.07
3203	87	129	94.21
3204	87	131	48.11
3205	87	133	76.86
3206	87	140	72.73
3207	87	147	53.65
3208	87	149	34.89
3209	87	158	58.69
3210	87	159	31.97
3211	87	160	32.85
3212	87	161	34.89
3213	87	163	36.11
3214	87	166	48.13
3215	87	170	56.57
3216	87	171	51.54
3217	87	172	51.77
3218	87	177	55.11
3219	87	181	95.62
3220	87	186	34.82
3221	87	187	34.31
3222	87	188	92.21
3223	87	190	92.56
3224	88	125	36.83
3225	88	155	44.62
3226	88	183	46.46
3227	89	110	49.86
3228	89	102	34.43
3229	89	109	51.27
3230	89	117	32.27
3231	89	120	32.58
3232	89	121	31.69
3233	89	127	30.99
3234	89	135	34.77
3235	89	130	36.29
3236	89	132	30.85
3237	89	142	31.38
3238	89	150	65.63
3239	89	178	30.28
3240	89	180	31.41
3241	90	134	33.95
3242	90	165	36.84
3243	91	102	41.69
3244	91	112	33.56
3245	91	113	45.08
3246	91	117	32.03
3247	91	118	39.49
3248	91	120	31.36
3249	91	121	31.86
3250	91	127	31.19
3251	91	130	38.81
3252	91	132	33.39
3253	91	150	31.86
3254	91	156	38.31
3255	91	157	30.34
3256	91	169	45.08
3257	91	178	30.34
3258	91	180	30.34
3259	91	182	45.08
3260	91	191	33.56
3261	91	193	31.86
3262	92	94	35.12
3263	92	106	34.06
3264	92	137	63.53
3265	92	141	35.84
3266	92	143	38.49
3267	92	146	65.65
3268	92	174	49.28
3269	92	184	52.27
3270	92	192	65.35
3271	92	195	33.37
3272	93	95	59.71
3273	93	96	49.02
3274	93	97	55.11
3275	93	98	59.27
3276	93	99	49.17
3277	93	100	45.5
3278	93	101	56.45
3279	93	103	40.48
3280	93	104	39.21
3281	93	105	40.32
3282	93	114	56.09
3283	93	119	38.19
3284	93	122	52.81
3285	93	124	64.05
3286	93	128	54.35
3287	93	129	49.17
3288	93	131	53.61
3289	93	133	51.65
3290	93	140	50.33
3291	93	147	68.12
3292	93	149	39.78
3293	93	158	50.73
3294	93	159	38.03
3295	93	160	40.66
3296	93	161	40.95
3297	93	163	39.68
3298	93	166	54.55
3299	93	170	89.86
3300	93	171	68.68
3301	93	172	64.62
3302	93	177	57.97
3303	93	181	53.65
3304	93	186	39.57
3305	93	187	39.2
3306	93	188	49.18
3307	93	190	48.35
3308	94	106	51.17
3309	94	137	48.72
3310	94	141	57.87
3311	94	143	59.21
3312	94	146	37.59
3313	94	184	47
3314	94	192	39.31
3315	94	195	50.25
3316	110	102	36.07
3317	110	107	55.06
3318	110	108	55.06
3319	110	109	98.95
3320	110	112	54.22
3321	110	113	53.73
3322	110	115	55.18
3323	110	116	53.83
3324	110	117	39.55
3325	110	118	53.54
3326	110	120	40.15
3327	110	121	41.85
3328	110	127	50.8
3329	110	135	40
3330	110	130	37.26
3331	110	132	52.67
3332	110	142	38.77
3333	110	145	33.47
3334	110	150	64.09
3335	110	156	49.64
3336	110	157	51.55
3337	110	158	30.95
3338	110	169	53.73
3339	110	178	51.05
3340	110	180	55.47
3341	110	182	53.73
3342	110	191	53.01
3343	110	193	53.71
3344	110	194	47.02
3345	95	96	61.31
3346	95	97	66.79
3347	95	98	62.2
3348	95	99	58.76
3349	95	100	67.67
3350	95	101	68.68
3351	95	103	34.76
3352	95	104	34.44
3353	95	105	35.87
3354	95	114	65.22
3355	95	119	36.74
3356	95	122	59.42
3357	95	124	56.61
3358	95	128	63.04
3359	95	129	59.26
3360	95	131	53.44
3361	95	133	59.26
3362	95	140	61.57
3363	95	147	55.22
3364	95	149	38.04
3365	95	157	32.62
3366	95	158	58.76
3367	95	159	32.92
3368	95	160	34.38
3369	95	161	33.36
3370	95	163	34.13
3371	95	166	55.04
3372	95	170	59.71
3373	95	171	58.38
3374	95	172	54.92
3375	95	177	62.75
3376	95	181	64.89
3377	95	186	37.1
3378	95	187	34.13
3379	95	188	58.85
3380	95	190	60.08
3381	96	97	60.41
3382	96	98	49.1
3383	96	99	57.27
3384	96	100	51.17
3385	96	101	66.86
3386	96	103	31.31
3387	96	114	48.85
3388	96	119	33.36
3389	96	122	56.94
3390	96	124	49.17
3391	96	128	58.03
3392	96	129	58.1
3393	96	131	46.56
3394	96	133	56.94
3395	96	140	58.1
3396	96	147	42.95
3397	96	149	34.18
3398	96	158	47.3
3399	96	159	31.89
3400	96	160	33.69
3401	96	161	34.18
3402	96	163	30.16
3403	96	166	46.64
3404	96	170	48.03
3405	96	171	52.62
3406	96	172	43.77
3407	96	177	46.56
3408	96	181	56.15
3409	96	186	32.3
3410	96	188	59.67
3411	96	190	58.1
3412	97	98	52.68
3413	97	99	73.55
3414	97	100	55.75
3415	97	101	62.81
3416	97	103	30.56
3417	97	114	58.76
3418	97	119	32.99
3419	97	122	75.54
3420	97	124	48.93
3421	97	128	79.93
3422	97	129	74.38
3423	97	131	50.9
3424	97	132	31.51
3425	97	133	72.73
3426	97	140	71.9
3427	97	147	51.17
3428	97	149	33.28
3429	97	157	32.98
3430	97	158	58.69
3431	97	159	31.24
3432	97	160	31.97
3433	97	161	32.41
3434	97	166	46.34
3435	97	170	54.38
3436	97	171	56.25
3437	97	172	50.23
3438	97	177	55.84
3439	97	181	76.64
3440	97	186	34.23
3441	97	187	32.41
3442	97	188	74.18
3443	97	190	74.38
3444	98	99	55.37
3445	98	100	52.58
3446	98	101	61.16
3447	98	103	37.97
3448	98	104	38.46
3449	98	105	37.48
3450	98	114	57.64
3451	98	119	36.1
3452	98	122	53.72
3453	98	124	62.81
3454	98	128	52.6
3455	98	129	55.37
3456	98	131	70.9
3457	98	133	57.02
3458	98	140	55.37
3459	98	147	59.11
3460	98	149	38.21
3461	98	158	52.85
3462	98	159	37.89
3463	98	160	38.7
3464	98	161	34.47
3465	98	163	40.08
3466	98	166	76.42
3467	98	170	62.2
3468	98	171	54.39
3469	98	172	61.22
3470	98	177	67.89
3471	98	181	53.01
3472	98	186	36.02
3473	98	187	36.91
3474	98	188	54.51
3475	98	190	55.37
3476	99	100	69.92
3477	99	101	56.53
3478	99	103	38.1
3479	99	104	36.45
3480	99	105	36.78
3481	99	114	48.51
3482	99	119	31.4
3483	99	122	78.51
3484	99	124	51.07
3485	99	128	89.17
3486	99	129	99.17
3487	99	131	50
3488	99	133	78.51
3489	99	140	75.21
3490	99	147	48.02
3491	99	149	33.39
3492	99	158	53.72
3493	99	159	33.88
3494	99	160	33.88
3495	99	161	34.71
3496	99	163	37.27
3497	99	166	50.91
3498	99	170	49.83
3499	99	171	46.53
3500	99	172	49.34
3501	99	177	47.52
3502	99	181	95.87
3503	99	186	34.46
3504	99	187	33.39
3505	99	188	92.98
3506	99	190	96.69
3507	100	101	53.58
3508	100	103	34.33
3509	100	104	34.17
3510	100	105	34.33
3511	100	114	45.5
3512	100	119	34.25
3513	100	122	60.75
3514	100	124	48.58
3515	100	128	65.5
3516	100	129	70.75
3517	100	131	47.33
3518	100	133	59.92
3519	100	140	60.92
3520	100	147	43.33
3521	100	149	33.75
3522	100	158	47.58
3523	100	159	33.58
3524	100	160	32.75
3525	100	161	34.08
3526	100	163	34.67
3527	100	166	53.58
3528	100	170	43.67
3529	100	171	45.83
3530	100	172	48.5
3531	100	177	49.67
3532	100	181	70.92
3533	100	186	35.33
3534	100	187	32.75
3535	100	188	69.5
3536	100	190	71.58
3537	111	168	71.93
3538	111	175	60.13
3539	111	176	60.56
3540	111	179	87.94
3541	101	103	37.44
3542	101	104	36.78
3543	101	105	37.77
3544	101	114	60.41
3545	101	119	37.19
3546	101	122	57.02
3547	101	124	57.85
3548	101	128	57.27
3549	101	129	57.36
3550	101	131	54.13
3551	101	133	57.85
3552	101	140	57.02
3553	101	147	55.12
3554	101	149	37.85
3555	101	158	48.76
3556	101	159	35.54
3557	101	160	38.68
3558	101	161	36.86
3559	101	163	38.1
3560	101	166	53.72
3561	101	170	55.62
3562	101	171	55.12
3563	101	172	56.28
3564	101	177	51.82
3565	101	181	54.88
3566	101	186	38.6
3567	101	187	34.55
3568	101	188	58.1
3569	101	190	56.53
3570	102	107	31.48
3571	102	108	36.39
3572	102	109	36.07
3573	102	112	72.13
3574	102	113	64.92
3575	102	115	30.16
3576	102	116	34.1
3577	102	117	38.85
3578	102	118	92.62
3579	102	120	37.21
3580	102	121	35.41
3581	102	126	34.43
3582	102	127	41.31
3583	102	135	38.03
3584	102	130	72.95
3585	102	132	30.98
3586	102	142	31.48
3587	102	150	36.07
3588	102	156	46.89
3589	102	169	66.56
3590	102	178	32.3
3591	102	180	33.28
3592	102	182	64.92
3593	102	191	72.13
3594	102	193	35.08
3595	103	104	82.54
3596	103	105	83.33
3597	103	114	34.29
3598	103	119	57.7
3599	103	122	39.09
3600	103	124	41.24
3601	103	128	36.83
3602	103	129	38.1
3603	103	131	39.51
3604	103	133	39.09
3605	103	140	36.12
3606	103	147	42.54
3607	103	149	55.48
3608	103	159	55
3609	103	160	56.11
3610	103	161	56.59
3611	103	163	88.1
3612	103	166	39.92
3613	103	170	42.7
3614	103	171	39.21
3615	103	172	40.79
3616	103	177	36.35
3617	103	181	36.75
3618	103	186	60.32
3619	103	187	55.95
3620	103	188	39.02
3621	103	190	38.1
3622	104	105	88.89
3623	104	114	34.6
3624	104	119	58.49
3625	104	122	36.61
3626	104	124	40.58
3627	104	128	34.44
3628	104	129	36.45
3629	104	131	38.36
3630	104	133	35.29
3631	104	140	33.31
3632	104	147	40.16
3633	104	149	57.86
3634	104	159	58.17
3635	104	160	56.59
3636	104	161	56.59
3637	104	163	85.71
3638	104	166	38.78
3639	104	170	41.75
3640	104	171	36.19
3641	104	172	39.52
3642	104	177	35.24
3643	104	181	34.37
3644	104	186	61.59
3645	104	187	60.71
3646	104	188	35.74
3647	104	190	35.62
3648	105	114	34.44
3649	105	119	61.67
3650	105	122	39.26
3651	105	124	40.91
3652	105	128	34.44
3653	105	129	36.78
3654	105	131	37.87
3655	105	133	38.93
3656	105	140	32.98
3657	105	147	39.21
3658	105	149	64.05
3659	105	159	60.08
3660	105	160	58.49
3661	105	161	60.71
3662	105	163	88.1
3663	105	166	38.29
3664	105	170	42.06
3665	105	171	38.57
3666	105	172	40.63
3667	105	177	36.03
3668	105	181	35.48
3669	105	186	64.76
3670	105	187	61.03
3671	105	188	36.89
3672	105	190	36.78
3673	106	137	44.42
3674	106	141	48.27
3675	106	143	52.99
3676	106	146	41.98
3677	106	184	46.4
3678	106	192	43.55
3679	106	195	53.65
3680	107	108	86.42
3681	107	109	55.06
3682	107	112	49.14
3683	107	113	47.41
3684	107	115	72.1
3685	107	116	93.83
3686	107	117	30.45
3687	107	118	51.48
3688	107	120	32.27
3689	107	121	35.38
3690	107	127	53.83
3691	107	135	35.38
3692	107	132	50.25
3693	107	142	33.85
3694	107	145	39.26
3695	107	150	52.35
3696	107	156	46.67
3697	107	157	63.58
3698	107	158	30.37
3699	107	169	46.67
3700	107	178	47.78
3701	107	180	53.46
3702	107	182	47.41
3703	107	191	47.9
3704	107	193	55.8
3705	107	194	45.56
3706	108	109	55.06
3707	108	112	49.14
3708	108	113	50.12
3709	108	115	70.37
3710	108	116	85.19
3711	108	117	33.79
3712	108	118	54.44
3713	108	120	33.79
3714	108	121	35.38
3715	108	127	55.31
3716	108	135	35.08
3717	108	128	30.49
3718	108	132	49.75
3719	108	142	32.92
3720	108	145	36.79
3721	108	150	53.09
3722	108	156	48.89
3723	108	157	58.64
3724	108	158	31.85
3725	108	169	49.38
3726	108	178	50.74
3727	108	180	55.68
3728	108	182	50.12
3729	108	191	47.9
3730	108	193	53.33
3731	108	194	44.81
3732	109	112	54.22
3733	109	113	53.73
3734	109	115	55.18
3735	109	116	53.83
3736	109	117	39.55
3737	109	118	53.54
3738	109	120	39.55
3739	109	121	40.31
3740	109	127	50.8
3741	109	135	40
3742	109	130	37.26
3743	109	132	52.67
3744	109	142	38.15
3745	109	145	33.47
3746	109	150	65.16
3747	109	156	49.64
3748	109	157	51.55
3749	109	158	30.53
3750	109	169	53.73
3751	109	178	51.05
3752	109	180	55.47
3753	109	182	53.73
3754	109	191	53.01
3755	109	193	53.26
3756	109	194	47.5
3757	112	113	66.27
3758	112	115	46.75
3759	112	116	50.37
3760	112	117	35
3761	112	118	84.76
3762	112	120	33.48
3763	112	121	36.92
3764	112	126	33.33
3765	112	127	54.46
3766	112	135	34.15
3767	112	130	87.9
3768	112	132	51.69
3769	112	142	33.54
3770	112	145	36.63
3771	112	150	52.29
3772	112	156	52.77
3773	112	157	46.87
3774	112	169	66.27
3775	112	178	48.8
3776	112	180	53.37
3777	112	182	66.27
3778	112	191	98.8
3779	112	193	51.33
3780	112	194	45.18
3781	113	115	45.54
3782	113	116	47.41
3783	113	118	75
3784	113	121	32
3785	113	127	51.33
3786	113	130	53.39
3787	113	132	47.59
3788	113	145	38.07
3789	113	150	49.88
3790	113	156	59.04
3791	113	157	46.14
3792	113	169	97.59
3793	113	178	46.14
3794	113	180	45.9
3795	113	182	98.8
3796	113	191	65.06
3797	113	193	46.99
3798	113	194	41.57
3799	114	119	39.2
3800	114	122	51.16
3801	114	124	52.48
3802	114	128	53.33
3803	114	129	48.84
3804	114	131	47.87
3805	114	133	52.48
3806	114	140	48.68
3807	114	147	59.71
3808	114	149	36.88
3809	114	158	52.92
3810	114	159	34.38
3811	114	160	36.13
3812	114	161	35.55
3813	114	163	35.71
3814	114	166	50.49
3815	114	170	55.07
3816	114	171	50.29
3817	114	172	51.69
3818	114	177	56.52
3819	114	181	53.8
3820	114	186	38.26
3821	114	187	35.72
3822	114	188	48.69
3823	114	190	48.35
3824	115	116	72.1
3825	115	117	36.52
3826	115	118	48.66
3827	115	120	37.12
3828	115	121	39.69
3829	115	127	52.77
3830	115	135	38.15
3831	115	132	55.3
3832	115	142	37.85
3833	115	145	39.04
3834	115	150	50.84
3835	115	156	44.34
3836	115	157	65.66
3837	115	169	45.3
3838	115	173	31.45
3839	115	178	52.41
3840	115	180	55.3
3841	115	182	45.54
3842	115	191	45.54
3843	115	193	52.77
3844	115	194	46.14
3845	116	118	53.46
3846	116	120	31.36
3847	116	121	33.85
3848	116	127	55.31
3849	116	135	34.46
3850	116	130	31.13
3851	116	132	50.74
3852	116	142	33.23
3853	116	145	39.26
3854	116	150	51.11
3855	116	156	44.94
3856	116	157	61.11
3857	116	169	46.67
3858	116	178	49.51
3859	116	180	52.22
3860	116	182	47.41
3861	116	191	49.14
3862	116	193	54.32
3863	116	194	44.32
3864	117	118	34.55
3865	117	120	93.94
3866	117	121	71.54
3867	117	126	32.22
3868	117	127	36.52
3869	117	135	42.92
3870	117	130	37.1
3871	117	132	44.24
3872	117	142	71.54
3873	117	150	38.33
3874	117	156	31.97
3875	117	157	35.45
3876	117	178	39.09
3877	117	180	57.58
3878	117	191	35
3879	117	193	39.24
3880	118	120	33.03
3881	118	121	33.69
3882	118	126	33.49
3883	118	127	57.44
3884	118	135	35.54
3885	118	130	70.97
3886	118	132	50.49
3887	118	145	37.2
3888	118	150	53.05
3889	118	156	59.15
3890	118	157	48.78
3891	118	169	76.22
3892	118	178	48.54
3893	118	180	52.2
3894	118	182	75
3895	118	191	83.54
3896	118	193	52.56
3897	118	194	44.88
3898	119	122	34.55
3899	119	124	39.34
3900	119	128	33.55
3901	119	129	31.4
3902	119	131	37.3
3903	119	133	34.05
3904	119	140	31.74
3905	119	147	38.77
3906	119	149	67.55
3907	119	158	34.89
3908	119	159	58.69
3909	119	160	58.69
3910	119	161	57.08
3911	119	163	61.67
3912	119	166	40.65
3913	119	170	37.46
3914	119	171	38.6
3915	119	172	39.62
3916	119	177	39.2
3917	119	181	32.85
3918	119	186	80.21
3919	119	187	62.9
3920	119	188	33.2
3921	119	190	31.9
3922	120	121	71.54
3923	120	126	30.32
3924	120	127	36.52
3925	120	135	42.92
3926	120	130	36.13
3927	120	132	44.24
3928	120	142	73.08
3929	120	150	38.33
3930	120	156	31.06
3931	120	157	35.15
3932	120	178	38.79
3933	120	180	60.61
3934	120	191	33.48
3935	120	193	40.15
3936	121	127	40.62
3937	121	135	41.54
3938	121	130	36.61
3939	121	132	46.62
3940	121	142	81.54
3941	121	150	40.62
3942	121	156	35.38
3943	121	157	36.77
3944	121	169	32
3945	121	178	33.69
3946	121	180	59.23
3947	121	182	32
3948	121	191	36.92
3949	121	193	43.69
3950	122	124	52.07
3951	122	128	80.08
3952	122	129	78.51
3953	122	131	50.5
3954	122	133	91.74
3955	122	140	71.07
3956	122	147	48.84
3957	122	149	34.21
3958	122	158	53.22
3959	122	159	31.24
3960	122	160	33.22
3961	122	161	35.7
3962	122	163	38.6
3963	122	166	50.58
3964	122	170	55.12
3965	122	171	49.01
3966	122	172	48.02
3967	122	177	49.5
3968	122	181	77.19
3969	122	186	34.46
3970	122	187	31.57
3971	122	188	79.75
3972	122	190	77.69
3973	123	162	88.37
3974	123	164	84.08
3975	124	128	51.98
3976	124	129	51.9
3977	124	131	57.44
3978	124	133	52.89
3979	124	140	50.41
3980	124	147	59.59
3981	124	149	40
3982	124	158	54.55
3983	124	159	35.87
3984	124	160	39.01
3985	124	161	38.51
3986	124	163	40.08
3987	124	166	59.34
3988	124	170	68.18
3989	124	171	60.25
3990	124	172	61.4
3991	124	177	54.46
3992	124	181	50.41
3993	124	186	41.57
3994	124	187	37.52
3995	124	188	54.13
3996	124	190	51.07
3997	125	155	39.17
3998	125	183	38.17
3999	126	127	33.33
4000	126	130	32.74
4001	126	132	30.32
4002	126	150	34.29
4003	126	156	30.79
4004	126	180	30.95
4005	126	191	34.92
4006	126	193	30.16
4007	126	194	30.63
4008	127	135	32.62
4009	127	130	38.55
4010	127	132	54.53
4011	127	142	36
4012	127	145	34.48
4013	127	150	51.49
4014	127	156	46.99
4015	127	157	49.4
4016	127	169	51.33
4017	127	178	51.28
4018	127	180	52.91
4019	127	182	51.33
4020	127	191	53.25
4021	127	193	62.3
4022	127	194	44.88
4023	135	130	33.39
4024	135	132	35.85
4025	135	142	38.46
4026	135	150	38.15
4027	135	156	30.77
4028	135	157	34.62
4029	135	169	30.77
4030	135	178	35.85
4031	135	180	41.38
4032	135	191	32.62
4033	135	193	36
4034	128	129	90
4035	128	131	50.66
4036	128	133	77.27
4037	128	140	71.49
4038	128	147	51.01
4039	128	149	35.14
4040	128	157	31.43
4041	128	158	60.07
4042	128	159	33.36
4043	128	160	33.94
4044	128	161	33.5
4045	128	163	35.24
4046	128	166	47.89
4047	128	170	56.52
4048	128	171	51.76
4049	128	172	48.31
4050	128	177	55.8
4051	128	181	92.63
4052	128	186	35.22
4053	128	187	35
4054	128	188	90.98
4055	128	190	89.17
4056	129	131	50
4057	129	133	78.51
4058	129	140	75.21
4059	129	147	48.02
4060	129	149	33.55
4061	129	158	54.05
4062	129	159	33.88
4063	129	160	33.88
4064	129	161	34.71
4065	129	163	37.27
4066	129	166	50.91
4067	129	170	49.83
4068	129	171	47.36
4069	129	172	50.17
4070	129	177	48.35
4071	129	181	96.69
4072	129	186	34.46
4073	129	187	33.39
4074	129	188	93.8
4075	129	190	97.52
4076	130	132	33.55
4077	130	142	36.29
4078	130	150	34.68
4079	130	156	36.94
4080	130	169	53.39
4081	130	178	30.32
4082	130	180	35.16
4083	130	182	53.39
4084	130	191	87.9
4085	130	193	36.29
4086	131	133	52.15
4087	131	140	52.31
4088	131	147	51.15
4089	131	149	39.43
4090	131	158	53.69
4091	131	159	35.49
4092	131	160	35.33
4093	131	161	33.36
4094	131	163	39.51
4095	131	166	70.41
4096	131	170	57.21
4097	131	171	49.51
4098	131	172	52.3
4099	131	177	62.46
4100	131	181	50.57
4101	131	186	39.34
4102	131	187	33.85
4103	131	188	52.3
4104	131	190	51.65
4105	132	142	42
4106	132	145	33.37
4107	132	150	51.74
4108	132	156	46.14
4109	132	157	52.86
4110	132	169	47.59
4111	132	178	66.28
4112	132	180	54.19
4113	132	182	47.59
4114	132	191	50.48
4115	132	193	51.05
4116	132	194	44.05
4117	133	140	68.6
4118	133	147	50.5
4119	133	149	34.05
4120	133	158	54.05
4121	133	159	32.73
4122	133	160	33.55
4123	133	161	36.03
4124	133	163	38.43
4125	133	166	50.41
4126	133	170	53.47
4127	133	171	48.68
4128	133	172	48.84
4129	133	177	49.5
4130	133	181	76.03
4131	133	186	35.29
4132	133	187	30.25
4133	133	188	78.93
4134	133	190	76.86
4135	134	165	49.74
4136	136	139	33.9
4137	136	173	66.59
4138	137	141	68.42
4139	137	143	72.63
4140	137	146	72.5
4141	137	173	36
4142	137	174	39.19
4143	137	184	43.75
4144	137	192	69.14
4145	137	195	45.64
4146	139	174	39.22
4147	140	147	47.69
4148	140	149	31.57
4149	140	158	54.05
4150	140	159	32.23
4151	140	160	31.4
4152	140	161	33.22
4153	140	163	34.3
4154	140	166	52.07
4155	140	170	53.64
4156	140	171	47.52
4157	140	172	48.84
4158	140	177	50.83
4159	140	181	74.38
4160	140	186	33.64
4161	140	187	31.9
4162	140	188	74.79
4163	140	190	75.21
4164	141	143	81.93
4165	141	146	39.9
4166	141	184	50.15
4167	141	192	42.82
4168	141	195	52.87
4169	142	150	36.92
4170	142	156	33.54
4171	142	157	36.46
4172	142	178	35.54
4173	142	180	63.85
4174	142	191	33.54
4175	142	193	41.23
4176	143	146	43.76
4177	143	184	55.32
4178	143	192	46.63
4179	143	195	53.81
4180	145	150	32.69
4181	145	156	34.46
4182	145	157	37.26
4183	145	169	38.31
4184	145	178	39.88
4185	145	180	33.6
4186	145	182	38.31
4187	145	191	35.42
4188	145	193	37.98
4189	145	194	32.98
4190	146	174	45.86
4191	146	184	76.81
4192	146	192	75.76
4193	146	195	38.91
4194	147	149	38.77
4195	147	158	47.08
4196	147	159	39.78
4197	147	160	43.28
4198	147	161	38.03
4199	147	163	40.95
4200	147	166	53.09
4201	147	170	66.81
4202	147	171	59.56
4203	147	172	68.31
4204	147	177	59.42
4205	147	181	51.9
4206	147	186	38.55
4207	147	187	40.65
4208	147	188	47.87
4209	147	190	47.19
4210	148	167	75.43
4211	148	185	70.6
4212	148	189	84.4
4213	149	158	35.18
4214	149	159	60.88
4215	149	160	63.07
4216	149	161	60.88
4217	149	163	57.06
4218	149	166	39.51
4219	149	170	39.49
4220	149	171	41.25
4221	149	172	38.23
4222	149	177	38.77
4223	149	181	33.87
4224	149	186	67.6
4225	149	187	68.97
4226	149	188	33.52
4227	149	190	32.73
4228	150	156	46.99
4229	150	157	52.74
4230	150	169	48.92
4231	150	178	49.19
4232	150	180	51.05
4233	150	182	49.88
4234	150	191	51.08
4235	150	193	54.16
4236	150	194	47.02
4237	155	183	60.25
4238	156	157	48.55
4239	156	169	59.04
4240	156	178	44.46
4241	156	180	47.59
4242	156	182	57.83
4243	156	187	31.08
4244	156	191	51.57
4245	156	193	45.3
4246	156	194	45.18
4247	157	169	46.14
4248	157	171	30.71
4249	157	178	50.95
4250	157	180	54.52
4251	157	182	46.14
4252	157	191	45.66
4253	157	193	50.36
4254	157	194	45.24
4255	158	159	31.09
4256	158	160	31.82
4257	158	161	34.31
4258	158	163	30.08
4259	158	166	51.22
4260	158	170	54.38
4261	158	171	51.1
4262	158	172	44.23
4263	158	177	56.86
4264	158	181	60.15
4265	158	186	36.42
4266	158	187	32.7
4267	158	188	54.84
4268	158	190	54.05
4269	159	160	87.59
4270	159	161	78.1
4271	159	163	58.97
4272	159	166	35.28
4273	159	170	37.88
4274	159	171	35.37
4275	159	172	38.85
4276	159	177	35.4
4277	159	181	31.24
4278	159	186	58.61
4279	159	187	85.99
4280	159	188	34.02
4281	159	190	33.06
4282	160	161	80.29
4283	160	163	56.59
4284	160	166	38.7
4285	160	170	39.2
4286	160	171	37.57
4287	160	172	40.54
4288	160	177	36.42
4289	160	181	31.39
4290	160	186	59.34
4291	160	187	83.8
4292	160	188	34.84
4293	160	190	33.06
4294	161	163	57.38
4295	161	166	38.05
4296	161	170	38.47
4297	161	171	40.96
4298	161	172	40.38
4299	161	177	33.21
4300	161	181	32.85
4301	161	186	58.91
4302	161	187	77.96
4303	161	188	35.49
4304	161	190	33.88
4305	162	164	87.18
4306	163	166	41.06
4307	163	170	41.9
4308	163	171	37.62
4309	163	172	39.21
4310	163	177	37.14
4311	163	181	35.95
4312	163	186	65.56
4313	163	187	57.54
4314	163	188	37.38
4315	163	190	37.27
4316	166	170	54.07
4317	166	171	51.3
4318	166	172	58.78
4319	166	177	68.21
4320	166	181	50.57
4321	166	186	39.76
4322	166	187	39.02
4323	166	188	51.72
4324	166	190	52.56
4325	167	185	75.97
4326	167	189	85.66
4327	168	175	61.89
4328	168	176	62.31
4329	168	179	71.34
4330	169	178	46.14
4331	169	180	47.11
4332	169	182	98.8
4333	169	191	65.06
4334	169	193	46.99
4335	169	194	41.81
4336	170	171	66.47
4337	170	172	63.38
4338	170	177	58.26
4339	170	181	54.38
4340	170	186	39.57
4341	170	187	37.75
4342	170	188	50.66
4343	170	190	48.18
4344	171	172	61.38
4345	171	177	55.44
4346	171	181	51.1
4347	171	186	41.32
4348	171	187	38.6
4349	171	188	47.05
4350	171	190	47.36
4351	172	177	57.23
4352	172	181	50.54
4353	172	186	38.31
4354	172	187	39.31
4355	172	188	49.02
4356	172	190	49.34
4357	173	174	51.18
4358	173	192	34.64
4359	174	184	40.54
4360	174	192	40.18
4361	175	176	96.64
4362	175	179	63.61
4363	176	179	64.03
4364	177	181	57.3
4365	177	186	36.67
4366	177	187	35.58
4367	177	188	50
4368	177	190	50.83
4369	178	180	52.33
4370	178	182	46.14
4371	178	191	47.59
4372	178	193	51.98
4373	178	194	42.14
4374	180	182	45.9
4375	180	191	52.17
4376	180	193	56.16
4377	180	194	45
4378	181	186	35.11
4379	181	187	33.43
4380	181	188	93.03
4381	181	190	97.52
4382	181	193	30.79
4383	182	191	65.06
4384	182	193	46.99
4385	182	194	41.81
4386	184	192	49.02
4387	184	195	49.26
4388	185	189	74.81
4389	186	187	63.38
4390	186	188	35.08
4391	186	190	34.46
4392	187	188	33.52
4393	187	190	32.56
4394	188	190	94.63
4395	191	193	50.12
4396	191	194	43.98
4397	192	195	43.02
4398	193	194	45.6
\.


--
-- Data for Name: proteins; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.proteins (id, uniprot_id, name, subfamily, reviewed, species_id, family_id, sequence, length, signal_peptide, domains, function, mechanism, target, disease_association, keywords, created_at, updated_at) FROM stdin;
1	A0A1Z0YU59	Mambaquaretin-1	\N	t	1	1	RPSFCNLPVKPGPCNGFFSAFYYSQKTNKCHSFTYGGCKGNANRFSTIEKCRRTCVG	57	\N	BPTI/Kunitz inhibitor (5-55)	Selectively interacts with vasopressin V2 receptor (V2R/AVPR2) and fully inhibits three major signaling pathways of this receptor that are GalphaS protein, the interaction with beta-arrestin and activation of MAP kinase (PubMed:28630289, PubMed:35122240). Inhibits vasopressin binding human V2R in the nanomolar range (Ki=5.02 nM), and also potently inhibits vasopressin-induced cAMP production (IC(50)=94 nM) (PubMed:35122240). In vivo, this protein shows an aquaretic effect (PubMed:28630289, PubMed:35122240). Urine output increases and urine osmolality decreases dramatically under treatment with this protein, without differences observed between healthy mice and the pcy mice model of the autosomal-dominant polycystic kidney disease (ADPKD) (PubMed:28630289). This protein does not modify electrolyte, protein and urea excretions in the urine samples, but produces a 3-fold decrease of creatinine levels (PubMed:28630289). Intraperitoneal injection of this protein into the pcy mice significantly reduces the number of renal cysts and the total area of cysts (PubMed:28630289). This protein also shows high efficacy in preventing hyponatremia in rat models (induced by DAVP) (PubMed:33052234). Is highly visible in mice liver and kidney after intravenous injection (PubMed:33052234). Is rapidly eliminated in the liver, whereas it exhibits slow elimination in the kidney due to the high expression of V2R which acts as a reservoir (PubMed:33052234). In addition, its elimination from blood is rapid (PubMed:33052234). Fluorescent MQ1 probes could also be used for imaging V2R-overexpressing cancer cells; note that these probes label the three renal cancer cell lines CAKI-2, ACHN and A498 that highly express V2R (PubMed:33052234). In vivo, does not show any toxicity on animals, even at highest doses tested, such as prostration, spidy coat, appetite or weight loss (PubMed:33052234)	Belongs to the venom Kunitz-type family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled receptor impairing toxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
2	A0A4P1LYC9	Dendroaspis polylepis MT9	\N	t	2	2	TICHIQISKTHGILKTCEENSCYKMSVRGWIIGRGCGCPSAVRPRQVQCCTSDKCNY	57	\N	\N	When tested on muscarinic GPCR, specifically antagonizes the type 2 receptor (CHRM2) subtype (Ki/Kd=120-399 nM). Ex vivo, it reverses the M2R-agonist-induced relaxation in rat and human arteries	Belongs to the three-finger toxin family. Short-chain subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled acetylcholine receptor impairing toxin, G protein-coupled receptor impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
3	A0S864	Irditoxin subunit A	\N	t	3	2	MKTLLLAVAVVAFVCLGSADQLGLGRQQIDWGQGQAVGPPYTLCFECNRMTSSDCSTALRCYRGSCYTLYRPDENCELKWAVKGCAETCPTAGPNERVKCCRSPRCNDD	109	1-19	\N	This bird and reptile-specific postsynaptic neurotoxin inhibits the chick muscle alpha-1-beta-1-gamma-delta (CHRNA1-CHRNB1-CHRNG-CHNRD) nicotinic acetylcholine receptor (nAChR) 100-fold more compared with the mouse receptor. In vivo, produces rapid flaccid paralysis, dyspnea and increased respiratory rate in geckos. At sublethal doses geckos were immobilized for up to three days and then recovered. Chicks injected with lethal doses showed rapid onset of inactivity, dyspnea and neck droop, and no extended paralysis with survival was seen	Belongs to the three-finger toxin family. Ancestral subfamily. Boigatoxin sub-subfamily	Secreted	LD(50) is 0.55 mg/kg by intraperitoneal injection into geckos; LD(50) is 0.22 mg/kg by intraperitoneal injection into chicks	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Pyrrolidone carboxylic acid, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
4	A0S865	Irditoxin subunit B	\N	t	3	2	MKTLLLAVAVVAFVCLGSADQLGLGRQQIDWGKGQAKGPPYTLCFECNRETCSNCFKDNRCPPYHRTCYTLYRPDGNGEMKWAVKGCAKTCPTAQPGESVQCCNTPKCNDY	111	1-19	\N	This bird and reptile-specific postsynaptic neurotoxin inhibits the chick muscle alpha-1-beta-1-gamma-delta (CHRNA1-CHRNB1-CHRNG-CHRND) nicotinic acetylcholine receptor (nAChR) 100-fold more compared with the mouse receptor. In vivo, produces rapid flaccid paralysis, dyspnea and increased respiratory rate in geckos. At sublethal doses geckos were immobilized for up to three days and then recovered. Chicks injected with lethal doses showed rapid onset of inactivity, dyspnea and neck droop, and no extended paralysis with survival was seen	Belongs to the three-finger toxin family. Ancestral subfamily. Boigatoxin sub-subfamily	Secreted	LD(50) is 0.55 mg/kg by intraperitoneal injection into geckos; LD(50) is 0.22 mg/kg by intraperitoneal injection into chicks	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Pyrrolidone carboxylic acid, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
5	A4FS04	Acidic phospholipase A2 natratoxin	\N	t	4	3	NLYQFKNMIQCTVPSRSWWDFADYGCYCGKGGSGTPVDDLDRCCQVHDNCYNEAEKISGCWPYFKTYSYECSQGTLTCKGGNNACAAAVCDCDRLAAICFAGAPYTDANYNIDLKARCQ	119	\N	\N	Snake venom phospholipase A2 (PLA2) that has an effectively inhibitory effect on A-type K(+) currents (Kv/KCN) in acutely dissociated rat dorsal root ganglion (DRG) neurons. This inhibitory effect is independent of its enzymatic activity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Ion channel impairing toxin, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Potassium channel impairing toxin, Secreted, Toxin, Voltage-gated potassium channel impairing toxin	2026-07-05 17:24:55.891705+00	\N
6	A8HDK9	Long neurotoxin 1	\N	t	5	2	MKTLLLTLVVVTIVCLDLGYTRRCFTTPSVRSERCPPGQEVCYTKTWTDGHGGSRGKRVDLGCAATCPTPKKKDIKIICCSTDNCNTFPKWP	92	1-21	\N	Binds with high affinity to muscular (alpha-1/CHRNA1) and neuronal (alpha-7/CHRNA7) nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
7	A8N286	Haditoxin	\N	t	6	2	MKTLLLTLVVVTIVYLDLGYTTKCYNHQSTTPETTEICPDSGYFCYKSSWIDGREGRIERGCTFTCPELTPNGKYVYCCRRDKCNQ	86	1-21	\N	Antagonist of muscle (alpha-1-beta-1-delta-epsilon/CHRNA1-CHRNB1-CHRND-CHRNE) and neuronal (alpha-7/CHRNA7, alpha-3-beta-2/CHRNA3-CHRNB2, alpha-4-beta-2/CHRNA4-CHRNB2) nicotinic acetylcholine receptors (nAChR) (PubMed:20071329). The highest affinity is for human alpha-7/CHRNA7 nAChRs (IC(50)=180 nM), compared to human alpha-1-beta-1-delta-epsilon/CHRNA1-CHRNB1-CHRND-CHRNE nAChR (IC(50)= 550 nM), alpha-3-beta-2/CHRNA3-CHRNB2 nAChR (IC(50)=500 nM), and alpha-4-beta-2/CHRNA4-CHRNB2 nAChR (IC(50)=2.6 uM)	Belongs to the three-finger toxin family. Short-chain subfamily. Orphan group VIII (haditoxin) sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
30	P00981	Kunitz-type serine protease inhibitor homolog dendrotoxin K	\N	t	2	1	SGHLLLLLGLLTLWAELTPVSGAAKYCKLPLRIGPCKRKIPSFYYKWKAKQCLPFDYSGCGGNANRFKTIEECRRTCVG	79	\N	BPTI/Kunitz inhibitor (27-77)	Serine protease inhibitor homolog that selectively blocks voltage-gated potassium channels homooligomer Kv1.1/KCNA1 (EC(50)=0.6 nM) and Kv1.1-containing heterooligomer	Belongs to the venom Kunitz-type family	Secreted	LD(50) is 30 mg/kg by intravenous injection	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Potassium channel impairing toxin, Secreted, Signal, Toxin, Voltage-gated potassium channel impairing toxin	2026-07-05 17:24:55.891705+00	\N
8	A8QL58	L-amino-acid oxidase	\N	t	4	4	MNVLFIFSLLFLAALESCADDRRSPLEKCFQEADYEDFLEIARNGLKETSNPKHVVVVGAGMAGLSAAYVLAGAGHKVTLLEASERVGGRVITYHNDREGWYVNMGPMRLPERHRIVREYIRKFGLKLNEFFQENENAWYYINNIRKRVWEVKKDPSLLKYPVKPSEEGKSASQLYQESLRKVIEELKRTNCSYILNKYDSYSTKEYLIKEGNLSRGAVDMIGDLLNEDSSYHLSFMESLKSDALFSYEKRFDEIVGGFDQLPISMYQAIAEMVHLNARVIKIQYDAEKVRVTYQTPAKTFVTADYVIVCSTSRAARRIYFEPPLPPKKAHALRSIHYRSATKIFLTCSKKFWEADGIHGGKSTTDLPSRFIHYPNHNFTSGIGVIMAYVLADDSDFFQALDTKTCADIVINDLSLIHDLPKREIQALCYPSIKKWNLDKYTMGSITSFTPYQFQDYFESAAAPVGRIHFAGEYTGRFHGWIDSTIMTGLRAARDVNRASQKPSKIR	507	1-19	\N	Catalyzes an oxidative deamination of predominantly hydrophobic and aromatic L-amino acids, thus producing hydrogen peroxide that may contribute to the diverse toxic effects of this enzyme (PubMed:18180850). Shows activity on L-Leu (PubMed:18180850). Exhibits diverse biological activities, such as hemorrhage, hemolysis, edema, apoptosis of vascular endothelial cells or tumor cell lines, antibacterial and antiparasitic activities (By similarity). This protein induces platelet aggregation by both hydrogen peroxide production and binding to platelet membrane proteins (that would enhance the sensitivity of platelets to hydrogen peroxide). Effects of snake L-amino oxidases on platelets are controversial, since they either induce aggregation or inhibit agonist-induced aggregation. These different effects are probably due to different experimental conditions	Belongs to the flavin monoamine oxidase family. FIG1 subfamily	Secreted	\N	3D-structure, Antibiotic, Antimicrobial, Apoptosis, Cytolysis, Direct protein sequencing, Disulfide bond, FAD, Flavoprotein, Glycoprotein, Hemolysis, Hemostasis impairing toxin, Oxidoreductase, Platelet aggregation activating toxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
9	B3EWH9	Three-finger hemachatoxin	\N	t	7	2	LKCHNKLVPFLSKTCPEGKNLCYKMTLMKMPKIPIKRGCTDACPKSSLLVKVVCCNKDKCN	61	\N	\N	This protein lyses red blood cells and has cardiotoxic and hypotensive activities	Belongs to the three-finger toxin family. Short-chain subfamily. Type IB cytotoxin sub-subfamily	Secreted	\N	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Hypotensive agent, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
10	C0HJD7	Alpha-elapitoxin-Dpp2d	\N	t	2	2	RTCNKTFSDQSKICPPGENICYTKTWCDAFCSQRGKRVELGCAATCPKVKAGVEIKCCSTDNCNKFQFGKPR	72	\N	\N	Binds with high affinity to muscular (IC(50)=114 nM) and neuronal (alpha-7/CHRNA7) (IC(50)=58 nM) nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission. Competitive radioligand binding assays also demonstrate that this toxin competes with epibatidine binding to the Lymnaea stagnalis acetylcholine-binding protein (Ls-AChBP) (IC(50)=4.9 nM)	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Amidation, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
11	C0HJT5	Ringhalexin	\N	t	7	2	RLCLSDYSIFSETIEICPEGHNYCFKKFPKGITRLPWVIRGCAATCPKPEAQVYVDCCARDKCNR	65	\N	\N	Has anticoagulant activity, since it is able to inhibit the activation of coagulation factor X (F10) by coagulation factor VIIa (F7) (IC(50)=123.8 nM) (PubMed:27173146). Also shows weak irreversible neurotoxicity (PubMed:27173146)	Belongs to the three-finger toxin family. Short-chain subfamily. Orphan group I sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
12	C0HLB2	Kunitz-type serine protease inhibitor PPTI	\N	t	8	1	EDRPKFCYLPDDPGVCKAHIPRFYYNPASNKCKEFIYGGCGGNANNFETRAECRHTCVASRKGGPRRP	68	\N	BPTI/Kunitz inhibitor (7-57)	Serine protease inhibitor that weakly inhibits trypsin (Ki=0.2 uM) (PubMed:30452896). May have potassium channel blocking activities (PubMed:30973886)	Belongs to the venom Kunitz-type family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Potassium channel impairing toxin, Protease inhibitor, Pyrrolidone carboxylic acid, Secreted, Serine protease inhibitor, Toxin, Voltage-gated potassium channel impairing toxin	2026-07-05 17:24:55.891705+00	\N
13	C0HM14	Phospholipase A2 crotoxin basic subunit CBd	\N	t	9	3	HLLQFNKMIKFETRKNAIPFYAFYGCYCGWGGRGRPKDATDRCCFVHDCCYGKLAKCNTKWDIYRYSLKSGYITCGKGTWCEEQICECDRVAAECLRRSLSTYKYGYMFYPDSRCRGPSETC	122	\N	\N	Heterodimer CA-CB: Crotoxin is a potent presynaptic neurotoxin that possesses phospholipase A2 (PLA2) activity and exerts a lethal action by blocking neuromuscular transmission (PubMed:8513799). It consists of a non-covalent association of a basic and weakly toxic PLA2 subunit (CBa2, CBb, CBc, or CBd), with a small acidic, non-enzymatic and non-toxic subunit (CA1, CA2, CA3 or CA4) (PubMed:8513799). The complex acts by binding to a specific 48-kDa protein (R48) receptor located on presynaptic membranes, forming a transient ternary complex CA-CB-R48, followed by dissociation of the CA-CB complex and release of the CA subunit (PubMed:12657321). At equilibrium, only the CB subunits remain associated with the specific crotoxin receptor (PubMed:12657321). In addition to neurotoxicity, crotoxin has been found to exert myotoxicity, nephrotoxicity, and cardiovascular toxicity (By similarity). Moreover, anti-inflammatory, immunomodulatory, anti-tumor and analgesic effects of crotoxin have also been reported (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	In monomer CBd, LD(50) is 480 ug/kg by intravenous injection into mice; In class 1 heterodimer CA2-CBd, LD(50) is 70 ug/kg by intravenous injection into mice; In class 1 heterodimer CA3-CBd, LD(50) is 90 ug/kg by intravenous injection into mice	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Ion channel impairing toxin, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
14	G9I929	Kunitz-type neurotoxin MitTx-alpha	\N	t	10	1	MSSGGLLLLLGLLTLCAELTPVSSQIRPAFCYEDPPFFQKCGAFVDSYYFNRSRITCVHFFYGQCDVNQNHFTTMSECNRVCHG	84	1-24	BPTI/Kunitz inhibitor (31-82)	MitTx, a heteromeric complex between Kunitz- and phospholipase-A2-like proteins, potently, persistently and selectively activates rat and chicken acid-sensing ion channel ASIC1 (PubMed:22094702, PubMed:24507937). Both alternatively spliced rat isoforms ASIC1a and ASIC1b are activated, with a higher potency for ASIC1a (EC(50)=9.4 nM) vs ASIC1b (EC(50)=23 nM) (PubMed:22094702). The rat ASIC3 subtype is also sensitive to the heterodimer, but with a lower potency (EC(50)=830 nM) (PubMed:22094702). On rat ASIC2a, the toxin shows a very weak activation, but produces a remarkable potentiation (>100-fold) of protons when the extracellular pH drops below neutrality (PubMed:22094702). Moderate and weak activations are also observed on the heterotrimers Asic1a-Asic2a and Asic1a-Asic3 (expressed in CHO cells), respectively (PubMed:22094702). The binding sites of the beta subunit of MitTx and the spider psalmotoxin-1 overlap, explaining why these toxins are mutually exclusive (PubMed:22094702, PubMed:24507937). In vivo, the heterodimer elicits robust pain-related behavior in mice by activation of ASIC1 channels on capsaicin-sensitive nerve fibers (PubMed:22094702)	Belongs to the venom Kunitz-type family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Protease inhibitor, Proton-gated sodium channel impairing toxin, Pyrrolidone carboxylic acid, Secreted, Serine protease inhibitor, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
15	G9I930	Basic phospholipase A2 homolog MitTx-beta	\N	t	10	3	MDKMNPAHLLVLAAVCVSLLGASSIPPQALNLNQFRLMIKCTNDRVWADFVDYGCYCVARDSNTPVDDLDRCCQAQKQCYDEAVKVHGCKPLVMFYSFECRYLASDLDCSGNNTKCRNFVCNCDRTATLCILTATYNRNNHKIDPSRCQ	149	1-30	\N	Heterodimer: MitTx, a heteromeric complex between Kunitz- and phospholipase-A2-like proteins, potently, persistently and selectively activates rat and chicken acid-sensing ion channel ASIC1 (PubMed:22094702, PubMed:24507937). Both alternatively spliced rat isoforms ASIC1a and ASIC1b are activated, with a higher potency for ASIC1a (EC(50)=9.4 nM) vs ASIC1b (EC(50)=23 nM) (PubMed:22094702). The rat ASIC3 subtype is also sensitive to the heterodimer, but with a lower potency (EC(50)=830 nM) (PubMed:22094702). On rat ASIC2a, the toxin shows a very weak activation, but produces a remarkable potentiation (>100-fold) of protons when the extracellular pH drops below neutrality (PubMed:22094702). Moderate and weak activations are also observed on the heterotrimers Asic1a-Asic2a and Asic1a-Asic3 (expressed in CHO cells), respectively (PubMed:22094702). The binding sites of the beta subunit of MitTx and the spider psalmotoxin-1 toxin overlap, explaining why these toxins are mutually exclusive (PubMed:22094702, PubMed:24507937). In vivo, the heterodimer elicits robust pain-related behavior in mice by activation of ASIC1 channels on capsaicin-sensitive nerve fibers (PubMed:22094702)	Belongs to the phospholipase A2 family. Group I subfamily. K49 sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Proton-gated sodium channel impairing toxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
16	I4CHP3	Thrombin-like enzyme AhV_TL-I	\N	t	11	5	IIGGDECNINEHRFLVALYTSRSRTLFCGGTLINQEWVLTAAHCDRKNFRIKLGMHSKKVPNEDEQTRVPKEKFFCLSSKNYTLWDKDIMLIRLDSPVKNSKHIAPFSLPSSPPSVGSVCRIMGWGRISPTEGTYPDVPHCVNINLLEYEMCRAPYPEFELPATSRTLCAGILEGGKDTCKGDSGGPLICNGQFQGIASWGDDPCAQPHKPAAYTKVFDHLDWIENIIAGNTDASCPP	238	\N	Peptidase S1 (1-229)	Thrombin-like enzyme that shows fibrinogenolytic activity against both the Aalpha (FGA) and Bbeta (FGB) chains of bovine fibrinogen. This enzyme has poor esterolytic activity upon BAEE substrate. It induces mouse thoracic aortic ring contraction with EC(50)=147 nmol/L. It shows vasoconstrictor effects that are independent of the enzymatic activity, but related to the release of calcium ions form the calcium store, potentially through the activation of ryanodine receptors	Belongs to the peptidase S1 family. Snake venom subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Fibrinogenolytic toxin, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Protease, Secreted, Serine protease, Toxin	2026-07-05 17:24:55.891705+00	\N
17	I6L8L6	Basic phospholipase A2 homolog 2	\N	t	12	3	SLFQLGKMILQETGKNPAASYGAYGCNCGVLGRGKPKDATDRCCYVHKCCKKKLTGCDPKKDRYSYSWKDKTIVCGENNPCLKELCECDKAVAICLRENLNTYNKKYRYHLKPFCKKADPC	121	\N	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity. Is myotoxic and displays edema-inducing activities in mouse paw (PubMed:18602430). Also displays cytotoxic activity against some cell lines, and antimicrobial activities against E.coli, C.albicans and Leishmania (PubMed:18602430). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (PubMed:24145104). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (PubMed:24145104). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (PubMed:24145104). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (PubMed:24145104). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (PubMed:24145104)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	\N	3D-structure, Antibiotic, Antimicrobial, Direct protein sequencing, Disulfide bond, Myotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
18	O42187	Basic phospholipase A2 B	\N	t	11	3	MRALWIVAVLLLGVEGSLLQFRKMIKKMTGKEPVVSYAFYGCYCGSGGRGKPKDATDRCCFVHDCCYEKLTGCDPKWDDYTYSWKNGTIVCGGDDPCKKEVCECDKAAAICFRDNLKTYKKRYMTYPNILCSSKSEKC	138	1-16	\N	Snake venom phospholipase A2 (PLA2) that shows potent hemolytic activity, and exhibits medium anticoagulant effects by binding to factor Xa (F10) and inhibiting the prothrombinase activity (IC(50) is 90 nM). It is one of the few phospholipases A2 capable of hydrolyzing the phospholipids of E.coli membranes in the presence of a bactericidal/permeability-increasing protein (BPI) of neutrophils. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
19	O42191	Acidic phospholipase A2 A	\N	t	11	3	SLLQFETLIMKVAKKSGMVWYSNYGCYCGWGGQGRPQDATDRCCFVHDCCYGKVTGCDPKMDVYSFSEENGDIVCGGDDPCKKEICECDRAAAICFRDNLNTYNDKKYWAFGAKNCPQEESEPC	124	\N	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted	2026-07-05 17:24:55.891705+00	\N
20	O57385	Basic phospholipase A2 homolog acutohaemolysin	\N	t	13	3	MRALWIVAVLLVGVEGSLFELGKMIWQETGKNPVKNYGLYGCNCGVGGRGEPLDATDRCCFVHKCCYKKLTDCDSKKDRYSYKWKNKAIVCGKNQPCMQEMCECDKAFAICLRENLDTYNKSFRYHLKPSCKKTSEQC	138	1-16	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity (PubMed:10930841). Is myotoxic (By similarity). Has a strong indirect hemolytic activity and anticoagulant activity (PubMed:10930841). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Myotoxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
21	P00598	Acidic phospholipase A2 1	\N	t	4	3	MTPAHLLILAAVCVSPLGASSNRPMPLNLYQFKNMIQCTVPSRSWWDFADYGCYCGRGGSGTPVDDLDRCCQVHDNCYNEAEKISGCWPYFKTYSYECSQGTLTCKGGNNACAAAVCDCDRLAAICFAGAPYNNNNYNIDLKARCQ	146	1-21	\N	Snake venom phospholipase A2 (PLA2) that has high affinity for muscarinic acetylcholine receptors mAChRs (CHRM) and has the ability to activate them. In guinea-pig ileum, produces an onset and dose-dependent contraction. Also has weak anticoagulant activity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, G protein-coupled acetylcholine receptor impairing toxin, G protein-coupled receptor impairing toxin, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
22	P00608	Basic phospholipase A2 notexin	\N	t	14	3	NLVQFSYLIQCANHGKRPTWHYMDYGCYCGAGGSGTPVDELDRCCKIHDDCYDEAGKKGCFPKMSAYDYYCGENGPYCRNIKKKCLRFVCDCDVEAAFCFAKAPYNNANWNIDTKKRCQ	119	\N	\N	Snake venom phospholipase A2 (PLA2) that inhibits neuromuscular transmission by blocking acetylcholine release from the nerve termini. Is directly toxic to skeletal muscle upon local application in vivo (dystrophic effect). Also has direct nephrotoxicity in experimental mice; a single subcutaneous dose (1.38 ug/kg) produces renal tubular and glomerular damage within 24 hours (PubMed:7580101). PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	LD(50) is 0.025 mg/kg by intravenous injection	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Myotoxin, Neurotoxin, Presynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
23	P00609	Basic phospholipase A2 notechis II-5	\N	t	14	3	NLVQFSYLIQCANHGRRPTRHYMDYGCYCGWGGSGTPVDELDRCCKIHDDCYSDAEKKGCSPKMSAYDYYCGENGPYCRNIKKKCLRFVCDCDVEAAFCFAKAPYNNANWNIDTKKRCQ	119	\N	\N	Snake venom phospholipase A2 (PLA2) that inhibits neuromuscular transmission by blocking acetylcholine release from the nerve termini. Notechis II-5 is less toxic than notexin but has a higher specific phospholipase activity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	LD(50) is 0.045 mg/kg by intravenous injection	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
24	P00615	Neutral phospholipase A2 homolog taipoxin beta chain 1	\N	t	5	3	MHPAHLLVLLAVCVSLLGASDIPPLPLNLVQFGKMIECAIRNRRPALDFMNYGCYCGKGGSGTPVDDLDRCCQVHDECYAEAEKHGCYPSLTTYTWECRQVGPYCNSKTQCEVFVCACDFAAAKCFAQEDYNPAHSNINTGERCK	145	1-27	\N	Heterotrimer: Snake venom phospholipase A2 (PLA2) heterotrimer that acts as a potent presynaptic neurotoxin by blocking synaptic transmission and synaptic vesicle recycling. May act by binding in a calcium-dependent fashion to neurotonal pentraxin-1 (NPTX1) and neurotonal pentraxin-2 (NPTX2), but not to neuronal pentraxin receptor (NPTXR). Also binds to taipoxin-associated calcium binding protein 49 (RCN2), a protein localized in the lumen of endoplasmic reticulum	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	Heterotrimer: LD(50) is 2 ug/kg by intravenous injection into mice	3D-structure, Direct protein sequencing, Disulfide bond, Secreted, Signal	2026-07-05 17:24:55.891705+00	\N
25	P00617	Basic phospholipase A2 beta-bungarotoxin A1 chain	\N	t	15	3	MNPAHLLVLSAVCVSLLGAANIPPHPLNLINFMEMIRYTIPCEKTWGEYADYGCYCGAGGSGRPIDALDRCCYVHDNCYGDAEKKHKCNPKTQSYSYKLTKRTIICYGAAGTCGRIVCDCDRTAALCFGNSEYIEGHKNIDTARFCQ	147	1-19	\N	Snake venom phospholipase A2 (PLA2) that inhibits neuromuscular transmission by blocking acetylcholine release from the nerve termini. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	LD(50) is 0.019 mg/kg by intraperitoneal injection into mice (beta-1 bungarotoxin); LD(50) is 0.029 mg/kg by intraperitoneal injection into mice (beta-2 bungarotoxin)	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
26	P00624	Acidic phospholipase A2	\N	t	16	3	MRTLWIVAVLLLGVEGSLVQFETLIMKIAGRSGLLWYSAYGCYCGWGGHGLPQDATDRCCFVHDCCYGKATDCNPKTVSYTYSEENGEIICGGDDPCGTQICECDKAAAICFRDNIPSYDNKYWLFPPKNCREEPEPC	138	1-16	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
27	P00626	Basic phospholipase A2 ammodytoxin A	\N	t	17	3	MRTLWIVAVCLIGVEGSLLEFGMMILGETGKNPLTSYSFYGCYCGVGGKGTPKDATDRCCFVHDCCYGNLPDCSPKTDRYKYHRENGAIVCGKGTSCENRICECDRAAAICFRKNLKTYNYIYRNYPDFLCKKESEKC	138	1-16	\N	Snake venom phospholipase A2 (PLA2) that acts as a presynaptic neurotoxin, an inhibitor of blood coagulation, and has been found to bind with high affinity to intracellular proteins. The response of indirectly stimulated neuromuscular preparations to ammodytoxin (Atx) is triphasic. The first phase, the transient inhibition of the acetylcholine (ACh) release, starts soon after the addition of Atx and lasts for several minutes. This phase is probably independent of Atx enzymatic activity. The effect may be due to the specific binding of the toxin to presynaptic receptors. These receptors, called N-type receptors, are still unidentified. It is noteworthy that a neuronal isoform of the M-type PLA2 receptor (R180) has been identified as a high-affinity receptor for Atx in neuronal plasma membranes. It was demonstrated however that this receptor is not essential for expression of neurotoxicity by Atx. The second phase corresponds to an augmentation of neurotransmitter release. A peak is reached 10-20 minutes after exposure of the preparation to Atx and is followed by a gradual reduction. In this phase, the enzymatic activity of Atx of the mammalian is not significant. It is speculated that the increased release of neurotransmitter in this phase is induced by the interference of Atx with voltage-gated potassium channels. Measurements of ionic currents showed however that voltage-gated potassium channels are not affected by Atx. The third phase of the response of neuromuscular preparations to Atx, which corresponds to a complete and irreversible paralysis, is clearly dependent on the hydrolytic activity of the toxin. In addition to its presynaptic neurotoxicity, Atx shows an anticoagulant activity by binding with high affinity to activated coagulation factor X (F10) thus inhibiting the formation of the prothrombinase complex (FX/FV) and its activity (IC(50) is 20 nM). Surprisingly, Atx was discovered to bind intracellular proteins such as calmodulin (CaM) (IC(50) is 6 nM), 14-3-3 proteins gamma (YWHAG) and epsilon (YWHAE) (by similarity with AtxC), as well as R25 (by similarity with AtxC), a mitochondrial integral membrane protein found in cerebral cortex. These findings raised a doubt about the dogma of the exclusively extracellular action of PLA2s, defended by the potential instability of these molecules in the reducing environment of the eukaryotic cytosol coupled with their possible inability to act as enzymes in this cellular compartment, due to too low concentration of calcium ions. This hypothesis was challenged efficiently by demonstrating the internalization of AtxA into a culture cells, but still remains to be directly demonstrated in vivo. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted; Host cytoplasm, host cytosol	LD(50) is 0.021 mg/kg by intravenous injection into mice	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Host cytoplasm, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
28	P00979	Kunitz-type serine protease inhibitor homolog dendrotoxin I	\N	t	2	1	QPLRKLCILHRNPGRCYQKIPAFYYNQKKKQCEGFTWSGCGGNSNRFKTIEECRRTCIRK	60	\N	BPTI/Kunitz inhibitor (7-57)	Serine protease inhibitor homolog that blocks voltage-gated potassium channels (Kv1.1/KCNA1, Kv1.2/KCNA2, and Kv1.6/KCNA6) (IC(50)=0.13-50 nM)	Belongs to the venom Kunitz-type family	Secreted	LD(50) is 38 mg/kg by intravenous injection	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Potassium channel impairing toxin, Secreted, Toxin, Voltage-gated potassium channel impairing toxin	2026-07-05 17:24:55.891705+00	\N
29	P00980	Kunitz-type serine protease inhibitor homolog alpha-dendrotoxin	\N	t	1	1	QPRRKLCILHRNPGRCYDKIPAFYYNQKKKQCERFDWSGCGGNSNRFKTIEECRRTCIG	59	\N	BPTI/Kunitz inhibitor (7-57)	Serine protease inhibitor homolog that blocks voltage-gated potassium channels (Kv1.1/KCNA1, Kv1.2/KCNA2, and Kv1.6/KCNA6) (IC(50)=0.4-150 nM) and facilitates neurotransmitter release	Belongs to the venom Kunitz-type family	Secreted	LD(50) is 23 mg/kg by intravenous injection	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Potassium channel impairing toxin, Pyrrolidone carboxylic acid, Secreted, Toxin, Voltage-gated potassium channel impairing toxin	2026-07-05 17:24:55.891705+00	\N
31	P00989	Kunitz-type serine protease inhibitor homolog beta-bungarotoxin B2 chain	\N	t	15	1	MSSGGLLLLLGLLTLCAELTPVSSRKRHPDCDKPPDTKICQTVVRAFYYKPSAKRCVQFRYGGCNGNGNHFKSDHLCRCECLEYR	85	1-24	BPTI/Kunitz inhibitor (31-81)	Beta-2-bungarotoxin is a presynaptic neurotoxin of the venom. The B chain is homologous to venom basic protease inhibitors but has no protease inhibitor activity and blocks voltage-gated potassium channels (Kv)	Belongs to the venom Kunitz-type family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Potassium channel impairing toxin, Presynaptic neurotoxin, Secreted, Signal, Toxin, Voltage-gated potassium channel impairing toxin	2026-07-05 17:24:55.891705+00	\N
32	P01021	Bradykinin-potentiating and C-type natriuretic peptides	\N	t	18	6	MFVSRLAASGLLLLALMALSLDGKPVQQWSQGRPPGPPIPRLVVQQWSQGLPPGPPIPRLVVQQWSQGLPPGPPIPPLVVQQWSQGLPPRPKIPPLVVQQWSQGLPPRPKIPPLVVQKWDPPPVSPPLLLQPHESPAGGTTALREELSLGPEAASGPAAAGADGGRSGSKAPAALHRLSKSKGASATSASASRPMRDLRTDGKQARQNWARMVNPDHHAVGGCCCGGGGGGARRLKGLVKKGVAKGCFGLKLDRIGTMSGLGC	263	1-23	\N	Inhibits the rabbit lung angiotensin-converting enzyme (ACE) (IC(50)=15 uM) (PubMed:10866809). Contracts the rat gastric fundus smooth muscle in a rapid and transient manner (PubMed:10519653, PubMed:10866809)	In the N-terminal section; belongs to the bradykinin-potentiating peptide family	Secreted	\N	3D-structure, Cleavage on pair of basic residues, Direct protein sequencing, Disulfide bond, Hypotensive agent, Metalloenzyme inhibitor, Metalloprotease inhibitor, Protease inhibitor, Pyrrolidone carboxylic acid, Repeat, Secreted, Signal, Toxin, Vasoactive, Vasodilator	2026-07-05 17:24:55.891705+00	\N
33	P01379	Alpha-elapitoxin-Ls2a	\N	t	19	2	MKTLLLTLVVVTIVCLDLGYTRECYLNPHDTQTCPSGQEICYVKSWCNAWCSSRGKVLEFGCAATCPSVNTGTEIKCCSADKCNTYP	87	1-21	\N	Binds with high affinity to muscular (tested on Torpedo marmorata, Kd=1.6 nM) and neuronal (chimeric alpha-7/CHRNA7, Kd=3 nM) nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission (PubMed:9305882). Also shows a very weak inhibition on GABA(A) receptors (PubMed:26221036). The toxin (10 uM) inhibits 83% of current in channels composed of alpha-1-beta-3-gamma-2 (GABRA1-GABRB3-GABRG2) subunits, 39% of current in channels composed of alpha-2-beta-2-gamma-2 (GABRA2-GABRB2-GABRG2) subunits, and 33% of current in channels composed of alpha-5-beta-2-gamma-2 (GABRA5-GABRB2-GABRG2) subunits (PubMed:26221036)	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 1.24 mg/kg by intramuscular injection	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
34	P01382	Alpha-elapitoxin-Nno2a	\N	t	20	2	ITCYKTPIPITSETCAPGQNLCYTKTWCDAWCGSRGKVIELGCAATCPTVESYQDIKCCSTDDCNPHPKQKRP	73	\N	\N	Binds with high affinity to muscular (tested on Torpedo marmorata AChR, Kd=0.38 nM) and neuronal (tested on chimeric alpha-7/CHRNA7, Kd=12 nM) nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission (PubMed:9305882). The toxin also shows a very weak inhibition of GABA(A) receptors composed of alpha-1-beta-3-gamma-2 (GABRA1-GABRB3-GABRG2) subunits (PubMed:26221036)	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.56 mg/kg by intraperitoneal injection into mice	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
35	P01386	Long neurotoxin 2	\N	t	6	2	TKCYVTPDATSQTCPDGQDICYTKTWCDGFCSSRGKRIDLGCAATCPKVKPGVDIKCCSTDNCNPFPTWKRKH	73	\N	\N	Binds with high affinity to muscular (alpha-1/CHRNA1) and neuronal (alpha-7/CHRNA7) nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.35 mg/kg by subcutaneous injection	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
36	P01391	Alpha-cobratoxin	\N	t	21	2	IRCFITPDITSKDCPNGHVCYTKTWCDAFCSIRGKRVDLGCAATCPTVKTGVDIQCCSTDNCNPFPTRKRP	71	\N	\N	Monomer: binds with high affinity to muscular (alpha-1-beta-1-gamma-delta/CHRNA1-CHRNB1-CHRNG-CHRND) nAChR (tested on Torpedo californica, Kd=0.2-4.5 nM) and neuronal alpha-7/CHRNA7 nicotinic acetylcholine receptors (Kd=13-105 nM) (PubMed:18381281, PubMed:22223648, PubMed:9305882). Also inhibits GABA(A) channels (PubMed:26221036). Heteropentamer targets studied are composed of alpha-1-beta-3-gamma-2 (GABRA1-GABRB3-GABRG2) subunits (IC(50)=236 nM), alpha-1-beta-2-gamma-2 (GABRA1-GABRB2-GABRG2) subunits (IC(50)=469 nM), alpha-2-beta-2-gamma-2 (GABRA2-GABRB2-GABRG2) subunits (IC(50)=485 nM), alpha-5-beta-3-gamma-2 (GABRA5-GABRB3-GABRG2) subunits (IC(50)=635 nM), and alpha-2-beta-3-gamma-2 (GABRA2-GABRB3-GABRG2) subunits (IC(50)=1099 nM) (activated by 10 uM GABA) (PubMed:26221036)	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
37	P01398	Kappa-bungarotoxin	\N	t	15	2	MKTLLLTLVVVTIVCLDLGYTRTCLISPSSTPQTCPNGQDICFLKAQCDKFCSIRGPVIEQGCVATCPQFRSNYRSLLCCTTDNCNH	87	1-21	\N	Postsynaptic neurotoxin that binds and inhibits neuronal nicotinic acetylcholine receptors (nAChR) with high affinity (IC(50)<100 nM). Is a selective, and slowly reversible antagonist of alpha-3/CHRNA3-containing and some alpha-4/CHRNA4-containing AChRs	Belongs to the three-finger toxin family. Long-chain subfamily. Kappa-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:24:55.891705+00	\N
38	P01414	Toxin FS-2	\N	t	2	2	RICYSHKASLPRATKTCVENTCYKMFIRTHRQYISERGCGCPTAMWPYQTECCKGDRCNK	60	\N	\N	Specific blocker of the voltage-dependent L-type calcium channel (Cav1/CACNA1) (PubMed:8826098). Inhibits cardiac contractions (By similarity)	Belongs to the three-finger toxin family. Short-chain subfamily. L-type calcium blocker sub-subfamily	Secreted	LD(50) is 8 mg/kg by subcutaneous injection	3D-structure, Calcium channel impairing toxin, Cardiotoxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Secreted, Toxin, Voltage-gated calcium channel impairing toxin	2026-07-05 17:24:55.891705+00	\N
39	P01416	Short neurotoxin 1	\N	t	2	2	RICYNHQSTTRATTKSCEENSCYKKYWRDHRGTIIERGCGCPKVKPGVGIHCCQSDKCNY	60	\N	\N	Binds to muscle nicotinic acetylcholine receptor (nAChR) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.09 mg/kg by subcutaneous injection	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
40	P01426	Short neurotoxin 1	\N	t	22	2	LECHNQQSSQPPTTKTCPGETNCYKKVWRDHRGTIIERGCGCPTVKPGIKLNCCTTDKCNN	61	\N	\N	Binds with high affinity to muscular nicotinic acetylcholine receptors (nAChRs) (tested on Torpedo marmorata AChR, Kd=0.07 nM) and with low affinity to neuronal alpha-7/CHRNA7 nAChRs (tested on chimeric receptor, Kd=3 uM) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission (PubMed:9305882). Produces peripheral paralysis by blocking neuromuscular transmission at the postsynaptic site	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.036 mg/kg by subcutaneous injection	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
41	P01427	Short neurotoxin 1	\N	t	20	2	LECHNQQSSQPPTTKTCSGETNCYKKWWSDHRGTIIERGCGCPKVKPGVNLNCCRTDRCNN	61	\N	\N	Binds to muscle nicotinic acetylcholine receptor (nAChR) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:24:55.891705+00	\N
42	P01441	Cytotoxin 2	\N	t	20	2	LKCKKLVPLFSKTCPAGKNLCYKMFMVAAPHVPVKRGCIDVCPKSSLLVKYVCCNTDKCN	60	\N	\N	This three-finger cytotoxin is a basic protein that interacts and penetrates into the cell membrane, with the tips of all the three loops. Cytotoxins which have a Pro-30 (P-type) interacts with membrane stronger that those which have a 'Ser-28' (S-type). CTII interacts with membrane stronger than CTI	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	\N	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Membrane, Secreted, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
43	P01442	Cytotoxin 2	\N	t	4	2	MKTLLLTLVVVTIVCLDLGYTLKCNKLVPLFYKTCPAGKNLCYKMFMVSNLTVPVKRGCIDVCPKNSALVKYVCCNTDRCN	81	1-21	\N	Basic protein that binds to cell membrane and depolarizes cardiomyocytes. It also shows lytic activities, but 2-fold less important than that of CTX-A4. It binds to the integrin alpha-V/beta-3 (ITGAV/ITGB3) with a moderate affinity. It may interact with sulfatides in the cell membrane which induces pore formation and cell internalization and is responsible for cytotoxicity in cardiomyocytes. It may also target the mitochondrial membrane and induce mitochondrial swelling and fragmentation	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	LD(50) is 2.1 mg/kg by intravenous injection into mice; LD(50) is 56 mg/kg by subcutaneous injection into mice	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Membrane, Secreted, Signal, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
44	P01443	Cytotoxin 4	\N	t	4	2	MKTLLLTLVVVTIVCLDLGYTRKCNKLVPLFYKTCPAGKNLCYKMFMVSNLTVPVKRGCIDVCPKNSALVKYVCCNTDRCN	81	1-21	\N	Basic protein that bind to cell membrane and depolarizes cardiomyocytes. This cytotoxin also shows lytic activities, but 2-fold more important than that of CTX-A2. It binds to the integrin alpha-V/beta-3 with a moderate affinity. Inhibits protein kinase C. It may interact with sulfatides in the cell membrane, which induces pore formation and cell internalization and is responsible for cytotoxicity in cardiomyocytes. It may also target the mitochondrial membrane and induces mitochondrial swelling and fragmentation	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	LD(50) is 2.1 mg/kg by intravenous injection into mice; LD(50) is 48 mg/kg by subcutaneous injection into mice	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Membrane, Protein kinase inhibitor, Secreted, Signal, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
45	P01445	Cytotoxin 2	\N	t	21	2	LKCNKLIPLAYKTCPAGKNLCYKMFMVSNKTVPVKRGCIDVCPKNSLLVKYVCCNTDRCN	60	\N	\N	Monomer: shows cytolytic activity	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	LD(50) is 1.2 mg/kg by intravenous injection	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Membrane, Secreted, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
46	P01446	Cytotoxin 3	\N	t	21	2	LKCNKLIPLAYKTCPAGKNLCYKMFMVSNKTVPVKRGCIDACPKNSLLVKYVCCNTDRCN	60	\N	\N	Heterodimer: has no cytolytic activity, but retains most of the alpha-cobratoxin capacity to compete with alpha-bungarotoxin for binding to Torpedo and alpha-7/CHRNA7 nicotinic acetylcholine receptors (nAChRs) as well as to Lymnea stagnalis acetylcholine-binding protein	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	LD(50) of the glycosylated form is 13.4 +/- 0.7 into crickets (G.assimilis); LD(50) of the non-glycosylated form is 5.8 +/- 0.3 nmol/g into crickets (G.assimilis)	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Glycoprotein, Membrane, Secreted, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
47	P01451	Cytotoxin 1	\N	t	20	2	LKCNKLVPIAYKTCPEGKNLCYKMFMMSDLTIPVKRGCIDVCPKNSLLVKYVCCNTDRCN	60	\N	\N	This three-finger cytotoxin is a basic protein that interacts and penetrates into the cell membrane, with the tips of all the three loops. Cytotoxins which have a 'Pro-30' (P-type) interacts with membrane stronger that those which have a Ser-28 (S-type). CTI interacts with membrane weaker than CTII	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	\N	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Membrane, Secreted, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
48	P01452	Cytotoxin 4	\N	t	23	2	LKCNKLIPIAYKTCPEGKNLCYKMMLASKKMVPVKRGCINVCPKNSALVKYVCCSTDRCN	60	\N	\N	Shows cytolytic activity on many different cells by forming pore in lipid membranes. In vivo, increases heart rate or kills the animal by cardiac arrest. In addition, it binds to heparin with high affinity, interacts with Kv channel-interacting protein 1 (KCNIP1) in a calcium-independent manner, and binds to integrin alpha-V/beta-3 (ITGAV/ITGB3) with moderate affinity	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	LD(50) is 1.97 mg/kg by intravenous injection	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Membrane, Secreted, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
144	Q02471	Basic phospholipase A2 RV-4	\N	t	35	3	MRTLWIVAVCLIGVEGNLFQFARMINGKLGAFSVWNYISYGCYCGWGGQGTPKDATDRCCFVHDCCYGGVKGCNPKLAIYSYSFQRGNIVCGRNNGCLRTICECDRVAANCFHQNKNTYNKEYKFLSSSKCRQRSEQC	138	1-16	\N	Heterodimer RV-4/RV-7: acts as a presynaptic neurotoxin	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	LD(50) is 0.32 mg/kg by intravenous injection for RV-4 and 0.15 mg/kg for RV-4/RV-7 complex	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
49	P01467	Cytotoxin 1	\N	t	23	2	LKCNQLIPPFWKTCPKGKNLCYKMTMRAAPMVPVKRGCIDVCPKSSLLIKYMCCNTNKCN	60	\N	\N	Shows cytolytic activity on many different cells by forming pore in lipid membranes. In vivo, increases heart rate or kills the animal by cardiac arrest. In addition, it binds to heparin with high affinity, interacts with Kv channel-interacting protein 1 (KCNIP1) in a calcium-independent manner, and binds to integrin alpha-V/beta-3 (ITGAV/ITGB3) with moderate affinity	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	LD(50) is 0.83 mg/kg by intravenous injection	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Membrane, Secreted, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
50	P01468	Cytotoxin 1	\N	t	22	2	LKCNQLIPPFWKTCPKGKNLCYKMTMRAAPMVPVKRGCIDVCPKSSLLIKYMCCNTDKCN	60	\N	\N	Basic protein that binds to cell membrane and depolarizes cardiomyocytes. This cytotoxin also possesses lytic activity on many other cells, including red blood cells. Interaction with sulfatides in the cell membrane induces pore formation and cell internalization and is responsible for cytotoxicity in cardiomyocytes. It targets the mitochondrial membrane and induces mitochondrial swelling and fragmentation. Inhibits protein kinases C. It binds to the integrin alpha-V/beta-3 with a moderate affinity	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	\N	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Membrane, Secreted, Target cell membrane, Target membrane, Toxin	2026-07-05 17:24:55.891705+00	\N
51	P04056	Basic phospholipase A2 PA-11	\N	t	24	3	NLIQFGNMIQCANKGSRPSLDYADYGCYCGWGGSGTPVDELDRCCQVHDNCYEQAGKKGCFPKLTLYSWKCTGNVPTCNSKPGCKSFVCACDAAAAKCFAKAPYKKENYNIDTKKRCK	118	\N	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	LD(50) is 0.24 mg/kg by intravenous injection	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted	2026-07-05 17:25:08.360549+00	\N
52	P04084	Acidic phospholipase A2 homolog vipoxin A chain	\N	t	25	3	NLFQFGDMILQKTGKEAVHSYAIYGCYCGWGGQGRAQDATDRCCFAQDCCYGRVNDCNPKTATYTYSFENGDIVCGDNDLCLRAVCECDRAAAICLGENVNTYDKNYEYYSISHCTEESEQC	122	\N	\N	Heterodimer: postsynaptic neurotoxin	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	Heterodimer: LD(50) is 0.7-1.2 mg/kg by intraperitoneal injection into mice and 0.9-1.3 mg/kg by intravenous injection into mice; Heterodimer: LD(50) is 0.9-1.3 mg/kg by intravenous injection into mice; Monomer: LD(50) is >30 mg/kg by intraperitoneal injection into mice	3D-structure, Direct protein sequencing, Disulfide bond, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
53	P04361	Basic phospholipase A2 homolog AppP2	\N	t	26	3	SVLELGKMILQETGKNAITSYGSYGCNCGWGHRGQPKDATDRCCFVHKCCYKKLTDCNHKTDRYSYSWKNKAIICEEKNPCLKEMCECDKAVAICLRENLDTYNKKYKAYFKLKCKKPDTC	121	\N	\N	Snake venom phospholipase A2 (PLA2) that lacks enzymatic activity (PubMed:1429612, PubMed:28633930). Displays edema-inducing activities (PubMed:1429612). Is myotoxic (By similarity). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	LD(50) is 25 mg/kg by intravenous injection	3D-structure, Direct protein sequencing, Disulfide bond, Myotoxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
54	P07525	Cytotoxin 5	\N	t	4	2	LKCNKLVPLFYKTCPAGKNLCYKMFMVSNKMVPVKRGCIDVCPKSSLLVKYVCCNTDRCN	60	\N	\N	Basic protein that binds to cell membrane and depolarizes cardiomyocytes. It also possesses lytic activity on many other cells, including red blood cells. Interaction with sulfatides in the cell membrane induces pore formation and cell internalization and is responsible for cytotoxicity in cardiomyocytes. It targets the mitochondrial membrane and induces mitochondrial swelling and fragmentation. Inhibits protein kinases C. It binds to the integrin alpha-V/beta-3 with a moderate affinity (By similarity). Is cardiotoxic and cytocidal to Yoshida sarcoma cells	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	\N	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Ion channel impairing toxin, Membrane, Secreted, Target cell membrane, Target membrane, Toxin	2026-07-05 17:25:08.360549+00	\N
55	P08878	Phospholipase A2 homolog crotoxin acid subunit CA	\N	t	9	3	MRALWIVAVLLVGVEGSLVEFETLMMKIAGRSGISYYSSYGCYCGAGGQGWPQDASDRCCFEHDCCYAKLTGCDPTTDVYTYRQEDGEIVCGEDDPCGTQICECDKAAAICFRNSMDTYDYKYLQFSPENCQGESQPC	138	1-37	\N	CAalpha-CAbeta-CAgamma: The acidic subunit of crotoxin (CA) is a heterotrimer of three disulfide-linked chains generated by post-translational maturation of a PLA2-like precursor. CA has no PLA2 activity and is not neurotoxic by itself, but plays several important functions in the crotoxin complex by increasing the lethal potency of the uncomplexed CB subunit. It acts by physically occluding the hydrophobic interfacial binding surface (IBS) of CB (PubMed:21787789). This effect decreases the adsorption of CB to phospholipid membranes, targeting the crotoxin complex to reach the specific presynaptic receptor (R48) at the neuromuscular junction. It also prevents the formation of the reactive CB dimer. Moreover, the CA subunit inhibits the catalytic activity by partially masking the catalytic site of CB (PubMed:21787789) and inhibits its anticoagulant activity	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	In class 2 heterodimer CA2-CBa2, LD(50) is 420 ug/kg by intravenous injection into mice; In class 2 heterodimer CA2-CBa2, LD(50) is 650 ug/kg by subcutaneous injection into mice; In class 2 heterodimer CA3-CBa2, LD(50) is 450 ug/kg by intravenous injection into mice; In class 1 heterodimer CA2-CBb, LD(50) is 110 ug/kg by intravenous injection into mice; In class 1 heterodimer CA3-CBb, LD(50) is 95 ug/kg by intravenous injection into mice; In class 1 heterodimer CA2-CBc, LD(50) is 80 ug/kg by intravenous injection into mice; In class 1 heterodimer CA3-CBc, LD(50) is 110 ug/kg by intravenous injection into mice; In class 1 heterodimer CA2-CBd, LD(50) is 70 ug/kg by intravenous injection into mice; In class 1 heterodimer CA2-CBd, LD(50) is 150 ug/kg by subcutaneous injection into mice; In class 1 heterodimer CA3-CBd, LD(50) is 90 ug/kg by intravenous injection into mice; Crotoxin (CA-CBc) is under phase II clinical trial as an anti-tumor drug	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled receptor impairing toxin, Neurotoxin, Pharmaceutical, Presynaptic neurotoxin, Pyrrolidone carboxylic acid, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
152	Q5EE07	Disintegrin	\N	t	28	7	NSVHPCCDPVKCEPREGEHCISGPCCRNCKFLNAGTICKRAMLDGLHDYCTGVTSDCPRNRYNH	64	\N	Disintegrin (1-64)	Inhibits adhesion of cells expressing alpha-4/beta-1 (ITGA4/ITGB1) and alpha-4/beta-7 (ITGA4/ITGB7) integrins to the natural ligands vascular cell adhesion molecule 1 (VCAM-1) and mucosal addressin cell adhesion molecule 1 (MADCAM-1)	Belongs to the disintegrin family. Dimeric disintegrin subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Disulfide bond, Secreted, Toxin	2026-07-05 17:25:33.489951+00	\N
56	P09872	Protein C activator	\N	t	27	5	VIGGDECNINEHRFLALVYANGSLCGGTLINQEWVLTARHCDRGNMRIYLGMHNLKVLNKDALRRFPKEKYFCLNTRNDTIWDKDIMLIRLNRPVRNSAHIAPLSLPSNPPSVGSVCRIMGWGTITSPNATLPDVPHCANINILDYAVCQAAYKGLAATTLCAGILEGGKDTCKGDSGGPLICNGQFQGILSVGGNPCAQPRKPGIYTKVFDYTDWIQSIISGNTDATCPP	231	\N	Peptidase S1 (1-222)	Snake venom serine protease that selectively cleaves the heavy chain of protein C (PROC). This activation is thrombomodulin-independent	Belongs to the peptidase S1 family. Snake venom subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Direct protein sequencing, Disulfide bond, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Protease, Secreted, Serine protease, Toxin	2026-07-05 17:25:08.360549+00	\N
57	P0C1Y9	Fasciculin-1	\N	t	1	2	TMCYSHTTTSRAILTNCGENSCYRKSRRHPPKMVLGRGCGCPPGDDYLEVKCCTSPDKCNY	61	\N	\N	Interferes with neuromuscular transmission by inhibiting the enzyme acetylcholinesterase (AChE) present at the neuromuscular junction. It selectively binds and inhibits with a 1:1 stoichiometry the mammalian and electric fish AChE at picomolar concentrations. It is highly specific for the peripheral site of AChE and blocks the entry of acetylcholine into the active site of the enzyme, thereby preventing its breakdown. It has been called fasciculin since after injection into mice it causes severe, generalized and long-lasting (5-7 hours) fasciculations	Belongs to the three-finger toxin family. Short-chain subfamily. Acn-esterase inhibitor sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
58	P0C1Z0	Fasciculin-2	\N	t	1	2	TMCYSHTTTSRAILTNCGENSCYRKSRRHPPKMVLGRGCGCPPGDDNLEVKCCTSPDKCNY	61	\N	\N	Interferes with neuromuscular transmission by inhibiting the enzyme acetylcholinesterase (AChE) present at the neuromuscular junction. It selectively binds and inhibits with a 1:1 stoichiometry the mammalian and electric fish AChE at picomolar concentrations. It is highly specific for the peripheral site of AChE and blocks the entry of acetylcholine into the active site of the enzyme (through the Met-33 residue), thereby preventing its breakdown. It has been called fasciculin since after injection into mice it causes severe, generalized and long-lasting (5-7 hours) fasciculations	Belongs to the three-finger toxin family. Short-chain subfamily. Acn-esterase inhibitor sub-subfamily	Secreted	LD(50) is >20 mg/kg by intravenous injection	3D-structure, Direct protein sequencing, Disulfide bond, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
59	P0C6B4	Disintegrin schistatin-like subunit A	\N	t	28	7	SVNPCCDPVICKPRDGEHCISGPCCNNCKFLNSGTICQRARGDGNHDYCTGITTDCPRNRYN	62	\N	Disintegrin (1-62)	May bind to both alpha-IIb/beta-3 (ITGA2B/ITGB3) and alpha-V/beta-3 (ITGAV/ITGB3) integrins, and may inhibit platelet aggregation	Belongs to the disintegrin family. Dimeric disintegrin subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
60	P0C6B5	Disintegrin schistatin-like subunit B	\N	t	28	7	NSVNPCCDPQTCKPIEGKHCISGPCCENCYFLRSGTICQRARGDGNNDYCTGITPDCPRNRYN	63	\N	Disintegrin (1-63)	May bind to both alpha-IIb/beta-3 (ITGA2B/ITGB3) and alpha-V/beta-3 (ITGAV/ITGB3) integrins, and may inhibit platelet aggregation	Belongs to the disintegrin family. Dimeric disintegrin subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
61	P0CG56	Phospholipase A2 crotoxin basic subunit CBb	\N	t	9	3	HLLQFNKMIKFETRKNAVPFYAFYGCYCGWGGQGRPKDATDRCCFVHDCCYGKLAKCNTKWDIYRYSLKSGYITCGKGTWCEEQICECDRVAAECLRRSLSTYKNGYMFYPDSRCRGPSETC	122	\N	\N	Heterodimer CA-CB: Crotoxin is a potent presynaptic neurotoxin that possesses phospholipase A2 (PLA2) activity and exerts a lethal action by blocking neuromuscular transmission. It consists of a non-covalent association of a basic and weakly toxic PLA2 subunit (CBa2, CBb, CBc, or CBd), with a small acidic, non-enzymatic and non-toxic subunit (CA1, CA2, CA3 or CA4). The complex acts by binding to a specific 48-kDa protein (R48) receptor located on presynaptic membranes, forming a transient ternary complex CA-CB-R48, followed by dissociation of the CA-CB complex and release of the CA subunit. At equilibrium, only the CB subunits remain associated with the specific crotoxin receptor. In addition to neurotoxicity, crotoxin has been found to exert myotoxicity, nephrotoxicity, and cardiovascular toxicity (PubMed:20109480). Moreover, anti-inflammatory, immunomodulatory, anti-tumor and analgesic effects of crotoxin have also been reported (PubMed:20109480)	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	In monomer CBb, LD(50) is 500 ug/kg by intravenous injection into mice; In class 1 heterodimer CA2-CBb, LD(50) is 110 ug/kg by intravenous injection into mice; In class 1 heterodimer CA3-CBb, LD(50) is 95 ug/kg by intravenous injection into mice; May be used to develop new agents to treat the most common mutation of cystic fibrosis (DelF508CFTR). It shows a double function: (i) as a potentiator, by increasing the chloride channel current, and (ii) as a corrector, by permitting DelF508CFTR to escape from the degradation pathway, facilitating its biosynthesis and subsequent delivery to the plasma membrane	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Ion channel impairing toxin, Metal-binding, Pharmaceutical, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
62	P0CG57	Neutral phospholipase A2 homolog taipoxin beta chain 2	\N	t	5	3	NLVQFGFMIECAIRNRRPALDFMNYGCYCGTVGRGTPVDDLDRCCQVHDECYATAEKHGCYPSLTTYQWECRQVGNECNSKTQCEVFVCACDLAAAKCLAQEDYNPAHFNINTGERCK	118	\N	\N	Heterotrimer: Snake venom phospholipase A2 (PLA2) heterotrimer that acts as a potent presynaptic neurotoxin by blocking synaptic transmission and synaptic vesicle recycling. May act by binding in a calcium-dependent fashion to neurotonal pentraxin-1 (NPTX1) and neurotonal pentraxin-2 (NPTX2), but not to neuronal pentraxin receptor (NPTXR). Also binds to taipoxin-associated calcium binding protein 49 (RCN2), a protein localized in the lumen of endoplasmic reticulum	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	Heterotrimer: LD(50) is 2 ug/kg by intravenous injection into mice	3D-structure, Direct protein sequencing, Disulfide bond, Secreted	2026-07-05 17:25:08.360549+00	\N
63	P0DI84	L-amino-acid oxidase	\N	t	17	4	DRNPLEECFRETDYEEFLEIARNGLKKTSNPKHVVVVGAGMSGLSAAYVLAGAGHKVTVLEASERAGGRVRTHRNSKEGWYANLGPMRIPEKHRIVREYIRKFGLNLNEFSQENDNAWYFIKNIRKRVGEVNKDPGLLKYPVKPSEEGKSAGQLYEESLGSAVKDLKRTNCSYILNKYDTYSTKEYLIKEGNLSPGAVDMIGDLLNEDSGYYVSFIESLKHDDIFAYEKRFDEIVGGMDQLPTSMYRAIEEKVKFNARVIKIQQNANQVTVTYQTPEKDTSSNTADYVIVCTTSRAARRIQFEPPLPPKKQHALRSVHYRSGTKIFLTCSSKFWEDDGIHGGKSTTDLPSRFIYYPNHNFSTGVGVIIAYGIGDDANFFQALKFKDCADIVFNDLSLIHQLPKEEIQSFCYPSMIQKWSLDKYAMGAITTFTPYQFQRFSEALTAPQGRIFFAGEYTAEAHGWIDSTIKSGLTAARDVNRASEQ	484	\N	\N	Catalyzes an oxidative deamination of predominantly hydrophobic and aromatic L-amino acids, thus producing hydrogen peroxide that may contribute to the diverse toxic effects of this enzyme. Exhibits diverse biological activities, such as hemorrhage, hemolysis, edema, apoptosis of vascular endothelial cells or tumor cell lines, antibacterial and antiparasitic activities, as well as regulation of platelet aggregation. Effects of snake L-amino oxidases on platelets are controversial, since they either induce aggregation or inhibit agonist-induced aggregation. These different effects are probably due to different experimental conditions	Belongs to the flavin monoamine oxidase family. FIG1 subfamily	Secreted	\N	3D-structure, Antibiotic, Antimicrobial, Apoptosis, Cytolysis, Disulfide bond, FAD, Flavoprotein, Glycoprotein, Hemolysis, Hemostasis impairing toxin, Metal-binding, Oxidoreductase, Secreted, Toxin, Zinc	2026-07-05 17:25:08.360549+00	\N
153	Q5G290	Acidic phospholipase A2 6	\N	t	45	3	SNRPMPLNIKQFNNMIQCTVPARSWWDFADYGCYCGSGSGSPVDDLDRCCQVHDNCYNAGGGVTGCAPKSKTYTYECSQGTLTCSGENSACAATVCDCDRLAAICFAGAPYNDNNYNIDLKSRCQ	125	1-1	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted, Signal, Zinc	2026-07-05 17:25:33.489951+00	\N
64	P0DJJ9	Basic phospholipase A2 BP-II	\N	t	29	3	MRTLWIMAVLLVGVDGSLVQLWKMIFQETGKEAAKNYGLYGCNCGVGRRGKPKDATDSCCYVHKCCYKKVTGCNPKMDSYSYSWKNKAIVCGEKNPPCLKQVCECDKAVAICLRENLGTYNKKYTIYPKPFCKKADTC	138	1-16	\N	Snake venom phospholipase A2 (PLA2) that shows anticoagulant activities, strong myolytic activity, infiltration of polymorphonuclear cells, and edema in stromal tissues. Induces cell death of Jurkat cells in a concentration-dependent manner. Shows a low phospholipase A2 activity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Metal-binding, Myotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
65	P0DKR6	Mambalgin-1	\N	t	2	2	MKTLLLTLLVVTIVCLDLGYSLKCYQHGKVVTCHRDMKFCYHNTGMPFRNLKLILQGCSSSCSETENNKCCSTDRCNK	78	1-21	\N	This three-finger toxin inhibits ASIC channels. It acts as a gating modifier toxin by decreasing the apparent proton sensitivity of activation and by slightly increasing the apparent proton sensitivity for inactivation (PubMed:23034652). It binds more tightly to the closed state and to a much lesser extent the inactivated/desensitized state of ASIC1a isoform of ASIC1 (PubMed:23034652). It interacts directly with the outside surface of the thumb domain of chicken ASIC1a (ASIC1a), but does not insert into the acidic pocket as suggested for mambalgin-2 (PubMed:29872539). This binding leads to relocation of the thumb domain that could disrupt the acidic pocket of cASIC1a (PubMed:29872539). It reversibly inhibits rat ASIC1a (IC(50)=3.4-55 nM), rat ASIC1a-ASIC2b (IC(50)=61 nM), rat ASIC1a-ASIC1b (IC(50)=72 nM), human ASIC1a (IC(50)=127-580 nM), chicken ASIC1a (IC(50)=123.6 nM), rat ASIC1b (IC(50)=22.2-203 nM), rat ASIC1a-ASIC2a (IC(50)=152-252 nM) (PubMed:23034652, PubMed:23624383, PubMed:24619065, PubMed:25873388, PubMed:26680001, PubMed:29872539). In vivo, it shows a potent naloxone-resistant analgesic effect against acute and inflammatory pain upon central and peripheral injection (PubMed:23034652). In addition, it also has an opioid-independent effect on both thermal and mechanical inflammatory pain after systemic administration and is effective against neuropathic pain (PubMed:26680001)	Belongs to the three-finger toxin family. Short-chain subfamily. Mambalgin sub-subfamily	Secreted	Promising peptide that shows a potent analgesic effect against acute and inflammatory pain that can be as strong as morphine but resistant to naloxone, with much less tolerance and no respiratory distress	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Pharmaceutical, Proton-gated sodium channel impairing toxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
66	P0DKS3	Mambalgin-2	\N	t	2	2	LKCFQHGKVVTCHRDMKFCYHNTGMPFRNLKLILQGCSSSCSETENNKCCSTDRCNK	57	\N	\N	This three-finger toxin inhibits ASIC channels. It acts as a gating modifier toxin by decreasing the apparent proton sensitivity of activation and by slightly increasing the apparent proton sensitivity for inactivation (PubMed:24695733). It binds more tightly to the closed state and to a much lesser extent the inactivated/desensitized state of ASIC1a isoform of ASIC1 (PubMed:24695733). It interacts directly with the outside surface of the thumb domain of chicken ASIC1a (ASIC1a), but does not insert into the acidic pocket as suggested previously (By similarity). This binding leads to relocation of the thumb domain that could disrupt the acidic pocket of cASIC1a (By similarity). The peptide exerts both stimulatory and inhibitory effects on ASIC1a (PubMed:24695733). It reversibly inhibits rat ASIC1a (IC(50)=21-55 nM), rat ASIC1b (IC(50)=103-192 nM), rat ASIC1a-ASIC1b (IC(50)=72 nM), rat ASIC1a-ASIC2a (IC(50)=246-252 nM) and rat ASIC1a-ASIC2b (IC(50)=61 nM) (PubMed:23034652, PubMed:23624383, PubMed:24323786, PubMed:24695733, PubMed:26991634). In vivo, it shows a potent naloxone-resistant analgesic effect against acute and inflammatory pain upon central and peripheral injection (By similarity). In addition, it also has an opioid-independent effect on both thermal and mechanical inflammatory pain after systemic administration and is effective against neuropathic pain (By similarity)	Belongs to the three-finger toxin family. Short-chain subfamily. Mambalgin sub-subfamily	Secreted	Promising peptide that shows a potent analgesic effect against acute and inflammatory pain that can be as strong as morphine but resistant to naloxone, with much less tolerance and no respiratory distress	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Pharmaceutical, Proton-gated sodium channel impairing toxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
67	P0DQP2	Venom protein SynTx	\N	t	30	2	TLLLTLVVVTIVCLDLGYTLTCVTDKSFGGVITEECAAGQKICFKNWKKMGPKLYDVKRGCTATCPKADDNGCVKCCNTDKCNK	84	1-19	\N	This protein shows a synergetic toxic effect in that it enhances the toxicity of other toxins	Belongs to the three-finger toxin family. Short-chain subfamily. Aminergic toxin sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
68	P0DQT6	Snake venom metalloproteinase BmooMP-I	\N	t	31	8	AFSPRYIELAVVADNGMFTKYNSNLNTIRTRVHEMVNTVNGFYSSVNANASLANLQVWSIKDLIKVEKDSNKTLTSFGEWRERDLLPRISHDHAQLLTTIVFDNYVIGRSRSGKMCDPEQSVGVVRDHSKNNLWVAVTMAHELGHNLDMHHDDTCSCGAKSCIMASVLSKTKSYAFSTCSQNEYQTFLTKHNPQCILNEP	200	\N	Peptidase M12B (5-200)	Zinc metalloprotease that displays fibrinogenolytic, gelatinase and weak hemorrhagic activities (PubMed:32946987). Degrades the three chain of fibrinogen Aalpha-chain (FGA), Bbeta-chain (FGB), and gamma (FGG) (PubMed:32946987)	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Hydrolase, Metal-binding, Metalloprotease, Protease, Secreted, Zinc	2026-07-05 17:25:08.360549+00	\N
69	P11407	Basic phospholipase A2 ammodytoxin C	\N	t	17	3	MRTLWIVAVCLIGVEGSLLEFGMMILGETGKNPLTSYSFYGCYCGVGGKGTPKDATDRCCFVHDCCYGNLPDCSPKTDRYKYHRENGAIVCGKGTSCENRICECDRAAAICFRKNLKTYNYIYRNYPDILCKEESEKC	138	1-16	\N	Snake venom phospholipase A2 (PLA2) that acts as a presynaptic neurotoxin, an inhibitor of blood coagulation, and has been found to bind with high affinity to intracellular proteins. The response of indirectly stimulated neuromuscular preparations to ammodytoxin (Atx) is triphasic. The first phase, the transient inhibition of the acetylcholine (ACh) release, starts soon after the addition of Atx and lasts for several minutes. This phase is probably independent of Atx enzymatic activity. The effect may be due to the specific binding of the toxin to presynaptic receptors. These receptors, called N-type receptors, are still unidentified. It is noteworthy that a neuronal isoform of the M-type PLA2 receptor (R180) has been identified as a high-affinity receptor for Atx in neuronal plasma membranes. It was demonstrated however that this receptor is not essential for expression of neurotoxicity by Atx. The second phase corresponds to an augmentation of neurotransmitter release. A peak is reached 10-20 minutes after exposure of the preparation to Atx and is followed by a gradual reduction. In this phase, the enzymatic activity of Atx of the mammalian is not significant. It is speculated that the increased release of neurotransmitter in this phase is induced by the interference of Atx with voltage-gated potassium channels. Measurements of ionic showed however that voltage-gated potassium channels are not affected by Atx. The third phase of the response of neuromuscular preparations to Atx, which corresponds to a complete and irreversible paralysis, is clearly dependent on the hydrolytic activity of the toxin. In addition to its presynaptic neurotoxicity, Atx shows an anticoagulant activity by binding with high affinity to activated coagulation factor X (F10) thus inhibiting the formation of the prothrombinase complex (FX/FV) and its activity (IC(50) is 240 nM). Surprisingly, Atx was discovered to bind intracellular proteins such as calmodulin (CaM), 14-3-3 proteins gamma (YWHAG) and epsilon (YWHAE), as well as R25, a mitochondrial integral membrane protein found in cerebral cortex. These findings raised a doubt about the dogma of the exclusively extracellular action of PLA2s, defended by the potential instability of these molecules in the reducing environment of the eukaryotic cytosol coupled with their possible inability to act as enzymes in this cellular compartment, due to too low concentration of calcium ions. This hypothesis was challenged efficiently by demonstrating the internalization of AtxA into a culture cells, but still remains to be directly demonstrated in vivo (By similarity). PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted; Host cytoplasm, host cytosol	LD(50) is 0.36 mg/kg by intravenous injection into mice	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Host cytoplasm, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
70	P14418	Acidic phospholipase A2	\N	t	11	3	SLIQFETLIMKVAKKSGMFWYSNYGCYCGWGGQGRPQDATDRCCFVHDCCYGKVTGCDPKMDVYSFSEENGDIVCGGDDPCKKEICECDRAAAICFRDNLTLYNDKKYWAFGAKNCPQEESEPC	124	\N	\N	Snake venom phospholipase A2 (PLA2) that acts in vivo as an anti-thrombotic agent. Inhibits platelet aggregation induced by ADP, arachidonic acid, and thrombin. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	The venom of this snake has been orally administered to patients in China for about 2000 years, mostly to treat thrombotic diseases	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Pharmaceutical, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
154	Q5G291	Acidic phospholipase A2 5	\N	t	45	3	SNRPMPLNTYQFRNMIQCTVPSRSWWDFADYGCYCGCGSGTPVDDLDRCCQVHCNCYRQAGEISGCRPKFKTYTYECSGGTLTCKGDNNACAASSCDCDRLAAICFAGAPYNDNNYNIDLKARCN	125	1-1	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. C49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted, Signal, Zinc	2026-07-05 17:25:33.489951+00	\N
71	P14420	Basic phospholipase A2 vipoxin B chain	\N	t	25	3	NLFQFAKMINGKLGAFSVWNYISYGCYCGWGGQGTPKDATDRCCFVHDCCYGRVRGCNPKLAIYSYSFKKGNIVCGKNNGCLRDICECDRVAANCFHQNKNTYNKNYKFLSSSRCRQTSEQC	122	\N	\N	Heterodimer: postsynaptic neurotoxin	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	Heterodimer: LD(50) is 0.7-1.2 mg/kg by intraperitoneal injection into mice and 0.9-1.3 mg/kg by intravenous injection into mice; Heterodimer: LD(50) is 0.9-1.3 mg/kg by intravenous injection into mice; Monomer: LD(50) is 10-13 mg/kg by intraperitoneal injection into mice; Monomer: LD(50) is 2.2-3.0 mg/kg by intravenous injection into mice	3D-structure, Calcium, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Platelet aggregation inhibiting toxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
72	P14421	Neutral phospholipase A2 agkistrodotoxin	\N	t	11	3	NLLQFNKMIKEETGKNAIPFYAFYGCYCGGGGQGKPKDGTDRCCFVHDCCYGRLVNCNTKSDIYSYSLKEGYITCGKGTNCEEQICECDRVAAECFRRNLDTYNNGYMFYRDSKCTETSEEC	122	\N	\N	Snake venom phospholipase A2 (PLA2) that inhibits neuromuscular transmission by blocking acetylcholine release from the nerve termini. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
73	P15167	Snake venom metalloproteinase atrolysin-D	\N	t	16	8	MIEVLLVTICLAVFPYQGSSIILESGNVNDYEVVYPRKVTALPKGAVQPKYEDAMQYELKVNGEPVVLHLEKNKELFSKDYSETHYSPDGRKITTNPSVEDHCYYRGRIENDADSTASISACNGLKGHFKLQGEMYLIEPLELSDSEAHAVFKLENVEKEDEAPKMCGVTQNWESYEPIKKASDLNLNPDQQNLPQRYIELVVVADHRVFMKYNSDLNTIRTRVHEIVNFINGFYRSLNIHVSLTDLEIWSNEDQINIQSASSDTLNAFAEWRETDLLNRKSHDNAQLLTAIELDEETLGLAPLGTMCDPKLSIGIVQDHSPINLLMGVTMAHELGHNLGMEHDGKDCLRGASLCIMRPGLTKGRSYEFSDDSMHYYERFLKQYKPQCILNKPLRIDPVSTPVSGNELLEAGEE	414	1-20	Peptidase M12B (197-393)	Snake venom zinc metalloproteinase that causes hemorrhage by provoking the degradation of the sub-endothelial matrix proteins (fibronectin, laminin, type IV collagen, nidogen, and gelatins)	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Calcium, Collagen degradation, Direct protein sequencing, Disulfide bond, Hemorrhagic toxin, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Protease, Pyrrolidone carboxylic acid, Secreted, Signal, Toxin, Zinc, Zymogen	2026-07-05 17:25:08.360549+00	\N
74	P15445	Acidic phospholipase A2 2	\N	t	32	3	NLYQFKNMIKCTVPSRSWWDFADYGCYCGRGGSGTPVDDLDRCCQVHDNCYNEAEKISGCWPYFKTYSYECSQGTLTCKGDNNACAASVCDCDRLAAICFAGAPYNDNNYNIDLKARCQ	119	\N	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Reference proteome, Secreted	2026-07-05 17:25:08.360549+00	\N
75	P17347	Disintegrin metalloproteinase/disintegrin echistatin	\N	t	33	8	IGIAYNRGMCDPKKSVGTVMDHSTEHLSVAVAMAHEMGHNLGMDHDGNQCNCGGAGCVMSEELIESRSYKFSDCSKNQYQNYLTIYKPQCILNQPLRTDTVSTPVSGNELLQNSANPCYDPLTCHPREGEQCESGPCCRNCKFLKEGTICKRARGDDMDDYCNGKTCDCPRNPHKGPATAKGSVLM	186	\N	Peptidase M12B (1-95); Disintegrin (103-177)	Impairs hemostasis in the envenomed animal	Belongs to the venom metalloproteinase (M12B) family. P-II subfamily. P-IIa sub-subfamily	Secreted	This peptide has served as a model to produce tirofiban (Aggrastat), a nonpeptide drug available in the market as antiplatelet agent	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Pharmaceutical, Platelet aggregation inhibiting toxin, Protease, Pyrrolidone carboxylic acid, Secreted, Toxin, Zinc	2026-07-05 17:25:08.360549+00	\N
76	P17497	Disintegrin bitistatin	\N	t	34	8	SPPVCGNKILEQGEDCDCGSPANCQDRCCNAATCKLTPGSQCNYGECCDQCRFKKAGTVCRIARGDWNDDYCTGKSSDCPWNH	83	\N	Disintegrin (2-83)	Inhibits fibrinogen interaction with platelets. Acts by binding to alpha-IIb/beta-3 (ITGA2B/ITGB3) on the platelet surface and inhibits aggregation induced by ADP, thrombin, platelet-activating factor and collagen	Belongs to the venom metalloproteinase (M12B) family. P-II subfamily. P-IIa sub-subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
77	P17935	Basic phospholipase A2 homolog ammodytin L	\N	t	17	3	MRILWIVAVCLIGVEGSVIEFGKMIQEETDKNPLTSYSFYGCHCGLGNKGKPKDATDRCCFVHSCCYAKLPDCSPKTNRYEYHRENGAIVCGSSTPCKKQICECDRAAAICFRENLKTYNKKYKVYLRFKCKGVSEKC	138	1-16	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity. Is very active in inducing myonecrosis in vivo and shows a potent calcium-independent membrane-damaging activity in vitro, most probably by binding and incorporating in the membrane. Also acts as a presynaptic neurotoxin. A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. S49 sub-subfamily	Secreted	Is not lethal to mice even at 10 mg/kg	3D-structure, Direct protein sequencing, Disulfide bond, Myotoxin, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
78	P18328	Muscarinic toxin 2	\N	t	1	2	MKTLLLTLVVVTIVCLDLGYTLTCVTTKSIGGVTTEDCPAGQNVCFKRWHYVTPKNYDIIKGCAATCPKVDNNDPIRCCGTDKCND	86	1-21	\N	Binds irreversibly to M1 (CHRM1) muscarinic acetylcholine receptors, and reveals a slightly weaker effect on M3 (CHRM3) receptors. The mechanism of toxin-receptor interaction comprises at least two steps. The first step is fast with no competition between the toxin and the antagonist. The second step is slow with formation of a more stable toxin-receptor complex and inhibition of the antagonist binding	Belongs to the three-finger toxin family. Short-chain subfamily. Aminergic toxin sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled acetylcholine receptor impairing toxin, G protein-coupled receptor impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
79	P18619	Zinc metalloproteinase/disintegrin	\N	t	29	8	MIQVLLVTICLAVFPYQGSSIILESGNVNDYEVVYPRKVTALPKRAVQQKYEDAMQYELKVNGEPVVLHLEKNKGLFSEDYSETHYSPDGREITTYPSVEDHCYYHGRIHNDADSTASISACDGLKGYFKLQGETYLIEPLKLSDSEAHAVYKYENIEKEDEAPKMCGVTQNWESDESIKKASQLYLTPEQQRFPQRYIELAIVVDHGMYKKYNHDSDKIKVRVHQMVNHINEMYRPLNIAITLSLLQIWSNKDLITVKSASNVTLNLFGNWRETVLLKRRSHDCAHLLTDINFTGNIIGLAYKQGMCNPKLSVGLVQDYSSNVFVVAVIMTHELGHNLGMEHDEEKNGKKCNCKTCIMSPAISDPPAQLFSDCSKNDYHTFLTNRNPQCILNAPLRTDTVSTPVSGNEFLEAGEECDCGSPSNPCCDAATCKLRPGAQCADGLCCDQCRFKKKRTICRIARGDFPDDRCTGLSNDCPRWNDL	483	1-20	Peptidase M12B (197-395); Disintegrin (403-483)	Impairs hemostasis in the envenomed animal	Belongs to the venom metalloproteinase (M12B) family. P-II subfamily. P-IIa sub-subfamily	Secreted	\N	3D-structure, Calcium, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Platelet aggregation inhibiting toxin, Protease, Secreted, Signal, Toxin, Zinc, Zymogen	2026-07-05 17:25:08.360549+00	\N
80	P18965	Factor V activator RVV-V gamma	\N	t	35	4	MVLIKVLANLLVLQLSYAQKSSELVVGGDECNINEHPFLVALYTSASSTIHCAGALINREWVLTAAHCDRRNIRIKLGMHSKNIRNEDEQIRVPRGKYFCLNTKFPNGLDKDIMLIRLRRPVTYSTHIAPVSLPSRSRGVGSRCRIMGWGKISTTEDTYPDVPHCTNIFIVKHKWCEPLYPWVPADSRTLCAGILKGGRDTCHGDSGGPLICNGEMHGIVAGGSEPCGQHLKPAVYTKVFDYNNWIQSIIAGNRTVTCPP	260	1-18	Peptidase S1 (25-251)	Venom serine protease that selectively activates factor V (F5) in a calcium-independent manner. It cleaves the Arg(1545)-Ser(1546) linkage in the human factor V molecule. Induces the coagulation of mammalian plasma	Belongs to the peptidase S1 family. Snake venom subfamily	Secreted	\N	3D-structure, Blood coagulation cascade activating toxin, Direct protein sequencing, Disulfide bond, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Protease, Secreted, Serine protease, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
81	P20165	Snake venom metalloproteinase trimerelysin-2	\N	t	29	8	QRFPQRYIELAIVVDHGMYKKYNQNSDKIKVRVHQMVNHINEMYRPLNIAISLNRLQIWSKKDLITVKSASNVTLESFGNWRETVLLKQQNNDCAHLLTATNLNDNTIGLAYKKGMCNPKLSVGLVQDYSPNVFMVAVTMTHELGHNLGMEHDDKDKCKCEACIMSDVISDKPSKLFSDCSKNDYQTFLTKYNPQCILNAP	201	\N	Peptidase M12B (6-201)	Major venom non-hemorrhagic metalloproteinase	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Glycoprotein, Hydrolase, Metal-binding, Metalloprotease, Protease, Pyrrolidone carboxylic acid, Secreted, Zinc	2026-07-05 17:25:08.360549+00	\N
82	P20474	Basic phospholipase A2 myotoxin I	\N	t	36	3	MRTLWIMAVLLVGVEGSLIEFAKMILEETKRLPFPYYTTYGCYCGWGGQGQPKDATDRCCFVHDCCYGKLSNCKPKTDRYSYSRKSGVIICGEGTPCEKQICECDKAAAVCFRENLRTYKKRYMAYPDLLCKKPAEKC	138	1-16	\N	Snake venom phospholipase A2 (PLA2) that displays local myotoxic activity. It also displays anticoagulant action in plasma and edema-inducing activities (PubMed:2327788, PubMed:9839670). In addition, it shows cytotoxic activity to a variety of cell types and bactericidal activity to a variety of Gram-negative and Gram-positive bacteria (PubMed:9654096, PubMed:9920486). PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	LD(50) is 5.6 mg/kg (95 ug/16-18 g) by intravenous injection into mice (PubMed:2873948). LD(50) is 25 ug/kg (0.42 ug/16-18 g) by intracerebroventricular injection into mice (PubMed:2873948). LD(50) is 8 mg/kg by intravenous injection into mice (PubMed:2327788)	3D-structure, Antibiotic, Antimicrobial, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Myotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
83	P21859	Disintegrin triflavin	\N	t	29	8	GEECDCGSPSNPCCDAATCKLRPGAQCADGLCCDQCRFKKKRTICRIARGDFPDDRCTGQSADCPRWNGL	70	\N	Disintegrin (1-70)	Inhibits fibrinogen interaction with platelets. Acts by binding to alpha-IIb/beta-3 (ITGA2B/ITGB3) on the platelet surface and inhibits aggregation induced by ADP, thrombin, platelet-activating factor and collagen	Belongs to the venom metalloproteinase (M12B) family. P-II subfamily. P-IIa sub-subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
84	P21963	C-type lectin Cal	\N	t	16	9	NNCPLDWLPMNGLCYKIFNQLKTWEDAEMFCRKYKPGCHLASFHRYGESLEIAEYISDYHKGQENVWIGLRDKKKDFSWEWTDRSCTDYLTWDKNQPDHYQNKEFCVELVSLTGYRLWNDQVCESKDAFLCQCKF	135	\N	C-type lectin (10-132)	Galactose-binding protein which recognizes specific carbohydrate structures and agglutinates a variety of animal cells by binding to cell-surface glycoproteins and glycolipids. Calcium-dependent lectin. Shows high hemagglutinating activity (MHC=10 ng/ml) (PubMed:1989986)	Belongs to the true venom lectin family	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hemagglutinin, Lectin, Metal-binding, Secreted	2026-07-05 17:25:08.360549+00	\N
85	P22947	Calciseptine	\N	t	2	2	RICYIHKASLPRATKTCVENTCYKMFIRTQREYISERGCGCPTAMWPYQTECCKGDRCNK	60	\N	\N	Selectively blocks the L-type calcium channel Cav1.2/CACNA1C in a use- and voltage-independent manner (PubMed:38167790). Acts as a gating-modifier toxin, likely inhibiting channel activity by stabilizing an inactivated state; notably, it does not make direct contact with the channel voltage-sensing domain, but sits on the shoulder of the pore domain, away from the permeation path (PubMed:37972591, PubMed:38167790). Potently inhibits cardiac contraction without altering the pacemaker activity in sino-atrial node cells (PubMed:38167790). In isolated preparations, abolishes contractions and produces dose-dependent relaxation in veins, arteries, and smooth muscle (PubMed:1848702, PubMed:7474554). Does not share the same binding site than the dihydropyridine (DHP) calcium channel blocker drug (PubMed:38167790). In vivo, induces hypotension, and muscle relaxation (PubMed:7474554)	Belongs to the three-finger toxin family. Short-chain subfamily. L-type calcium blocker sub-subfamily	Secreted	\N	3D-structure, Calcium channel impairing toxin, Cardiotoxin, Direct protein sequencing, Disulfide bond, Hypotensive agent, Ion channel impairing toxin, Myotoxin, Secreted, Toxin, Voltage-gated calcium channel impairing toxin	2026-07-05 17:25:08.360549+00	\N
86	P24027	Phospholipase A2 crotoxin basic chain CBa2	\N	t	9	3	MRALWIVAVLLVGVEGSLLQFNKMIKFETRKNAVPFYAFYGCYCGWGGQGRPKDATDRCCFVHDCCYGKLAKCNTKWDIYRYSLKSGYITCGKGTWCKEQICECDRVAAECLRRSLSTYKNEYMFYPDSRCREPSETC	138	1-16	\N	Heterodimer CA-CB: Crotoxin is a potent presynaptic neurotoxin that possesses phospholipase A2 (PLA2) activity and exerts a lethal action by blocking neuromuscular transmission. It consists of a non-covalent association of a basic and weakly toxic PLA2 subunit (CBa2, CBb, CBc, or CBd), with a small acidic, non-enzymatic and non-toxic subunit (CA1, CA2, CA3 or CA4). The complex acts by binding to a specific 48-kDa protein (R48) receptor located on presynaptic membranes, forming a transient ternary complex CA-CB-R48, followed by dissociation of the CA-CB complex and release of the CA subunit. At equilibrium, only the CB subunits remain associated with the specific crotoxin receptor. In addition to neurotoxicity, crotoxin has been found to exert myotoxicity, nephrotoxicity, and cardiovascular toxicity (PubMed:20109480). Moreover, anti-inflammatory, immunomodulatory, anti-tumor and analgesic effects of crotoxin have also been reported (PubMed:20109480)	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	In monomer CBa2, LD(50) is 700 ug/kg by intravenous injection into mice; In monomer CBa2, LD(50) is >3000 ug/kg by subcutaneous injection into mice; In class 2 heterodimer CA2-CBa2, LD(50) is 420 ug/kg by intravenous injection into mice; In class 2 heterodimer CA2-CBa2, LD(50) is 650 ug/kg by subcutaneous injection into mice; In class 2 heterodimer CA3-CBa2, LD(50) is 450 ug/kg by intravenous injection into mice; May be used to develop new agents to treat the most common mutation of cystic fibrosis (DelF508CFTR). It shows a double function: (i) as a potentiator, by increasing the chloride channel current, and (ii) as a corrector, by permitting DelF508CFTR to escape from the degradation pathway, facilitating its biosynthesis and subsequent delivery to the plasma membrane	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Ion channel impairing toxin, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Pharmaceutical, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
87	P24605	Basic phospholipase A2 homolog 2	\N	t	36	3	MRTLWIMAVLLVGVEGSLFELGKMILQETGKNPAKSYGAYGCNCGVLGRGKPKDATDRCCYVHKCCYKKLTGCNPKKDRYSYSWKDKTIVCGENNSCLKELCECDKAVAICLRENLNTYNKKYRYYLKPLCKKADAC	137	1-16	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity. Is myotoxic and induces a dose-dependent edema in the mouse foot pad (PubMed:2781572, PubMed:9839670). Also exhibits strong anticoagulant effects by binding to factor Xa (F10) and inhibiting the prothrombinase activity (IC(50) is 3 nM) (PubMed:18062812). In addition, it shows cytotoxic activity to a variety of cell types and bactericidal activity to a variety of Gram-negative and Gram-positive bacteria (PubMed:7886694, PubMed:9654096, PubMed:9920486). Also induces a very rapid release of large amounts of potassium ions and ATP from muscle cells, which accounts for the pain reaction characteristic of viperid envenomations (PubMed:20660736). The released ATP amplifies the effect of the myotoxins, acting as a 'danger signal', which spreads and causes further damage by acting on purinergic receptors (PubMed:20660736). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	K49-P1-20, a twenty-residue N-terminal peptide that corresponds to residues 17-36 of myotoxin II, enhances the activity of endothelin converting enzyme-1 (ECE1) and neprilysin (MME), two enzymes that degrade amyloid beta in the brain. It could be an excellent research tool to study mechanisms of ECE1 and MME stimulation, and a potential novel drug lead in the fight against Alzheimer's disease	3D-structure, Antibiotic, Antimicrobial, Blood coagulation cascade inhibiting toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Heparin-binding, Lipoprotein, Myotoxin, Pharmaceutical, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
88	P25660	Kunitz-type serine protease inhibitor IX	\N	t	37	1	KNRPTFCNLLPETGRCNALIPAFYYNSHLHKCQKFNYGGCGGNANNFKTIDECQRTCAAKYGRSS	65	\N	BPTI/Kunitz inhibitor (7-57)	Dual-function toxin that inhibits both serine proteases (high activity on chymotrypsin (Ki = 18 nM), and low activity on elastase) and voltage-gated potassium channels Kv1.3/KCNA3 (IC(50) = 120.0 nM)	Belongs to the venom Kunitz-type family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Potassium channel impairing toxin, Protease inhibitor, Secreted, Serine protease inhibitor, Toxin, Voltage-gated potassium channel impairing toxin	2026-07-05 17:25:08.360549+00	\N
89	P25671	Long neurotoxin 3	\N	t	32	2	IRCFITPDITSKDCPNGHVCYTKTWCDAFCSIRGKRVDLGCAATCPTVKTGVDIQCCSTDDCDPFPTRKRP	71	\N	\N	Binds with high affinity to muscular (alpha-1/CHRNA1) and neuronal (alpha-7/CHRNA7) nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.10 to 0.15 mg/kg by subcutaneous injection	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Reference proteome, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
90	P28374	Natriuretic peptide DNP	\N	t	1	6	EVKYDPCFGHKIDRINHVSNLGCPSLRDPRPNAPSTSA	38	\N	\N	Exhibits vasodilator, natriuretic and diuretic properties in animal models and human tissues. Acts by stimulating cGMP via the natriuretic peptide receptor 1 (NPR1) (PubMed:16778132). Is a poor agonist of the atrial natriuretic peptide receptor 2 (NPR2). Is not degraded by neutral endopeptidase (NEP/MME). Binds to atrial natriuretic peptide clearance receptor (NPR-C/NPR3), which may be responsible of the removal of DNP from the circulation (PubMed:17475216). Increases calcium uptake and induces histamine release from rat peritoneal mast cells. Increases calcium-activated potassium (KCa) current in gastric antral circular smooth muscle cells by increasing cGMP production and activating inositol trisphosphate receptors (IP3Rs) (PubMed:18096107). In vivo, reduces both systolic and diastolic blood pressure with no effect on heart rate, when intravenously injected in conscious rabbits (PubMed:37049825)	Belongs to the natriuretic peptide family	Secreted	Cenderitide, a chimeric peptide consisting of C-type natriuretic peptide (NPPC) fused to the C-terminal tail of Dendroaspis natriuretic peptide (DNP) is under phase II clinical trial to treat heart failure (HF) with reduced ejection fraction (HFrEF) and HF with preserved ejection fraction (HFpEF). unlike the 2 peptides from which it is derived, Cenderitide activates both NPR1 and NPR2	3D-structure, Calcium-activated potassium channel impairing toxin, Direct protein sequencing, Disulfide bond, Hypotensive agent, Ion channel impairing toxin, Pharmaceutical, Potassium channel impairing toxin, Secreted, Toxin, Vasoactive, Vasodilator	2026-07-05 17:25:08.360549+00	\N
91	P28375	Dendroaspin	\N	t	38	2	RICYNHLGTKPPTTETCQEDSCYKNIWTFDNIIRRGCGCFTPRGDMPGPYCCESDKCNL	59	\N	\N	Inhibits ADP-induced platelet aggregation and inhibits the binding of purified platelet fibrinogen receptor alpha-IIb/beta-3 (ITGA2B/ITGB3) to immobilized fibrinogen (PubMed:1591238). Has also been described to inhibit cell adhesion to fibrinogen, fibronectin, laminin and collagen (PubMed:11336631, PubMed:16798616)	Belongs to the three-finger toxin family. Short-chain subfamily. Antiplatelet toxin sub-subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
92	P30403	Zinc metalloproteinase/disintegrin	\N	t	39	8	MIQVLLVTICLAAFPYQGSSIILESGNVNDYEVVYPRKVIALSEGAAQQKYEDTMQYEFKVNGEPVVLHLEKNKGLFAKDYSETHYSPDGTRITTYPSVEDHCYYQGRIHNDADSTASISACNGLKGHFKLQGETYFIEPMKLPDSEAHAVFKYENIEKEDESPKMCGVTETNWESDEPIKKVSQLNLNHEIKRHVDIVVVVDSRFCTKHSNDLEVIRKFVHEVVNAIIESYKYMHFGISLVNLETWCNGDLINVQEDSYETLKAFGKWRESDLIKHVNHSNAQFLMDMKFIKNIIGKAYLDSICDPERSVGIVQNYHGITLNVAAIMAHEMGHNLGVRHDGEYCTCYGSSECIMSSHISDPPSKYFSNCSYYQFWKYIENQNPQCILNKPLRTVSIPVSGNEHLEAGKECDCSSPENPCCDAATCKLRPGAQCGEGLCCEQCKFSRAGKICRIPRGDMPDDRCTGQSADCPRYHSHA	478	1-20	Peptidase M12B (194-391); Disintegrin (397-478)	Impairs hemostasis in the envenomed animal	Belongs to the venom metalloproteinase (M12B) family. P-II subfamily. P-IIa sub-subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Platelet aggregation inhibiting toxin, Protease, Secreted, Signal, Toxin, Zinc, Zymogen	2026-07-05 17:25:08.360549+00	\N
93	P31100	Acidic phospholipase A2 RV-7	\N	t	35	3	MRTLWIVAVCLIGVEGNLFQFGEMILEKTGKEVVHSYAIYGCYCGWGGQGRAQDATDRCCFVHDCCYGTVNDCNPKTATYSYSFENGDIVCGDNDLCLRTVCECDRAAAICLGQNVNTYDKNYEYYSISHCTEESEQC	138	1-16	\N	Heterodimer: RV-4/RV-7 targets the presynaptic sites of the neuromuscular junction	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Phospholipase A2 inhibitor, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
94	P34179	Snake venom metalloproteinase adamalysin-2	\N	t	40	8	QQNLPQRYIELVVVADRRVFMKYNSDLNIIRTRVHEIVNIINGFYRSLNIDVSLVNLEIWSGQDPLTIQSSSSNTLNSEGLWREKVLLNKKKKDNAQLLTAIEFKCETLGKAYLNSMCNPRSSVGIVKDHSPINLLVAVTMAHELGHNLGMEHDGKDCLRGASLCIMRPGLTPGRSYEFSDDSMGYYQKFLNQYKPQCILNKP	203	\N	Peptidase M12B (7-203)	Has no significant hemorrhagic activity, but inactivates serpins by limited proteolysis of their reactive-site loops	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Metal-binding, Metalloprotease, Protease, Secreted, Zinc	2026-07-05 17:25:08.360549+00	\N
110	P60616	Alpha-bungarotoxin isoform V31	\N	t	15	2	MKTLLLTLVVVTIVCLDLGYTIVCHTTATSPISAVTCPPGENLCYRKMWCDVFCSSRGKVVELGCAATCPSKKPYEEVTCCSTDKCNPHPKQRPG	95	1-21	\N	Binds with high affinity to muscular (alpha-1/CHRNA1) and neuronal (alpha-7/CHRNA7) nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
95	P45881	Basic phospholipase A2 homolog bothropstoxin-II	\N	t	41	3	MRTLWIMAVLLVGVEGDLWQFGQMILKETGKLPFPYYTTYGCYCGWGGQGQPKDATDRCCFVHDCCYGKLTNCKPKTDRYSYSRENGVIICGEGTPCEKQICECDKAAAVCFRENLRTYKKRYMAYPDVLCKKPAEKC	138	1-16	\N	Snake venom phospholipase A2 (PLA2) that shows low enzymatic activity even tough it conserves the catalytic residues (PubMed:9619591). Shows a strong myotoxic activity and induces indirect hemolysis, anticoagulant properties, and cytotoxic activities (PubMed:11018293). In vivo, it induces muscle necrosis, accompanied by polymorphonuclear cell infiltration, and edema in the mouse paw (PubMed:11018293, PubMed:1660822). It exerts its function even in the absence of extracellular calcium, indicating it is not a calcium-dependent enzyme (PubMed:20878713). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	LD(50) is 7.0 mg/kg by intraperitoneal injection into mice; Has been tested as therapy in mice cutaneous leishmaniasis model. Incorporated in liposomes, it is able to decrease the size of the mice paw injury and induce a marked inhibition for Leishmania amazonensis amastigotes in lymph node and paw tissues. It also induces the production of inflammatory mediators, such as TNF and nitric oxid (NO), that probably are responsible of the leishmaniasis infection decrease	3D-structure, Blood coagulation cascade inhibiting toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Myotoxin, Pharmaceutical, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
96	P48650	Basic phospholipase A2 homolog ecarpholin S	\N	t	28	3	SVVELGKMIIQETGKSPFPSYTSYGCFCGGGERGPPLDATDRCCLAHSCCYDTLPDCSPKTDRYKYKRENGEIICENSTSCKKRICECDKAVAVCLRKNLNTYNKKYTYYPNFWCKGDIEKC	122	\N	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity. Shows high myotoxin activities and displays edema-inducing activities (PubMed:18586854)	Belongs to the phospholipase A2 family. Group II subfamily. S49 sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Secreted	2026-07-05 17:25:08.360549+00	\N
97	P49121	Basic phospholipase A2 homolog MT1	\N	t	42	3	MRTLWIVALLLVGVEGSLLELGKMILQETGKNAITSYGSYGCNCGWGHRGQPKDATDRCCFVHKCCYKKLTDCNHKTDRYSYSWKNKAIICEEKNPCLKEMCECDKAVAICLRENLDTYNKKYKAYFKFKCKKPETC	137	1-16	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity. Has myotoxic activities (PubMed:9920492). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Heparin-binding, Myotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:08.360549+00	\N
98	P51972	Basic phospholipase A2 APP-D49	\N	t	26	3	NLFQFEKLIKKMTGKSGMLWYSAYGCYCGWGGQGRPKDATDRCCFVHDCCYGKVTGCNPKMDIYTYSVDNGNIVCGGTNPCKKQICECDRAAAICFRDNLKTYDSKTYWKYPKKNCKEESEPC	123	\N	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Lipoprotein, Metal-binding, Palmitate, Secreted	2026-07-05 17:25:08.360549+00	\N
99	P58399	Basic phospholipase A2 homolog piratoxin-1	\N	t	43	3	SLFELGKMILQETGKNPAKSYGAYGCNCGVLGRGKPKDATDRCCYVHKCCYKKLTGCNPKKDRYSYSWKDKTIVCGENNPCLKELCECDKAVAICLRENLGTYNKLYRYHLKPFCKKADDC	121	\N	\N	Snake venom phospholipase A2 (PLA2) homolog that lacks enzymatic activity (PubMed:7660366). Is myotoxic and displays edema-inducing activities (PubMed:7660366). Induces neuromuscular blockage (PubMed:26192963). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	LD(50) is 8 mg/kg by intraperitoneal injection into mice	3D-structure, Direct protein sequencing, Disulfide bond, Myotoxin, Neurotoxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
100	P58464	Basic phospholipase A2 homolog piratoxin-3	\N	t	43	3	DLWQFGQMILKETGKLPFPYYTYGGCYCGVGGRRGLGTKDDRCCYVHDCCYKKLTGCPKTDDRYSYSWLDLTIVCGEDDPCKELCECDKAIAVCFRENLGTYNKKYRYHLKPCKKADKPC	120	\N	\N	Snake venom phospholipase A2 (PLA2) that lacks enzymatic activity. Shows high myotoxin activities (PubMed:10395455). Also has anticoagulant activity (PubMed:10395455). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Myotoxin, Secreted, Toxin	2026-07-05 17:25:08.360549+00	\N
111	P60623	Cysteine-rich venom protein	\N	t	46	10	PILAAVLQQSSGNVDFDSESPRKPEIQNEIVDLHNSLRRSVNPTASNMLRMEWYPEAADNAERWAYRCIESHSSYESRVIEGIKCGENIYMSPYPMKWTDIIHAWHDEYKDFKYGVGADPPNAVTGHYTQIVWYKSYRIGCAAAYCPSSPYSYFFVCQYCPAGNFIGKTATPYTSGTPCGDCPSDCDNGLCTNPCTRENKFTNCNTMVQQSSCQDNYMKTNCPASCFCQNKII	233	1-12	SCP (31-159); ShKT (195-228)	Blocks contraction of smooth muscle elicited by high potassium-induced depolarization, but does not block caffeine-stimulated contraction. May target voltage-gated calcium channels on smooth muscle (By similarity)	Belongs to the CRISP family	Secreted	\N	3D-structure, Calcium channel impairing toxin, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
101	P59071	Basic phospholipase A2 VRV-PL-VIIIa	\N	t	44	3	SLLEFGKMILEETGKLAIPSYSSYGCYCGWGGKGTPKDATDRCCFVHDCCYGNLPDCNPKSDRYKYKRVNGAIVCEKGTSCENRICECDKAAAICFRQNLNTYSKKYMLYPDFLCKGELKC	121	\N	\N	Snake venom phospholipase A2 (PLA2) that shows weak neurotoxicity and medium anticoagulant effects by binding to factor Xa (F10) and inhibiting the prothrombinase activity (IC(50) is 130 nM) (PubMed:18062812). It also damages vital organs such as lung, liver and kidney, displays edema-inducing activities when injected into the foot pads of mice and induces necrosis of muscle cells when injected into the thigh muscle. Has a low enzymatic activity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	LD(50) is between 5.3 and 5.5 mg/kg by intravenous injection into mice	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Myotoxin, Neurotoxin, Presynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
102	P59276	Cobrotoxin-c	\N	t	21	2	LECHNQQSSQAPTTKTCSGETNCYKKWWSDHRGTIIERGCGCPKVKPGVNLNCCRTDRCNN	61	\N	\N	Produces peripheral paralysis by blocking neuromuscular transmission at the postsynaptic site. Binds to the nicotinic acetylcholine receptor	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 80 mg/kg by intraperitoneal injection into mice	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
103	P60043	Basic phospholipase A2 1	\N	t	45	3	SNRPMPLNTYQFKNMIQCTVPKRSWWDFADYGCYCGRGGSGTPIDDLDRCCQVHDNCYNSAREQGGCRPKQKTYSYECKAGTLSCSGSNNSCAATVCDCDRLAAICFAGAPYNDNNYNIDLKARCQ	126	\N	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted	2026-07-05 17:25:20.892976+00	\N
104	P60044	Acidic phospholipase A2 2	\N	t	45	3	SNRPMPLNRWQFKNMISCTVPSRSWWDFADYGCYCGRGGSGTPVDDLDRCCQVHDNCYNEAEKISGCNPRFRTYSYECTAGTLTCTGRNNACAASVCDCDRLAAICFAGAPYNDNNYNIDLQARCN	126	\N	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted	2026-07-05 17:25:20.892976+00	\N
105	P60045	Acidic phospholipase A2 3	\N	t	45	3	SNRPMPLNLYQFKNMIQCTVPSRSWQDFADYGCYCGKGGSGTPVDDLDRCCQVHDNCYNEAENISGCRPYFKTYSYECTQGTLTCKGDNNACAASVCDCDRLAAICFAGAPYNDANYNIDLKARCN	126	\N	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted	2026-07-05 17:25:20.892976+00	\N
106	P60244	Snake venom metalloproteinase acutolysin-C	\N	t	13	8	PAPQTSIELFLIVDHSMYAKYNSNSSKITTTLKARVNIMNAIYSSLNLVITLSGIEMWSAADLITVQSSSRNTLKLFASWRETDLLKRTSNDNAQLLTATNFNGNTVGLAYLKTMCNSKYSVGLIQDHSAIPLLMAVTMAHELGHNLGMNHDGAGCSCATCIMAPVLSSGPAKSFSDCSKHDYQSFLTIHKPQCLLN	197	\N	Peptidase M12B (5-197)	This protein is an alkaline zinc metalloprotease from snake venom that possesses weak hemorrhagic activity	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Disulfide bond, Glycoprotein, Hemorrhagic toxin, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Protease, Secreted, Toxin, Zinc	2026-07-05 17:25:20.892976+00	\N
107	P60301	Cytotoxin 3	\N	t	4	2	MKTLLLTLVVVTIVCLDLGYTLKCNKLVPLFYKTCPAGKNLCYKMFMVATPKVPVKRGCIDVCPKSSLLVKYVCCNTDRCN	81	1-21	\N	Basic protein that binds to cell membrane and depolarizes cardiomyocytes. This cytotoxin also possesses lytic activity on many other cells, including red blood cells (PubMed:8182052). Interaction with sulfatides in the cell membrane induces pore formation and cell internalization. Cytotoxicity is due to pore formation, and to another mechanism independent of membrane-damaging activity. When internalized, it targets the mitochondrial membrane and induces mitochondrial swelling and fragmentation. It inhibits protein kinases C. It binds to the integrin alpha-V/beta-3 (ITGAV/ITGB3) with a moderate affinity (PubMed:16407244). It also binds with high affinity to heparin (PubMed:17685633)	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	\N	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Membrane, Secreted, Signal, Target cell membrane, Target membrane, Toxin	2026-07-05 17:25:20.892976+00	\N
108	P60304	Cytotoxin 1	\N	t	4	2	MKTLLLTLVVVTIVCLDLGYTLKCNKLIPIASKTCPAGKNLCYKMFMMSDLTIPVKRGCIDVCPKNSLLVKYVCCNTDRCN	81	1-21	\N	Basic protein that binds to cell membrane and depolarizes cardiomyocytes. It also shows lytic activities on many other cells, including red blood cells. Interaction with sulfatides in the cell membrane induces pore formation and cell internalization and is responsible for cytotoxicity in cardiomyocytes. It targets the mitochondrial membrane and induces mitochondrial swelling and fragmentation (By similarity). It binds to the integrin alpha-V/beta-3 (ITGAV/ITGB3) with a moderate affinity and inhibits protein kinases C (PubMed:8448165). It also binds with high affinity to heparin (PubMed:17685633). It also causes skeletal muscle necrosis after intramuscular injection into mice (PubMed:8342169)	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	\N	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Membrane, Myotoxin, Secreted, Signal, Target cell membrane, Target membrane, Toxin	2026-07-05 17:25:20.892976+00	\N
109	P60615	Alpha-bungarotoxin	\N	t	15	2	MKTLLLTLVVVTIVCLDLGYTIVCHTTATSPISAVTCPPGENLCYRKMWCDAFCSSRGKVVELGCAATCPSKKPYEEVTCCSTDKCNPHPKQRPG	95	1-21	\N	Binds with high affinity to muscular (tested on Torpedo marmorata, Kd=0.4 nM) and neuronal (tested on chimeric alpha-7/CHRNA7, Kd=0.95 nM) nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission (PubMed:9305882). It also shows an activity on GABA(A) receptors (PubMed:16549768, PubMed:25634239). It antagonises GABA-activated currents with high potency when tested on primary hippocampal neurons (PubMed:25634239). It inhibits recombinantly expressed GABA(A) receptors composed of alpha-2-beta-2-gamma-2 (GABRA2-GABRB2-GABRG2) subunits with high potency (62.3% inhibition at 20 uM of toxin) (PubMed:25634239). It also shows a weaker inhibition on GABA(A) receptors composed of alpha-1-beta-2-gamma-2 (GABRA1-GABRB2-GABRG2) subunits, alpha-4-beta-2-gamma-2 (GABRA4-GABRB2-GABRG2) subunits, and alpha-5-beta-2-gamma-2 (GABRA5-GABRB2-GABRG2) subunits (PubMed:25634239). A very weak inhibition is also observed on GABA(A) receptor composed of alpha-1-beta-3-gamma-2 (GABRA1-GABRB3-GABRG2) (PubMed:26221036). It has also been shown to bind and inhibit recombinant GABA(A) receptor beta-3/GABRB3 subunit (Kd=about 50 nM) (PubMed:16549768). In addition, it blocks the extracellular increase of dopamine evoked by nicotine only at the higher dose (4.2 uM) (PubMed:9840221). In vivo, when intraperitoneally injected into mice, induces flaccid paralysis of the limbs and respiratory distress, and causes death in a dose-dependent manner	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.3 mg/kg by subcutaneous injection	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
112	P60770	Cobrotoxin	\N	t	4	2	MKTLLLTLLVVTIVCLDLGYTLECHNQQSSQTPTTTGCSGGETNCYKKRWRDHRGYRTERGCGCPSVKNGIEINCCTTDRCNN	83	1-21	\N	Binds to muscle nicotinic acetylcholine receptor (nAChR) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission. Has a higher toxicity than cobrotoxin-b (PubMed:9498573). In vivo, when tested on rat arthritis models, shows anti-inflammation and immunosuppression effects (PubMed:27840083)	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.09 mg/kg by subcutaneous injection; Analgesic available under the trade name Cobratide (approved by the National Medical Products Administration of China). Has been safely used since 1978	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Pharmaceutical, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
113	P60775	Erabutoxin a	\N	t	19	2	MKTLLLTLVVVTIVCLDLGYTRICFNHQSSQPQTTKTCSPGESSCYNKQWSDFRGTIIERGCGCPTVKPGIKLSCCESEVCNN	83	1-21	\N	Binds with high affinity to muscular nicotinic acetylcholine receptors (nAChRs) (tested on Torpedo marmorata, Kd=21 uM) and with low affinity to neuronal alpha-7/CHRNA7 nAChRs (tested on chimeric alpha-7/CHRNA7, Kd=0.07 nM) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission (PubMed:7721859). Blocks the extracellular increase of dopamine evoked by nicotine at 4.2 uM concentrations (PubMed:9840221). In vivo, produces peripheral paralysis	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
114	P62022	Phospholipase A2 crotoxin basic subunit CBc	\N	t	9	3	MRALWIVAVLLVGVEGHLLQFNKMIKFETRKNAIPFYAFYGCYCGWGGRGRPKDATDRCCFVHDCCYGKLAKCNTKWDIYPYSLKSGYITCGKGTWCEEQICECDRVAAECLRRSLSTYKYGYMFYPDSRCRGPSETC	138	1-16	\N	Heterodimer CA-CB: Crotoxin is a potent presynaptic neurotoxin that possesses phospholipase A2 (PLA2) activity and exerts a lethal action by blocking neuromuscular transmission (By similarity). It consists of a non-covalent association of a basic and weakly toxic PLA2 subunit (CBa2, CBb, CBc, or CBd), with a small acidic, non-enzymatic and non-toxic subunit (CA1, CA2, CA3 or CA4) (By similarity). The complex acts by binding to a specific 48-kDa protein (R48) receptor located on presynaptic membranes, forming a transient ternary complex CA-CB-R48, followed by dissociation of the CA-CB complex and release of the CA subunit (By similarity). At equilibrium, only the CB subunits remain associated with the specific crotoxin receptor (By similarity). In addition to neurotoxicity, crotoxin has been found to exert myotoxicity, nephrotoxicity, and cardiovascular toxicity (PubMed:20109480). Moreover, anti-inflammatory, immunomodulatory, anti-tumor and analgesic effects of crotoxin have also been reported (PubMed:20109480)	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	In monomer CBc, LD(50) is 480 ug/kg by intravenous injection into mice; In class 1 heterodimer CA2-CBc, LD(50) is 80 ug/kg by intravenous injection into mice; In class 1 heterodimer CA3-CBc, LD(50) is 110 ug/kg by intravenous injection into mice; Crotoxin (CA-CBc) is under phase I clinical trial as an anti-tumor drug. It has been shown to induce neurotoxic tolerance in animals allowing them to receive high doses associated with effective anti-tumor activity in the absence of adverse side effects; May be used to develop new agents to treat the most common mutation of cystic fibrosis (Phe-508 DEL). It shows a double function: (i) as a potentiator, by increasing the chloride channel current, and (ii) as a corrector, by permitting Phe-508 DEL to escape from the degradation pathway, facilitating its biosynthesis and subsequent delivery to the plasma membrane	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Ion channel impairing toxin, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Pharmaceutical, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
115	P62375	Cytotoxin A5	\N	t	4	2	MKTLLLTMVVVTIVCLDLGYTLKCHNTQLPFIYKTCPEGKNLCFKATLKKFPLKFPVKRGCADNCPKNSALLKYVCCSTDKCN	83	1-21	\N	Non-cytotoxic protein that does not show lytic and hemolytic activities, but can induce aggregation and fusion of sphingomyelin vesicles (PubMed:8182052). It binds to integrin alpha-V/beta-3 (ITGAV/ITGB3) with high affinity, and it inhibits osteoclast differentiation and bone resorption in mice, probably due to binding to integrin alpha-V/beta-3 (PubMed:16407244)	Belongs to the three-finger toxin family. Short-chain subfamily. Orphan group XV sub-subfamily	Secreted; Target cell membrane	\N	3D-structure, Direct protein sequencing, Disulfide bond, Membrane, Secreted, Signal, Target cell membrane, Target membrane, Toxin	2026-07-05 17:25:20.892976+00	\N
116	P80245	Cytotoxin 6	\N	t	4	2	MKTLLLTLVVVTIVCLDLGYTLKCNQLIPPFYKTCAAGKNLCYKMFMVAAPKVPVKRGCIDVCPKSSLLVKYVCCNTDRCN	81	1-21	\N	Basic protein that bind to cell membrane and depolarizes cardiomyocytes. This cytotoxin also shows lytic activities, on many other cells including red blood cells. Interaction with sulfatides in the cell membrane induces pore formation and cell internalization and is responsible for cytotoxicity in cardiomyocytes. It targets the mitochondrial membrane and induces mitochondrial swelling and fragmentation. Inhibits protein kinases C (By similarity). It binds to the integrin alpha-V/beta-3 with a moderate affinity (PubMed:16407244)	Belongs to the three-finger toxin family. Short-chain subfamily. Type IA cytotoxin sub-subfamily	Secreted; Target cell membrane	\N	3D-structure, Cardiotoxin, Cytolysis, Direct protein sequencing, Disulfide bond, Hemolysis, Membrane, Secreted, Signal, Target cell membrane, Target membrane, Toxin	2026-07-05 17:25:20.892976+00	\N
117	P80494	Muscarinic toxin alpha	\N	t	2	2	LTCVTSKSIFGITTENCPDGQNLCFKKWYYLNHRYSDITWGCAATCPKPTNVRETIHCCETDKCNE	66	\N	\N	Selectively binds with high-affinity to the a2B-adrenoceptor subtype (ADRA2B) (PubMed:20466015). The toxin reversibly binds to ADRA2B, and its mode of inhibition is non-competitive (PubMed:20466015). The toxin has also been described to bind with high affinity to all muscarinic receptor subtypes (Ki=23 nM (on CHRM1), Ki=44 nM (on CHRM2), Ki=3 nM (on CHRM3), Ki=5 nM (on CHRM4), and Ki=8 nM (on CHRM5)) but no other data support these affinity values (PubMed:8536706)	Belongs to the three-finger toxin family. Short-chain subfamily. Aminergic toxin sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled receptor impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
118	P80958	Cobrotoxin-b	\N	t	4	2	MKTLLLTLLVVTIVCLDLGYTLECHNQQSSQTPTTKTCSGETNCYKKWWSDHRGTIIERGCGCPKVKPGVNLNCCTTDRCNN	82	1-21	\N	Binds to muscle nicotinic acetylcholine receptor (nAChR) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission. Produces peripheral paralysis by blocking neuromuscular transmission at the postsynaptic site. Has a lower toxicity than cobrotoxin	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.18 mg/kg by intravenous injection into mice	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
119	P80966	Acidic phospholipase A2 1	\N	t	6	3	MNPAHLLVLSAVCVSLLGASSIPPQPLHLIQFGNMIQCTVPGFLSWIKYADYGCYCGAGGSGTPVDKLDRCCQVHDNCYTQAQKLPACSSIMDSPYVKIYSYDCSERTVTCKADNDECAAFICNCDRVAAHCFAASPYNNNNYNIDTTTRC	151	1-21	\N	Snake venom phospholipase A2 (PLA2) that may exhibit cardiotoxicity, myotoxicity, antiplatelet activity, and edema-inducing activity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Cardiotoxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Myotoxin, Platelet aggregation inhibiting toxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
120	P81030	Muscarinic toxin 1	\N	t	1	2	LTCVTSKSIFGITTENCPDGQNLCFKKWYYIVPRYSDITWGCAATCPKPTNVRETIRCCETDKCNE	66	\N	\N	Shows a non-competitive interaction with adrenergic and muscarinic receptors. Binds to alpha-2b (ADRA2B) (IC(50)=2.3 nM), alpha-1a (ADRA1A), alpha-1b (ADRA1B), and alpha-2c (ADRA2C) adrenergic receptors. Reversibly binds to M1 (CHRM1) muscarinic acetylcholine receptors, probably by interacting with the orthosteric site (PubMed:12488533, PubMed:24793485, PubMed:7778123). Also reveals a slightly weaker effect at M3 (CHRM3) and M4 (CHRM4) receptors (PubMed:12488533, PubMed:24793485, PubMed:7778123). The order of potency is ADRA2B>>CHRM1>ADRA1A>ADRA1B>ADRA2C/CHRM4 (PubMed:24793485)	Belongs to the three-finger toxin family. Short-chain subfamily. Aminergic toxin sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled acetylcholine receptor impairing toxin, G protein-coupled receptor impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
121	P81031	Muscarinic toxin 3	\N	t	1	2	LTCVTKNTIFGITTENCPAGQNLCFKRWHYVIPRYTEITRGCAATCPIPENYDSIHCCKTDKCNE	65	\N	\N	Potent antagonist (IC(50)=1-10 nM) of M4 (CHRM4) muscarinic receptors (PubMed:8154745, PubMed:24793485, PubMed:21557730), and CHRM1, ADRA1A (PubMed:8154745), ADRA2A and ADRA2C adrenergic receptors. Also antagonises ADRA1B and ADRA1D adrenergic receptors with a 10-times lower affinity (PubMed:24793485)	Belongs to the three-finger toxin family. Short-chain subfamily. Aminergic toxin sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled acetylcholine receptor impairing toxin, G protein-coupled receptor impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
122	P81165	Basic phospholipase A2 homolog GodMT-II	\N	t	47	3	SMYQLWKMILQETGKNAVPSYGLYGCNCGVGSRGKPKDATDRCCFVHKCCYKKLTDCSPKTDSYSYSWKDKTIVCGDNNPCLQEMCECDKAVAICLRENLDTYNKNYKIYPKPLCKKADAC	121	\N	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity but shows high myotoxic activities (PubMed:1524423). In vivo, induces a mild edema when subcutaneously injected into mice foot pad (PubMed:1524423)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	LD(50) is 4.2 ug/g by intravenous injection into mice	3D-structure, Direct protein sequencing, Disulfide bond, Myotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
123	P81382	L-amino-acid oxidase	\N	t	39	4	MNVFFMFSLLFLAALGSCADDRNPLAECFQENDYEEFLEIARNGLKATSNPKHVVIVGAGMAGLSAAYVLAGAGHQVTVLEASERPGGRVRTYRNEEAGWYANLGPMRLPEKHRIVREYIRKFDLRLNEFSQENDNAWYFIKNIRKKVGEVKKDPGLLKYPVKPSEAGKSAGQLYEESLGKVVEELKRTNCSYILNKYDTYSTKEYLIKEGDLSPGAVDMIGDLLNEDSGYYVSFIESLKHDDIFAYEKRFDEIVDGMDKLPTAMYRDIQDKVHFNAQVIKIQQNDQKVTVVYETLSKETPSVTADYVIVCTTSRAVRLIKFNPPLLPKKAHALRSVHYRSGTKIFLTCTTKFWEDDGIHGGKSTTDLPSRFIYYPNHNFTNGVGVIIAYGIGDDANFFQALDFKDCADIVFNDLSLIHQLPKKDIQSFCYPSVIQKWSLDKYAMGGITTFTPYQFQHFSDPLTASQGRIYFAGEYTAQAHGWIDSTIKSGLRAARDVNLASENPSGIHLSNDNEL	516	1-18	\N	Catalyzes an oxidative deamination of predominantly hydrophobic and aromatic L-amino acids, thus producing hydrogen peroxide that may contribute to the diverse toxic effects of this enzyme (PubMed:11248687, PubMed:8080286). Shows high affinity for L-Phe, L-Trp, L-Met, L-Leu, and L-Ile, moderate affinity for L-Arg, L-Asp, and L-His, and very low affinity for L-Gln, L-Lys, and L-Ala (PubMed:8080286). Also shows high activity on L-norleucine (L-2-aminohexanoate), and L-norvaline (L-2-aminopentanoate) and a weak activity on L-ornithine and L-aminobutyric acid (PubMed:8080286). Also exhibits diverse biological activities, such as hemorrhage, hemolysis, edema, apoptosis of vascular endothelial cells or tumor cell lines, and antiparasitic activities, as well as regulation of platelet aggregation (By similarity). Its effect on platelets is controversial, since it either induces aggregation or inhibits agonist-induced aggregation. These different effects are probably due to different experimental conditions (By similarity). A possible explanation of high efficacy it that LAAO may bind to target cells through its sialylated glycan moiety that would bind to sialic acid-binding lectins (siglec) on target cells (PubMed:11453999). This interaction may result in production of locally high concentrations of hydrogen peroxide in or near the binding interface, leading, in turn to oxidative damage of the siglec or another adjacent cell structural elements (PubMed:11453999)	Belongs to the flavin monoamine oxidase family. FIG1 subfamily	Secreted	\N	3D-structure, Antibiotic, Antimicrobial, Apoptosis, Cytolysis, Direct protein sequencing, Disulfide bond, FAD, Flavoprotein, Glycoprotein, Hemostasis impairing toxin, Oxidoreductase, Platelet aggregation inhibiting toxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
124	P81458	Basic phospholipase A2 RVV-VD	\N	t	44	3	NLFQFAEMIVKMTGKNPLSSYSDYGCYCGWGGKGKPQDATDRCCFVHDCCYEKVKSCKPKLSLYSYSFQNGGIVCGDNHSCKRAVCECDRVAATCFRDNLNTYDKKYHNYPPSQCTGTEQC	121	\N	\N	Snake venom phospholipase A2 (PLA2) that has low enzymatic activity, is devoid of lethal activity but has strong anticoagulant activity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
125	P81658	Kunitz-type serine protease inhibitor homolog calcicludine	\N	t	1	1	WQPPWYCKEPVRIGSCKKQFSSFYFKWTAKKCLPFLFSGCGGNANRFQTIGECRKKCLGK	60	\N	BPTI/Kunitz inhibitor (7-57)	Potent blocker of high-voltage-activated calcium ion channels in the nanomolar range, particularly the L-type channels in cerebellar granule cells. The sensitivity of L-, N- and P-type channels to CAC is tissue and species-dependent. Blocks the L-type current of cardiac cells, depressing cardiac contractility	Belongs to the venom Kunitz-type family	Secreted	\N	3D-structure, Calcium channel impairing toxin, Cardiotoxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
126	P81782	Bucandin	\N	t	48	2	MECYRCGVSGCHLKITCSAEETFCYKWLNKISNERWLGCAKTCTEIDTWNVYNKCCTTNLCNT	63	\N	\N	This toxin is described as enhancing presynaptic acetylcholine release, but neither experimental results, nor references to other sources are available	Belongs to the three-finger toxin family. Ancestral subfamily. Orphan group XIX sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Neurotoxin, Presynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
127	P81783	Candoxin	\N	t	48	2	MKTLLLTLVVVTIVCLDLGYTMKCKICNFDTCRAGELKVCASGEKYCFKESWREARGTRIERGCAATCPKGSVYGLYVLCCTTDDCN	87	1-21	\N	Binds and inhibits muscular and neuronal nicotinic acetylcholine receptors (nAChR). Is a reversible antagonist of muscle nAChR (alpha-1-beta-1-delta-epsilon/CHRNA1-CHRNB1-CHRND-CHRNE) (IC(50)=10 nM) and a potent and poorly reversible antagonist of the neuronal alpha-7/CHRNA7 nAChR (IC(50)=50 nM). May exhibit differential affinities for the two binding sites on the muscle nAChR	Belongs to the three-finger toxin family. Ancestral subfamily. Orphan group IV sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
135	P83346	Bucain	\N	t	48	2	RKCLIKYSQANESSKTCPSGQLLCLKKWEIGNPSGKEVKRGCVATCPKPWKNEIIQCCAKDKCNA	65	\N	\N	\N	Belongs to the three-finger toxin family. Short-chain subfamily. Orphan group III sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
128	P82114	Basic phospholipase A2 homolog MjTX-I	\N	t	31	3	MRTLWIMAVLLVGVEGSLVELGKMILQETGKNPVTSYGAYGCNCGVLGRGKPKDATDRCCYVHKCCYKKLTDCNPKKDRYSYSWKDKTIVCGENNSCLKELCECDKAVAICLRENLDTYNKKYKNNYLKPFCKKADPC	138	1-16	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity (PubMed:28265084). In vivo, it displays local myotoxin and edema-inducing activities and is lethal by intraperitoneal injection (PubMed:10620318, PubMed:33865953). The myotoxicity effect is weaker in comparison to other myotoxins, probably due to the formation of high molecular weight complexes and to the oligomeric conformation (conventional dimer) (PubMed:10620318, PubMed:23573271). It shows specificity toward neurons and myotubes, but not on a variety of other cell types (PubMed:10620318, PubMed:28265084). This PLA2 excites a cohort of sensory neurons via ATP release and consequent activation of P2RX2 and/or P2RX3 purinergic receptors (PubMed:28265084). Pannexin hemichannels act as downstream mediators of toxin-evoked ATP release (PubMed:28265084). In vivo, it elicits nonneurogenic inflammatory pain, thermal hyperalgesia, and mechanical allodynia, of which the latter is completely dependent on purinergic signaling (PubMed:28265084)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	LD(50) is 8.5 mg/kg by intraperitoneal injection into mice	3D-structure, Direct protein sequencing, Disulfide bond, Myotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
129	P82287	Basic phospholipase A2 homolog piratoxin-2	\N	t	43	3	SLFELGKMILQETGKNPAKSYGAYGCNCGVLGRGKPKDATDRCCYVHKCCYKKLTGCNPKKDRYSYSWKDKTIVCGENNPCLKELCECDKAVAICLRENLGTYNKKYRYHLKPFCKKADDC	121	\N	\N	Snake venom phospholipase A2 (PLA2) homolog that lacks enzymatic activity (PubMed:10863008). Shows myotoxic activity and edema-inducing activities in vivo (PubMed:10863008). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Myotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
130	P82849	Cobrotoxin II	\N	t	21	2	LECHNQQSSQTPTTTGCSGGENNCYKKEWRDNRGYRTERGCGCPSVKKGIGINCCTTDRCNN	62	\N	\N	Binds to muscle nicotinic acetylcholine receptor (nAChR) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
131	P82896	Acidic phospholipase A2 5	\N	t	46	3	NLMQFELLIMKVAGRSGIVWYSDYGCFCGKGGHGRPQDATDRCCFVHDCCYGKVTECDPKMDFYRYSSNNGDIVCEANNPCTKEICECDKAAAICFRDNKDTYDNKYWNIPMEGCQEESEPC	122	\N	\N	Snake venom phospholipase A2 (PLA2) that inhibits platelet aggregation induced by ADP, arachidonic acid and PAF (Ref.1). Acts in a enzymatic independent manner on a proteinase-activated receptor (PAR1, F2R) to evoke calcium release through the inositol 1,4,5-trisphosphate receptor (ITPR1, IP3R) and induces mouse aorta contraction (PubMed:25447533). PAR1, phospholipase C and IP3R inhibitors suppress PA2-induced aorta contraction (PubMed:25447533). PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
132	P82935	Tryptophan-containing weak neurotoxin	\N	t	21	2	MKTLLLTLVVVTIVCLDLGYTLTCLNCPEMFCGKFQICRNGEKICFKKLHQRRPLSWRYIRGCADTCPVGKPYEMIECCSTDKCNR	86	1-21	\N	Neurotoxin that irreversibly inhibits nicotinic acetylcholine receptors (nAChR) and allosterically interacts with muscarinic acetylcholine receptors (mAChR) (PubMed:11279130, PubMed:19682302). The loop II is involved in the interaction of this toxin with nAChR and mAChR (PubMed:26242733, PubMed:27343701). On nAChR, it acts as a competitive antagonist (muscle-type and alpha-7/CHRNA7) with IC(50) values in the micromolar range (PubMed:11279130, PubMed:27343701). On mAChR, in presence of ACh, it partially inhibits the effect of acetylcholine (ACh) (allosteric antagonist), whereas in the absence of ACh, it activates the receptor (allosteric agonist) (PubMed:19682302). It also shows a very weak inhibition of GABA(A) receptor composed of alpha-1-beta-3-gamma-2 (GABRA1 and GABRB3 and GABRG2) subunits (10 uM inhibit 31% current) (PubMed:26221036). In vivo, is nonlethal to mice at concentrations up to 20 mg/kg, but exerts a myorelaxant effect, induces a dose-dependent decrease in blood pressure and an increase in heart rate in mice and rats (PubMed:15581687, PubMed:17371532)	Belongs to the three-finger toxin family. Ancestral subfamily. Orphan group II sub-subfamily	Secreted	\N	3D-structure, Cardiotoxin, Direct protein sequencing, Disulfide bond, G protein-coupled acetylcholine receptor impairing toxin, G protein-coupled receptor impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
133	P82950	Basic phospholipase A2 homolog	\N	t	49	3	NLYQLWKMILQETGKNAAPSYGFYGCNCGVGSRGKPKDATDRCCFVHKCCYKALTDCSPKTDSYSYSWKDKTIVCGKNNPCLKQECECDKAVAICLRDNLDTYNKNYKIYPKPLCKKADDC	121	\N	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity, but has myotoxic and cytolytic activities	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	\N	3D-structure, Cytolysis, Direct protein sequencing, Disulfide bond, Myotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
134	P83230	Natriuretic peptide TNPc	\N	t	50	6	SDSKIGNGCFGFPLDRIGSVSGLGCNRIMQNPPKKFSGE	39	\N	\N	Snake venom natriuretic peptide that exhibits vasoactive and hypotensive activity (By similarity). Produces a near complete relaxation in pre-contracted aortae by activating the natriuretic peptide receptor 1 (NPR1) (PubMed:15652496). Stimulates cGMP production through the natriuretic peptide receptor 1 (NPR1) with high potencies for the rat NPR1 (EC(50)=100 nM), and very weak potencies over human NPR1 (28% activation at 10 uM) (PubMed:37049825). In vivo, reduces both systolic and diastolic blood pressure with no effect on heart rate, when intravenously injected in conscious rabbits (PubMed:37049825). Also enhances the bradycardia due to cardiac afferent stimulation (Bezold-Jarisch reflex) (PubMed:37049825)	Belongs to the natriuretic peptide family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Hypotensive agent, Secreted, Toxin, Vasoactive, Vasodilator	2026-07-05 17:25:20.892976+00	\N
136	P83469	Disintegrin obtustatin	\N	t	51	7	CTTGPCCRQCKLKPAGTTCWKTSLTSHYCTGKSCDCPLYPG	41	\N	Disintegrin (1-41)	Is a potent and selective inhibitor of alpha-1/beta-1 (ITGA1/ITGB1) integrin. It blocks the adhesion of alpha-1/beta-1-expressing K562 cells to immobilized collagens IV and I with IC(50) of 2 and 0.5 nM, respectively. Potently inhibits angiogenesis in chicken and in mouse model and reduces tumor development by half. Is 25-fold less potent than viperistatin	Belongs to the disintegrin family. Short disintegrin subfamily	Secreted	\N	3D-structure, Angiogenesis, Cell adhesion impairing toxin, Developmental protein, Differentiation, Direct protein sequencing, Disulfide bond, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
137	P83512	Snake venom metalloproteinase BaP1	\N	t	36	8	MIEVLLVTICLAVFPYQGSSIILESGNVNDYEVVYPRKVTELPKGAVQPKYEDAMQYEFKVNGEPVVLHLEKNKGLFSEDYSETHYSPDGRKIITYPSFEDHCYYHGRIENDADSTASISACNGLKGHFKLQGETYLIEPLKLSDSEAHAVYKYENVEKEDEAPKMCGVTETNWESYEPIKKASQSNLTPEQQRFSPRYIELAVVADHGIFTKYNSNLNTIRTRVHEMLNTVNGFYRSVDVHAPLANLEVWSKQDLIKVQKDSSKTLKSFGEWRERDLLPRISHDHAQLLTAVVFDGNTIGRAYTGGMCDPRHSVGVVRDHSKNNLWVAVTMAHELGHNLGIHHDTGSCSCGAKSCIMASVLSKVLSYEFSDCSQNQYETYLTNHNPQCILNKPLLTVSGNELLEAGE	408	1-20	Peptidase M12B (198-394)	Zinc metalloprotease that exhibits a weak hemorrhagic activity (with a minimum hemorrhagic dose of 20 ug by intradermal and intramuscular injection into mice). The basal membrane components collagen (all chains of type IV) (COL4A4), laminin and nidogen are all degraded by this toxin (PubMed:23385358). Rapidly degrades the Aalpha-chain (FGA) of fibrinogen, and later on, degrades the Bbeta-chain (FGB) of fibrinogen (PubMed:7778126). Also activates the complement system, and induces rat neutrophil chemotaxis (PubMed:11200361). Induces edema in mouse food pad and shows a mild myotoxicity (PubMed:7778126)	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Chemotaxis, Complement system impairing toxin, Direct protein sequencing, Disulfide bond, Fibrinogenolytic toxin, Hemorrhagic toxin, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Myotoxin, Protease, Pyrrolidone carboxylic acid, Secreted, Signal, Toxin, Zinc	2026-07-05 17:25:20.892976+00	\N
138	P83519	C-type lectin BJcuL	\N	t	41	9	MGRFLFVASSACWFVFLSLSGAKGNNCPQDWLPMNGLCYKIFNELKAWKDAEMFCRKYKPGCHLASIHLYGESPEIAEYISDYHKGQSEVWIGLCDKKKDFSWEWTDRSCTDYLSWDKNQPDHYQNKEFCVELVSNTGYRLWNDQVCESKNAFLCQCKF	159	1-24	C-type lectin (34-156)	Galactose-binding lectin which recognizes specific carbohydrate structures and agglutinates a variety of animal cells by binding to cell-surface glycoproteins and glycolipids. Calcium-dependent lectin. Also binds lactose and raffinose (PubMed:28003128). Shows high hemagglutinating activity on mammalian erythrocytes (PubMed:16309723, Ref.5). It also involved in immunological functions, since it is able of inducing potent neutrophil activation (PubMed:16309723, PubMed:21266049). In vivo, it causes edema and increases vascular permeability after injection into mouse hind paws (10-100 ug/paw). In anesthetized rats, it decreases the blood pressure by approximately 15%, with a rapid return to the resting level (PubMed:16309723). Is an effective inhibitor of cell growth in some cancer cell lines, especially against renal and pancreatic cancer cell lines, human breast and ovarian carcinoma, glioblastoma and a bovine brain microvascular endothelial cell line (PubMed:10628348, PubMed:11478954)	Belongs to the true venom lectin family	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hemagglutinin, Lectin, Metal-binding, Secreted, Signal	2026-07-05 17:25:20.892976+00	\N
139	P83658	Disintegrin schistatin	\N	t	28	7	NSVHPCCDPVICEPREGEHCISGPCCENCYFLNSGTICKRARGDGNQDYCTGITPDCPRNRYNV	64	\N	Disintegrin (1-64)	May bind to both alpha-IIb/beta-3 (ITGA2B/ITGB3) and alpha-V/beta-3 (ITGAV/ITGB3) integrins, and may inhibit platelet aggregation	Belongs to the disintegrin family. Dimeric disintegrin subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
140	P84776	Basic phospholipase A2 homolog zhaoermiatoxin	\N	t	52	3	SLIELTKMVFQETGKNPVTYYTLYGCNCGVGRRGKPKDATDRCCFVHRCCYKKLTGCDPKKDRYSYSWENKAIVCGEKNPCLKELCECDKAVAICLRKNLGTYDKNYRFTMKFLCDKPEKC	121	\N	\N	Snake venom phospholipase A2 homolog that induces myonecrosis, and edema. Has low myotoxic activity	Belongs to the phospholipase A2 family. Group II subfamily. R49 sub-subfamily	Secreted	LD(50) is in the range of 6.25-12.5 mg/kg by intraperitoneal injection into mice	3D-structure, Direct protein sequencing, Disulfide bond, Myotoxin, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
141	P84907	Snake venom metalloproteinase leucurolysin-A	\N	t	53	8	QQFSPRYIELVVVADHGMFKKYNSNLNTIRKWVHEMLNTVNGFFRSMNVDASLVNLEVWSKKDLIKVEKDSSKTLTSFGEWRERDLLPRISHDHAQLLTVIFLDEETIGIAYTAGMCDLSQSVAVVMDHSKKNLRVAVTMAHELGHNLGMRHDGNQCHCNAPSCIMADTLSKGLSFEFSDCSQNQYQTYLTKHNPQCILNKP	202	\N	Peptidase M12B (6-202)	Non-hemorrhagic metalloproteinase that hydrolyzes the alpha chains of fibrinogen, as well as fibrin, fibronectin and casein. Beta and gamma chains are also hydrolyzed, but more slowly. Thrombolytic activity is also observed. Induces detachment of endothelial cells followed by death, and inhibits endothelial cell adhesion to fibronectin. Induces edema in mouse paw. Inhibits ADP-induced platelet aggregation on human platelet-rich plasma with an IC(50) of 2.8 uM	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Platelet aggregation inhibiting toxin, Protease, Pyrrolidone carboxylic acid, Secreted, Toxin, Zinc	2026-07-05 17:25:20.892976+00	\N
142	P85092	Toxin AdTx1	\N	t	1	2	LTCVTSKSIFGITTEDCPDGQNLCFKRRHYVVPKIYDSTRGCAATCPIPENYDSIHCCKTDKCNE	65	\N	\N	Orthosteric antagonist of the alpha-1A adrenergic receptor (ADRA1A) with an affinity of 0.35 nM (PubMed:20015090). Also has affinity for ADRA1B > ADRA2C > ADRA1D (PubMed:23935897). Acts as a relaxant of smooth muscle. Reduces prostatic muscle tone as efficiently as tamsulosin (an antagonist presently used), but with fewer cardiovascular side effects (PubMed:23005263)	Belongs to the three-finger toxin family. Short-chain subfamily. Aminergic toxin sub-subfamily	Secreted	Due to its high selectivity and potent relaxing effect on isolated prostate smooth muscle, this peptide is in the process of therapeutic development	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled receptor impairing toxin, Pharmaceutical, Secreted, Toxin	2026-07-05 17:25:20.892976+00	\N
143	P85314	Snake venom metalloproteinase BmooMPalpha-I	\N	t	31	8	EQQKFSPRYIELVVVADHGMFKKYNSNLNTIRKWVHEMVNSMNGFYRSVDVTASLANLEVWSKKDLINVQKDSRETLKSFGEWRERDLLPRISHDNAQLLTAIVFDGHTIGRAYTGGMCDPRHSVGVVMDHSPKNLQVAVTMAHELGHNLGMHHDGNQCHCDAASCIMADSLSVVLSYEFSDCSQNQYQTYLTKHNPQCILNEPL	205	\N	Peptidase M12B (8-204)	Snake venom zinc metalloproteinase that cleaves the alpha chain of fibrinogen (FGA) first followed by the beta chain (FGB) and shows no effect on the gamma chain. Cleaves only the beta chain of fibrin, leaving the gamma-dimer untouched. Shows proteolytic activity towards azocasein. Causes defibrinogenation when intraperitoneally administered on mice	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Fibrinogenolytic toxin, Fibrinolytic toxin, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Protease, Secreted, Toxin, Zinc	2026-07-05 17:25:20.892976+00	\N
145	Q06ZW0	Denmotoxin	\N	t	54	2	MKTLLLAVAVVAFVCLGSADQLGLGRQQIDWGQGQAVGLPHGFCIQCNRKTWSNCSIGHRCLPYHMTCYTLYKPDENGEMKWAVKGCARMCPTAKSGERVKCCTGASCNSD	111	1-19	\N	This bird-specific postsynaptic neurotoxin irreversibly binds and inhibits the chick muscle alpha-1-beta-1-gamma-delta (CHRNA1-CHRNB1-CHRNG-CHNRD) nicotinic acetylcholine receptor (nAChR) 100-fold more compared with the mouse receptor. The weak binding to mouse receptor is reversible	Belongs to the three-finger toxin family. Ancestral subfamily. Boigatoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Pyrrolidone carboxylic acid, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
146	Q0NZX5	Zinc metalloproteinase/disintegrin	\N	t	55	8	MIEVLLVTICLAAFPYQGSSIILESGNVNDYEVIYPRKVTALPKGAVQPKYEDAMQYELKVNGEPVVLHLEKNKGLFSKDYSETHYSPDGRKITTNPPVEDHCYYHGRIENDADSTASISACNGLKGHFKLQGETYLIEPLKLSDSEAHAVFKFENVEKEDEAPKMCGVTQNWESYEPIKKASQSNLTPEHQRYIELFLVVDHGMFMKYNGNSDKIRRRIHQMVNIMKEAYRYLYIDIALTGVEIWSNKDMINVQPAAPQTLDSFGEWRKTDLLNRKSHDNAQLLTSTDFNGPTIGLAYVGSMCDPKRSTAVIEDHSETDLLVAVTMAHELGHNLGIRHDTGSCSCGGYSCIMAPVISHDIAKYFSDCSYIQCWDFIMKDNPQCILNKQLRTDTVSTPVSGNELLEAGEECDCGTPGNPCCDAATCKLRPGAQCAEGLCCDQCRFMKEGTVCRRARGDDMDDYCNGISAGCPRNPFHA	478	1-20	Disintegrin (397-478)	Binds alpha-5/beta-1 (ITGAV/ITGB1), alpha-V/beta-3 (ITGAV/ITGB3) and alpha-M/beta-2 (ITGAM/ITGB2) integrins (PubMed:14697344, PubMed:17854854, PubMed:37972836). Is a potent inhibitor of platelet aggregation induced by ADP, collagen, and thrombin (PubMed:10471323). Induces neutrophil chemotaxis and inhibits the chemotaxis of human neutrophils toward fMLP, IL-8, and jarastatin itself (PubMed:10471323, PubMed:14697344). Directly activates an integrin-coupled signaling and modulate the MAPK pathway in different ways, leading the neutrophils to express different functional response (PubMed:14697344). Induces Erk-2 translocation to nucleus and a delay of the spontaneous apoptosis of neutrophils (PubMed:14697344). Increases the IL-8 mRNA levels in neutrophils (PubMed:14697344). When injected simultaneously with melanoma cells in mice, jarastatin, flavoridin (FL) and kistrin (KR) significantly reduce tumor lung colonization (PubMed:17854854). Inhibits mouse melanoma B16F10 cell growth in vitro (PubMed:17854854). When it interacts with melanoma cells, it induces actin cytoskeleton rearrangement, increasing actin polymerization and PTK2/FAK1 phosphorylation (PubMed:17854854). Interferes with NF-kappaB translocation in melanoma cells (PubMed:17854854)	Belongs to the venom metalloproteinase (M12B) family. P-II subfamily. P-IIa sub-subfamily	Secreted	\N	3D-structure, Apoptosis, Calcium, Cell adhesion impairing toxin, Chemotaxis, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Metal-binding, Platelet aggregation inhibiting toxin, Reference proteome, Secreted, Signal, Toxin, Zinc, Zymogen	2026-07-05 17:25:20.892976+00	\N
147	Q1RP79	Basic phospholipase A2 chain HDP-1P	\N	t	56	3	MRILWIVAVCLIGVEGNLFQFAKMINGKLGAFSVWNYISYGCYCGWGGQGTPKDATDRCCFVHDCCYGRVRGCNPKLAIYAYSFKKGNIVCGKNNGCLRDICECDRVAANCFHQNQNTYNKNYKFLSSSRCRQTSEQC	138	1-16	\N	Heterodimer: shows the same activities as the monomer, but with a lower potency	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Metal-binding, Neurotoxin, Platelet aggregation inhibiting toxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
148	Q2PQJ3	Thrombin-like enzyme BjussuSP-1	\N	t	41	5	VLGGDECDINEHPFLAFLYSHGYFCGLTLINQEWVVTAAHCDSTNFQMQLGVHSKKVLNEDEQTRNPKEKFICPNKNMSEVLDKDIMLIKLDKPISNSKHIAPLSLPSNPPSVGSVCRIMGWGSITIPNETYPDVPYCANINLVDYEVCQGAYNGLPAKTTLCAGVLEGGKDTCVGDSGGPLICNGQFQGIVSYGAHSCGQGPKPGIYTNVFDYTDWIQRNIAGNTDATCPP	232	\N	Peptidase S1 (1-223)	Thrombin-like enzyme that shows clotting activity upon human plasma. Shows specific fibrinogenolytic activity for Aalpha chain (FGA). Hydrolyzes fibrin, BAPNA and TAME, as well as chromogenic artificial substrates of the blood coagulation cascasde: S-27654 for factor X (F10), S-2302 for kallikrein (KLK), factor XIa (F11), and XIIa (F12), and S-2266 for kallikrein and factor XIa (F11). Subcutaneous injection into mice induces a mild edema. Intravenous and intramuscular injection reduce plasma fibrinogen concentration and increase the levels of fibrin(ogen) degradation products. Intramuscular injection also promotes an increase in the expression of proMMP-9, but is unable to activate it	Belongs to the peptidase S1 family. Snake venom subfamily	Secreted	\N	3D-structure, Blood coagulation cascade activating toxin, Direct protein sequencing, Disulfide bond, Fibrinolytic toxin, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Protease, Secreted, Serine protease, Sialic acid, Toxin	2026-07-05 17:25:20.892976+00	\N
149	Q45Z29	Acidic phospholipase A2 2	\N	t	57	3	MYPAHLLVLLAVCVSLLGAASIPARPLNLYQFGNMIQCANHGRRPTRHYMDYGCYCGKGGSGTPVDELDRCCQTHDDCYGEAEKLPACNYMMSGPYYNTYSYECNDGELTCKDNNDECKAFICNCDRTAAICFARAPYNDANWNIDTKTRC	151	1-27	\N	PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
150	Q53B58	Alpha-elapitoxin-Oh3a	\N	t	6	2	MKTLLLTLVVVTIVCLDLGYTTKCYVTPDVKSETCPAGQDICYTETWCDAWCTSRGKRVNLGCAATCPIVKPGVEIKCCSTDNCNPFPTRKRP	93	1-21	\N	Binds to muscular and neuronal nicotinic acetylcholine receptor (nAChR) and inhibits acetylcholine from binding to the receptor, thereby impairing neuromuscular and neuronal transmission (PubMed:35341214). Pseudo-irreversibly inhibits twitches in chick biventer cervicis nerve-muscle preparations in a concentration-dependent manner (PubMed:35341214)	Belongs to the three-finger toxin family. Long-chain subfamily. Type II alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 120 ug/kg by intraperitoneal injection into mice	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:20.892976+00	\N
151	Q56VR3	Venom prothrombin activator pseutarin-C catalytic subunit	\N	t	58	5	MAPQLLLCLILTFLWSLPEAESNVFLKSKVANRFLQRTKRANSLVEEFKSGNIERECIEERCSKEEAREVFEDDEKTETFWNVYVDGDQCSSNPCHYRGICKDGIGSYTCTCLSGYEGKNCERVLYKSCRVDNGNCWHFCKSVQNDIQCSCAEGYLLGEDGHSCVAGGNFSCGRNIKTRNKREASLPDFVQSHNATLLKKSDNPSPDIRIVNGMDCKLGECPWQAALVDDKKGVFCGGTILSPIYVLTAAHCINETETISVVVGEIDRSRAETGPLLSVDKVYVHKKFVPPKKSQEFYEKFDLVSYDYDIAIIQMKTPIQFSENVVPACLPTADFANQVLMKQDFGIVSGFGGIFERGPNSKTLKVLKVPYVDRHTCMLSSNFPITPTMFCAGYDTLPQDACQGDSGGPHITAYRDTHFITGIVSWGEGCARKGRYGIYTKLSKFIPWIKRIMRQKLPSTESSTGRL	467	1-22	Gla (41-86); EGF-like 1; calcium-binding (86-122); EGF-like 2 (129-164); Peptidase S1 (210-454)	Snake prothrombin activator that attacks the hemostatic system of prey. This non-catalytic subunit is functionally similar to blood coagulation factor V (PubMed:12362232, PubMed:23869089). It serves as a critical cofactor for the prothrombinase activity of the catalytic subunit, which is similar to the blood coagulation factor X (PubMed:12362232, PubMed:23869089). The complex converts prothrombin to thrombin by sequential cleavage at two positions, Arg-320 followed by Arg-271 (PubMed:23869089). Cleavage at Arg-320 produces an active intermediate known as meizothrombin (PubMed:23869089). Meizothrombin is the 'second' substrate for prothrombinase, and it docks in an altered manner to present the second cleavage site (271) (PubMed:23869089). Cleavage at Arg-271 releases active thrombin from its pro-fragment (PubMed:23869089). This order of events is reversed if the protease component of prothrombinase is used on its own, suggesting that the 271 site is inherently more accessible to proteolysis (PubMed:23869089). The complex converts prothrombin to thrombin in presence but also in the absence of membrane (PubMed:23869089)	Belongs to the peptidase S1 family. Snake venom subfamily	Secreted	Intravenous injection (23 ug/kg bodyweight) of the group C prothrombin activator causes death in rats through disseminated intravascular coagulopathy (PubMed:3075905), whereas pseutarin-C is not lethal even at 10 mg/kg in mice when injected intraperitoneally (PubMed:15351847); Is under preclinical trial by the Australian biopharmaceutical company QRxPharma Ltd, its subsidiary Venomics Pty Ltd (VPL) and the University of Queensland (UQ) under the name Haempatch (Q8009). Tested as a topical hemostatic agent to reduce blood loss resulting from surgery or trauma	3D-structure, Blood coagulation cascade activating toxin, Calcium, Cleavage on pair of basic residues, Direct protein sequencing, Disulfide bond, EGF-like domain, Gamma-carboxyglutamic acid, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Pharmaceutical, Protease, Prothrombin activator, Reference proteome, Repeat, Secreted, Serine protease, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
155	Q5ZPJ7	Kunitz-type serine protease inhibitor NACI	\N	t	4	1	MSSGGLLLLLGLLTLWAELTPVSGRPRFCELAPSAGSCFAFVPSYYYNQYSNTCHSFTYSGCGGNANRFRTIDECNRTCVG	81	1-24	BPTI/Kunitz inhibitor (29-79)	Serine protease inhibitor that inhibits chymotrypsin (Ki=25 nM) (PubMed:14990218, PubMed:15698956). Also interacts with vasopressin V2 receptor (V2R/AVPR2) (PubMed:35122240). Inhibits vasopressin binding human V2R in the nanomolar range (Ki=112 nM), and also moderately inhibits vasopressin-induced cAMP production (IC(50)=138 nM). In vivo, intraperitoneal injection of this protein into rats increases diuresis by 2.2-fold, without any loss of electrolytes (PubMed:35122240)	Belongs to the venom Kunitz-type family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled receptor impairing toxin, Glycoprotein, Protease inhibitor, Secreted, Serine protease inhibitor, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
156	Q69CJ8	Weak toxin DE-1 homolog 1	\N	t	6	2	MKPVLLTLVVVTIVCLDLGYTRICLKQEPFQPETTTTCPEGEDACYNLFWSDHSEIKIEMGCGCPKTEPYTNLYCCKIDSCNK	83	1-21	\N	Binds to muscle nicotinic acetylcholine receptor (nAChR) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
157	Q69CK0	Beta-cardiotoxin CTX27	\N	t	6	2	MKTLLLTLVVVTIVCLDLGYTRKCLNTPLPLIYTTCPIGQDKCVKMTIKKLPSKYDVIRGCIDICPKSSADVEVLCCDTNKCNK	84	1-21	\N	Acts as a beta-blocker by binding to beta-1 and beta-2 adrenergic receptors (ADRB1 and ADRB2). It dose-dependently decreases the heart rate (bradycardia), whereas conventional cardiotoxins increases it. At 100 mg/kg, intraperitoneal injection into mice provokes labored breathing, impaired locomotion, lack of response to external stimuli, and death (after 30 minutes)	Belongs to the three-finger toxin family. Short-chain subfamily. Aminergic toxin sub-subfamily	Secreted	\N	3D-structure, Cardiotoxin, Direct protein sequencing, Disulfide bond, G protein-coupled receptor impairing toxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
158	Q6H3D7	Basic phospholipase A2 homolog CTs-R6	\N	t	46	3	MRTLLIMAVLLLGVEGSLLQLRKMIKKMTNKEPILSYSKYGCNCGMAGRGKPVDATDTCCSIHNCCYGKVTSCSTKWDSYSYSWENGDIVCDEKHPCKDVCECDKAVATCFRDNLDTYKKRNIFHPTSSCVKVSTPC	137	1-16	\N	Snake venom phospholipase A2 homolog that induces local edema a few hours after injection (5-10 ug) in the hind paw, and shows weak anticoagulant and myotoxic activities	Belongs to the phospholipase A2 family. Group II subfamily. N49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Myotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
159	Q6SLM0	Basic phospholipase A2 3	\N	t	59	3	LVAVCVSLLGAANIPPQPLNLQQFKNMIQCAGTRTWTAYINYGCYCGKGGSGTPVDKLDRCCYTHDHCYNQADSIPGCNPNIKTYSYTCTQPNITCTRTADACAKFLCDCDRTAAICFASAPYNINNIMISASNSCQ	137	1-11	\N	Snake venom phospholipase A2 (PLA2) that shows anticoagulant and neurotoxic activities. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides (By similarity)	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
160	Q6SLM1	Basic phospholipase A2 2	\N	t	59	3	LVAVCVSLLGAANIPPQPLNLKQFKNMIQCAGTRTWTSYIGYGCYCGYGGSGTPVDELDRCCYTHDHCYNKAANIPGCNPLIKTYSYTCTKPNITCNDTSDSCARFICDCDRTAAICFASAPYNINNIMISASTSCQ	137	1-11	\N	Snake venom phospholipase A2 (PLA2) that shows anticoagulant and neurotoxic activities	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hydrolase, Metal-binding, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
161	Q6SLM2	Acidic phospholipase A2 1	\N	t	59	3	LVAVCVSLLGAANIPPQPLNLYQLMNMIQCANTRTWPSYTNYGCYCGKGGSGTPVDDLDRCCYTHDHCYNDAKNIDGCNPVTKTYSYTCTEPTITCNDSKDKCARFVCDCDRTAAICFAKAPYNTSNVMIRSTNSCQ	137	1-11	\N	Snake venom phospholipase A2 (PLA2) that shows anticoagulant and neurotoxic activities. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides (By similarity)	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
162	Q6STF1	L-amino-acid oxidase	\N	t	11	4	MNVFFMFSLLFLAALGSCANDRNPLEECFRETDYEEFLEIARNGLKATSNPKHVVVVGAGMSGLSAAYVLSGAGHQVTVLEASERAGGRVRTYRNDKEDWYANLGPMRLPEKHRIVREYIRKFGLQLNEFSQENDNAWYFIKNIRKRVGEVKKDPGVLKYPVKPSEEGKSAGQLYEESLGKVVEELKRTNCSYILNKYDTYSTKEYLLKEGNLSPGAVDMIGDLMNEDSGYYVSFPESLRHDDIFAYEKRFDEIVGGMDKLPTSMYRAIEEKVHLNAQVIKIQKNAEKVTVVYQTPAKEMASVTADYVIVCTTSRATRRIKFEPPLPPKKAHALRSVHYRSGTKIFLTCTKKFWEDEGIHGGKSTTDLPSRFIYYPNHNFTSGVGVIIAYGIGDDANFFQALDFKDCADIVINDLSLIHQLPREEIQTFCYPSMIQKWSLDKYAMGGITTFTPYQFQHFSESLTASVDRIYFAGEHTAEAHGWIDSTIKSGLRAARDVNRASEQ	504	1-18	\N	Catalyzes an oxidative deamination of predominantly hydrophobic and aromatic L-amino acids, thus producing hydrogen peroxide that may contribute to the diverse toxic effects of this enzyme (PubMed:15103157). Shows activity on L-Leu (PubMed:15103157). Exhibits diverse biological activities, such as hemorrhage, hemolysis, edema, antibacterial and antiparasitic activities, as well as regulation of platelet aggregation (By similarity). Its effect on platelets is controversial, since it either induces aggregation or inhibits agonist-induced aggregation (By similarity). These different effects are probably due to different experimental conditions (By similarity). This protein induces apoptosis of cultured HeLa cells (PubMed:15103157)	Belongs to the flavin monoamine oxidase family. FIG1 subfamily	Secreted	\N	3D-structure, Antibiotic, Antimicrobial, Apoptosis, Cytolysis, Direct protein sequencing, Disulfide bond, FAD, Flavoprotein, Glycoprotein, Hemolysis, Hemorrhagic toxin, Hemostasis impairing toxin, Oxidoreductase, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
163	Q6T179	Acidic phospholipase A2 4	\N	t	45	3	SNRPMPLNIYQFKNMIQCTVPSRSWWDFADYGCYCGRGGSGTPVDDLDRCCQVHDNCYNQAQEITGCRPKWKTYTYECSQGTLTCKGRNNACAATVCDCDRLAAICFAGAPYNDNNYNIDLKARCQ	126	1-1	\N	Snake venom phospholipase A2 (PLA2) that exhibits strong anticoagulant activity, which is not due to the catalytic activity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
164	Q6TGQ9	L-amino-acid oxidase BjussuLAAO-I	\N	t	41	11	MNVFFMFSKPGKLADDRNPLEECFRETDYEEFLEIAKNGLSTTSNPKRVVIVGAGMSGLSAAYVLANAGHQVTVLEASERAGGQVKTYRNEKEGWYANLGPMRLPEKHRIVREYIRKFGLQLNEFSQENENAWYFIKNIRKRVGEVNKDPGVLDYPVKPSEVGKSAGQLYEESLQKAVEELRRTNCSYMLNKYDTYSTKEYLLKEGNLSPGAVDMIGDLLNEDSGYYVSFIESLKHDDIFAYEKRFDEIVGGMDKLPTSMYQAIQEKVHLNARVIKIQQDVKEVTVTYQTSEKETLSVTADYVIVCTTSRAARRIKFEPPLPPKKAHALRSVHYRSGTKIFLTCTKKFWEDDGIHGGKSTTDLPSRFIYYPNHNFPNGVGVIIAYGIGDDANYFEALDFEDCGDIVINDLSLIHQLPKEEIQAICRPSMIQRWSLDKYAMGGITTFTPYQFQHFSEALTAPVDRIYFAGEYTAQAHGWIASTIKSGPEGLDVNRASE	497	1-13	\N	Catalyzes an oxidative deamination of predominantly hydrophobic and aromatic L-amino acids, thus producing hydrogen peroxide that may contribute to the diverse toxic effects of this enzyme (PubMed:22490662). Shows high specificity for L-Met, L-Leu, L-Phe, L-Tyr, L-Ile, L-Trp, a moderate activity on L-Cys and low activity on L-Val, L-Lys, L-Arg, L-His, L-Gln, L-Thr and L-Ser (PubMed:22490662). Exhibits diverse biological activities, such as hemorrhage, hemolysis, edema, apoptosis of vascular endothelial cells or tumor cell lines, and antibacterial, as well as regulation of platelet aggregation (By similarity). Effects of snake L-amino oxidases on platelets are controversial, since they either induce aggregation or inhibit agonist-induced aggregation (By similarity). These different effects are probably due to different experimental conditions (By similarity). In vitro, shows parasiticidal activities against both trypanosomes and leishmania, as a result of enzyme-catalyzed hydrogen peroxide production (PubMed:17292326)	Belongs to the flavin monoamine oxidase family. FIG1 subfamily	Secreted	\N	3D-structure, Antibiotic, Antimicrobial, Apoptosis, Cytolysis, Disulfide bond, FAD, Flavoprotein, Glycoprotein, Hemolysis, Hemostasis impairing toxin, Nucleotide-binding, Oxidoreductase, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
165	Q7LZ09	Lebetin-2-alpha	\N	t	60	6	GDNKPPKKGPPNGCFGHKIDRIGSHSGLGCNKVDDNKG	38	\N	\N	Inhibits platelet aggregation induced by thrombin, collagen and PAF-acether (PubMed:8769304, PubMed:9839678). Human platelet aggregation induced by thrombin is inhibited by synthetic lebetin-1-alpha with (IC(50)=140 nM) (PubMed:11910186). In vivo, inhibits collagen-induced thrombocytopenia in rats (PubMed:8769304, PubMed:9839678). Is not toxic upon intravenous injection into mice and rats (PubMed:8769304)	Belongs to the natriuretic peptide family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hypotensive agent, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:33.489951+00	\N
166	Q7SID6	Acidic phospholipase A2	\N	t	13	3	SLIQFETLIMKVVKKSGMFWYSAYGCYCGWGGHGRPQDATDRCCFVHDCCYGKVTGCDPKMDSYTYSEENGDIVCGGDDPCKREICECDRVAAVCFRDNLDTYNSDTYWRYPTKNCQEEPDPC	123	\N	\N	Snake venom phospholipase A2 (PLA2) that inhibits ADP-induced platelet aggregation. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Platelet aggregation inhibiting toxin, Secreted, Toxin	2026-07-05 17:25:33.489951+00	\N
167	Q7SZE1	Thrombin-like enzyme saxthrombin	\N	t	61	5	MVLIRVLANLLILQLSYAQKSSELVIGGDECNINEHRSLVAFFNSTGFFCSGTLINEEWVLTAAHCDNTNFQMKLGVHSKKVLNEDEQTRNPKEKFICPNKKNDEVLDKDIMLIKLDSRVSNSEHIVPLSLPSSPPSVGSVCHIMGWGSITPIKVTYPDVPYCAYINLLDDAVCQAGYPELLTEYRTLCAGILEGGKDTCGGDSGGPLICNGQFQGIVSFGAHPCGQGLKPGVYTKVFDYNHWIQSIIAGNTTVTCPQ	258	1-18	Peptidase S1 (25-249)	Thrombin-like snake venom serine protease that shows strong blood coagulation activity in vitro	Belongs to the peptidase S1 family. Snake venom subfamily	Secreted	\N	3D-structure, Blood coagulation cascade activating toxin, Disulfide bond, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Protease, Secreted, Serine protease, Signal, Toxin, Zymogen	2026-07-05 17:25:33.489951+00	\N
168	Q7T1K6	Cysteine-rich venom protein natrin-1	\N	t	4	10	MIAFSLLCFAAVLQQSFGNVDFNSESTRRKKKQKEIVDLHNSLRRRVSPTASNMLKMEWYPEAASNAERWANTCSLNHSPDNLRVLEGIQCGESIYMSSNARTWTEIIHLWHDEYKNFVYGVGANPPGSVTGHYTQIVWYQTYRAGCAVSYCPSSAWSYFYVCQYCPSGNFQGKTATPYKLGPPCGDCPSACDNGLCTNPCTIYNKLTNCDSLLKQSSCQDDWIKSNCPASCFCRNKII	239	1-18	SCP (37-165); ShKT (201-234)	Inhibits calcium-activated potassium channels (KCa1.1/KCNMA1), voltage-gated potassium channel Kv1.3/KCNA3, and the calcium release channel/ryanodine receptor (RyR). Binds specifically to type 1 RyR (RyR1) from skeletal muscle. Inhibit both the binding of ryanodine to RyR1, and RyR1's calcium-channel activity. Inhibits carbachol-induced muscle contraction and weakly blocks muscle contraction evoked by potassium	Belongs to the CRISP family	Secreted	\N	3D-structure, Calcium channel impairing toxin, Calcium-activated potassium channel impairing toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Potassium channel impairing toxin, Ryanodine-sensitive calcium-release channel impairing toxin, Secreted, Signal, Toxin, Voltage-gated potassium channel impairing toxin	2026-07-05 17:25:33.489951+00	\N
169	Q7T2I5	Erabutoxin c	\N	t	19	2	MKTLLLTLVVVTIVCLDLGYTRICFNHQSSQPQTTKTCSPGESSCYHKQWSDFRGTIIERGCGCPTVKPGINLSCCESEVCNN	83	1-21	\N	Binds to muscle nicotinic acetylcholine receptor (nAChR) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission. Binds to Torpedo marmorata nAChR (Kd=0.14 nM) (PubMed:7721859)	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	LD(50) is 0.15 mg/kg by intramuscular injection into mice	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
170	Q7T2R1	Acidic phospholipase A2 daboiatoxin A chain	\N	t	35	3	MRTLWIMAVCLIGVEGNFFQFAEMIVKMTGKEAVHSYAIYGCYCGWGGQGKPQDATDRCCFVHDCCYGTVNDCNPKMATYSYSFENGDIVCGDNNLCLKTVCECDRAAAICLGQNVNTYDKNYENYAISHCTEESEQC	138	1-16	\N	Heterodimer (A and B chains): phospholipase A2 that acts as a presynaptic neurotoxin and shows a PLA2 activity of 1377 umol/min/mg. In vivo, induces edema and produces neurotoxic symptoms in mice. Also exhibits indirect hemolysis, a strong myonecrotic activity and cytotoxicity. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	Monomer: DbTx-A alone is non-lethal, even at doses as high as 2 ug/g; Heterodimer (A and B chains): LD(50) is estimated to be about 0.1 ug/g by intraperitoneal injection into mice	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Myotoxin, Neurotoxin, Phospholipase A2 inhibitor, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
171	Q7T3S7	Acidic phospholipase A2 EC-I	\N	t	28	3	MKTLWIVAVWLIAVEGNLYQFGRMIWNRTGKLPILSYGSYGCYCGWGGQGPPKDATDRCCLVHDCCYTRVGDCSPKMTLYSYRFENGDIICDNKDPCKRAVCECDREAAICLGENVNTYDKKYKSYEDCTEEVQEC	136	1-16	\N	Snake venom phospholipase A2 (PLA2) that inhibits human platelet aggregation induced by ADP, collagen and epinephrin (possibly by binding the platelet receptor alpha-IIb/beta-III) and induces mild edema in the foot pads of mice. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Platelet aggregation inhibiting toxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
172	Q7T3T5	Acidic phospholipase A2 daboiatoxin B chain	\N	t	35	3	MCLIGVEGNLFQFARLIDAKQEAFSFFKYISYGCYCGWGGQGTPKDATDRCCFVHDCCYARVKGCNPKLVEYSYSYRTGKIVCGGDDPCLRAVCECDRVAAICFRENMNTYDKKYMLYSIFDCKEESDQC	130	1-8	\N	Monomer: Snake venom phospholipase A2 (PLA2) that shows a high PLA2 activity (2110 umol/min/mg)	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	Monomer: LD(50) of DbTx-B alone is estimated to be 0.5 ug/g by intraperitoneal injection into mice; Heterodimer (A and B chains): LD(50) is estimated to be about 0.1 ug/g by intraperitoneal injection into mice	3D-structure, Calcium, Disulfide bond, Hydrolase, Inflammatory response, Lipid degradation, Lipid metabolism, Metal-binding, Myotoxin, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
173	Q7ZZM2	Disintegrin jerdostatin	\N	t	62	7	MIQVLLVTICLAVFPYQVSSKTLKSGSVNEYEVVNPGTVTGLPKGAVKQPEKKHEPMKGNTLQKLPLCTTGPCCRQCKLKPAGTTCWRTSVSSHYCTGRSCECPSYPGNG	110	1-20	Disintegrin (27-110)	Recombinant protein inhibits the adhesion of alpha-1/beta-1-K562 (ITGA1/ITGB1) cells to collagen IV with an IC(50) of 80 nM	Belongs to the disintegrin family. Short disintegrin subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Disulfide bond, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
174	Q805F7	Disintegrin acostatin-alpha	\N	t	27	7	MIQVLLVTLCLAVFPYQGSSIILESGNVNDYEVVYPRKVTALPKGAIQPKNPCCDAATCKLTPGSQCAEGLCCDQCKFIKAGKICRRARGDNPDYRCTGQSGDCPRKHFYA	111	1-20	Disintegrin (47-111)	Inhibits fibrinogen interaction with platelets. Acts by binding to alpha-IIb/beta-3 (ITGA2B/ITGB3) on the platelet surface and inhibits ADP-induced platelet aggregation in human platelet-rich plasma	Belongs to the disintegrin family. Dimeric disintegrin subfamily	Secreted	\N	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Platelet aggregation inhibiting toxin, Pyrrolidone carboxylic acid, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
175	Q8AVA3	Cysteine-rich venom protein pseudecin	\N	t	63	10	MIAFIVLLSLAAVLQQSSGTVDFASESSNKKNYQKEIVDKHNALRRSVKPTARNMLQMKWNSHAAQNAKRWADRCTFAHSPPNTRTVGKLRCGENIFMSSQPFPWSGVVQAWYDEIKNFVYGIGAKPPGSVIGHYTQVVWYKSHLIGCASAKCSSSKYLYVCQYCPAGNIRGSIATPYKSGPPCADCPSACVNRLCTNPCNYNNDFSNCKSLAKKSKCQTEWIKKKCPASCFCHNKII	238	1-19	SCP (38-164); ShKT (200-233)	Blocks olfactory (CNGA2) and retinal (CNGA1) CNG channel currents. Is really less potent that Pseudechetoxin. Does not affect neither depolarization- nor caffeine-induced contraction of smooth muscle	Belongs to the CRISP family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Metal-binding, Neurotoxin, Secreted, Signal, Toxin, Zinc	2026-07-05 17:25:33.489951+00	\N
176	Q8AVA4	Cysteine-rich venom protein pseudechetoxin	\N	t	24	10	MIAFIVLLSLAAVLQQSSGTADFASESSNKKNYQKEIVDKHNALRRSVKPTARNMLQMKWNSRAAQNAKRWANRCTFAHSPPNKRTVGKLRCGENIFMSSQPFPWSGVVQAWYDEIKNFVYGIGAKPPGSVIGHYTQVVWYKSYLIGCASAKCSSSKYLYVCQYCPAGNIRGSIATPYKSGPPCADCPSACVNKLCTNPCKRNNDFSNCKSLAKKSKCQTEWIKKKCPASCFCHNKII	238	1-19	SCP (38-164); ShKT (200-233)	Blocks olfactory (CNGA2) and retinal (CNGA1) cyclic nucleotide-gated (CNG) ion channel currents. Does not inhibit retinal (CNGA3) currents. It forms high-affinity contacts with the pore turret region and most likely inhibits CNG channel current by blocking the external entrance to the transmembrane pore. Is really more potent that Pseudecin. Does not affect neither depolarization- nor caffeine-induced contraction arterial smooth muscle	Belongs to the CRISP family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Metal-binding, Neurotoxin, Secreted, Signal, Toxin, Zinc	2026-07-05 17:25:33.489951+00	\N
177	Q8AXY1	Acidic phospholipase A2 BthA-1	\N	t	41	3	MRTLWIMAVLLVGVEGSLWQFGKMINYVMGESGVLQYLSYGCYCGLGGQGQPTDATDRCCFVHDCCYGKVTGCDPKIDSYTYSKKNGDVVCGGDDPCKKQICECDRVATTCFRDNKDTYDIKYWFYGAKNCQEKSEPC	138	1-16	\N	Snake venom phospholipase A2 (PLA2) that displays edema-inducing activities (activity that is inhibited by EDTA and dexamethasone), inhibits phospholipid-dependent collagen/ADP-induced platelet aggregation, possess hypotensive as well as anticoagulant activities. In addition, this enzyme shows bactericidal activity against E.coli and S.aureus. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group II subfamily. D49 sub-subfamily	Secreted	LD(50) is 25 mg/kg by intraperitoneal injection into mice; LD(50) is 7.5 mg/kg by intravenous injection into mice; LD(50) is 0.5 mg/kg by intracerebroventricular injection	3D-structure, Antibiotic, Antimicrobial, Blood coagulation cascade inhibiting toxin, Calcium, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Hypotensive agent, Lipid degradation, Lipid metabolism, Metal-binding, Platelet aggregation inhibiting toxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
178	Q8AY51	Weak toxin 1	\N	t	48	2	MKTLLLTLVVVAIVCLDLGYTLTCLICPEKDCQKVHTCRNEEKICVKRFYDKNQLGWRAQRGCAVSCPKAKPNETVQCCSTDKCNK	86	1-23	\N	Binds with low affinity to muscular (alpha-1-beta-1-delta-epsilon/CHRNA1-CHRNB1-CHRND-CHRNE) and very low affinity to neuronal (alpha-7/CHRNA7) nicotinic acetylcholine receptor (nAChR)	Belongs to the three-finger toxin family. Ancestral subfamily. Orphan group II sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
179	Q8JI39	Cysteine-rich venom protein triflin	\N	t	29	10	MIAFIVLPILAAVLQQSSGNVDFDSESPRKPEIQNEIIDLHNSLRRSVNPTASNMLKMEWYPEAAANAERWAYRCIESHSSRDSRVIGGIKCGENIYMATYPAKWTDIIHAWHGEYKDFKYGVGAVPSDAVIGHYTQIVWYKSYRAGCAAAYCPSSKYSYFYVCQYCPAGNIIGKTATPYKSGPPCGDCPSDCDNGLCTNPCTRENEFTNCDSLVQKSSCQDNYMKSKCPASCFCQNKII	240	1-19	SCP (39-166); ShKT (202-235)	Blocks contraction of smooth muscle elicited by high potassium-induced depolarization (PubMed:12047379). May target voltage-gated calcium channels (Cav) on smooth muscle	Belongs to the CRISP family	Secreted	\N	3D-structure, Calcium channel impairing toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Secreted, Signal, Toxin, Voltage-gated calcium channel impairing toxin	2026-07-05 17:25:33.489951+00	\N
180	Q8QGR0	Muscarinic toxin 7	\N	t	1	2	MKTLLLTLVVVTIVCLDLGYTLTCVKSNSIWFPTSEDCPDGQNLCFKRWQYISPRMYDFTRGCAATCPKAEYRDVINCCGTDKCNK	86	1-21	\N	Binds specifically and irreversibly to an allosteric site of the muscarinic acetylcholine M1 receptor (CHRM1) at subnanomolar concentrations and shows a very slow dissociation rate (PubMed:10799315, PubMed:11562434, PubMed:12488533, PubMed:21557730). It also inhibits agonist-mediated guanosine 5'-O-(3'-thiotriphosphate) (GTP-g-S) binding and downstream signaling, and decreases the dissociation rate of orthosteric antagonists (N-methylscopolamine (NMS) or pirenzepine) (PubMed:10799315, PubMed:15033377). Is a potent negative allosteric modulator (NAM) for CHRM1 activation and a positive allosteric modulator (PAM) for antagonist binding (Probable)	Belongs to the three-finger toxin family. Short-chain subfamily. Aminergic toxin sub-subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, G protein-coupled acetylcholine receptor impairing toxin, G protein-coupled receptor impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
181	Q90249	Basic phospholipase A2 homolog bothropstoxin-I	\N	t	41	3	MRTLWIMAVLLVGVEGSLFELGKMILQETGKNPAKSYGAYGCNCGVLGRGKPKDATDRCCYVHKCCYKKLTGCDPKKDRYSYSWKDKTIVCGENNPCLKELCECDKAVAICLRENLGTYNKKYRYHLKPFCKKADPC	137	1-16	\N	Snake venom phospholipase A2 homolog that lacks enzymatic activity. Shows local myotoxic activity (PubMed:11018293, PubMed:12079495, PubMed:31906173). Induces inflammation, since it induces edema and leukocytes infiltration (PubMed:11018293, PubMed:31906173). In addition, it induces NLRP3 NLRP3, ASC (PYCARD), caspase-1 (CASP1), and IL-1beta (IL1B) gene expression in the gastrocnemius muscle, showing that it is able to activate NLRP3 inflammasome (PubMed:31906173). It also damages artificial and myoblast membranes by a calcium-independent mechanism, has bactericidal activity, and induces neuromuscular blockade (PubMed:27531710). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity) (PubMed:27531710). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity) (PubMed:27531710). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity) (PubMed:27531710). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity) (PubMed:27531710). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity) (PubMed:27531710)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	LD(50) is 7.5-8.5 mg/kg by intraperitoneal injection into mice; LD(50) is 4.8 mg/kg by intravenous injection into mice	3D-structure, Antibiotic, Antimicrobial, Direct protein sequencing, Disulfide bond, Heparin-binding, Myotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
182	Q90VW1	Erabutoxin b	\N	t	19	2	MKTLLLTLVVVTIVCLDLGYTRICFNHQSSQPQTTKTCSPGESSCYHKQWSDFRGTIIERGCGCPTVKPGIKLSCCESEVCNN	83	1-21	\N	Binds with high affinity to muscular nicotinic acetylcholine receptors (nAChRs) (tested on Torpedo marmorata, Kd=0.07 nM), and with low affinity to neuronal alpha-7/CHRNA7 nAChRs (tested on chimeric alpha-7/CHRNA7, Kd=22 uM) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission (PubMed:7721859). Produces peripheral paralysis by blocking neuromuscular transmission at the postsynaptic site	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
183	Q90WA1	Kunitz-type serine protease inhibitor textilinin-1	\N	t	64	1	MSSGGLLLLLGLLTLWEVLTPVSSKDRPDFCELPADTGPCRVRFPSFYYNPDEKKCLEFIYGGCEGNANNFITKEECESTCAA	83	1-24	BPTI/Kunitz inhibitor (31-81)	Strongly inhibits plasmin (Ki=0.44 nM) and trypsin (Ki=0.42 nM). Has little effect on plasma (Ki=1870 nM) and tissue (Ki=12900 nM) kallikreins. Its plasmin-inhibiting activity makes it an antifibrinolytic agent. In vivo, reduces blood loss in a mouse tail vein bleeding model	Belongs to the venom Kunitz-type family	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Pharmaceutical, Protease inhibitor, Secreted, Serine protease inhibitor, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
184	Q90WC0	Zinc metalloproteinase/disintegrin	\N	t	65	8	EAPKMCGVTQNWESYEPIKKASQSNLTPAHQRYIELVIVADHGMFTKYNGDSDKIREWVRQMVNTVDEIYSYMYIDVALAGLEIWSNEDLINVQPAAPHTLDSFGKWRERDLLHRIHHDNAMLLTAIDFDGPTIGLAYVGTMCKPKGSTGVVQDHSTINLRVAVTMAHEIGHNLGIHHDTGSCSCGGYSCIMSPVISHEPSKYFSDCSYTQCWDFIMNQKPQCILNKPLRTDTVSTPVSGNELLEAGEECDCGSPGNPCCDAATCKLRQGAQCAEGLCCDQCRFMKEGTICRRARGDDLDDYCNGISAGCPRNPFHA	317	\N	Peptidase M12B (32-228); Disintegrin (236-317)	metalloproteinase that impairs hemostasis in the envenomed animal	Belongs to the venom metalloproteinase (M12B) family. P-II subfamily. P-IIa sub-subfamily	Secreted	\N	3D-structure, Calcium, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Platelet aggregation inhibiting toxin, Protease, Secreted, Toxin, Zinc, Zymogen	2026-07-05 17:25:33.489951+00	\N
185	Q91516	Venom plasminogen activator TSV-PA	\N	t	46	5	MELIRVLANLLILQLSYAQKSSELVFGGDECNINEHRSLVVLFNSNGFLCGGTLINQDWVVTAAHCDSNNFQLLFGVHSKKILNEDEQTRDPKEKFFCPNRKKDDEVDKDIMLIKLDSSVSNSEHIAPLSLPSSPPSVGSVCRIMGWGKTIPTKEIYPDVPHCANINILDHAVCRTAYSWRQVANTTLCAGILQGGRDTCHFDSGGPLICNGIFQGIVSWGGHPCGQPGEPGVYTKVFDYLDWIKSIIAGNKDATCPP	258	1-18	Peptidase S1 (25-249)	Snake venom serine protease that activates plasminogen	Belongs to the peptidase S1 family. Snake venom subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Fibrinolytic toxin, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Plasminogen activation, Protease, Secreted, Serine protease, Signal, Toxin, Zymogen	2026-07-05 17:25:33.489951+00	\N
186	Q9DF33	Acidic phospholipase A2 2	\N	t	6	3	MNPAHLLVLSAVCVSLLGASSIPPQPLHLVQFNGMIRCTIPGSIPWWDYSDYGCYCGSGGSGTPVDELDRCCQVHDNCYTQAQQLTECSPYSKRYSYDCSEGTLTCKADNDECAAFVCDCDRVAAICFAGAPYNKENINIDTTTRC	146	1-21	\N	Snake venom phospholipase A2 (PLA2) that displays edema-inducing and moderate anticoagulant activities. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
187	Q9DF52	Basic phospholipase A2 KPA2	\N	t	59	3	MYPAHLLVLVAVCVSLLGAANIPPQPLNLIQFKNMIQCAGTRPWTAYVNYGCYCGKGGSGTPVDELDRCCYTHDNCYNEAEKIPGCNPNIKTYSYTCTEPNLTCTDTADTCARFLCDCDRTAAICFASAPYNSNNVMISSSTNCQ	145	1-19	\N	Snake venom phospholipase A2 (PLA2) that shows anticoagulant and neurotoxic activities. PLA2 catalyzes the calcium-dependent hydrolysis of the 2-acyl groups in 3-sn-phosphoglycerides	Belongs to the phospholipase A2 family. Group I subfamily. D49 sub-subfamily	Secreted	\N	3D-structure, Blood coagulation cascade inhibiting toxin, Calcium, Disulfide bond, Hemostasis impairing toxin, Hydrolase, Lipid degradation, Lipid metabolism, Metal-binding, Neurotoxin, Presynaptic neurotoxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
188	Q9I834	Basic phospholipase A2 homolog myotoxin II	\N	t	31	3	SLFELGKMILQETGKNPAKSYGVYGCNCGVGGRGKPKDATDRCCYVHKCCYKKLTGCDPKKDRYSYSWKDKTIVCGENNSCLKELCECDKAVAICLRENLDTYNKKYRYNYLKPFCKKADPC	122	\N	\N	Snake venom phospholipase A2 (PLA2) homolog that lacks enzymatic activity. Shows high myotoxin activities (PubMed:16442348, PubMed:31748642, PubMed:9637370). Also shows neurotoxicity, since it induces muscle paralysis when tested on mouse phrenic-diaphragm preparations (PubMed:16442348, PubMed:23810946, PubMed:26457430, PubMed:30679550). Displays edema-inducing activities (PubMed:16442348, PubMed:26457430, PubMed:9637370). Also displays antimicrobial activity against E.coli and C.albicans, as well as antitumoral activity against some human and mice cell lines (PubMed:16442348). In addition, it is effective as parasiticidal agent against Leishmania sp. and S.mansoni (PubMed:16442348). It also disrupts negatively charged liposomes in a dose- and temperature-dependent manner and shows toxicity by intraperitoneal route (PubMed:16442348). In contrast to other phospholipase A2-like toxins, this myotoxin does not require fatty acid binding to be active (PubMed:29287778)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	\N	3D-structure, Antibiotic, Antimicrobial, Direct protein sequencing, Disulfide bond, Fungicide, Myotoxin, Neurotoxin, Postsynaptic neurotoxin, Secreted, Toxin	2026-07-05 17:25:33.489951+00	\N
189	Q9I8X1	Snake venom serine protease Dav-PA	\N	t	13	5	MVLIRVLANLLILQLSYAQKSSELVIGGNECDINEHRFLVAFFNTTGFFCGGTLINPEWVVTAAHCDSTDFQMQLGVHSKKVLNEDEQTRNPKEKFICPNKNNNEVLDKDIMLIKLDKPISNSKHIAPLSLPSSPPSVGSVCRIMGWGSITPVKETFPDVPYCANINLLDHAVCQAGYPELLAEYRTLCAGIVQGGKDTCGGDSGGPLICNGQFQGIVSYGAHPCGQGPKPGIYTNVFDYTDWIQRNIAGNTDATCPP	258	1-18	Peptidase S1 (25-249)	Snake venom serine protease that has fibrinogenolytic activities. Also possess esterolysis and amidolytic activities. Selectively cleaves Arg-|-Xaa bonds	Belongs to the peptidase S1 family. Snake venom subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Fibrinogenolytic toxin, Glycoprotein, Hemostasis impairing toxin, Hydrolase, Protease, Secreted, Serine protease, Signal, Toxin, Zymogen	2026-07-05 17:25:33.489951+00	\N
190	Q9IAT9	Basic phospholipase A2 homolog BnSP-7	\N	t	66	3	SLFELGKMILQETGKNPAKSYGAYGCNCGVLGRGQPKDATDRCCYVHKCCYKKLTGCDPKKDRYSYSWKDKTIVCGENNPCLKELCECDKAVAICLRENLGTYNKKYRYHLKPFCKKADPC	121	\N	\N	Snake venom phospholipase A2 (PLA2) that lacks enzymatic activity (PubMed:10860537). Is myotoxic and displays edema-inducing activity (PubMed:10860537, PubMed:9972319). Displays bactericidal activity and promotes the blockage of the neuromuscular contraction of the chick biventer cervicis muscle (PubMed:10860537, PubMed:9972319). Also disrupts artificial membranes, and provokes tissue damages characterized by edema, necrosis and inflammation (PubMed:10860537, PubMed:9972319). May act as pro-inflammatory mediators, inducing metalloproteinase and cytokine production from the inflammatory and satellite cells (PubMed:19673103). A model of myotoxic mechanism has been proposed: an apo Lys49-PLA2 is activated by the entrance of a hydrophobic molecule (e.g. fatty acid) at the hydrophobic channel of the protein leading to a reorientation of a monomer (By similarity). This reorientation causes a transition between 'inactive' to 'active' states, causing alignment of C-terminal and membrane-docking sites (MDoS) side-by-side and putting the membrane-disruption sites (MDiS) in the same plane, exposed to solvent and in a symmetric position for both monomers (By similarity). The MDoS region stabilizes the toxin on membrane by the interaction of charged residues with phospholipid head groups (By similarity). Subsequently, the MDiS region destabilizes the membrane with penetration of hydrophobic residues (By similarity). This insertion causes a disorganization of the membrane, allowing an uncontrolled influx of ions (i.e. calcium and sodium), and eventually triggering irreversible intracellular alterations and cell death (By similarity)	Belongs to the phospholipase A2 family. Group II subfamily. K49 sub-subfamily	Secreted	LD(50) is 7.8 mg/kg by intraperitoneal injection into mice (PubMed:10860537). LD(50) is 7.75 mg/kg by intraperitoneal injection into mice (PubMed:9972319)	3D-structure, Antibiotic, Antimicrobial, Direct protein sequencing, Disulfide bond, Myotoxin, Neurotoxin, Secreted, Toxin	2026-07-05 17:25:33.489951+00	\N
191	Q9PTT0	Cobrotoxin homolog	\N	t	32	2	METLLLTLLVVTIVCLDLGYTLECHNQQSSQTPTTTGCSGGETNCYKKRWRDHRGYRTERGCGCPSVKNGIEINCCTTDRCNN	83	1-21	\N	Binds to muscle nicotinic acetylcholine receptor (nAChR) and inhibit acetylcholine from binding to the receptor, thereby impairing neuromuscular transmission	Belongs to the three-finger toxin family. Short-chain subfamily. Type I alpha-neurotoxin sub-subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Disulfide bond, Ion channel impairing toxin, Neurotoxin, Postsynaptic neurotoxin, Reference proteome, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
192	Q9PW35	Snake venom metalloproteinase acutolysin-A	\N	t	13	8	MIQVLLVTICLAAFPYQGSSIILESGNVNDYEVVYPRKVTALPKGAVQQKYEDAMQYEFKVNGEPVVLHLEKNKGLFSKDYSEIHYSPDGRRITTHPLVEDHCYYRGHIRNDADSTASISACNGLKGHFKLQGEMYLIEPMKMSYSEAHAVYKYGNVEKEDEAPKMCGVTQNWESYEPIKKASQLIVSTEFQRYMEIVIVVDHSMVKKYNGDSDKIKAWVYEMINTITESYSYLYIDIILSGLEIWSEKDLINVETSAENTLKSFGEWRAKDLIHRISHDNAQLLTATDFDGPTIGLAYVASMCDPKRSVGVVQDHSSVNRLVAITLAHEMAHNLGVRHDEGSCSCGSGYTCIMSPVINSEVIKYFSDCSYIQCREYISKENPPCILNKPLRTDTVSTPVSGNELLEAGKDYD	413	1-20	Peptidase M12B (193-390)	This protein is a zinc metalloprotease from snake venom that possesses hemorrhagic activity	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Calcium, Direct protein sequencing, Disulfide bond, Hemorrhagic toxin, Hemostasis impairing toxin, Hydrolase, Metal-binding, Metalloprotease, Protease, Secreted, Signal, Toxin, Zinc, Zymogen	2026-07-05 17:25:33.489951+00	\N
193	Q9YGJ0	Gamma-bungarotoxin	\N	t	15	2	MKTLLLTLVVVTIVCLDLGYTMQCKTCSFYTCPNSETCPDGKNICVKRSWTAVRGDGPKREIRRECAATCPPSKLGLTVFCCTTDNCNH	89	1-21	\N	Exhibits M2 muscarinic acetylcholine receptor (CHRM2)-blocking activity, but has a weak binding activity toward nicotinic AChR. Moreover, it inhibits collagen-induced platelet aggregation	Belongs to the three-finger toxin family. Ancestral subfamily. Orphan group V sub-subfamily	Secreted	LD(50) is 0.15 mg/kg by intravenous injection into mice	3D-structure, Cell adhesion impairing toxin, Direct protein sequencing, Disulfide bond, G protein-coupled acetylcholine receptor impairing toxin, G protein-coupled receptor impairing toxin, Hemostasis impairing toxin, Neurotoxin, Platelet aggregation inhibiting toxin, Secreted, Signal, Toxin	2026-07-05 17:25:33.489951+00	\N
194	U3FAE1	Fulditoxin	\N	t	67	2	MKTLLLTLVVVTIVCLDLGNSLKCYSSRTETMTCPEGEDKCEKYAVGLMHGSFFFIYTCTSKCHEGAYNVCCSTDLCNKSSTSG	84	1-21	\N	Postsynaptic neurotoxin that produces potent, and completely reversible, postsynaptic neuromuscular blockade, as well as broad spectrum inhibition of human muscle and neuronal nicotinic acetylcholine receptors (nAChRs). Inhibition is potent or moderate, depending on the receptor (alpha-1-beta-1-delta-epsilon/CHRNA1-CHRNB1-CHRND-CHRNE (IC(50)=2.56 uM), alpha-4-beta-2/CHRNA4-CHRNB2 (IC(50)=1.8 uM), alpha-7/CHRNA7 (IC(50)=7 uM), and alpha-3-beta-2/CHRNA3-CHRNB2 (IC(50)=12.6 uM)) (PubMed:31877243). Acts as a competitive antagonist of ACh (PubMed:31877243). Binds to chicken muscle-type nicotinic acetylcholine receptor (AChR) with high potency compared with the cloned human receptor (PubMed:31877243). Unlike short-chain alpha-3FTxs that only bind to muscle nAChRs, this toxin utilizes dimerization to expand its pharmacological targets to block neuronal nAChRs (PubMed:31877243)	Belongs to the three-finger toxin family. Short-chain subfamily	Secreted	\N	3D-structure, Acetylcholine receptor inhibiting toxin, Direct protein sequencing, Disulfide bond, Metal-binding, Neurotoxin, Postsynaptic neurotoxin, Secreted, Signal, Toxin, Zinc	2026-07-05 17:25:33.489951+00	\N
195	U3KRG1	Snake venom metalloproteinase TM-1	\N	t	68	8	QQRFPQRYVMLAIVADHGMVTKYSGNSSAITTRVHQMVSHVTEMYSPLNIATTLSLLRIWSSKDLITVQSDSSVTLGSFGDWRKVVLLSQQAHDCAFLNTATALDDSTIGLAYSNGMCDPKFSVGLVQDHSSNVFMVAVTMTHELGHNLGMAHDEAGGCACSSCIMSPAASSGPSKLFSDCSKDDYQTFLTNTNPQCILNAP	202	\N	Peptidase M12B (7-202)	Potent fibrinogenolytic protease which cleaves mainly the Aalpha (FGA) and Bbeta (FGB) chains of fibrinogen and slightly the gamma chain (FGG) (PubMed:7488093, PubMed:8193588). Shows preference for substrates having a moderate-size and hydrophobic residue at the P1' position. Preferentially cleaves Ala-|-Leu and Tyr-|-Leu bonds (PubMed:23732127). Is more susceptible to tripeptide inhibitors than TM-3 (AC O57413) (PubMed:9703966)	Belongs to the venom metalloproteinase (M12B) family. P-I subfamily	Secreted	\N	3D-structure, Direct protein sequencing, Disulfide bond, Hydrolase, Metal-binding, Metalloprotease, Protease, Pyrrolidone carboxylic acid, Secreted, Zinc	2026-07-05 17:25:33.489951+00	\N
\.


--
-- Data for Name: references; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public."references" (id, title, authors, journal, year, doi, pubmed_id) FROM stdin;
\.


--
-- Data for Name: species; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.species (id, scientific_name, common_name, taxonomy_id, genus, taxonomic_family, habitat, image_url, created_at, updated_at) FROM stdin;
1	Dendroaspis angusticeps	Eastern green mamba	8618	Dendroaspis	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
2	Dendroaspis polylepis polylepis	Black mamba	8620	Dendroaspis	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
3	Boiga irregularis	Brown tree snake	92519	Boiga	Colubridae	\N	\N	2026-07-05 17:24:55.891705+00	\N
4	Naja atra	Chinese cobra	8656	Naja	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
5	Oxyuranus scutellatus scutellatus	Australian taipan	8667	Oxyuranus	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
6	Ophiophagus hannah	King cobra	8665	Ophiophagus	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
7	Hemachatus haemachatus	Rinkhals	8626	Hemachatus	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
8	Pseudocerastes persicus	Persian horned viper	47769	Pseudocerastes	Viperidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
9	Crotalus durissus terrificus	South American rattlesnake	8732	Crotalus	Viperidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
10	Micrurus tener tener	Texas coral snake	1114302	Micrurus	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
11	Gloydius halys	Chinese water mocassin	8714	Gloydius	Viperidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
12	Bothrops brazili	Brazil's lancehead	157546	Bothrops	Viperidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
13	Deinagkistrodon acutus	Hundred-pace snake	36307	Deinagkistrodon	Viperidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
14	Notechis scutatus scutatus	Mainland tiger snake	70142	Notechis	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
15	Bungarus multicinctus	Many-banded krait	8616	Bungarus	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
16	Crotalus atrox	Western diamondback rattlesnake	8730	Crotalus	Viperidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
17	Vipera ammodytes ammodytes	Western sand viper	8705	Vipera	Viperidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
18	Gloydius blomhoffii	Mamushi	242054	Gloydius	Viperidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
19	Laticauda semifasciata	Black-banded sea krait	8631	Laticauda	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
20	Naja oxiana	Central Asian cobra	8657	Naja	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
21	Naja kaouthia	Monocled cobra	8649	Naja	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
22	Naja pallida	Red spitting cobra	8658	Naja	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
23	Naja mossambica	Mozambique spitting cobra	8644	Naja	Elapidae	\N	\N	2026-07-05 17:24:55.891705+00	\N
24	Pseudechis australis	Mulga snake	8670	Pseudechis	Elapidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
25	Vipera ammodytes meridionalis	Eastern sand viper	73841	Vipera	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
26	Agkistrodon piscivorus piscivorus	Eastern cottonmouth	8716	Agkistrodon	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
27	Agkistrodon contortrix contortrix	Southern copperhead	8713	Agkistrodon	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
28	Echis carinatus	Saw-scaled viper	40353	Echis	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
29	Protobothrops flavoviridis	Habu	88087	Protobothrops	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
30	Dendroaspis jamesoni jamesoni	Jameson's mamba	2032609	Dendroaspis	Elapidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
31	Bothrops moojeni	Lance-headed viper	98334	Bothrops	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
32	Naja naja	Indian cobra	35670	Naja	Elapidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
33	Echis carinatus sochureki	Sochurek's saw-scaled viper	124223	Echis	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
34	Bitis arietans	African puff adder	8692	Bitis	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
35	Daboia siamensis	Eastern Russel's viper	343250	Daboia	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
36	Bothrops asper	Terciopelo	8722	Bothrops	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
37	Bungarus fasciatus	Banded krait	8613	Bungarus	Elapidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
38	Dendroaspis jamesoni kaimosae	Eastern Jameson's mamba	8619	Dendroaspis	Elapidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
39	Calloselasma rhodostoma	Malayan pit viper	8717	Calloselasma	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
40	Crotalus adamanteus	Eastern diamondback rattlesnake	8729	Crotalus	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
41	Bothrops jararacussu	Jararacussu	8726	Bothrops	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
42	Agkistrodon contortrix laticinctus	Broad-banded copperhead	2782196	Agkistrodon	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
43	Bothrops pirajai	Piraja's lancehead	113192	Bothrops	Viperidae	\N	\N	2026-07-05 17:25:08.360549+00	\N
44	Daboia russelii	Russel's viper	8707	Daboia	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
45	Naja sagittifera	Andaman cobra	195058	Naja	Elapidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
46	Trimeresurus stejnegeri	Chinese green tree viper	39682	Trimeresurus	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
47	Cerrophidion godmani	Porthidium godmani	44722	Cerrophidion	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
48	Bungarus candidus	Malayan krait	92438	Bungarus	Elapidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
49	Metlapilcoatlus nummifer	Mexican jumping pitviper	3148373	Metlapilcoatlus	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
50	Oxyuranus microlepidotus	Inland taipan	111177	Oxyuranus	Elapidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
51	Macrovipera lebetina obtusa	Levant blunt-nosed viper	209528	Macrovipera	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
52	Protobothrops mangshanensis	Mangshan pitviper	242058	Protobothrops	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
53	Bothrops leucurus	Whitetail lancehead	157295	Bothrops	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
54	Boiga dendrophila	Mangrove snake	46286	Boiga	Colubridae	\N	\N	2026-07-05 17:25:20.892976+00	\N
55	Bothrops jararaca	Jararaca	8724	Bothrops	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
56	Vipera nikolskii	Nikolsky's adder	1808362	Vipera	Viperidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
57	Tropidechis carinatus	Australian rough-scaled snake	100989	Tropidechis	Elapidae	\N	\N	2026-07-05 17:25:20.892976+00	\N
58	Pseudonaja textilis	Eastern brown snake	8673	Pseudonaja	Elapidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
59	Bungarus caeruleus	Indian krait	132961	Bungarus	Elapidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
60	Macrovipera lebetinus	Levantine viper	3148341	Macrovipera	Viperidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
61	Gloydius intermedius	Central Asian pit viper	44732	Gloydius	Viperidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
62	Protobothrops jerdonii	Jerdon's pitviper	242841	Protobothrops	Viperidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
63	Pseudechis porphyriacus	Red-bellied black snake	8671	Pseudechis	Elapidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
64	Pseudonaja textilis textilis	Eastern brown snake	169397	Pseudonaja	Elapidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
65	Gloydius brevicauda	Korean slamosa snake	3148161	Gloydius	Viperidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
66	Bothrops pauloensis	Neuwied's lancehead	1042543	Bothrops	Viperidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
67	Micrurus fulvius	Eastern coral snake	8637	Micrurus	Elapidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
68	Protobothrops mucrosquamatus	Taiwan habu	103944	Protobothrops	Viperidae	\N	\N	2026-07-05 17:25:33.489951+00	\N
\.


--
-- Data for Name: structures; Type: TABLE DATA; Schema: public; Owner: venomscope
--

COPY public.structures (id, protein_id, source, pdb_id, method, resolution, chains, ligands, plddt, ptm, iptm, file_path, created_at) FROM stdin;
1	1	EXPERIMENTAL	5M4V	x-ray diffraction	1.06	A	PGO	\N	\N	\N	data/structures/experimental/A0A1Z0YU59_5M4V.pdb	2026-07-05 17:25:44.837054+00
2	1	EXPERIMENTAL	9HB3	electron microscopy	2.5	A,H,K,L,R	\N	\N	\N	\N	data/structures/experimental/A0A1Z0YU59_9HB3.pdb	2026-07-05 17:25:44.837054+00
3	2	EXPERIMENTAL	6R5M	x-ray diffraction	1.9	A,B,C	PGO	\N	\N	\N	data/structures/experimental/A0A4P1LYC9 _6R5M.pdb	2026-07-05 17:25:44.837054+00
4	3	EXPERIMENTAL	2H7Z	x-ray diffraction	1.5	A,B	\N	\N	\N	\N	data/structures/experimental/A0S864 _2H7Z.pdb	2026-07-05 17:25:44.837054+00
5	4	EXPERIMENTAL	2H7Z	x-ray diffraction	1.5	A,B	\N	\N	\N	\N	data/structures/experimental/A0S865_2H7Z.pdb	2026-07-05 17:25:44.837054+00
6	5	EXPERIMENTAL	2OSH	x-ray diffraction	2.2	A	\N	\N	\N	\N	data/structures/experimental/A4FS04_2OSH.pdb	2026-07-05 17:25:44.837054+00
7	6	EXPERIMENTAL	8D9Y	x-ray diffraction	2.2	A,B,C,D,E,F,G,H,I,J,K,L	PG6	\N	\N	\N	data/structures/experimental/A8HDK9_8D9Y.pdb	2026-07-05 17:25:44.837054+00
8	7	EXPERIMENTAL	3HH7	x-ray diffraction	1.55	A,B	\N	\N	\N	\N	data/structures/experimental/A8N286_3HH7.pdb	2026-07-05 17:25:44.837054+00
9	8	EXPERIMENTAL	5Z2G	x-ray diffraction	2.68	A,B	FAD,NAG	\N	\N	\N	data/structures/experimental/A8QL58_5Z2G.pdb	2026-07-05 17:25:44.837054+00
10	9	EXPERIMENTAL	3VTS	x-ray diffraction	2.43	A,B	\N	\N	\N	\N	data/structures/experimental/B3EWH9_3VTS.pdb	2026-07-05 17:25:44.837054+00
11	10	EXPERIMENTAL	8DA0	x-ray diffraction	2.2	A,B,C,D,E,F	\N	\N	\N	\N	data/structures/experimental/C0HJD7_8DA0.pdb	2026-07-05 17:25:44.837054+00
12	11	EXPERIMENTAL	4ZQY	x-ray diffraction	2.95	A,B,C	\N	\N	\N	\N	data/structures/experimental/C0HJT5 _4ZQY.pdb	2026-07-05 17:25:44.837054+00
13	12	EXPERIMENTAL	6A5I	solution nmr	\N	A	PCA	\N	\N	\N	data/structures/experimental/C0HLB2_6A5I.pdb	2026-07-05 17:25:44.837054+00
14	13	EXPERIMENTAL	6TMY	x-ray diffraction	1.8	A,B,C,D,E,F	\N	\N	\N	\N	data/structures/experimental/C0HM14_6TMY.pdb	2026-07-05 17:25:44.837054+00
15	13	EXPERIMENTAL	8G4B	x-ray diffraction	1.89	A,B	\N	\N	\N	\N	data/structures/experimental/C0HM14_8G4B.pdb	2026-07-05 17:25:44.837054+00
16	14	EXPERIMENTAL	4NTX	x-ray diffraction	2.27	A,B,C	AMR,NAG,PCA	\N	\N	\N	data/structures/experimental/G9I929_4NTX.pdb	2026-07-05 17:25:44.837054+00
17	14	EXPERIMENTAL	4NTY	x-ray diffraction	2.65	A,B,C	PCA	\N	\N	\N	data/structures/experimental/G9I929_4NTY.pdb	2026-07-05 17:25:44.837054+00
18	14	EXPERIMENTAL	9E4I	electron microscopy	2.33	A,B,C,D,E,F,G,H,I	PCA	\N	\N	\N	data/structures/experimental/G9I929_9E4I.pdb	2026-07-05 17:25:44.837054+00
19	14	EXPERIMENTAL	9E4J	electron microscopy	2.87	A,B,C,D,E,F,G,H,I	PCA	\N	\N	\N	data/structures/experimental/G9I929_9E4J.pdb	2026-07-05 17:25:44.837054+00
20	15	EXPERIMENTAL	4NTW	x-ray diffraction	2.07	A,B,C	NAG,PCA	\N	\N	\N	data/structures/experimental/G9I930_4NTW.pdb	2026-07-05 17:25:44.837054+00
21	15	EXPERIMENTAL	4NTX	x-ray diffraction	2.27	A,B,C	AMR,NAG,PCA	\N	\N	\N	data/structures/experimental/G9I930_4NTX.pdb	2026-07-05 17:25:44.837054+00
22	15	EXPERIMENTAL	4NTY	x-ray diffraction	2.65	A,B,C	PCA	\N	\N	\N	data/structures/experimental/G9I930_4NTY.pdb	2026-07-05 17:25:44.837054+00
23	15	EXPERIMENTAL	9E4I	electron microscopy	2.33	A,B,C,D,E,F,G,H,I	PCA	\N	\N	\N	data/structures/experimental/G9I930_9E4I.pdb	2026-07-05 17:25:44.837054+00
24	15	EXPERIMENTAL	9E4J	electron microscopy	2.87	A,B,C,D,E,F,G,H,I	PCA	\N	\N	\N	data/structures/experimental/G9I930_9E4J.pdb	2026-07-05 17:25:44.837054+00
25	16	EXPERIMENTAL	4E7N	x-ray diffraction	1.75	A,B	NAG	\N	\N	\N	data/structures/experimental/I4CHP3_4E7N.pdb	2026-07-05 17:25:44.837054+00
26	17	EXPERIMENTAL	4DCF	x-ray diffraction	2.7	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/I6L8L6_4DCF.pdb	2026-07-05 17:25:44.837054+00
27	17	EXPERIMENTAL	4K06	x-ray diffraction	2.08	A,B	7PE	\N	\N	\N	data/structures/experimental/I6L8L6_4K06.pdb	2026-07-05 17:25:44.837054+00
28	17	EXPERIMENTAL	4K09	x-ray diffraction	2.11	A,B	\N	\N	\N	\N	data/structures/experimental/I6L8L6_4K09.pdb	2026-07-05 17:25:44.837054+00
29	18	EXPERIMENTAL	1B4W	x-ray diffraction	2.6	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/O42187_1B4W.pdb	2026-07-05 17:25:44.837054+00
30	18	EXPERIMENTAL	1C1J	x-ray diffraction	2.8	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/O42187_1C1J.pdb	2026-07-05 17:25:44.837054+00
31	18	EXPERIMENTAL	1JIA	x-ray diffraction	2.13	A,B	\N	\N	\N	\N	data/structures/experimental/O42187_1JIA.pdb	2026-07-05 17:25:44.837054+00
32	18	EXPERIMENTAL	4HG9	x-ray diffraction	1.6	A,B,C,D	G3P	\N	\N	\N	data/structures/experimental/O42187_4HG9.pdb	2026-07-05 17:25:44.837054+00
33	19	EXPERIMENTAL	1M8R	x-ray diffraction	1.9	A	BU1	\N	\N	\N	data/structures/experimental/O42191_1M8R.pdb	2026-07-05 17:25:44.837054+00
34	19	EXPERIMENTAL	1M8S	x-ray diffraction	1.9	A	BU1	\N	\N	\N	data/structures/experimental/O42191_1M8S.pdb	2026-07-05 17:25:44.837054+00
35	20	EXPERIMENTAL	1MC2	x-ray diffraction	0.85	A	\N	\N	\N	\N	data/structures/experimental/O57385_1MC2.pdb	2026-07-05 17:25:44.837054+00
36	20	EXPERIMENTAL	1MG6	x-ray diffraction	1.6	A	\N	\N	\N	\N	data/structures/experimental/O57385_1MG6.pdb	2026-07-05 17:25:44.837054+00
37	21	EXPERIMENTAL	1POA	x-ray diffraction	1.5	A	\N	\N	\N	\N	data/structures/experimental/P00598_1POA.pdb	2026-07-05 17:25:44.837054+00
38	21	EXPERIMENTAL	1POB	x-ray diffraction	2	A,B	GEL	\N	\N	\N	data/structures/experimental/P00598_1POB.pdb	2026-07-05 17:25:44.837054+00
39	22	EXPERIMENTAL	1AE7	x-ray diffraction	2	A	\N	\N	\N	\N	data/structures/experimental/P00608_1AE7.pdb	2026-07-05 17:25:44.837054+00
40	22	EXPERIMENTAL	4E4C	x-ray diffraction	1.8	A	\N	\N	\N	\N	data/structures/experimental/P00608_4E4C.pdb	2026-07-05 17:25:44.837054+00
41	23	EXPERIMENTAL	2NOT	x-ray diffraction	3	A,B	\N	\N	\N	\N	data/structures/experimental/P00609_2NOT.pdb	2026-07-05 17:25:44.837054+00
42	24	EXPERIMENTAL	3VC0	x-ray diffraction	2.15	A	\N	\N	\N	\N	data/structures/experimental/P00615_3VC0.pdb	2026-07-05 17:25:44.837054+00
43	25	EXPERIMENTAL	1BUN	x-ray diffraction	2.45	A,B	\N	\N	\N	\N	data/structures/experimental/P00617_1BUN.pdb	2026-07-05 17:25:44.837054+00
44	26	EXPERIMENTAL	1PP2	x-ray diffraction	2.5	L,R	\N	\N	\N	\N	data/structures/experimental/P00624_1PP2.pdb	2026-07-05 17:25:44.837054+00
45	27	EXPERIMENTAL	3G8G	x-ray diffraction	1.7	A	\N	\N	\N	\N	data/structures/experimental/P00626_3G8G.pdb	2026-07-05 17:25:44.837054+00
46	28	EXPERIMENTAL	1DEM	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P00979 _1DEM.pdb	2026-07-05 17:25:44.837054+00
47	28	EXPERIMENTAL	1DEN	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P00979 _1DEN.pdb	2026-07-05 17:25:44.837054+00
48	29	EXPERIMENTAL	1DTX	x-ray diffraction	2.2	A	PCA	\N	\N	\N	data/structures/experimental/P00980_1DTX.pdb	2026-07-05 17:25:44.837054+00
49	29	EXPERIMENTAL	8VC3	electron microscopy	3.2	A,B,C,D,E	\N	\N	\N	\N	data/structures/experimental/P00980_8VC3.pdb	2026-07-05 17:25:44.837054+00
50	30	EXPERIMENTAL	1DTK	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P00981_1DTK.pdb	2026-07-05 17:25:44.837054+00
51	31	EXPERIMENTAL	1BUN	x-ray diffraction	2.45	A,B	\N	\N	\N	\N	data/structures/experimental/P00989_1BUN.pdb	2026-07-05 17:25:49.050156+00
52	32	EXPERIMENTAL	4AA2	x-ray diffraction	1.99	A,B,P	BMA,MAN,NAG	\N	\N	\N	data/structures/experimental/P01021_4AA2.pdb	2026-07-05 17:25:49.050156+00
53	32	EXPERIMENTAL	4APJ	x-ray diffraction	2.6	A,B,P	BMA,NAG,PCA	\N	\N	\N	data/structures/experimental/P01021_4APJ.pdb	2026-07-05 17:25:49.050156+00
54	33	EXPERIMENTAL	1LSI	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01379_1LSI.pdb	2026-07-05 17:25:49.050156+00
55	34	EXPERIMENTAL	1NTN	x-ray diffraction	1.9	A	\N	\N	\N	\N	data/structures/experimental/P01382_1NTN.pdb	2026-07-05 17:25:49.050156+00
56	34	EXPERIMENTAL	1W6B	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01382_1W6B.pdb	2026-07-05 17:25:49.050156+00
57	35	EXPERIMENTAL	1TXA	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01386_1TXA.pdb	2026-07-05 17:25:49.050156+00
58	35	EXPERIMENTAL	1TXB	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01386_1TXB.pdb	2026-07-05 17:25:49.050156+00
59	35	EXPERIMENTAL	8SXP	x-ray diffraction	2.9	C,H,L	\N	\N	\N	\N	data/structures/experimental/P01386_8SXP.pdb	2026-07-05 17:25:49.050156+00
60	36	EXPERIMENTAL	1LXG	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P01391_1LXG.pdb	2026-07-05 17:25:49.050156+00
61	36	EXPERIMENTAL	1LXH	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P01391_1LXH.pdb	2026-07-05 17:25:49.050156+00
62	36	EXPERIMENTAL	1YI5	x-ray diffraction	4.2	A,B,C,D,E,F,G,H,I,J	\N	\N	\N	\N	data/structures/experimental/P01391_1YI5.pdb	2026-07-05 17:25:49.050156+00
63	36	EXPERIMENTAL	4AEA	x-ray diffraction	1.94	A,B	GLY	\N	\N	\N	data/structures/experimental/P01391_4AEA.pdb	2026-07-05 17:25:49.050156+00
64	36	EXPERIMENTAL	6ZFM	x-ray diffraction	1.9	A,B,C,D,E,F	QJE	\N	\N	\N	data/structures/experimental/P01391_6ZFM.pdb	2026-07-05 17:25:49.050156+00
65	36	EXPERIMENTAL	7ULG	x-ray diffraction	1.57	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P01391_7ULG.pdb	2026-07-05 17:25:49.050156+00
66	36	EXPERIMENTAL	9BK5	x-ray diffraction	2.68	A,B	\N	\N	\N	\N	data/structures/experimental/P01391_9BK5.pdb	2026-07-05 17:25:49.050156+00
67	36	EXPERIMENTAL	9FYT	x-ray diffraction	1.55	A,B,C,D,I,M	\N	\N	\N	\N	data/structures/experimental/P01391_9FYT.pdb	2026-07-05 17:25:49.050156+00
68	36	EXPERIMENTAL	9GCN	x-ray diffraction	3	A,B,C,D,V,X,Y,Z	\N	\N	\N	\N	data/structures/experimental/P01391_9GCN.pdb	2026-07-05 17:25:49.050156+00
69	36	EXPERIMENTAL	9HUO	x-ray diffraction	1.6	A,B,C,D,I,M	\N	\N	\N	\N	data/structures/experimental/P01391_9HUO.pdb	2026-07-05 17:25:49.050156+00
70	36	EXPERIMENTAL	9HXO	x-ray diffraction	1.49	A,B,C,D,I,M	\N	\N	\N	\N	data/structures/experimental/P01391_9HXO.pdb	2026-07-05 17:25:49.050156+00
71	37	EXPERIMENTAL	1KBA	x-ray diffraction	2.3	A,B	\N	\N	\N	\N	data/structures/experimental/P01398_1KBA.pdb	2026-07-05 17:25:49.050156+00
72	37	EXPERIMENTAL	2NBT	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P01398_2NBT.pdb	2026-07-05 17:25:49.050156+00
73	37	EXPERIMENTAL	7ULR	x-ray diffraction	1.8	A,B	\N	\N	\N	\N	data/structures/experimental/P01398_7ULR.pdb	2026-07-05 17:25:49.050156+00
74	38	EXPERIMENTAL	1TFS	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01414_1TFS.pdb	2026-07-05 17:25:49.050156+00
75	39	EXPERIMENTAL	1NTX	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01416_1NTX.pdb	2026-07-05 17:25:49.050156+00
76	39	EXPERIMENTAL	8R4N	x-ray diffraction	2.2	H,L,N	\N	\N	\N	\N	data/structures/experimental/P01416_8R4N.pdb	2026-07-05 17:25:49.050156+00
77	39	EXPERIMENTAL	8V13	x-ray diffraction	1.8	H,L,T,h,l,t	\N	\N	\N	\N	data/structures/experimental/P01416_8V13.pdb	2026-07-05 17:25:49.050156+00
78	40	EXPERIMENTAL	1IQ9	x-ray diffraction	1.8	A	\N	\N	\N	\N	data/structures/experimental/P01426_1IQ9.pdb	2026-07-05 17:25:49.050156+00
79	40	EXPERIMENTAL	1NEA	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01426_1NEA.pdb	2026-07-05 17:25:49.050156+00
80	40	EXPERIMENTAL	3NDS	x-ray diffraction	1.2	A	\N	\N	\N	\N	data/structures/experimental/P01426_3NDS.pdb	2026-07-05 17:25:49.050156+00
81	40	EXPERIMENTAL	8S72	x-ray diffraction	2.78	A,H,L,N,X,Y	PCA	\N	\N	\N	data/structures/experimental/P01426_8S72.pdb	2026-07-05 17:25:49.050156+00
82	40	EXPERIMENTAL	9RIU	x-ray diffraction	2.5	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P01426_9RIU.pdb	2026-07-05 17:25:49.050156+00
83	41	EXPERIMENTAL	1NOR	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01427 _1NOR.pdb	2026-07-05 17:25:49.050156+00
84	41	EXPERIMENTAL	2MJ4	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01427 _2MJ4.pdb	2026-07-05 17:25:49.050156+00
85	42	EXPERIMENTAL	1CB9	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01441_1CB9.pdb	2026-07-05 17:25:49.050156+00
86	42	EXPERIMENTAL	1CCQ	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01441_1CCQ.pdb	2026-07-05 17:25:49.050156+00
87	42	EXPERIMENTAL	1FFJ	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01441_1FFJ.pdb	2026-07-05 17:25:49.050156+00
88	43	EXPERIMENTAL	1CRE	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01442 _1CRE.pdb	2026-07-05 17:25:49.050156+00
89	43	EXPERIMENTAL	1CRF	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01442 _1CRF.pdb	2026-07-05 17:25:49.050156+00
90	43	EXPERIMENTAL	4OM4	x-ray diffraction	2.74	A,B,C,D,E	\N	\N	\N	\N	data/structures/experimental/P01442 _4OM4.pdb	2026-07-05 17:25:49.050156+00
91	44	EXPERIMENTAL	4OM5	x-ray diffraction	2.55	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P01443 4OM5.pdb	2026-07-05 17:25:49.050156+00
92	44	EXPERIMENTAL	1KBS	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01443 _1KBS.pdb	2026-07-05 17:25:49.050156+00
93	44	EXPERIMENTAL	1KBT	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01443 _1KBT.pdb	2026-07-05 17:25:49.050156+00
94	45	EXPERIMENTAL	7O2K	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01445_7O2K.pdb	2026-07-05 17:25:49.050156+00
95	46	EXPERIMENTAL	6RC7	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01446_6RC7.pdb	2026-07-05 17:25:49.050156+00
96	47	EXPERIMENTAL	1ZAD	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01451_1ZAD.pdb	2026-07-05 17:25:49.050156+00
97	47	EXPERIMENTAL	5LUE	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01451_5LUE.pdb	2026-07-05 17:25:49.050156+00
98	47	EXPERIMENTAL	5NPN	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01451_5NPN.pdb	2026-07-05 17:25:49.050156+00
99	47	EXPERIMENTAL	5NQ4	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01451_5NQ4.pdb	2026-07-05 17:25:49.050156+00
100	47	EXPERIMENTAL	5T8A	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01451_5T8A.pdb	2026-07-05 17:25:49.050156+00
101	48	EXPERIMENTAL	1CDT	x-ray diffraction	2.5	A,B	\N	\N	\N	\N	data/structures/experimental/P01452_1CDT.pdb	2026-07-05 17:25:56.547243+00
102	49	EXPERIMENTAL	2CCX	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01467_2CCX.pdb	2026-07-05 17:25:56.547243+00
103	50	EXPERIMENTAL	1CXN	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01468 _1CXN.pdb	2026-07-05 17:25:56.547243+00
104	50	EXPERIMENTAL	1CXO	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P01468 _1CXO.pdb	2026-07-05 17:25:56.547243+00
105	50	EXPERIMENTAL	1TGX	x-ray diffraction	1.55	A,B,C	\N	\N	\N	\N	data/structures/experimental/P01468 _1TGX.pdb	2026-07-05 17:25:56.547243+00
106	50	EXPERIMENTAL	9BK6	x-ray diffraction	2	A,B	\N	\N	\N	\N	data/structures/experimental/P01468 _9BK6.pdb	2026-07-05 17:25:56.547243+00
107	50	EXPERIMENTAL	9RIT	x-ray diffraction	1.6	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P01468 _9RIT.pdb	2026-07-05 17:25:56.547243+00
108	51	EXPERIMENTAL	3V9M	x-ray diffraction	1.56	A,B	\N	\N	\N	\N	data/structures/experimental/P04056_3V9M.pdb	2026-07-05 17:25:56.547243+00
109	52	EXPERIMENTAL	1AOK	x-ray diffraction	2	A,B	\N	\N	\N	\N	data/structures/experimental/P04084_1AOK.pdb	2026-07-05 17:25:56.547243+00
110	52	EXPERIMENTAL	1JLT	x-ray diffraction	1.4	A,B	MRD	\N	\N	\N	data/structures/experimental/P04084_1JLT.pdb	2026-07-05 17:25:56.547243+00
111	52	EXPERIMENTAL	1Q5T	x-ray diffraction	1.9	A,B	\N	\N	\N	\N	data/structures/experimental/P04084_1Q5T.pdb	2026-07-05 17:25:56.547243+00
112	52	EXPERIMENTAL	1VPI	x-ray diffraction	1.76	A	\N	\N	\N	\N	data/structures/experimental/P04084_1VPI.pdb	2026-07-05 17:25:56.547243+00
113	53	EXPERIMENTAL	1PPA	x-ray diffraction	2	A	ANL	\N	\N	\N	data/structures/experimental/P04361_1PPA.pdb	2026-07-05 17:25:56.547243+00
114	54	EXPERIMENTAL	1CHV	solution nmr	\N	S	\N	\N	\N	\N	data/structures/experimental/P075251CHV.pdb	2026-07-05 17:25:56.547243+00
115	55	EXPERIMENTAL	3R0L	x-ray diffraction	1.35	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P08878_3R0L.pdb	2026-07-05 17:25:56.547243+00
116	56	EXPERIMENTAL	2AIP	x-ray diffraction	1.65	A	NAG	\N	\N	\N	data/structures/experimental/P09872 _2AIP.pdb	2026-07-05 17:25:56.547243+00
117	56	EXPERIMENTAL	2AIQ	x-ray diffraction	1.54	A	BEN,NAG	\N	\N	\N	data/structures/experimental/P09872 _2AIQ.pdb	2026-07-05 17:25:56.547243+00
118	57	EXPERIMENTAL	1FAS	x-ray diffraction	1.8	A	\N	\N	\N	\N	data/structures/experimental/P0C1Y9_1FAS.pdb	2026-07-05 17:25:56.547243+00
119	58	EXPERIMENTAL	1B41	x-ray diffraction	2.76	A,B,C	FUC,NAG	\N	\N	\N	data/structures/experimental/P0C1Z0 1B41.pdb	2026-07-05 17:25:56.547243+00
120	58	EXPERIMENTAL	1F8U	x-ray diffraction	2.9	A,B,C	NAG	\N	\N	\N	data/structures/experimental/P0C1Z0 _1F8U.pdb	2026-07-05 17:25:56.547243+00
121	58	EXPERIMENTAL	1FSC	x-ray diffraction	2	A	\N	\N	\N	\N	data/structures/experimental/P0C1Z0 _1FSC.pdb	2026-07-05 17:25:56.547243+00
122	58	EXPERIMENTAL	1FSS	x-ray diffraction	3	A,B	NAG	\N	\N	\N	data/structures/experimental/P0C1Z0 _1FSS.pdb	2026-07-05 17:25:56.547243+00
123	58	EXPERIMENTAL	1KU6	x-ray diffraction	2.5	A,B	NAG	\N	\N	\N	data/structures/experimental/P0C1Z0 _1KU6.pdb	2026-07-05 17:25:56.547243+00
124	58	EXPERIMENTAL	1MAH	x-ray diffraction	3.2	A,F	NAG	\N	\N	\N	data/structures/experimental/P0C1Z0 _1MAH.pdb	2026-07-05 17:25:56.547243+00
125	58	EXPERIMENTAL	2X8B	x-ray diffraction	2.95	A,B	NAG,SEN	\N	\N	\N	data/structures/experimental/P0C1Z0 _2X8B.pdb	2026-07-05 17:25:56.547243+00
126	58	EXPERIMENTAL	4BDT	x-ray diffraction	3.1	A,B,C	FUL,HUW,NAG	\N	\N	\N	data/structures/experimental/P0C1Z0 _4BDT.pdb	2026-07-05 17:25:56.547243+00
127	58	EXPERIMENTAL	4EY8	x-ray diffraction	2.6	A,B,C	BMA,FUC,NAG	\N	\N	\N	data/structures/experimental/P0C1Z0 _4EY8.pdb	2026-07-05 17:25:56.547243+00
128	59	EXPERIMENTAL	1TEJ	x-ray diffraction	1.9	A,B	\N	\N	\N	\N	data/structures/experimental/P0C6B4_1TEJ.pdb	2026-07-05 17:25:56.547243+00
129	60	EXPERIMENTAL	1TEJ	x-ray diffraction	1.9	A,B	\N	\N	\N	\N	data/structures/experimental/P0C6B5_1TEJ.pdb	2026-07-05 17:25:56.547243+00
130	61	EXPERIMENTAL	3R0L	x-ray diffraction	1.35	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P0CG56_3R0L.pdb	2026-07-05 17:25:56.547243+00
131	61	EXPERIMENTAL	8G4B	x-ray diffraction	1.89	A,B	\N	\N	\N	\N	data/structures/experimental/P0CG56_8G4B.pdb	2026-07-05 17:25:56.547243+00
132	62	EXPERIMENTAL	3VBZ	x-ray diffraction	1.76	A,B	\N	\N	\N	\N	data/structures/experimental/P0CG57_3VBZ.pdb	2026-07-05 17:25:56.547243+00
133	63	EXPERIMENTAL	3KVE	x-ray diffraction	2.57	A,B,C,D	FAD,NAG	\N	\N	\N	data/structures/experimental/P0DI84 _3KVE.pdb	2026-07-05 17:25:56.547243+00
134	64	EXPERIMENTAL	6AL3	x-ray diffraction	2.57	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P0DJJ9_6AL3.pdb	2026-07-05 17:25:56.547243+00
135	65	EXPERIMENTAL	2MJY	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P0DKR6_2MJY.pdb	2026-07-05 17:25:56.547243+00
136	65	EXPERIMENTAL	5DO6	x-ray diffraction	1.7	A,B	PGO	\N	\N	\N	data/structures/experimental/P0DKR6_5DO6.pdb	2026-07-05 17:25:56.547243+00
137	65	EXPERIMENTAL	5DU1	x-ray diffraction	1.8	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P0DKR6_5DU1.pdb	2026-07-05 17:25:56.547243+00
138	65	EXPERIMENTAL	5DZ5	x-ray diffraction	1.95	A,B	\N	\N	\N	\N	data/structures/experimental/P0DKR6_5DZ5.pdb	2026-07-05 17:25:56.547243+00
139	65	EXPERIMENTAL	7CFT	electron microscopy	3.9	A,B,C,D,E,F	NAG	\N	\N	\N	data/structures/experimental/P0DKR6_7CFT.pdb	2026-07-05 17:25:56.547243+00
140	65	EXPERIMENTAL	7ULB	x-ray diffraction	2.49	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P0DKR6_7ULB.pdb	2026-07-05 17:25:56.547243+00
141	66	EXPERIMENTAL	2MFA	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P0DKS3_2MFA.pdb	2026-07-05 17:25:56.547243+00
142	67	EXPERIMENTAL	7C28	x-ray diffraction	2.4	A,B	\N	\N	\N	\N	data/structures/experimental/P0DQP2_7C28.pdb	2026-07-05 17:25:56.547243+00
143	68	EXPERIMENTAL	6X5X	x-ray diffraction	1.92	A	\N	\N	\N	\N	data/structures/experimental/P0DQT6 _6X5X.pdb	2026-07-05 17:25:56.547243+00
144	69	EXPERIMENTAL	3G8H	x-ray diffraction	1.35	A	\N	\N	\N	\N	data/structures/experimental/P11407_3G8H.pdb	2026-07-05 17:25:56.547243+00
145	70	EXPERIMENTAL	1BK9	x-ray diffraction	2	A	BU1,PBP	\N	\N	\N	data/structures/experimental/P14418_1BK9.pdb	2026-07-05 17:25:56.547243+00
146	70	EXPERIMENTAL	1PSJ	x-ray diffraction	2	A	\N	\N	\N	\N	data/structures/experimental/P14418_1PSJ.pdb	2026-07-05 17:25:56.547243+00
147	71	EXPERIMENTAL	1AOK	x-ray diffraction	2	A,B	\N	\N	\N	\N	data/structures/experimental/P14420_1AOK.pdb	2026-07-05 17:25:56.547243+00
148	71	EXPERIMENTAL	1JLT	x-ray diffraction	1.4	A,B	MRD	\N	\N	\N	data/structures/experimental/P14420_1JLT.pdb	2026-07-05 17:25:56.547243+00
149	71	EXPERIMENTAL	1RGB	x-ray diffraction	3.3	A,B,K,L	ELD	\N	\N	\N	data/structures/experimental/P14420_1RGB.pdb	2026-07-05 17:25:56.547243+00
150	72	EXPERIMENTAL	1A2A	x-ray diffraction	2.8	A,B,C,D,E,F,G,H	\N	\N	\N	\N	data/structures/experimental/P14421_1A2A.pdb	2026-07-05 17:25:56.547243+00
151	72	EXPERIMENTAL	1BJJ	x-ray diffraction	2.8	A,B,C,D,E,F	\N	\N	\N	\N	data/structures/experimental/P14421_1BJJ.pdb	2026-07-05 17:25:59.942907+00
152	73	EXPERIMENTAL	1ATL	x-ray diffraction	1.8	A,B	0QI	\N	\N	\N	data/structures/experimental/P15167_1ATL.pdb	2026-07-05 17:25:59.942907+00
153	73	EXPERIMENTAL	1DTH	x-ray diffraction	2	A,B	BAT	\N	\N	\N	data/structures/experimental/P15167_1DTH.pdb	2026-07-05 17:25:59.942907+00
154	73	EXPERIMENTAL	1HTD	x-ray diffraction	2.1	A,B	\N	\N	\N	\N	data/structures/experimental/P15167_1HTD.pdb	2026-07-05 17:25:59.942907+00
155	74	EXPERIMENTAL	1A3D	x-ray diffraction	1.8	A	\N	\N	\N	\N	data/structures/experimental/P15445_1A3D.pdb	2026-07-05 17:25:59.942907+00
156	74	EXPERIMENTAL	1A3F	x-ray diffraction	2.65	A,B,C	\N	\N	\N	\N	data/structures/experimental/P15445_1A3F.pdb	2026-07-05 17:25:59.942907+00
157	74	EXPERIMENTAL	1OWS	x-ray diffraction	2.3	A,B	NAG	\N	\N	\N	data/structures/experimental/P15445_1OWS.pdb	2026-07-05 17:25:59.942907+00
158	74	EXPERIMENTAL	1PSH	x-ray diffraction	2.3	A,B,C	\N	\N	\N	\N	data/structures/experimental/P15445_1PSH.pdb	2026-07-05 17:25:59.942907+00
159	74	EXPERIMENTAL	2WQ5	x-ray diffraction	1.65	A	MIY	\N	\N	\N	data/structures/experimental/P15445_2WQ5.pdb	2026-07-05 17:25:59.942907+00
160	75	EXPERIMENTAL	1RO3	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P17347_1RO3.pdb	2026-07-05 17:25:59.942907+00
161	75	EXPERIMENTAL	2ECH	solution nmr	\N	A	NH2	\N	\N	\N	data/structures/experimental/P17347_2ECH.pdb	2026-07-05 17:25:59.942907+00
162	75	EXPERIMENTAL	6LSQ	x-ray diffraction	1.8	A,B	\N	\N	\N	\N	data/structures/experimental/P17347_6LSQ.pdb	2026-07-05 17:25:59.942907+00
163	76	EXPERIMENTAL	2MOP	solution nmr	\N	1	\N	\N	\N	\N	data/structures/experimental/P17497 _2MOP.pdb	2026-07-05 17:25:59.942907+00
164	76	EXPERIMENTAL	2MP5	solution nmr	\N	1	\N	\N	\N	\N	data/structures/experimental/P17497 _2MP5.pdb	2026-07-05 17:25:59.942907+00
165	77	EXPERIMENTAL	3DIH	x-ray diffraction	2.6	A	\N	\N	\N	\N	data/structures/experimental/P17935_3DIH.pdb	2026-07-05 17:25:59.942907+00
166	78	EXPERIMENTAL	1FF4	x-ray diffraction	1.5	A	\N	\N	\N	\N	data/structures/experimental/P18328_1FF4.pdb	2026-07-05 17:25:59.942907+00
167	79	EXPERIMENTAL	1FVL	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P18619_1FVL.pdb	2026-07-05 17:25:59.942907+00
168	80	EXPERIMENTAL	3S9A	x-ray diffraction	1.9	A	NAG	\N	\N	\N	data/structures/experimental/P18965_3S9A.pdb	2026-07-05 17:25:59.942907+00
169	80	EXPERIMENTAL	3S9B	x-ray diffraction	1.9	A	NAG	\N	\N	\N	data/structures/experimental/P18965_3S9B.pdb	2026-07-05 17:25:59.942907+00
170	80	EXPERIMENTAL	3S9C	x-ray diffraction	1.8	A,B,C	BGC,BMA,GLC,NAG	\N	\N	\N	data/structures/experimental/P18965_3S9C.pdb	2026-07-05 17:25:59.942907+00
171	80	EXPERIMENTAL	3SBK	x-ray diffraction	2.55	A	0G6,NAG	\N	\N	\N	data/structures/experimental/P18965_3SBK.pdb	2026-07-05 17:25:59.942907+00
172	81	EXPERIMENTAL	1WNI	x-ray diffraction	2.2	A	\N	\N	\N	\N	data/structures/experimental/P20165_1WNI.pdb	2026-07-05 17:25:59.942907+00
173	82	EXPERIMENTAL	5TFV	x-ray diffraction	2.54	A,B	\N	\N	\N	\N	data/structures/experimental/P20474_5TFV.pdb	2026-07-05 17:25:59.942907+00
174	83	EXPERIMENTAL	1J2L	x-ray diffraction	1.7	A	\N	\N	\N	\N	data/structures/experimental/P21859_1J2L.pdb	2026-07-05 17:25:59.942907+00
175	84	EXPERIMENTAL	1JZN	x-ray diffraction	2.2	A,B,C,D,E,F,G,H,I,J	BGC,GAL	\N	\N	\N	data/structures/experimental/P21963_1JZN.pdb	2026-07-05 17:25:59.942907+00
176	84	EXPERIMENTAL	1MUQ	x-ray diffraction	2.3	A,B,C,D,E,G	GAL,YIO	\N	\N	\N	data/structures/experimental/P21963_1MUQ.pdb	2026-07-05 17:25:59.942907+00
177	85	EXPERIMENTAL	8WE7	electron microscopy	3.2	A,B,C,D,E,F,G,H,I	CLR,NAG	\N	\N	\N	data/structures/experimental/P22947_8WE7.pdb	2026-07-05 17:25:59.942907+00
178	85	EXPERIMENTAL	8WE8	electron microscopy	2.9	A,B,C,D,E,F,G,H,I	3PE,6UB,CLR,NAG,PT5	\N	\N	\N	data/structures/experimental/P22947_8WE8.pdb	2026-07-05 17:25:59.942907+00
179	86	EXPERIMENTAL	2QOG	x-ray diffraction	2.28	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P24027_2QOG.pdb	2026-07-05 17:25:59.942907+00
180	87	EXPERIMENTAL	1CLP	x-ray diffraction	2.8	A,B	\N	\N	\N	\N	data/structures/experimental/P24605_1CLP.pdb	2026-07-05 17:25:59.942907+00
181	87	EXPERIMENTAL	1Y4L	x-ray diffraction	1.7	A,B	P33,SVR	\N	\N	\N	data/structures/experimental/P24605_1Y4L.pdb	2026-07-05 17:25:59.942907+00
182	88	EXPERIMENTAL	1JC6	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P25660_1JC6.pdb	2026-07-05 17:25:59.942907+00
183	89	EXPERIMENTAL	2CTX	x-ray diffraction	2.4	A	\N	\N	\N	\N	data/structures/experimental/P25671_2CTX.pdb	2026-07-05 17:25:59.942907+00
184	89	EXPERIMENTAL	3FEV	x-ray diffraction	1.3	A,B,C	\N	\N	\N	\N	data/structures/experimental/P25671_3FEV.pdb	2026-07-05 17:25:59.942907+00
185	89	EXPERIMENTAL	3NEQ	x-ray diffraction	1.25	A,B	\N	\N	\N	\N	data/structures/experimental/P25671_3NEQ.pdb	2026-07-05 17:25:59.942907+00
186	89	EXPERIMENTAL	4DO8	x-ray diffraction	1.8	A,B	SCN	\N	\N	\N	data/structures/experimental/P25671_4DO8.pdb	2026-07-05 17:25:59.942907+00
187	90	EXPERIMENTAL	7BRI	x-ray diffraction	2.45	A,B,C,D,E,F,L	MAN,NAG	\N	\N	\N	data/structures/experimental/P28374_7BRI.pdb	2026-07-05 17:25:59.942907+00
188	91	EXPERIMENTAL	1DRS	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P28375_1DRS.pdb	2026-07-05 17:25:59.942907+00
189	91	EXPERIMENTAL	2LA1	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P28375_2LA1.pdb	2026-07-05 17:25:59.942907+00
190	92	EXPERIMENTAL	1N4Y	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_1N4Y.pdb	2026-07-05 17:25:59.942907+00
191	92	EXPERIMENTAL	1Q7I	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_1Q7I.pdb	2026-07-05 17:25:59.942907+00
192	92	EXPERIMENTAL	1Q7J	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_1Q7J.pdb	2026-07-05 17:25:59.942907+00
193	92	EXPERIMENTAL	26QZ	x-ray diffraction	1.8	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P30403_26QZ.pdb	2026-07-05 17:25:59.942907+00
194	92	EXPERIMENTAL	2LJV	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_2LJV.pdb	2026-07-05 17:25:59.942907+00
195	92	EXPERIMENTAL	2M75	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_2M75.pdb	2026-07-05 17:25:59.942907+00
196	92	EXPERIMENTAL	2M7F	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_2M7F.pdb	2026-07-05 17:25:59.942907+00
197	92	EXPERIMENTAL	2M7H	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_2M7H.pdb	2026-07-05 17:25:59.942907+00
198	92	EXPERIMENTAL	2PJF	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_2PJF.pdb	2026-07-05 17:25:59.942907+00
199	92	EXPERIMENTAL	2PJG	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_2PJG.pdb	2026-07-05 17:25:59.942907+00
200	92	EXPERIMENTAL	2PJI	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P30403_2PJI.pdb	2026-07-05 17:25:59.942907+00
201	92	EXPERIMENTAL	3UCI	x-ray diffraction	1.35	A	\N	\N	\N	\N	data/structures/experimental/P30403_3UCI.pdb	2026-07-05 17:26:07.21113+00
202	92	EXPERIMENTAL	4R5R	x-ray diffraction	0.96	A,B	\N	\N	\N	\N	data/structures/experimental/P30403_4R5R.pdb	2026-07-05 17:26:07.21113+00
203	92	EXPERIMENTAL	4R5U	x-ray diffraction	1.81	A,B	\N	\N	\N	\N	data/structures/experimental/P30403_4R5U.pdb	2026-07-05 17:26:07.21113+00
204	92	EXPERIMENTAL	4RQG	x-ray diffraction	1.66	A,B	\N	\N	\N	\N	data/structures/experimental/P30403_4RQG.pdb	2026-07-05 17:26:07.21113+00
205	92	EXPERIMENTAL	7X4S	x-ray diffraction	1.8	A,B	\N	\N	\N	\N	data/structures/experimental/P30403_7X4S.pdb	2026-07-05 17:26:07.21113+00
206	92	EXPERIMENTAL	7X4V	x-ray diffraction	1.38	A,B	\N	\N	\N	\N	data/structures/experimental/P30403_7X4V.pdb	2026-07-05 17:26:07.21113+00
207	92	EXPERIMENTAL	7X4Z	x-ray diffraction	1.48	A,B	\N	\N	\N	\N	data/structures/experimental/P30403_7X4Z.pdb	2026-07-05 17:26:07.21113+00
208	92	EXPERIMENTAL	9IUJ	electron microscopy	2.78	A,B,C,D,E,F,G,H,J,K	BMA,MAN,NAG	\N	\N	\N	data/structures/experimental/P30403_9IUJ.pdb	2026-07-05 17:26:07.21113+00
209	93	EXPERIMENTAL	1OQS	x-ray diffraction	1.9	A,B,C,D,E,F,G,H	\N	\N	\N	\N	data/structures/experimental/P31100_1OQS.pdb	2026-07-05 17:26:07.21113+00
210	94	EXPERIMENTAL	1IAG	x-ray diffraction	2	A	\N	\N	\N	\N	data/structures/experimental/P34179 _1IAG.pdb	2026-07-05 17:26:07.21113+00
211	94	EXPERIMENTAL	2AIG	x-ray diffraction	2.6	P	0GR	\N	\N	\N	data/structures/experimental/P34179 _2AIG.pdb	2026-07-05 17:26:07.21113+00
212	94	EXPERIMENTAL	3AIG	x-ray diffraction	2.8	A	0ZC	\N	\N	\N	data/structures/experimental/P34179 _3AIG.pdb	2026-07-05 17:26:07.21113+00
213	94	EXPERIMENTAL	4AIG	x-ray diffraction	2	A	FLX	\N	\N	\N	data/structures/experimental/P34179 _4AIG.pdb	2026-07-05 17:26:07.21113+00
214	95	EXPERIMENTAL	2OQD	x-ray diffraction	2.19	A,B	\N	\N	\N	\N	data/structures/experimental/P45881_2OQD.pdb	2026-07-05 17:26:07.21113+00
215	95	EXPERIMENTAL	3JR8	x-ray diffraction	2.1	A,B	\N	\N	\N	\N	data/structures/experimental/P45881_3JR8.pdb	2026-07-05 17:26:07.21113+00
216	95	EXPERIMENTAL	7RJI	x-ray diffraction	1.71	A	STE	\N	\N	\N	data/structures/experimental/P45881_7RJI.pdb	2026-07-05 17:26:07.21113+00
217	95	EXPERIMENTAL	7RJZ	x-ray diffraction	1.7	A,B	BEZ	\N	\N	\N	data/structures/experimental/P45881_7RJZ.pdb	2026-07-05 17:26:07.21113+00
218	96	EXPERIMENTAL	2QHD	x-ray diffraction	1.95	A,B	DAO	\N	\N	\N	data/structures/experimental/P48650_2QHD.pdb	2026-07-05 17:26:07.21113+00
219	96	EXPERIMENTAL	2QHE	x-ray diffraction	2	A	\N	\N	\N	\N	data/structures/experimental/P48650_2QHE.pdb	2026-07-05 17:26:07.21113+00
220	96	EXPERIMENTAL	3BJW	x-ray diffraction	2.3	A,B,C,D,E,F,G,H	SVR	\N	\N	\N	data/structures/experimental/P48650_3BJW.pdb	2026-07-05 17:26:07.21113+00
221	97	EXPERIMENTAL	1S8G	x-ray diffraction	2.3	A	DAO	\N	\N	\N	data/structures/experimental/P49121_1S8G.pdb	2026-07-05 17:26:07.21113+00
222	97	EXPERIMENTAL	1S8H	x-ray diffraction	1.8	A	\N	\N	\N	\N	data/structures/experimental/P49121_1S8H.pdb	2026-07-05 17:26:07.21113+00
223	97	EXPERIMENTAL	1S8I	x-ray diffraction	1.61	A	\N	\N	\N	\N	data/structures/experimental/P49121_1S8I.pdb	2026-07-05 17:26:07.21113+00
224	98	EXPERIMENTAL	1VAP	x-ray diffraction	1.6	A,B	\N	\N	\N	\N	data/structures/experimental/P51972_1VAP.pdb	2026-07-05 17:26:07.21113+00
225	99	EXPERIMENTAL	2OK9	x-ray diffraction	2.34	A,B	PBP	\N	\N	\N	data/structures/experimental/P58399_2OK9.pdb	2026-07-05 17:26:07.21113+00
226	99	EXPERIMENTAL	3QNL	x-ray diffraction	1.77	A,B	P33,ROA	\N	\N	\N	data/structures/experimental/P58399_3QNL.pdb	2026-07-05 17:26:07.21113+00
227	99	EXPERIMENTAL	4YU7	x-ray diffraction	1.65	A,B	DHC	\N	\N	\N	data/structures/experimental/P58399_4YU7.pdb	2026-07-05 17:26:07.21113+00
228	99	EXPERIMENTAL	4YZ7	x-ray diffraction	1.96	A,B	9AR	\N	\N	\N	data/structures/experimental/P58399_4YZ7.pdb	2026-07-05 17:26:07.21113+00
229	99	EXPERIMENTAL	8DND	x-ray diffraction	2.02	A,B	VRD	\N	\N	\N	data/structures/experimental/P58399_8DND.pdb	2026-07-05 17:26:07.21113+00
230	99	EXPERIMENTAL	9Z5Y	X-RAY DIFFRACTION	2.75	A,B	A1C06	\N	\N	\N	data/structures/experimental/P58399_9Z5Y.cif	2026-07-05 17:26:07.21113+00
231	100	EXPERIMENTAL	1GMZ	x-ray diffraction	2.4	A,B	\N	\N	\N	\N	data/structures/experimental/P58464_1GMZ.pdb	2026-07-05 17:26:07.21113+00
232	102	EXPERIMENTAL	1JE9	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P59276_1JE9.pdb	2026-07-05 17:26:07.21113+00
233	103	EXPERIMENTAL	1MH2	x-ray diffraction	2.7	A,B	\N	\N	\N	\N	data/structures/experimental/P60043_1MH2.pdb	2026-07-05 17:26:07.21113+00
234	103	EXPERIMENTAL	1MH7	x-ray diffraction	2	A	\N	\N	\N	\N	data/structures/experimental/P60043_1MH7.pdb	2026-07-05 17:26:07.21113+00
235	103	EXPERIMENTAL	1MH8	x-ray diffraction	1.86	A	\N	\N	\N	\N	data/structures/experimental/P60043_1MH8.pdb	2026-07-05 17:26:07.21113+00
236	103	EXPERIMENTAL	1S6B	x-ray diffraction	1.6	A,B	\N	\N	\N	\N	data/structures/experimental/P60043_1S6B.pdb	2026-07-05 17:26:07.21113+00
237	103	EXPERIMENTAL	1XXW	x-ray diffraction	2.7	A,B	\N	\N	\N	\N	data/structures/experimental/P60043_1XXW.pdb	2026-07-05 17:26:07.21113+00
238	103	EXPERIMENTAL	2RD4	x-ray diffraction	2.97	A,B,C	\N	\N	\N	\N	data/structures/experimental/P60043_2RD4.pdb	2026-07-05 17:26:07.21113+00
239	104	EXPERIMENTAL	1MH2	x-ray diffraction	2.7	A,B	\N	\N	\N	\N	data/structures/experimental/P60044_1MH2.pdb	2026-07-05 17:26:07.21113+00
240	104	EXPERIMENTAL	1S6B	x-ray diffraction	1.6	A,B	\N	\N	\N	\N	data/structures/experimental/P60044_1S6B.pdb	2026-07-05 17:26:07.21113+00
241	104	EXPERIMENTAL	1XXW	x-ray diffraction	2.7	A,B	\N	\N	\N	\N	data/structures/experimental/P60044_1XXW.pdb	2026-07-05 17:26:07.21113+00
242	104	EXPERIMENTAL	2RD4	x-ray diffraction	2.97	A,B,C	\N	\N	\N	\N	data/structures/experimental/P60044_2RD4.pdb	2026-07-05 17:26:07.21113+00
243	105	EXPERIMENTAL	1LN8	x-ray diffraction	1.65	A	\N	\N	\N	\N	data/structures/experimental/P60045_1LN8.pdb	2026-07-05 17:26:07.21113+00
244	105	EXPERIMENTAL	1MF4	x-ray diffraction	1.9	A,B	\N	\N	\N	\N	data/structures/experimental/P60045_1MF4.pdb	2026-07-05 17:26:07.21113+00
245	105	EXPERIMENTAL	1OXR	x-ray diffraction	1.93	A	AIN	\N	\N	\N	data/structures/experimental/P60045_1OXR.pdb	2026-07-05 17:26:07.21113+00
246	105	EXPERIMENTAL	1SZ8	x-ray diffraction	1.5	A	\N	\N	\N	\N	data/structures/experimental/P60045_1SZ8.pdb	2026-07-05 17:26:07.21113+00
247	105	EXPERIMENTAL	1TD7	x-ray diffraction	2.5	A	NFL	\N	\N	\N	data/structures/experimental/P60045_1TD7.pdb	2026-07-05 17:26:07.21113+00
248	105	EXPERIMENTAL	1YXL	x-ray diffraction	1.48	A	\N	\N	\N	\N	data/structures/experimental/P60045_1YXL.pdb	2026-07-05 17:26:07.21113+00
249	105	EXPERIMENTAL	1ZM6	x-ray diffraction	2.6	A,P	\N	\N	\N	\N	data/structures/experimental/P60045_1ZM6.pdb	2026-07-05 17:26:07.21113+00
250	105	EXPERIMENTAL	3GCI	x-ray diffraction	2.04	A,P	\N	\N	\N	\N	data/structures/experimental/P60045_3GCI.pdb	2026-07-05 17:26:07.21113+00
251	105	EXPERIMENTAL	3JQ5	x-ray diffraction	2.03	A,B	\N	\N	\N	\N	data/structures/experimental/P60045_3JQ5.pdb	2026-07-05 17:26:09.671152+00
252	105	EXPERIMENTAL	3JQL	x-ray diffraction	1.2	A,B	\N	\N	\N	\N	data/structures/experimental/P60045_3JQL.pdb	2026-07-05 17:26:09.671152+00
253	105	EXPERIMENTAL	3JTI	x-ray diffraction	1.8	A,B	\N	\N	\N	\N	data/structures/experimental/P60045_3JTI.pdb	2026-07-05 17:26:09.671152+00
254	105	EXPERIMENTAL	3NJU	x-ray diffraction	1.4	A	ANN	\N	\N	\N	data/structures/experimental/P60045_3NJU.pdb	2026-07-05 17:26:09.671152+00
255	105	EXPERIMENTAL	3OSH	x-ray diffraction	1.5	A	OIN	\N	\N	\N	data/structures/experimental/P60045_3OSH.pdb	2026-07-05 17:26:09.671152+00
256	105	EXPERIMENTAL	3Q4Y	x-ray diffraction	2.3	A	EOH	\N	\N	\N	data/structures/experimental/P60045_3Q4Y.pdb	2026-07-05 17:26:09.671152+00
257	106	EXPERIMENTAL	1QUA	x-ray diffraction	2.2	A	\N	\N	\N	\N	data/structures/experimental/P60244 _1QUA.pdb	2026-07-05 17:26:09.671152+00
258	107	EXPERIMENTAL	2CRT	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P603012CRT.pdb	2026-07-05 17:26:09.671152+00
259	107	EXPERIMENTAL	1H0J	x-ray diffraction	1.9	A,B,C	\N	\N	\N	\N	data/structures/experimental/P60301_1H0J.pdb	2026-07-05 17:26:09.671152+00
260	107	EXPERIMENTAL	1I02	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60301_1I02.pdb	2026-07-05 17:26:09.671152+00
261	107	EXPERIMENTAL	1XT3	x-ray diffraction	2.4	A,B,C	IDS,SGN	\N	\N	\N	data/structures/experimental/P60301_1XT3.pdb	2026-07-05 17:26:09.671152+00
262	107	EXPERIMENTAL	2BHI	x-ray diffraction	2.31	A,B	C10,SFT	\N	\N	\N	data/structures/experimental/P60301_2BHI.pdb	2026-07-05 17:26:09.671152+00
263	107	EXPERIMENTAL	2CRS	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60301_2CRS.pdb	2026-07-05 17:26:09.671152+00
264	108	EXPERIMENTAL	2CDX	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60304 2CDX.pdb	2026-07-05 17:26:09.671152+00
265	109	EXPERIMENTAL	9HUB	x-ray diffraction	1.33	B,C,I,M,X,Z	\N	\N	\N	\N	data/structures/experimental/P606159HUB.pdb	2026-07-05 17:26:09.671152+00
266	109	EXPERIMENTAL	1ABT	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1ABT.pdb	2026-07-05 17:26:09.671152+00
267	109	EXPERIMENTAL	1BXP	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1BXP.pdb	2026-07-05 17:26:09.671152+00
268	109	EXPERIMENTAL	1HAA	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1HAA.pdb	2026-07-05 17:26:09.671152+00
269	109	EXPERIMENTAL	1HAJ	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1HAJ.pdb	2026-07-05 17:26:09.671152+00
270	109	EXPERIMENTAL	1HC9	x-ray diffraction	1.8	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P60615_1HC9.pdb	2026-07-05 17:26:09.671152+00
271	109	EXPERIMENTAL	1HOY	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1HOY.pdb	2026-07-05 17:26:09.671152+00
272	109	EXPERIMENTAL	1IDG	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1IDG.pdb	2026-07-05 17:26:09.671152+00
273	109	EXPERIMENTAL	1IDH	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1IDH.pdb	2026-07-05 17:26:09.671152+00
274	109	EXPERIMENTAL	1IDI	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60615_1IDI.pdb	2026-07-05 17:26:09.671152+00
275	109	EXPERIMENTAL	1IDL	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60615_1IDL.pdb	2026-07-05 17:26:09.671152+00
276	109	EXPERIMENTAL	1IK8	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60615_1IK8.pdb	2026-07-05 17:26:09.671152+00
277	109	EXPERIMENTAL	1IKC	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60615_1IKC.pdb	2026-07-05 17:26:09.671152+00
278	109	EXPERIMENTAL	1JBD	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1JBD.pdb	2026-07-05 17:26:09.671152+00
279	109	EXPERIMENTAL	1KC4	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1KC4.pdb	2026-07-05 17:26:09.671152+00
280	109	EXPERIMENTAL	1KFH	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60615_1KFH.pdb	2026-07-05 17:26:09.671152+00
281	109	EXPERIMENTAL	1KL8	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1KL8.pdb	2026-07-05 17:26:09.671152+00
282	109	EXPERIMENTAL	1L4W	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1L4W.pdb	2026-07-05 17:26:09.671152+00
283	109	EXPERIMENTAL	1LJZ	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1LJZ.pdb	2026-07-05 17:26:09.671152+00
284	109	EXPERIMENTAL	1RGJ	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_1RGJ.pdb	2026-07-05 17:26:09.671152+00
285	109	EXPERIMENTAL	2ABX	x-ray diffraction	2.5	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_2ABX.pdb	2026-07-05 17:26:09.671152+00
286	109	EXPERIMENTAL	2BTX	solution nmr	\N	A,B	\N	\N	\N	\N	data/structures/experimental/P60615_2BTX.pdb	2026-07-05 17:26:09.671152+00
287	109	EXPERIMENTAL	6UWZ	electron microscopy	2.69	A,B,C,D,E,F,G,H,I,J,K,L	BMA,MAN,NAG,OCT,P1L,POV	\N	\N	\N	data/structures/experimental/P60615_6UWZ.pdb	2026-07-05 17:26:09.671152+00
288	109	EXPERIMENTAL	8DA1	x-ray diffraction	2.67	A,B,I	\N	\N	\N	\N	data/structures/experimental/P60615_8DA1.pdb	2026-07-05 17:26:09.671152+00
289	109	EXPERIMENTAL	8VY8	x-ray diffraction	2.4	A,B,C,D,E,F,G,H	\N	\N	\N	\N	data/structures/experimental/P60615_8VY8.pdb	2026-07-05 17:26:09.671152+00
290	109	EXPERIMENTAL	9FYS	x-ray diffraction	1.32	B,C,I,M,X,Z	\N	\N	\N	\N	data/structures/experimental/P60615_9FYS.pdb	2026-07-05 17:26:09.671152+00
291	109	EXPERIMENTAL	9GU0	electron microscopy	2.96	A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q	BMA,MAN,NAG	\N	\N	\N	data/structures/experimental/P60615_9GU0.pdb	2026-07-05 17:26:09.671152+00
292	109	EXPERIMENTAL	9GU1	electron microscopy	2.48	A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q	BMA,MAN,NAG	\N	\N	\N	data/structures/experimental/P60615_9GU1.pdb	2026-07-05 17:26:09.671152+00
293	110	EXPERIMENTAL	1HC9	x-ray diffraction	1.8	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P60616_1HC9.pdb	2026-07-05 17:26:09.671152+00
294	110	EXPERIMENTAL	2QC1	x-ray diffraction	1.94	A,B,C	MAN,NAG	\N	\N	\N	data/structures/experimental/P60616_2QC1.pdb	2026-07-05 17:26:09.671152+00
295	110	EXPERIMENTAL	4HQP	x-ray diffraction	3.51	A,B,C,D,E,F,G,H,I,J,K	NAG	\N	\N	\N	data/structures/experimental/P60616_4HQP.pdb	2026-07-05 17:26:09.671152+00
296	110	EXPERIMENTAL	4UY2	x-ray diffraction	2.7	A,B,C,D	NAG	\N	\N	\N	data/structures/experimental/P60616_4UY2.pdb	2026-07-05 17:26:09.671152+00
297	110	EXPERIMENTAL	5HBT	x-ray diffraction	2.61	A,B,C,D,E	BMA,MAN,NAG	\N	\N	\N	data/structures/experimental/P60616_5HBT.pdb	2026-07-05 17:26:09.671152+00
298	110	EXPERIMENTAL	5HBV	x-ray diffraction	2.7	A,B,C,D,E	BMA,MAN,NAG	\N	\N	\N	data/structures/experimental/P60616_5HBV.pdb	2026-07-05 17:26:09.671152+00
299	110	EXPERIMENTAL	7KOO	electron microscopy	3	A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T	BMA,MAN,NAG	\N	\N	\N	data/structures/experimental/P60616_7KOO.pdb	2026-07-05 17:26:09.671152+00
300	111	EXPERIMENTAL	1RC9	x-ray diffraction	1.6	A	\N	\N	\N	\N	data/structures/experimental/P60623_1RC9.pdb	2026-07-05 17:26:09.671152+00
301	112	EXPERIMENTAL	1COE	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P60770_1COE.pdb	2026-07-05 17:26:16.233926+00
302	112	EXPERIMENTAL	1V6P	x-ray diffraction	0.87	A,B	EOH	\N	\N	\N	data/structures/experimental/P60770_1V6P.pdb	2026-07-05 17:26:16.233926+00
303	113	EXPERIMENTAL	1QKD	x-ray diffraction	1.49	A,B	\N	\N	\N	\N	data/structures/experimental/P60775_1QKD.pdb	2026-07-05 17:26:16.233926+00
304	113	EXPERIMENTAL	1QKE	x-ray diffraction	1.5	A	\N	\N	\N	\N	data/structures/experimental/P60775_1QKE.pdb	2026-07-05 17:26:16.233926+00
305	113	EXPERIMENTAL	2ERA	x-ray diffraction	1.81	A	\N	\N	\N	\N	data/structures/experimental/P60775_2ERA.pdb	2026-07-05 17:26:16.233926+00
306	113	EXPERIMENTAL	3ERA	x-ray diffraction	1.7	A,B	SCN	\N	\N	\N	data/structures/experimental/P60775_3ERA.pdb	2026-07-05 17:26:16.233926+00
307	113	EXPERIMENTAL	5EBX	x-ray diffraction	2	A	\N	\N	\N	\N	data/structures/experimental/P60775_5EBX.pdb	2026-07-05 17:26:16.233926+00
308	113	EXPERIMENTAL	8YQN	electron microscopy	2.27	A,B,C,D,E,F,G,H,I,J,K,L	BMA,MAN,NAG,OCT,POV	\N	\N	\N	data/structures/experimental/P60775_8YQN.pdb	2026-07-05 17:26:16.233926+00
309	114	EXPERIMENTAL	2QOG	x-ray diffraction	2.28	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P62022_2QOG.pdb	2026-07-05 17:26:16.233926+00
310	115	EXPERIMENTAL	1CVO	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P62375_1CVO.pdb	2026-07-05 17:26:16.233926+00
311	115	EXPERIMENTAL	1KXI	x-ray diffraction	2.19	A,B	\N	\N	\N	\N	data/structures/experimental/P62375_1KXI.pdb	2026-07-05 17:26:16.233926+00
312	116	EXPERIMENTAL	1UG4	x-ray diffraction	1.6	A	\N	\N	\N	\N	data/structures/experimental/P80245_1UG4.pdb	2026-07-05 17:26:16.233926+00
313	117	EXPERIMENTAL	7ULS	x-ray diffraction	1.8	A	\N	\N	\N	\N	data/structures/experimental/P80494_7ULS.pdb	2026-07-05 17:26:16.233926+00
314	118	EXPERIMENTAL	1ONJ	x-ray diffraction	1.56	A	\N	\N	\N	\N	data/structures/experimental/P80958_1ONJ.pdb	2026-07-05 17:26:16.233926+00
315	118	EXPERIMENTAL	1VB0	x-ray diffraction	0.92	A	\N	\N	\N	\N	data/structures/experimental/P80958_1VB0.pdb	2026-07-05 17:26:16.233926+00
316	119	EXPERIMENTAL	1GP7	x-ray diffraction	2.6	A,B,C	\N	\N	\N	\N	data/structures/experimental/P80966_1GP7.pdb	2026-07-05 17:26:16.233926+00
317	120	EXPERIMENTAL	3FEV	x-ray diffraction	1.3	A,B,C	\N	\N	\N	\N	data/structures/experimental/P81030_3FEV.pdb	2026-07-05 17:26:16.233926+00
318	120	EXPERIMENTAL	3NEQ	x-ray diffraction	1.25	A,B	\N	\N	\N	\N	data/structures/experimental/P81030_3NEQ.pdb	2026-07-05 17:26:16.233926+00
319	120	EXPERIMENTAL	4DO8	x-ray diffraction	1.8	A,B	SCN	\N	\N	\N	data/structures/experimental/P81030_4DO8.pdb	2026-07-05 17:26:16.233926+00
320	121	EXPERIMENTAL	9IQR	electron microscopy	3.4	A,B	\N	\N	\N	\N	data/structures/experimental/P81031 9IQR.pdb	2026-07-05 17:26:16.233926+00
321	121	EXPERIMENTAL	9IQS	electron microscopy	3.6	A,B	\N	\N	\N	\N	data/structures/experimental/P81031 9IQS.pdb	2026-07-05 17:26:16.233926+00
322	121	EXPERIMENTAL	9IQV	electron microscopy	3.3	A,B	\N	\N	\N	\N	data/structures/experimental/P81031 _9IQV.pdb	2026-07-05 17:26:16.233926+00
323	122	EXPERIMENTAL	1GOD	x-ray diffraction	2.8	A	\N	\N	\N	\N	data/structures/experimental/P81165_1GOD.pdb	2026-07-05 17:26:16.233926+00
324	123	EXPERIMENTAL	1F8R	x-ray diffraction	2	A,B,C,D,E,F,G,H	FAD,FUC,NAG	\N	\N	\N	data/structures/experimental/P81382_1F8R.pdb	2026-07-05 17:26:16.233926+00
325	123	EXPERIMENTAL	1F8S	x-ray diffraction	2	A,B,C,D,E,F,G,H	BE2,FAD,NAG	\N	\N	\N	data/structures/experimental/P81382_1F8S.pdb	2026-07-05 17:26:16.233926+00
326	123	EXPERIMENTAL	2IID	x-ray diffraction	1.8	A,B,C,D,E,F,G	FAD,FUC,NAG,PHE	\N	\N	\N	data/structures/experimental/P81382_2IID.pdb	2026-07-05 17:26:16.233926+00
327	124	EXPERIMENTAL	1VIP	x-ray diffraction	2.2	A	\N	\N	\N	\N	data/structures/experimental/P81458_1VIP.pdb	2026-07-05 17:26:16.233926+00
328	125	EXPERIMENTAL	1BF0	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P81658_1BF0.pdb	2026-07-05 17:26:16.233926+00
329	125	EXPERIMENTAL	5YV7	x-ray diffraction	2.4	A	\N	\N	\N	\N	data/structures/experimental/P81658_5YV7.pdb	2026-07-05 17:26:16.233926+00
330	125	EXPERIMENTAL	6KZF	x-ray diffraction	2.52	A,B	ABA,DAL,DAR,DCY,DGL,DGN,DIL,DLE,DLY,DPN,DPR,DSG,DSN,DTH,DTR,DTY,DVA	\N	\N	\N	data/structures/experimental/P81658_6KZF.pdb	2026-07-05 17:26:16.233926+00
331	126	EXPERIMENTAL	1F94	x-ray diffraction	0.97	A	\N	\N	\N	\N	data/structures/experimental/P81782_1F94.pdb	2026-07-05 17:26:16.233926+00
332	126	EXPERIMENTAL	1IJC	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P81782_1IJC.pdb	2026-07-05 17:26:16.233926+00
333	127	EXPERIMENTAL	1JGK	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P81783 _1JGK.pdb	2026-07-05 17:26:16.233926+00
334	128	EXPERIMENTAL	3T0R	x-ray diffraction	2.49	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/P82114_3T0R.pdb	2026-07-05 17:26:16.233926+00
335	128	EXPERIMENTAL	6CE2	x-ray diffraction	2.15	A,B	SVR	\N	\N	\N	data/structures/experimental/P82114_6CE2.pdb	2026-07-05 17:26:16.233926+00
336	128	EXPERIMENTAL	7LYE	x-ray diffraction	1.76	A,B,C,D	VRD	\N	\N	\N	data/structures/experimental/P82114_7LYE.pdb	2026-07-05 17:26:16.233926+00
337	129	EXPERIMENTAL	1QLL	x-ray diffraction	2.04	A,B	TDA	\N	\N	\N	data/structures/experimental/P82287_1QLL.pdb	2026-07-05 17:26:16.233926+00
338	129	EXPERIMENTAL	2Q2J	x-ray diffraction	1.65	A,B	\N	\N	\N	\N	data/structures/experimental/P82287_2Q2J.pdb	2026-07-05 17:26:16.233926+00
516	47	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01451.cif	2026-07-05 17:26:29.548685+00
339	129	EXPERIMENTAL	3CYL	x-ray diffraction	1.87	A,B	VIT	\N	\N	\N	data/structures/experimental/P82287_3CYL.pdb	2026-07-05 17:26:16.233926+00
340	130	EXPERIMENTAL	1G6M	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P82849_1G6M.pdb	2026-07-05 17:26:16.233926+00
341	131	EXPERIMENTAL	4RFP	x-ray diffraction	1.6	A,B	\N	\N	\N	\N	data/structures/experimental/P82896_4RFP.pdb	2026-07-05 17:26:16.233926+00
342	132	EXPERIMENTAL	2MJ0	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P82935_2MJ0.pdb	2026-07-05 17:26:16.233926+00
343	133	EXPERIMENTAL	2AOZ	x-ray diffraction	2.08	A	\N	\N	\N	\N	data/structures/experimental/P82950_2AOZ.pdb	2026-07-05 17:26:16.233926+00
344	134	EXPERIMENTAL	8S9Y	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P83230_8S9Y.pdb	2026-07-05 17:26:16.233926+00
345	135	EXPERIMENTAL	1VYC	solution nmr; theoretical model	\N	A	\N	\N	\N	\N	data/structures/experimental/P83346_1VYC.pdb	2026-07-05 17:26:16.233926+00
346	135	EXPERIMENTAL	2H8U	x-ray diffraction	2.1	A,B	\N	\N	\N	\N	data/structures/experimental/P83346_2H8U.pdb	2026-07-05 17:26:16.233926+00
347	136	EXPERIMENTAL	1MPZ	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/P83469_1MPZ.pdb	2026-07-05 17:26:16.233926+00
348	137	EXPERIMENTAL	1ND1	x-ray diffraction	1.93	A	PCA	\N	\N	\N	data/structures/experimental/P83512_1ND1.pdb	2026-07-05 17:26:16.233926+00
349	137	EXPERIMENTAL	2W12	x-ray diffraction	1.46	A	PCA,WR2	\N	\N	\N	data/structures/experimental/P83512_2W12.pdb	2026-07-05 17:26:16.233926+00
350	137	EXPERIMENTAL	2W13	x-ray diffraction	1.14	A	PCA,WR2	\N	\N	\N	data/structures/experimental/P83512_2W13.pdb	2026-07-05 17:26:16.233926+00
351	137	EXPERIMENTAL	2W14	x-ray diffraction	1.08	A	PCA,WR2	\N	\N	\N	data/structures/experimental/P83512_2W14.pdb	2026-07-05 17:26:20.599078+00
352	137	EXPERIMENTAL	2W15	x-ray diffraction	1.05	A	PCA,WR2	\N	\N	\N	data/structures/experimental/P83512_2W15.pdb	2026-07-05 17:26:20.599078+00
353	138	EXPERIMENTAL	5F2Q	x-ray diffraction	2.95	A,B,C,D,E,F,G,H,I,J	\N	\N	\N	\N	data/structures/experimental/P83519_5F2Q.pdb	2026-07-05 17:26:20.599078+00
354	139	EXPERIMENTAL	1RMR	x-ray diffraction	2.5	A	\N	\N	\N	\N	data/structures/experimental/P83658_1RMR.pdb	2026-07-05 17:26:20.599078+00
355	140	EXPERIMENTAL	2PH4	x-ray diffraction	2.05	A,B	\N	\N	\N	\N	data/structures/experimental/P84776_2PH4.pdb	2026-07-05 17:26:20.599078+00
356	141	EXPERIMENTAL	4Q1L	x-ray diffraction	1.9	A,D	\N	\N	\N	\N	data/structures/experimental/P84907_4Q1L.pdb	2026-07-05 17:26:20.599078+00
357	142	EXPERIMENTAL	4IYE	x-ray diffraction	1.95	A	\N	\N	\N	\N	data/structures/experimental/P85092_4IYE.pdb	2026-07-05 17:26:20.599078+00
358	142	EXPERIMENTAL	5MG9	x-ray diffraction	1.8	A	PGO,YVR	\N	\N	\N	data/structures/experimental/P85092_5MG9.pdb	2026-07-05 17:26:20.599078+00
359	142	EXPERIMENTAL	8HN1	electron microscopy	2.9	A,C,D	\N	\N	\N	\N	data/structures/experimental/P85092_8HN1.pdb	2026-07-05 17:26:20.599078+00
360	143	EXPERIMENTAL	3GBO	x-ray diffraction	1.77	A	\N	\N	\N	\N	data/structures/experimental/P85314_3GBO.pdb	2026-07-05 17:26:20.599078+00
361	144	EXPERIMENTAL	1OQS	x-ray diffraction	1.9	A,B,C,D,E,F,G,H	\N	\N	\N	\N	data/structures/experimental/Q02471_1OQS.pdb	2026-07-05 17:26:20.599078+00
362	145	EXPERIMENTAL	2H5F	x-ray diffraction	1.9	A,B	\N	\N	\N	\N	data/structures/experimental/Q06ZW0_2H5F.pdb	2026-07-05 17:26:20.599078+00
363	146	EXPERIMENTAL	8S9E	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q0NZX5_8S9E.pdb	2026-07-05 17:26:20.599078+00
364	147	EXPERIMENTAL	2I0U	x-ray diffraction	2.2	A,E	TFA,TRT	\N	\N	\N	data/structures/experimental/Q1RP79_2I0U.pdb	2026-07-05 17:26:20.599078+00
365	148	EXPERIMENTAL	4GSO	x-ray diffraction	2.6	A	\N	\N	\N	\N	data/structures/experimental/Q2PQJ3_4GSO.pdb	2026-07-05 17:26:20.599078+00
366	149	EXPERIMENTAL	1P7O	x-ray diffraction	2.3	A,B,C,D,E,F	\N	\N	\N	\N	data/structures/experimental/Q45Z29_1P7O.pdb	2026-07-05 17:26:20.599078+00
367	150	EXPERIMENTAL	7ULQ	x-ray diffraction	2.2	A,B,C,D,E,F,G,H,I,J,K,L	\N	\N	\N	\N	data/structures/experimental/Q53B58_7ULQ.pdb	2026-07-05 17:26:20.599078+00
368	151	EXPERIMENTAL	4BXS	x-ray diffraction	3.32	A,B,C,D,E,V	BMA,FUC,MAN,NAG	\N	\N	\N	data/structures/experimental/Q56VR3_4BXS.pdb	2026-07-05 17:26:20.599078+00
369	151	EXPERIMENTAL	4BXW	x-ray diffraction	2.71	A,B,F	0GJ	\N	\N	\N	data/structures/experimental/Q56VR3_4BXW.pdb	2026-07-05 17:26:20.599078+00
370	152	EXPERIMENTAL	1Z1X	x-ray diffraction	3.2	A	\N	\N	\N	\N	data/structures/experimental/Q5EE07 _1Z1X.pdb	2026-07-05 17:26:20.599078+00
371	153	EXPERIMENTAL	1Y75	x-ray diffraction	2.3	A,B	NAG	\N	\N	\N	data/structures/experimental/Q5G290_1Y75.pdb	2026-07-05 17:26:20.599078+00
372	154	EXPERIMENTAL	1Y75	x-ray diffraction	2.3	A,B	NAG	\N	\N	\N	data/structures/experimental/Q5G291_1Y75.pdb	2026-07-05 17:26:20.599078+00
373	155	EXPERIMENTAL	2M99	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q5ZPJ7_2M99.pdb	2026-07-05 17:26:20.599078+00
374	156	EXPERIMENTAL	5XWE	x-ray diffraction	1.8	A,B	\N	\N	\N	\N	data/structures/experimental/Q69CJ8_5XWE.pdb	2026-07-05 17:26:20.599078+00
375	157	EXPERIMENTAL	3PLC	x-ray diffraction	2.41	A,B,C	\N	\N	\N	\N	data/structures/experimental/Q69CK0_3PLC.pdb	2026-07-05 17:26:20.599078+00
376	158	EXPERIMENTAL	4H0S	x-ray diffraction	1.55	A,B,C	\N	\N	\N	\N	data/structures/experimental/Q6H3D7_4H0S.pdb	2026-07-05 17:26:20.599078+00
377	159	EXPERIMENTAL	1G2X	x-ray diffraction	2.5	A,B,C	\N	\N	\N	\N	data/structures/experimental/Q6SLM0_1G2X.pdb	2026-07-05 17:26:20.599078+00
378	159	EXPERIMENTAL	2OSN	x-ray diffraction	2.5	A	\N	\N	\N	\N	data/structures/experimental/Q6SLM0_2OSN.pdb	2026-07-05 17:26:20.599078+00
379	160	EXPERIMENTAL	1G0Z	x-ray diffraction	2.18	A,B	\N	\N	\N	\N	data/structures/experimental/Q6SLM1_1G0Z.pdb	2026-07-05 17:26:20.599078+00
380	160	EXPERIMENTAL	1U4J	x-ray diffraction	2.18	A,B	MAN	\N	\N	\N	data/structures/experimental/Q6SLM1_1U4J.pdb	2026-07-05 17:26:20.599078+00
381	161	EXPERIMENTAL	1TC8	x-ray diffraction	2.7	A	TDA	\N	\N	\N	data/structures/experimental/Q6SLM2_1TC8.pdb	2026-07-05 17:26:20.599078+00
382	162	EXPERIMENTAL	1REO	x-ray diffraction	2.31	A	FAD,NAG	\N	\N	\N	data/structures/experimental/Q6STF1_1REO.pdb	2026-07-05 17:26:20.599078+00
383	162	EXPERIMENTAL	1TDK	x-ray diffraction	2.7	A	FAD,LVG,NAG	\N	\N	\N	data/structures/experimental/Q6STF1_1TDK.pdb	2026-07-05 17:26:20.599078+00
384	162	EXPERIMENTAL	1TDN	x-ray diffraction	2.7	A	FAD,LEU,NAG	\N	\N	\N	data/structures/experimental/Q6STF1_1TDN.pdb	2026-07-05 17:26:20.599078+00
385	162	EXPERIMENTAL	1TDO	x-ray diffraction	3	A	FAD,NAG,PHE	\N	\N	\N	data/structures/experimental/Q6STF1_1TDO.pdb	2026-07-05 17:26:20.599078+00
386	163	EXPERIMENTAL	1YXH	x-ray diffraction	1.86	A	EOH	\N	\N	\N	data/structures/experimental/Q6T179_1YXH.pdb	2026-07-05 17:26:20.599078+00
387	164	EXPERIMENTAL	4E0V	x-ray diffraction	3.1	A,B	FAD	\N	\N	\N	data/structures/experimental/Q6TGQ9_4E0V.pdb	2026-07-05 17:26:20.599078+00
388	165	EXPERIMENTAL	1Q01	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q7LZ09_1Q01.pdb	2026-07-05 17:26:20.599078+00
389	166	EXPERIMENTAL	1IJL	x-ray diffraction	2.6	A,B	\N	\N	\N	\N	data/structures/experimental/Q7SID6_1IJL.pdb	2026-07-05 17:26:20.599078+00
390	167	EXPERIMENTAL	3S69	x-ray diffraction	1.43	A	\N	\N	\N	\N	data/structures/experimental/Q7SZE1_3S69.pdb	2026-07-05 17:26:20.599078+00
391	168	EXPERIMENTAL	1XTA	x-ray diffraction	1.58	A,B	\N	\N	\N	\N	data/structures/experimental/Q7T1K6_1XTA.pdb	2026-07-05 17:26:20.599078+00
392	168	EXPERIMENTAL	1XX5	x-ray diffraction	2.4	A,B,C	EOH	\N	\N	\N	data/structures/experimental/Q7T1K6_1XX5.pdb	2026-07-05 17:26:20.599078+00
393	168	EXPERIMENTAL	2GIZ	x-ray diffraction	1.68	A,B	\N	\N	\N	\N	data/structures/experimental/Q7T1K6_2GIZ.pdb	2026-07-05 17:26:20.599078+00
394	168	EXPERIMENTAL	3MZ8	x-ray diffraction	2.7	A,B	\N	\N	\N	\N	data/structures/experimental/Q7T1K6_3MZ8.pdb	2026-07-05 17:26:20.599078+00
395	169	EXPERIMENTAL	6PNW	x-ray diffraction	2	A,B	\N	\N	\N	\N	data/structures/experimental/Q7T2I5_6PNW.pdb	2026-07-05 17:26:20.599078+00
396	170	EXPERIMENTAL	2H4C	x-ray diffraction	2.6	A,B,C,D,E,F,G,H	\N	\N	\N	\N	data/structures/experimental/Q7T2R1_2H4C.pdb	2026-07-05 17:26:20.599078+00
397	171	EXPERIMENTAL	1OZ6	x-ray diffraction	2.6	A	\N	\N	\N	\N	data/structures/experimental/Q7T3S7_1OZ6.pdb	2026-07-05 17:26:20.599078+00
398	172	EXPERIMENTAL	2H4C	x-ray diffraction	2.6	A,B,C,D,E,F,G,H	\N	\N	\N	\N	data/structures/experimental/Q7T3T5_2H4C.pdb	2026-07-05 17:26:20.599078+00
399	173	EXPERIMENTAL	2W9O	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q7ZZM2_2W9O.pdb	2026-07-05 17:26:20.599078+00
400	173	EXPERIMENTAL	2W9U	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q7ZZM2_2W9U.pdb	2026-07-05 17:26:20.599078+00
401	173	EXPERIMENTAL	2W9V	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q7ZZM2_2W9V.pdb	2026-07-05 17:26:24.872757+00
402	173	EXPERIMENTAL	2W9W	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q7ZZM2_2W9W.pdb	2026-07-05 17:26:24.872757+00
403	174	EXPERIMENTAL	3C05	x-ray diffraction	1.7	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/Q805F7_3C05.pdb	2026-07-05 17:26:24.872757+00
404	175	EXPERIMENTAL	2DDB	x-ray diffraction	1.9	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/Q8AVA3_2DDB.pdb	2026-07-05 17:26:24.872757+00
405	175	EXPERIMENTAL	2EPF	x-ray diffraction	2.3	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/Q8AVA3_2EPF.pdb	2026-07-05 17:26:24.872757+00
406	176	EXPERIMENTAL	2DDA	x-ray diffraction	2.25	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/Q8AVA4_2DDA.pdb	2026-07-05 17:26:24.872757+00
407	177	EXPERIMENTAL	1U73	x-ray diffraction	1.9	A,B	\N	\N	\N	\N	data/structures/experimental/Q8AXY1_1U73.pdb	2026-07-05 17:26:24.872757+00
408	177	EXPERIMENTAL	1UMV	x-ray diffraction	1.79	X	\N	\N	\N	\N	data/structures/experimental/Q8AXY1_1UMV.pdb	2026-07-05 17:26:24.872757+00
409	177	EXPERIMENTAL	1Z76	x-ray diffraction	1.85	A,B	PBP	\N	\N	\N	data/structures/experimental/Q8AXY1_1Z76.pdb	2026-07-05 17:26:24.872757+00
410	177	EXPERIMENTAL	1ZL7	x-ray diffraction	1.6	A	\N	\N	\N	\N	data/structures/experimental/Q8AXY1_1ZL7.pdb	2026-07-05 17:26:24.872757+00
411	177	EXPERIMENTAL	1ZLB	x-ray diffraction	0.97	A	\N	\N	\N	\N	data/structures/experimental/Q8AXY1_1ZLB.pdb	2026-07-05 17:26:24.872757+00
412	178	EXPERIMENTAL	2JQP	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q8AY51_2JQP.pdb	2026-07-05 17:26:24.872757+00
413	179	EXPERIMENTAL	1WVR	x-ray diffraction	2.4	A	\N	\N	\N	\N	data/structures/experimental/Q8JI39_1WVR.pdb	2026-07-05 17:26:24.872757+00
414	179	EXPERIMENTAL	6IMF	x-ray diffraction	2.3	A,B	\N	\N	\N	\N	data/structures/experimental/Q8JI39_6IMF.pdb	2026-07-05 17:26:24.872757+00
415	180	EXPERIMENTAL	2VLW	x-ray diffraction	1.39	A,B	TYI	\N	\N	\N	data/structures/experimental/Q8QGR0_2VLW.pdb	2026-07-05 17:26:24.872757+00
416	180	EXPERIMENTAL	3FEV	x-ray diffraction	1.3	A,B,C	\N	\N	\N	\N	data/structures/experimental/Q8QGR0_3FEV.pdb	2026-07-05 17:26:24.872757+00
417	180	EXPERIMENTAL	3NEQ	x-ray diffraction	1.25	A,B	\N	\N	\N	\N	data/structures/experimental/Q8QGR0_3NEQ.pdb	2026-07-05 17:26:24.872757+00
418	180	EXPERIMENTAL	6WJC	x-ray diffraction	2.55	A,C	ACM,OIN,Y01	\N	\N	\N	data/structures/experimental/Q8QGR0_6WJC.pdb	2026-07-05 17:26:24.872757+00
419	181	EXPERIMENTAL	2H8I	x-ray diffraction	1.9	A,B	\N	\N	\N	\N	data/structures/experimental/Q90249_2H8I.pdb	2026-07-05 17:26:24.872757+00
420	181	EXPERIMENTAL	3CXI	x-ray diffraction	1.83	A,B	VIT	\N	\N	\N	data/structures/experimental/Q90249_3CXI.pdb	2026-07-05 17:26:24.872757+00
421	181	EXPERIMENTAL	3HZD	x-ray diffraction	1.91	A,B	\N	\N	\N	\N	data/structures/experimental/Q90249_3HZD.pdb	2026-07-05 17:26:24.872757+00
422	181	EXPERIMENTAL	3HZW	x-ray diffraction	2.28	A,B	PBP	\N	\N	\N	data/structures/experimental/Q90249_3HZW.pdb	2026-07-05 17:26:24.872757+00
423	181	EXPERIMENTAL	3I03	x-ray diffraction	1.48	A	PBP	\N	\N	\N	data/structures/experimental/Q90249_3I03.pdb	2026-07-05 17:26:24.872757+00
424	181	EXPERIMENTAL	3I3H	x-ray diffraction	2.17	A,B	\N	\N	\N	\N	data/structures/experimental/Q90249_3I3H.pdb	2026-07-05 17:26:24.872757+00
425	181	EXPERIMENTAL	3I3I	x-ray diffraction	1.82	A	\N	\N	\N	\N	data/structures/experimental/Q90249_3I3I.pdb	2026-07-05 17:26:24.872757+00
426	181	EXPERIMENTAL	3IQ3	x-ray diffraction	1.55	A,B	\N	\N	\N	\N	data/structures/experimental/Q90249_3IQ3.pdb	2026-07-05 17:26:24.872757+00
427	181	EXPERIMENTAL	4WTB	x-ray diffraction	2.16	A,B	\N	\N	\N	\N	data/structures/experimental/Q90249_4WTB.pdb	2026-07-05 17:26:24.872757+00
428	181	EXPERIMENTAL	6DIK	x-ray diffraction	1.93	A,B	BCT,EOH,GKP	\N	\N	\N	data/structures/experimental/Q90249_6DIK.pdb	2026-07-05 17:26:24.872757+00
429	181	EXPERIMENTAL	7ROX	x-ray diffraction	2.1	A,B	85O	\N	\N	\N	data/structures/experimental/Q90249_7ROX.pdb	2026-07-05 17:26:24.872757+00
430	182	EXPERIMENTAL	1ERA	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q90VW1_1ERA.pdb	2026-07-05 17:26:24.872757+00
431	182	EXPERIMENTAL	1FRA	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q90VW1_1FRA.pdb	2026-07-05 17:26:24.872757+00
432	182	EXPERIMENTAL	1NXB	x-ray diffraction	1.38	A	\N	\N	\N	\N	data/structures/experimental/Q90VW1_1NXB.pdb	2026-07-05 17:26:24.872757+00
433	182	EXPERIMENTAL	3EBX	x-ray diffraction	1.4	A	\N	\N	\N	\N	data/structures/experimental/Q90VW1_3EBX.pdb	2026-07-05 17:26:24.872757+00
434	182	EXPERIMENTAL	6EBX	x-ray diffraction	1.7	A,B	SCN	\N	\N	\N	data/structures/experimental/Q90VW1_6EBX.pdb	2026-07-05 17:26:24.872757+00
435	183	EXPERIMENTAL	3BYB	x-ray diffraction	1.63	A,B,C	ETX	\N	\N	\N	data/structures/experimental/Q90WA1_3BYB.pdb	2026-07-05 17:26:24.872757+00
436	183	EXPERIMENTAL	3D65	x-ray diffraction	1.64	E,I	\N	\N	\N	\N	data/structures/experimental/Q90WA1_3D65.pdb	2026-07-05 17:26:24.872757+00
437	183	EXPERIMENTAL	3UIR	x-ray diffraction	2.78	A,B,C,D	\N	\N	\N	\N	data/structures/experimental/Q90WA1_3UIR.pdb	2026-07-05 17:26:24.872757+00
438	183	EXPERIMENTAL	5ZJ3	x-ray diffraction	1.88	A,B,C	\N	\N	\N	\N	data/structures/experimental/Q90WA1_5ZJ3.pdb	2026-07-05 17:26:24.872757+00
439	184	EXPERIMENTAL	1L3X	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q90WC0_1L3X.pdb	2026-07-05 17:26:24.872757+00
440	185	EXPERIMENTAL	1BQY	x-ray diffraction	2.5	A,B	0GJ	\N	\N	\N	data/structures/experimental/Q91516_1BQY.pdb	2026-07-05 17:26:24.872757+00
441	186	EXPERIMENTAL	1M8T	x-ray diffraction	2.1	A,B,C,D,E,F	HEZ	\N	\N	\N	data/structures/experimental/Q9DF33_1M8T.pdb	2026-07-05 17:26:24.872757+00
442	187	EXPERIMENTAL	1DPY	x-ray diffraction	2.45	A	\N	\N	\N	\N	data/structures/experimental/Q9DF52_1DPY.pdb	2026-07-05 17:26:24.872757+00
443	187	EXPERIMENTAL	1FE5	x-ray diffraction	2.45	A	\N	\N	\N	\N	data/structures/experimental/Q9DF52_1FE5.pdb	2026-07-05 17:26:24.872757+00
444	187	EXPERIMENTAL	1PO8	x-ray diffraction	2.71	A	SHV	\N	\N	\N	data/structures/experimental/Q9DF52_1PO8.pdb	2026-07-05 17:26:24.872757+00
445	188	EXPERIMENTAL	1XXS	x-ray diffraction	1.8	A,B	STE	\N	\N	\N	data/structures/experimental/Q9I834_1XXS.pdb	2026-07-05 17:26:24.872757+00
446	188	EXPERIMENTAL	4KF3	x-ray diffraction	1.92	A,B	\N	\N	\N	\N	data/structures/experimental/Q9I834_4KF3.pdb	2026-07-05 17:26:24.872757+00
447	188	EXPERIMENTAL	4YV5	x-ray diffraction	1.9	A,B	SVR	\N	\N	\N	data/structures/experimental/Q9I834_4YV5.pdb	2026-07-05 17:26:24.872757+00
448	188	EXPERIMENTAL	6B80	x-ray diffraction	1.95	A,B	\N	\N	\N	\N	data/structures/experimental/Q9I834_6B80.pdb	2026-07-05 17:26:24.872757+00
449	188	EXPERIMENTAL	6B81	x-ray diffraction	1.76	A,B	OCA	\N	\N	\N	data/structures/experimental/Q9I834_6B81.pdb	2026-07-05 17:26:24.872757+00
450	188	EXPERIMENTAL	6B83	x-ray diffraction	1.7	A,B	6NA	\N	\N	\N	data/structures/experimental/Q9I834_6B83.pdb	2026-07-05 17:26:24.872757+00
451	188	EXPERIMENTAL	6B84	x-ray diffraction	2	A,B	\N	\N	\N	\N	data/structures/experimental/Q9I834_6B84.pdb	2026-07-05 17:26:28.442549+00
452	188	EXPERIMENTAL	6MQD	x-ray diffraction	1.6	A,B	ROA	\N	\N	\N	data/structures/experimental/Q9I834_6MQD.pdb	2026-07-05 17:26:28.442549+00
453	188	EXPERIMENTAL	6MQF	x-ray diffraction	1.69	A,B	AIN	\N	\N	\N	data/structures/experimental/Q9I834_6MQF.pdb	2026-07-05 17:26:28.442549+00
454	188	EXPERIMENTAL	6PWH	x-ray diffraction	1.75	A,B	VRD	\N	\N	\N	data/structures/experimental/Q9I834_6PWH.pdb	2026-07-05 17:26:28.442549+00
455	189	EXPERIMENTAL	1OP0	x-ray diffraction	2	A,B	FUC,NAG	\N	\N	\N	data/structures/experimental/Q9I8X1_1OP0.pdb	2026-07-05 17:26:28.442549+00
456	189	EXPERIMENTAL	1OP2	x-ray diffraction	2.1	A	NAG	\N	\N	\N	data/structures/experimental/Q9I8X1_1OP2.pdb	2026-07-05 17:26:28.442549+00
457	190	EXPERIMENTAL	1PA0	x-ray diffraction	2.2	A,B	\N	\N	\N	\N	data/structures/experimental/Q9IAT9_1PA0.pdb	2026-07-05 17:26:28.442549+00
458	190	EXPERIMENTAL	1PC9	x-ray diffraction	2.5	A,B	\N	\N	\N	\N	data/structures/experimental/Q9IAT9_1PC9.pdb	2026-07-05 17:26:28.442549+00
459	190	EXPERIMENTAL	3MLM	x-ray diffraction	2.21	A,B	\N	\N	\N	\N	data/structures/experimental/Q9IAT9_3MLM.pdb	2026-07-05 17:26:28.442549+00
460	190	EXPERIMENTAL	5VFH	x-ray diffraction	1.59	A,B	\N	\N	\N	\N	data/structures/experimental/Q9IAT9_5VFH.pdb	2026-07-05 17:26:28.442549+00
461	190	EXPERIMENTAL	5VFJ	x-ray diffraction	2.08	A,B	DHC	\N	\N	\N	data/structures/experimental/Q9IAT9_5VFJ.pdb	2026-07-05 17:26:28.442549+00
462	190	EXPERIMENTAL	5VFM	x-ray diffraction	2.06	A,B	HC4,ME2	\N	\N	\N	data/structures/experimental/Q9IAT9_5VFM.pdb	2026-07-05 17:26:28.442549+00
463	190	EXPERIMENTAL	5VFN	x-ray diffraction	2.39	A,B	HCI,ME2	\N	\N	\N	data/structures/experimental/Q9IAT9_5VFN.pdb	2026-07-05 17:26:28.442549+00
464	191	EXPERIMENTAL	1COD	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q9PTT0 _1COD.pdb	2026-07-05 17:26:28.442549+00
465	192	EXPERIMENTAL	1BSW	x-ray diffraction	1.95	A	\N	\N	\N	\N	data/structures/experimental/Q9PW35_1BSW.pdb	2026-07-05 17:26:28.442549+00
466	192	EXPERIMENTAL	1BUD	x-ray diffraction	1.9	A	\N	\N	\N	\N	data/structures/experimental/Q9PW35_1BUD.pdb	2026-07-05 17:26:28.442549+00
467	193	EXPERIMENTAL	1MR6	solution nmr	\N	A	\N	\N	\N	\N	data/structures/experimental/Q9YGJ0_1MR6.pdb	2026-07-05 17:26:28.442549+00
468	194	EXPERIMENTAL	4RUD	x-ray diffraction	1.95	A,B	\N	\N	\N	\N	data/structures/experimental/U3FAE1_4RUD.pdb	2026-07-05 17:26:28.442549+00
469	195	EXPERIMENTAL	4J4M	x-ray diffraction	1.8	A,B	\N	\N	\N	\N	data/structures/experimental/U3KRG1 _4J4M.pdb	2026-07-05 17:26:28.442549+00
470	1	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/A0A1Z0YU59.cif	2026-07-05 17:26:29.548685+00
471	2	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/A0A4P1LYC9.cif	2026-07-05 17:26:29.548685+00
472	3	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/A0S864.cif	2026-07-05 17:26:29.548685+00
473	4	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/A0S865.cif	2026-07-05 17:26:29.548685+00
474	5	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/A4FS04.cif	2026-07-05 17:26:29.548685+00
475	6	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/A8HDK9.cif	2026-07-05 17:26:29.548685+00
476	7	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/A8N286.cif	2026-07-05 17:26:29.548685+00
477	30	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00981.cif	2026-07-05 17:26:29.548685+00
478	8	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/A8QL58.cif	2026-07-05 17:26:29.548685+00
479	9	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/B3EWH9.cif	2026-07-05 17:26:29.548685+00
480	10	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/C0HJD7.cif	2026-07-05 17:26:29.548685+00
481	11	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/C0HJT5.cif	2026-07-05 17:26:29.548685+00
482	12	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/C0HLB2.cif	2026-07-05 17:26:29.548685+00
483	13	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/C0HM14.cif	2026-07-05 17:26:29.548685+00
484	14	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/G9I929.cif	2026-07-05 17:26:29.548685+00
485	15	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/G9I930.cif	2026-07-05 17:26:29.548685+00
486	16	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/I4CHP3.cif	2026-07-05 17:26:29.548685+00
487	17	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/I6L8L6.cif	2026-07-05 17:26:29.548685+00
488	18	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/O42187.cif	2026-07-05 17:26:29.548685+00
489	19	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/O42191.cif	2026-07-05 17:26:29.548685+00
490	20	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/O57385.cif	2026-07-05 17:26:29.548685+00
491	21	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00598.cif	2026-07-05 17:26:29.548685+00
492	22	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00608.cif	2026-07-05 17:26:29.548685+00
493	23	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00609.cif	2026-07-05 17:26:29.548685+00
494	24	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00615.cif	2026-07-05 17:26:29.548685+00
495	25	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00617.cif	2026-07-05 17:26:29.548685+00
496	26	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00624.cif	2026-07-05 17:26:29.548685+00
497	27	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00626.cif	2026-07-05 17:26:29.548685+00
498	28	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00979.cif	2026-07-05 17:26:29.548685+00
499	29	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00980.cif	2026-07-05 17:26:29.548685+00
500	31	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P00989.cif	2026-07-05 17:26:29.548685+00
501	32	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01021.cif	2026-07-05 17:26:29.548685+00
502	33	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01379.cif	2026-07-05 17:26:29.548685+00
503	34	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01382.cif	2026-07-05 17:26:29.548685+00
504	35	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01386.cif	2026-07-05 17:26:29.548685+00
505	36	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01391.cif	2026-07-05 17:26:29.548685+00
506	37	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01398.cif	2026-07-05 17:26:29.548685+00
507	38	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01414.cif	2026-07-05 17:26:29.548685+00
508	39	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01416.cif	2026-07-05 17:26:29.548685+00
509	40	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01426.cif	2026-07-05 17:26:29.548685+00
510	41	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01427.cif	2026-07-05 17:26:29.548685+00
511	42	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01441.cif	2026-07-05 17:26:29.548685+00
512	43	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01442.cif	2026-07-05 17:26:29.548685+00
513	44	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01443.cif	2026-07-05 17:26:29.548685+00
514	45	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01445.cif	2026-07-05 17:26:29.548685+00
515	46	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01446.cif	2026-07-05 17:26:29.548685+00
517	48	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01452.cif	2026-07-05 17:26:29.548685+00
518	144	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q02471.cif	2026-07-05 17:26:29.548685+00
519	49	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01467.cif	2026-07-05 17:26:29.548685+00
520	50	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P01468.cif	2026-07-05 17:26:51.164907+00
521	51	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P04056.cif	2026-07-05 17:26:51.164907+00
522	52	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P04084.cif	2026-07-05 17:26:51.164907+00
523	53	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P04361.cif	2026-07-05 17:26:51.164907+00
524	54	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P07525.cif	2026-07-05 17:26:51.164907+00
525	55	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P08878.cif	2026-07-05 17:26:51.164907+00
526	152	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q5EE07.cif	2026-07-05 17:26:51.164907+00
527	56	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P09872.cif	2026-07-05 17:26:51.164907+00
528	57	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0C1Y9.cif	2026-07-05 17:26:51.164907+00
529	58	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0C1Z0.cif	2026-07-05 17:26:51.164907+00
530	59	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0C6B4.cif	2026-07-05 17:26:51.164907+00
531	60	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0C6B5.cif	2026-07-05 17:26:51.164907+00
532	61	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0CG56.cif	2026-07-05 17:26:51.164907+00
533	62	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0CG57.cif	2026-07-05 17:26:51.164907+00
534	63	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0DI84.cif	2026-07-05 17:26:51.164907+00
535	153	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q5G290.cif	2026-07-05 17:26:51.164907+00
536	64	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0DJJ9.cif	2026-07-05 17:26:51.164907+00
537	65	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0DKR6.cif	2026-07-05 17:26:51.164907+00
538	66	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0DKS3.cif	2026-07-05 17:26:51.164907+00
539	67	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0DQP2.cif	2026-07-05 17:26:51.164907+00
540	68	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P0DQT6.cif	2026-07-05 17:26:51.164907+00
541	69	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P11407.cif	2026-07-05 17:26:51.164907+00
542	70	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P14418.cif	2026-07-05 17:26:51.164907+00
543	154	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q5G291.cif	2026-07-05 17:26:51.164907+00
544	71	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P14420.cif	2026-07-05 17:26:51.164907+00
545	72	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P14421.cif	2026-07-05 17:26:51.164907+00
546	73	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P15167.cif	2026-07-05 17:26:51.164907+00
547	74	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P15445.cif	2026-07-05 17:26:51.164907+00
548	75	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P17347.cif	2026-07-05 17:26:51.164907+00
549	76	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P17497.cif	2026-07-05 17:26:51.164907+00
550	77	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P17935.cif	2026-07-05 17:26:51.164907+00
551	78	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P18328.cif	2026-07-05 17:26:51.164907+00
552	79	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P18619.cif	2026-07-05 17:26:51.164907+00
553	80	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P18965.cif	2026-07-05 17:26:51.164907+00
554	81	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P20165.cif	2026-07-05 17:26:51.164907+00
555	82	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P20474.cif	2026-07-05 17:26:51.164907+00
556	83	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P21859.cif	2026-07-05 17:26:51.164907+00
557	84	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P21963.cif	2026-07-05 17:26:51.164907+00
558	85	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P22947.cif	2026-07-05 17:26:51.164907+00
559	86	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P24027.cif	2026-07-05 17:26:51.164907+00
560	87	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P24605.cif	2026-07-05 17:26:51.164907+00
561	88	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P25660.cif	2026-07-05 17:26:51.164907+00
562	89	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P25671.cif	2026-07-05 17:26:51.164907+00
563	90	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P28374.cif	2026-07-05 17:26:51.164907+00
564	91	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P28375.cif	2026-07-05 17:26:51.164907+00
565	92	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P30403.cif	2026-07-05 17:26:51.164907+00
566	93	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P31100.cif	2026-07-05 17:26:51.164907+00
567	94	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P34179.cif	2026-07-05 17:26:51.164907+00
568	110	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60616.cif	2026-07-05 17:26:51.164907+00
569	95	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P45881.cif	2026-07-05 17:26:51.164907+00
570	96	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P48650.cif	2026-07-05 17:27:01.84203+00
571	97	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P49121.cif	2026-07-05 17:27:01.84203+00
572	98	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P51972.cif	2026-07-05 17:27:01.84203+00
573	99	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P58399.cif	2026-07-05 17:27:01.84203+00
574	100	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P58464.cif	2026-07-05 17:27:01.84203+00
575	111	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60623.cif	2026-07-05 17:27:01.84203+00
576	101	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P59071.cif	2026-07-05 17:27:01.84203+00
577	102	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P59276.cif	2026-07-05 17:27:01.84203+00
578	103	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60043.cif	2026-07-05 17:27:01.84203+00
579	104	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60044.cif	2026-07-05 17:27:01.84203+00
580	105	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60045.cif	2026-07-05 17:27:01.84203+00
581	106	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60244.cif	2026-07-05 17:27:01.84203+00
582	107	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60301.cif	2026-07-05 17:27:01.84203+00
583	108	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60304.cif	2026-07-05 17:27:01.84203+00
584	109	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60615.cif	2026-07-05 17:27:01.84203+00
585	112	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60770.cif	2026-07-05 17:27:01.84203+00
586	113	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P60775.cif	2026-07-05 17:27:01.84203+00
587	114	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P62022.cif	2026-07-05 17:27:01.84203+00
588	115	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P62375.cif	2026-07-05 17:27:01.84203+00
589	116	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P80245.cif	2026-07-05 17:27:01.84203+00
590	117	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P80494.cif	2026-07-05 17:27:01.84203+00
591	118	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P80958.cif	2026-07-05 17:27:01.84203+00
592	119	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P80966.cif	2026-07-05 17:27:01.84203+00
593	120	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P81030.cif	2026-07-05 17:27:01.84203+00
594	121	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P81031.cif	2026-07-05 17:27:01.84203+00
595	122	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P81165.cif	2026-07-05 17:27:01.84203+00
596	123	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P81382.cif	2026-07-05 17:27:01.84203+00
597	124	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P81458.cif	2026-07-05 17:27:01.84203+00
598	125	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P81658.cif	2026-07-05 17:27:01.84203+00
599	126	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P81782.cif	2026-07-05 17:27:01.84203+00
600	127	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P81783.cif	2026-07-05 17:27:01.84203+00
601	135	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P83346.cif	2026-07-05 17:27:01.84203+00
602	128	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P82114.cif	2026-07-05 17:27:01.84203+00
603	129	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P82287.cif	2026-07-05 17:27:01.84203+00
604	130	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P82849.cif	2026-07-05 17:27:01.84203+00
605	131	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P82896.cif	2026-07-05 17:27:01.84203+00
606	132	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P82935.cif	2026-07-05 17:27:01.84203+00
607	133	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P82950.cif	2026-07-05 17:27:01.84203+00
608	134	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P83230.cif	2026-07-05 17:27:01.84203+00
609	136	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P83469.cif	2026-07-05 17:27:01.84203+00
610	137	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P83512.cif	2026-07-05 17:27:01.84203+00
611	138	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P83519.cif	2026-07-05 17:27:01.84203+00
612	139	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P83658.cif	2026-07-05 17:27:01.84203+00
613	140	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P84776.cif	2026-07-05 17:27:01.84203+00
614	141	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P84907.cif	2026-07-05 17:27:01.84203+00
615	142	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P85092.cif	2026-07-05 17:27:01.84203+00
616	143	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/P85314.cif	2026-07-05 17:27:01.84203+00
617	145	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q06ZW0.cif	2026-07-05 17:27:01.84203+00
618	146	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q0NZX5.cif	2026-07-05 17:27:01.84203+00
619	147	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q1RP79.cif	2026-07-05 17:27:01.84203+00
620	148	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q2PQJ3.cif	2026-07-05 17:27:11.511537+00
621	149	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q45Z29.cif	2026-07-05 17:27:11.511537+00
622	150	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q53B58.cif	2026-07-05 17:27:11.511537+00
623	151	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q56VR3.cif	2026-07-05 17:27:11.511537+00
624	155	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q5ZPJ7.cif	2026-07-05 17:27:11.511537+00
625	156	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q69CJ8.cif	2026-07-05 17:27:11.511537+00
626	157	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q69CK0.cif	2026-07-05 17:27:11.511537+00
627	158	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q6H3D7.cif	2026-07-05 17:27:11.511537+00
628	159	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q6SLM0.cif	2026-07-05 17:27:11.511537+00
629	160	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q6SLM1.cif	2026-07-05 17:27:11.511537+00
630	161	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q6SLM2.cif	2026-07-05 17:27:11.511537+00
631	162	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q6STF1.cif	2026-07-05 17:27:11.511537+00
632	163	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q6T179.cif	2026-07-05 17:27:11.511537+00
633	164	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q6TGQ9.cif	2026-07-05 17:27:11.511537+00
634	165	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7LZ09.cif	2026-07-05 17:27:11.511537+00
635	166	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7SID6.cif	2026-07-05 17:27:11.511537+00
636	167	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7SZE1.cif	2026-07-05 17:27:11.511537+00
637	168	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7T1K6.cif	2026-07-05 17:27:11.511537+00
638	169	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7T2I5.cif	2026-07-05 17:27:11.511537+00
639	170	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7T2R1.cif	2026-07-05 17:27:11.511537+00
640	171	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7T3S7.cif	2026-07-05 17:27:11.511537+00
641	172	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7T3T5.cif	2026-07-05 17:27:11.511537+00
642	173	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q7ZZM2.cif	2026-07-05 17:27:11.511537+00
643	174	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q805F7.cif	2026-07-05 17:27:11.511537+00
644	175	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q8AVA3.cif	2026-07-05 17:27:11.511537+00
645	176	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q8AVA4.cif	2026-07-05 17:27:11.511537+00
646	177	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q8AXY1.cif	2026-07-05 17:27:11.511537+00
647	178	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q8AY51.cif	2026-07-05 17:27:11.511537+00
648	179	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q8JI39.cif	2026-07-05 17:27:11.511537+00
649	180	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q8QGR0.cif	2026-07-05 17:27:11.511537+00
650	181	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q90249.cif	2026-07-05 17:27:11.511537+00
651	182	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q90VW1.cif	2026-07-05 17:27:11.511537+00
652	183	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q90WA1.cif	2026-07-05 17:27:11.511537+00
653	184	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q90WC0.cif	2026-07-05 17:27:11.511537+00
654	185	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q91516.cif	2026-07-05 17:27:11.511537+00
655	186	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q9DF33.cif	2026-07-05 17:27:11.511537+00
656	187	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q9DF52.cif	2026-07-05 17:27:11.511537+00
657	188	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q9I834.cif	2026-07-05 17:27:11.511537+00
658	189	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q9I8X1.cif	2026-07-05 17:27:11.511537+00
659	190	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q9IAT9.cif	2026-07-05 17:27:11.511537+00
660	191	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q9PTT0.cif	2026-07-05 17:27:11.511537+00
661	192	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q9PW35.cif	2026-07-05 17:27:11.511537+00
662	193	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/Q9YGJ0.cif	2026-07-05 17:27:11.511537+00
663	194	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/U3FAE1.cif	2026-07-05 17:27:11.511537+00
664	195	ALPHAFOLD	\N	AlphaFold prediction	\N	\N	\N	\N	\N	\N	data/structures/alphafold/U3KRG1.cif	2026-07-05 17:27:11.511537+00
\.


--
-- Name: downloads_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.downloads_id_seq', 1, false);


--
-- Name: families_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.families_id_seq', 11, true);


--
-- Name: go_terms_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.go_terms_id_seq', 1176, true);


--
-- Name: properties_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.properties_id_seq', 195, true);


--
-- Name: protein_similarities_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.protein_similarities_id_seq', 4398, true);


--
-- Name: proteins_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.proteins_id_seq', 195, true);


--
-- Name: references_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.references_id_seq', 1, false);


--
-- Name: species_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.species_id_seq', 68, true);


--
-- Name: structures_id_seq; Type: SEQUENCE SET; Schema: public; Owner: venomscope
--

SELECT pg_catalog.setval('public.structures_id_seq', 664, true);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: downloads downloads_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.downloads
    ADD CONSTRAINT downloads_pkey PRIMARY KEY (id);


--
-- Name: families families_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.families
    ADD CONSTRAINT families_pkey PRIMARY KEY (id);


--
-- Name: go_terms go_terms_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.go_terms
    ADD CONSTRAINT go_terms_pkey PRIMARY KEY (id);


--
-- Name: properties properties_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.properties
    ADD CONSTRAINT properties_pkey PRIMARY KEY (id);


--
-- Name: protein_references protein_references_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.protein_references
    ADD CONSTRAINT protein_references_pkey PRIMARY KEY (protein_id, reference_id);


--
-- Name: protein_similarities protein_similarities_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.protein_similarities
    ADD CONSTRAINT protein_similarities_pkey PRIMARY KEY (id);


--
-- Name: proteins proteins_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.proteins
    ADD CONSTRAINT proteins_pkey PRIMARY KEY (id);


--
-- Name: references references_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public."references"
    ADD CONSTRAINT references_pkey PRIMARY KEY (id);


--
-- Name: species species_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.species
    ADD CONSTRAINT species_pkey PRIMARY KEY (id);


--
-- Name: structures structures_pkey; Type: CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.structures
    ADD CONSTRAINT structures_pkey PRIMARY KEY (id);


--
-- Name: ix_downloads_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_downloads_id ON public.downloads USING btree (id);


--
-- Name: ix_downloads_protein_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_downloads_protein_id ON public.downloads USING btree (protein_id);


--
-- Name: ix_families_code; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE UNIQUE INDEX ix_families_code ON public.families USING btree (code);


--
-- Name: ix_families_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_families_id ON public.families USING btree (id);


--
-- Name: ix_families_name; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE UNIQUE INDEX ix_families_name ON public.families USING btree (name);


--
-- Name: ix_go_terms_go_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_go_terms_go_id ON public.go_terms USING btree (go_id);


--
-- Name: ix_go_terms_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_go_terms_id ON public.go_terms USING btree (id);


--
-- Name: ix_go_terms_protein_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_go_terms_protein_id ON public.go_terms USING btree (protein_id);


--
-- Name: ix_properties_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_properties_id ON public.properties USING btree (id);


--
-- Name: ix_properties_protein_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE UNIQUE INDEX ix_properties_protein_id ON public.properties USING btree (protein_id);


--
-- Name: ix_protein_similarities_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_protein_similarities_id ON public.protein_similarities USING btree (id);


--
-- Name: ix_protein_similarities_protein_a_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_protein_similarities_protein_a_id ON public.protein_similarities USING btree (protein_a_id);


--
-- Name: ix_protein_similarities_protein_b_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_protein_similarities_protein_b_id ON public.protein_similarities USING btree (protein_b_id);


--
-- Name: ix_protein_similarities_sequence_identity; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_protein_similarities_sequence_identity ON public.protein_similarities USING btree (sequence_identity);


--
-- Name: ix_proteins_family_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_proteins_family_id ON public.proteins USING btree (family_id);


--
-- Name: ix_proteins_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_proteins_id ON public.proteins USING btree (id);


--
-- Name: ix_proteins_name; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_proteins_name ON public.proteins USING btree (name);


--
-- Name: ix_proteins_species_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_proteins_species_id ON public.proteins USING btree (species_id);


--
-- Name: ix_proteins_uniprot_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE UNIQUE INDEX ix_proteins_uniprot_id ON public.proteins USING btree (uniprot_id);


--
-- Name: ix_references_doi; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_references_doi ON public."references" USING btree (doi);


--
-- Name: ix_references_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_references_id ON public."references" USING btree (id);


--
-- Name: ix_references_pubmed_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_references_pubmed_id ON public."references" USING btree (pubmed_id);


--
-- Name: ix_species_common_name; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_species_common_name ON public.species USING btree (common_name);


--
-- Name: ix_species_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_species_id ON public.species USING btree (id);


--
-- Name: ix_species_scientific_name; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE UNIQUE INDEX ix_species_scientific_name ON public.species USING btree (scientific_name);


--
-- Name: ix_species_taxonomy_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_species_taxonomy_id ON public.species USING btree (taxonomy_id);


--
-- Name: ix_structures_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_structures_id ON public.structures USING btree (id);


--
-- Name: ix_structures_pdb_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_structures_pdb_id ON public.structures USING btree (pdb_id);


--
-- Name: ix_structures_protein_id; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_structures_protein_id ON public.structures USING btree (protein_id);


--
-- Name: ix_structures_source; Type: INDEX; Schema: public; Owner: venomscope
--

CREATE INDEX ix_structures_source ON public.structures USING btree (source);


--
-- Name: downloads downloads_protein_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.downloads
    ADD CONSTRAINT downloads_protein_id_fkey FOREIGN KEY (protein_id) REFERENCES public.proteins(id);


--
-- Name: go_terms go_terms_protein_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.go_terms
    ADD CONSTRAINT go_terms_protein_id_fkey FOREIGN KEY (protein_id) REFERENCES public.proteins(id);


--
-- Name: properties properties_protein_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.properties
    ADD CONSTRAINT properties_protein_id_fkey FOREIGN KEY (protein_id) REFERENCES public.proteins(id);


--
-- Name: protein_references protein_references_protein_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.protein_references
    ADD CONSTRAINT protein_references_protein_id_fkey FOREIGN KEY (protein_id) REFERENCES public.proteins(id);


--
-- Name: protein_references protein_references_reference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.protein_references
    ADD CONSTRAINT protein_references_reference_id_fkey FOREIGN KEY (reference_id) REFERENCES public."references"(id);


--
-- Name: protein_similarities protein_similarities_protein_a_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.protein_similarities
    ADD CONSTRAINT protein_similarities_protein_a_id_fkey FOREIGN KEY (protein_a_id) REFERENCES public.proteins(id) ON DELETE CASCADE;


--
-- Name: protein_similarities protein_similarities_protein_b_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.protein_similarities
    ADD CONSTRAINT protein_similarities_protein_b_id_fkey FOREIGN KEY (protein_b_id) REFERENCES public.proteins(id) ON DELETE CASCADE;


--
-- Name: proteins proteins_family_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.proteins
    ADD CONSTRAINT proteins_family_id_fkey FOREIGN KEY (family_id) REFERENCES public.families(id);


--
-- Name: proteins proteins_species_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.proteins
    ADD CONSTRAINT proteins_species_id_fkey FOREIGN KEY (species_id) REFERENCES public.species(id);


--
-- Name: structures structures_protein_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: venomscope
--

ALTER TABLE ONLY public.structures
    ADD CONSTRAINT structures_protein_id_fkey FOREIGN KEY (protein_id) REFERENCES public.proteins(id);


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: venomscope
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


--
-- PostgreSQL database dump complete
--

\unrestrict b5AtudtupKyDpoomK7PuChHgtqVfzAvIrKrAdCpXjqZbQOUtmPMvb2G93a7YZqL

