--
-- PostgreSQL database dump
--

\restrict a5fIqThwdbjBvYYqjCpZlH7dNn8VDZ5QRqpZeQdfScuofZltAzPAqu0O2xjTNxq

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

-- Started on 2025-10-26 00:47:56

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
-- TOC entry 6 (class 2615 OID 302787)
-- Name: ctgov; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA ctgov;


ALTER SCHEMA ctgov OWNER TO postgres;

--
-- TOC entry 342 (class 1255 OID 302788)
-- Name: category_insert_function(); Type: FUNCTION; Schema: ctgov; Owner: postgres
--

CREATE FUNCTION ctgov.category_insert_function() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
        BEGIN
          INSERT INTO ctgov_v2.search_results (id, nct_id, name, created_at, updated_at, grouping, study_search_id)

          VALUES (NEW.id, NEW.nct_id, NEW.name, NEW.created_at, NEW.updated_at, NEW.grouping, NEW.study_search_id);
          RETURN NEW;
        END;
        $$;


ALTER FUNCTION ctgov.category_insert_function() OWNER TO postgres;

--
-- TOC entry 343 (class 1255 OID 302789)
-- Name: ids_for_org(character varying); Type: FUNCTION; Schema: ctgov; Owner: postgres
--

CREATE FUNCTION ctgov.ids_for_org(character varying) RETURNS TABLE(nct_id character varying)
    LANGUAGE sql
    AS $_$
      SELECT DISTINCT nct_id FROM responsible_parties WHERE lower(affiliation) like lower($1)
      UNION
      SELECT DISTINCT nct_id FROM facilities WHERE lower(name) like lower($1) or lower(city) like lower($1) or lower(state) like lower($1) or lower(country) like lower($1)
      UNION
      SELECT DISTINCT nct_id FROM sponsors WHERE lower(name) like lower($1)
      UNION
      SELECT DISTINCT nct_id FROM result_contacts WHERE lower(organization) like lower($1)
      ;
      $_$;


ALTER FUNCTION ctgov.ids_for_org(character varying) OWNER TO postgres;

--
-- TOC entry 344 (class 1255 OID 302790)
-- Name: ids_for_term(character varying); Type: FUNCTION; Schema: ctgov; Owner: postgres
--

CREATE FUNCTION ctgov.ids_for_term(character varying) RETURNS TABLE(nct_id character varying)
    LANGUAGE sql
    AS $_$
        SELECT DISTINCT nct_id FROM browse_conditions WHERE downcase_mesh_term like lower($1)
        UNION
        SELECT DISTINCT nct_id FROM browse_interventions WHERE downcase_mesh_term like lower($1)
        UNION
        SELECT DISTINCT nct_id FROM studies WHERE lower(brief_title) like lower($1)
        UNION
        SELECT DISTINCT nct_id FROM keywords WHERE lower(name) like lower($1)
        ;
        $_$;


ALTER FUNCTION ctgov.ids_for_term(character varying) OWNER TO postgres;

--
-- TOC entry 356 (class 1255 OID 302791)
-- Name: study_summaries_for_condition(character varying); Type: FUNCTION; Schema: ctgov; Owner: postgres
--

CREATE FUNCTION ctgov.study_summaries_for_condition(character varying) RETURNS TABLE(nct_id character varying, title text, recruitment character varying, were_results_reported boolean, conditions text, interventions text, gender character varying, age text, phase character varying, enrollment integer, study_type character varying, sponsors text, other_ids text, study_first_submitted_date date, start_date date, completion_month_year character varying, last_update_submitted_date date, verification_month_year character varying, results_first_submitted_date date, acronym character varying, primary_completion_month_year character varying, outcome_measures text, disposition_first_submitted_date date, allocation character varying, intervention_model character varying, observational_model character varying, primary_purpose character varying, time_perspective character varying, masking character varying, masking_description text, intervention_model_description text, subject_masked boolean, caregiver_masked boolean, investigator_masked boolean, outcomes_assessor_masked boolean, number_of_facilities integer)
    LANGUAGE sql
    AS $_$
      SELECT DISTINCT s.nct_id,
          s.brief_title,
          s.overall_status,
          cv.were_results_reported,
          bc.mesh_term,
          i.names as interventions,
          e.gender,
          CASE
            WHEN e.minimum_age = 'N/A' AND e.maximum_age = 'N/A' THEN 'No age restriction'
            WHEN e.minimum_age != 'N/A' AND e.maximum_age = 'N/A' THEN concat(e.minimum_age, ' and older')
            WHEN e.minimum_age = 'N/A' AND e.maximum_age != 'N/A' THEN concat('up to ', e.maximum_age)
            ELSE concat(e.minimum_age, ' to ', e.maximum_age)
          END,
          CASE
            WHEN s.phase='N/A' THEN NULL
            ELSE s.phase
          END,
          s.enrollment,
          s.study_type,
          sp.names as sponsors,
          id.names as id_values,
          s.study_first_submitted_date,
          s.start_date,
          s.completion_month_year,
          s.last_update_submitted_date,
          s.verification_month_year,
          s.results_first_submitted_date,
          s.acronym,
          s.primary_completion_month_year,
          o.names as design_outcomes,
          s.disposition_first_submitted_date,
          d.allocation,
          d.intervention_model,
          d.observational_model,
          d.primary_purpose,
          d.time_perspective,
          d.masking,
          d.masking_description,
          d.intervention_model_description,
          d.subject_masked,
          d.caregiver_masked,
          d.investigator_masked,
          d.outcomes_assessor_masked,
          cv.number_of_facilities
      FROM studies s
        INNER JOIN browse_conditions         bc ON s.nct_id = bc.nct_id and bc.downcase_mesh_term  like lower($1)
        LEFT OUTER JOIN calculated_values    cv ON s.nct_id = cv.nct_id
        LEFT OUTER JOIN all_conditions       c  ON s.nct_id = c.nct_id
        LEFT OUTER JOIN all_interventions    i  ON s.nct_id = i.nct_id
        LEFT OUTER JOIN all_sponsors         sp ON s.nct_id = sp.nct_id
        LEFT OUTER JOIN eligibilities        e  ON s.nct_id = e.nct_id
        LEFT OUTER JOIN all_id_information   id ON s.nct_id = id.nct_id
        LEFT OUTER JOIN all_design_outcomes  o  ON s.nct_id = o.nct_id
        LEFT OUTER JOIN designs              d  ON s.nct_id = d.nct_id
     UNION
      SELECT DISTINCT s.nct_id,
          s.brief_title,
          s.overall_status,
          cv.were_results_reported,
          bc.name,
          i.names as interventions,
          e.gender,
          CASE
            WHEN e.minimum_age = 'N/A' AND e.maximum_age = 'N/A' THEN 'No age restriction'
            WHEN e.minimum_age != 'N/A' AND e.maximum_age = 'N/A' THEN concat(e.minimum_age, ' and older')
            WHEN e.minimum_age = 'N/A' AND e.maximum_age != 'N/A' THEN concat('up to ', e.maximum_age)
            ELSE concat(e.minimum_age, ' to ', e.maximum_age)
          END,
          CASE
            WHEN s.phase='N/A' THEN NULL
            ELSE s.phase
          END,
          s.enrollment,
          s.study_type,
          sp.names as sponsors,
          id.names as id_values,
          s.study_first_submitted_date,
          s.start_date,
          s.completion_month_year,
          s.last_update_submitted_date,
          s.verification_month_year,
          s.results_first_submitted_date,
          s.acronym,
          s.primary_completion_month_year,
          o.names as design_outcomes,
          s.disposition_first_submitted_date,
          d.allocation,
          d.intervention_model,
          d.observational_model,
          d.primary_purpose,
          d.time_perspective,
          d.masking,
          d.masking_description,
          d.intervention_model_description,
          d.subject_masked,
          d.caregiver_masked,
          d.investigator_masked,
          d.outcomes_assessor_masked,
          cv.number_of_facilities
      FROM studies s
        INNER JOIN conditions                bc ON s.nct_id = bc.nct_id and bc.downcase_name like lower($1)
        LEFT OUTER JOIN calculated_values    cv ON s.nct_id = cv.nct_id
        LEFT OUTER JOIN all_conditions       c  ON s.nct_id = c.nct_id
        LEFT OUTER JOIN all_interventions    i  ON s.nct_id = i.nct_id
        LEFT OUTER JOIN all_sponsors         sp ON s.nct_id = sp.nct_id
        LEFT OUTER JOIN eligibilities        e  ON s.nct_id = e.nct_id
        LEFT OUTER JOIN all_id_information   id ON s.nct_id = id.nct_id
        LEFT OUTER JOIN all_design_outcomes  o  ON s.nct_id = o.nct_id
        LEFT OUTER JOIN designs              d  ON s.nct_id = d.nct_id
     UNION
      SELECT DISTINCT s.nct_id,
          s.brief_title,
          s.overall_status,
          cv.were_results_reported,
          k.name,
          i.names as interventions,
          e.gender,
          CASE
            WHEN e.minimum_age = 'N/A' AND e.maximum_age = 'N/A' THEN 'No age restriction'
            WHEN e.minimum_age != 'N/A' AND e.maximum_age = 'N/A' THEN concat(e.minimum_age, ' and older')
            WHEN e.minimum_age = 'N/A' AND e.maximum_age != 'N/A' THEN concat('up to ', e.maximum_age)
            ELSE concat(e.minimum_age, ' to ', e.maximum_age)
          END,
          CASE
            WHEN s.phase='N/A' THEN NULL
            ELSE s.phase
          END,
          s.enrollment,
          s.study_type,
          sp.names as sponsors,
          id.names as id_values,
          s.study_first_submitted_date,
          s.start_date,
          s.completion_month_year,
          s.last_update_submitted_date,
          s.verification_month_year,
          s.results_first_submitted_date,
          s.acronym,
          s.primary_completion_month_year,
          o.names as outcome_measures,
          s.disposition_first_submitted_date,
          d.allocation,
          d.intervention_model,
          d.observational_model,
          d.primary_purpose,
          d.time_perspective,
          d.masking,
          d.masking_description,
          d.intervention_model_description,
          d.subject_masked,
          d.caregiver_masked,
          d.investigator_masked,
          d.outcomes_assessor_masked,
          cv.number_of_facilities
      FROM studies s
        INNER JOIN keywords k ON s.nct_id = k.nct_id and k.downcase_name like lower($1)
        LEFT OUTER JOIN calculated_values   cv ON s.nct_id = cv.nct_id
        LEFT OUTER JOIN all_conditions      c  ON s.nct_id = c.nct_id
        LEFT OUTER JOIN all_interventions   i  ON s.nct_id = i.nct_id
        LEFT OUTER JOIN all_sponsors        sp ON s.nct_id = sp.nct_id
        LEFT OUTER JOIN eligibilities       e  ON s.nct_id = e.nct_id
        LEFT OUTER JOIN all_id_information  id ON s.nct_id = id.nct_id
        LEFT OUTER JOIN all_design_outcomes o  ON s.nct_id = o.nct_id
        LEFT OUTER JOIN designs             d  ON s.nct_id = d.nct_id
        ;
        $_$;


ALTER FUNCTION ctgov.study_summaries_for_condition(character varying) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 218 (class 1259 OID 302792)
-- Name: browse_conditions; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.browse_conditions (
    id integer NOT NULL,
    nct_id character varying,
    mesh_term character varying,
    downcase_mesh_term character varying,
    mesh_type character varying
);


ALTER TABLE ctgov.browse_conditions OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 302797)
-- Name: all_browse_conditions; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_browse_conditions AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT mesh_term), '|'::text) AS names
   FROM ctgov.browse_conditions
  GROUP BY nct_id;


ALTER VIEW ctgov.all_browse_conditions OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 302801)
-- Name: browse_interventions; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.browse_interventions (
    id integer NOT NULL,
    nct_id character varying,
    mesh_term character varying,
    downcase_mesh_term character varying,
    mesh_type character varying
);


ALTER TABLE ctgov.browse_interventions OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 302806)
-- Name: all_browse_interventions; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_browse_interventions AS
 SELECT nct_id,
    array_to_string(array_agg(mesh_term), '|'::text) AS names
   FROM ctgov.browse_interventions
  GROUP BY nct_id;


ALTER VIEW ctgov.all_browse_interventions OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 302810)
-- Name: facilities; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.facilities (
    id integer NOT NULL,
    nct_id character varying,
    status character varying,
    name character varying,
    city character varying,
    state character varying,
    zip character varying,
    country character varying,
    latitude numeric(10,6),
    longitude numeric(10,6)
);


ALTER TABLE ctgov.facilities OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 302815)
-- Name: all_cities; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_cities AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT city), '|'::text) AS names
   FROM ctgov.facilities
  GROUP BY nct_id;


ALTER VIEW ctgov.all_cities OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 302819)
-- Name: conditions; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.conditions (
    id integer NOT NULL,
    nct_id character varying,
    name character varying,
    downcase_name character varying
);


ALTER TABLE ctgov.conditions OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 302824)
-- Name: all_conditions; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_conditions AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT name), '|'::text) AS names
   FROM ctgov.conditions
  GROUP BY nct_id;


ALTER VIEW ctgov.all_conditions OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 302828)
-- Name: countries; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.countries (
    id integer NOT NULL,
    nct_id character varying,
    name character varying,
    removed boolean
);


ALTER TABLE ctgov.countries OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 302833)
-- Name: all_countries; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_countries AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT name), '|'::text) AS names
   FROM ctgov.countries
  WHERE (removed IS NOT TRUE)
  GROUP BY nct_id;


ALTER VIEW ctgov.all_countries OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 302837)
-- Name: design_outcomes; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.design_outcomes (
    id integer NOT NULL,
    nct_id character varying,
    outcome_type character varying,
    measure text,
    time_frame text,
    population character varying,
    description text
);


ALTER TABLE ctgov.design_outcomes OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 302842)
-- Name: all_design_outcomes; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_design_outcomes AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT measure), '|'::text) AS names
   FROM ctgov.design_outcomes
  GROUP BY nct_id;


ALTER VIEW ctgov.all_design_outcomes OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 302846)
-- Name: all_facilities; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_facilities AS
 SELECT nct_id,
    array_to_string(array_agg(name), '|'::text) AS names
   FROM ctgov.facilities
  GROUP BY nct_id;


ALTER VIEW ctgov.all_facilities OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 302850)
-- Name: design_groups; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.design_groups (
    id integer NOT NULL,
    nct_id character varying,
    group_type character varying,
    title character varying,
    description text
);


ALTER TABLE ctgov.design_groups OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 302855)
-- Name: all_group_types; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_group_types AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT group_type), '|'::text) AS names
   FROM ctgov.design_groups
  GROUP BY nct_id;


ALTER VIEW ctgov.all_group_types OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 302859)
-- Name: id_information; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.id_information (
    id integer NOT NULL,
    nct_id character varying,
    id_source character varying,
    id_value character varying,
    id_type character varying,
    id_type_description character varying,
    id_link character varying
);


ALTER TABLE ctgov.id_information OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 302864)
-- Name: all_id_information; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_id_information AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT id_value), '|'::text) AS names
   FROM ctgov.id_information
  GROUP BY nct_id;


ALTER VIEW ctgov.all_id_information OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 302868)
-- Name: interventions; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.interventions (
    id integer NOT NULL,
    nct_id character varying,
    intervention_type character varying,
    name character varying,
    description text
);


ALTER TABLE ctgov.interventions OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 302873)
-- Name: all_intervention_types; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_intervention_types AS
 SELECT nct_id,
    array_to_string(array_agg(intervention_type), '|'::text) AS names
   FROM ctgov.interventions
  GROUP BY nct_id;


ALTER VIEW ctgov.all_intervention_types OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 302877)
-- Name: all_interventions; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_interventions AS
 SELECT nct_id,
    array_to_string(array_agg(name), '|'::text) AS names
   FROM ctgov.interventions
  GROUP BY nct_id;


ALTER VIEW ctgov.all_interventions OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 302881)
-- Name: keywords; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.keywords (
    id integer NOT NULL,
    nct_id character varying,
    name character varying,
    downcase_name character varying
);


ALTER TABLE ctgov.keywords OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 302886)
-- Name: all_keywords; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_keywords AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT name), '|'::text) AS names
   FROM ctgov.keywords
  GROUP BY nct_id;


ALTER VIEW ctgov.all_keywords OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 302890)
-- Name: overall_officials; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.overall_officials (
    id integer NOT NULL,
    nct_id character varying,
    role character varying,
    name character varying,
    affiliation character varying
);


ALTER TABLE ctgov.overall_officials OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 302895)
-- Name: all_overall_official_affiliations; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_overall_official_affiliations AS
 SELECT nct_id,
    array_to_string(array_agg(affiliation), '|'::text) AS names
   FROM ctgov.overall_officials
  GROUP BY nct_id;


ALTER VIEW ctgov.all_overall_official_affiliations OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 302899)
-- Name: all_overall_officials; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_overall_officials AS
 SELECT nct_id,
    array_to_string(array_agg(name), '|'::text) AS names
   FROM ctgov.overall_officials
  GROUP BY nct_id;


ALTER VIEW ctgov.all_overall_officials OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 302903)
-- Name: all_primary_outcome_measures; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_primary_outcome_measures AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT measure), '|'::text) AS names
   FROM ctgov.design_outcomes
  WHERE ((outcome_type)::text = 'primary'::text)
  GROUP BY nct_id;


ALTER VIEW ctgov.all_primary_outcome_measures OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 302907)
-- Name: all_secondary_outcome_measures; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_secondary_outcome_measures AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT measure), '|'::text) AS names
   FROM ctgov.design_outcomes
  WHERE ((outcome_type)::text = 'secondary'::text)
  GROUP BY nct_id;


ALTER VIEW ctgov.all_secondary_outcome_measures OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 302911)
-- Name: sponsors; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.sponsors (
    id integer NOT NULL,
    nct_id character varying,
    agency_class character varying,
    lead_or_collaborator character varying,
    name character varying
);


ALTER TABLE ctgov.sponsors OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 302916)
-- Name: all_sponsors; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_sponsors AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT name), '|'::text) AS names
   FROM ctgov.sponsors
  GROUP BY nct_id;


ALTER VIEW ctgov.all_sponsors OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 302920)
-- Name: all_states; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.all_states AS
 SELECT nct_id,
    array_to_string(array_agg(DISTINCT state), '|'::text) AS names
   FROM ctgov.facilities
  GROUP BY nct_id;


ALTER VIEW ctgov.all_states OWNER TO postgres;

--
-- TOC entry 248 (class 1259 OID 302924)
-- Name: baseline_counts; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.baseline_counts (
    id integer NOT NULL,
    nct_id character varying,
    result_group_id integer,
    ctgov_group_code character varying,
    units character varying,
    scope character varying,
    count integer
);


ALTER TABLE ctgov.baseline_counts OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 302929)
-- Name: baseline_counts_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.baseline_counts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.baseline_counts_id_seq OWNER TO postgres;

--
-- TOC entry 5606 (class 0 OID 0)
-- Dependencies: 249
-- Name: baseline_counts_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.baseline_counts_id_seq OWNED BY ctgov.baseline_counts.id;


--
-- TOC entry 250 (class 1259 OID 302930)
-- Name: baseline_measurements; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.baseline_measurements (
    id integer NOT NULL,
    nct_id character varying,
    result_group_id integer,
    ctgov_group_code character varying,
    classification character varying,
    category character varying,
    title character varying,
    description text,
    units character varying,
    param_type character varying,
    param_value character varying,
    param_value_num numeric,
    dispersion_type character varying,
    dispersion_value character varying,
    dispersion_value_num numeric,
    dispersion_lower_limit numeric,
    dispersion_upper_limit numeric,
    explanation_of_na character varying,
    number_analyzed integer,
    number_analyzed_units character varying,
    population_description character varying,
    calculate_percentage character varying
);


ALTER TABLE ctgov.baseline_measurements OWNER TO postgres;

--
-- TOC entry 251 (class 1259 OID 302935)
-- Name: baseline_measurements_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.baseline_measurements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.baseline_measurements_id_seq OWNER TO postgres;

--
-- TOC entry 5607 (class 0 OID 0)
-- Dependencies: 251
-- Name: baseline_measurements_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.baseline_measurements_id_seq OWNED BY ctgov.baseline_measurements.id;


--
-- TOC entry 252 (class 1259 OID 302936)
-- Name: brief_summaries; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.brief_summaries (
    id integer NOT NULL,
    nct_id character varying,
    description text
);


ALTER TABLE ctgov.brief_summaries OWNER TO postgres;

--
-- TOC entry 253 (class 1259 OID 302941)
-- Name: brief_summaries_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.brief_summaries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.brief_summaries_id_seq OWNER TO postgres;

--
-- TOC entry 5608 (class 0 OID 0)
-- Dependencies: 253
-- Name: brief_summaries_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.brief_summaries_id_seq OWNED BY ctgov.brief_summaries.id;


--
-- TOC entry 254 (class 1259 OID 302942)
-- Name: browse_conditions_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.browse_conditions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.browse_conditions_id_seq OWNER TO postgres;

--
-- TOC entry 5609 (class 0 OID 0)
-- Dependencies: 254
-- Name: browse_conditions_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.browse_conditions_id_seq OWNED BY ctgov.browse_conditions.id;


--
-- TOC entry 255 (class 1259 OID 302943)
-- Name: browse_interventions_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.browse_interventions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.browse_interventions_id_seq OWNER TO postgres;

--
-- TOC entry 5610 (class 0 OID 0)
-- Dependencies: 255
-- Name: browse_interventions_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.browse_interventions_id_seq OWNED BY ctgov.browse_interventions.id;


--
-- TOC entry 256 (class 1259 OID 302944)
-- Name: calculated_values; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.calculated_values (
    id integer NOT NULL,
    nct_id character varying,
    number_of_facilities integer,
    number_of_nsae_subjects integer,
    number_of_sae_subjects integer,
    registered_in_calendar_year integer,
    nlm_download_date date,
    actual_duration integer,
    were_results_reported boolean DEFAULT false,
    months_to_report_results integer,
    has_us_facility boolean,
    has_single_facility boolean DEFAULT false,
    minimum_age_num integer,
    maximum_age_num integer,
    minimum_age_unit character varying,
    maximum_age_unit character varying,
    number_of_primary_outcomes_to_measure integer,
    number_of_secondary_outcomes_to_measure integer,
    number_of_other_outcomes_to_measure integer
);


ALTER TABLE ctgov.calculated_values OWNER TO postgres;

--
-- TOC entry 257 (class 1259 OID 302951)
-- Name: calculated_values_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.calculated_values_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.calculated_values_id_seq OWNER TO postgres;

--
-- TOC entry 5611 (class 0 OID 0)
-- Dependencies: 257
-- Name: calculated_values_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.calculated_values_id_seq OWNED BY ctgov.calculated_values.id;


--
-- TOC entry 258 (class 1259 OID 302952)
-- Name: search_results; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.search_results (
    id integer NOT NULL,
    nct_id character varying NOT NULL,
    name character varying NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    "grouping" character varying DEFAULT ''::character varying NOT NULL,
    study_search_id integer
);


ALTER TABLE ctgov.search_results OWNER TO postgres;

--
-- TOC entry 259 (class 1259 OID 302958)
-- Name: categories; Type: VIEW; Schema: ctgov; Owner: postgres
--

CREATE VIEW ctgov.categories AS
 SELECT id,
    nct_id,
    name,
    created_at,
    updated_at,
    "grouping",
    study_search_id
   FROM ctgov.search_results;


ALTER VIEW ctgov.categories OWNER TO postgres;

--
-- TOC entry 260 (class 1259 OID 302962)
-- Name: categories_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.categories_id_seq OWNER TO postgres;

--
-- TOC entry 261 (class 1259 OID 302963)
-- Name: central_contacts; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.central_contacts (
    id integer NOT NULL,
    nct_id character varying,
    contact_type character varying,
    name character varying,
    phone character varying,
    email character varying,
    phone_extension character varying,
    role character varying
);


ALTER TABLE ctgov.central_contacts OWNER TO postgres;

--
-- TOC entry 262 (class 1259 OID 302968)
-- Name: central_contacts_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.central_contacts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.central_contacts_id_seq OWNER TO postgres;

--
-- TOC entry 5612 (class 0 OID 0)
-- Dependencies: 262
-- Name: central_contacts_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.central_contacts_id_seq OWNED BY ctgov.central_contacts.id;


--
-- TOC entry 263 (class 1259 OID 302969)
-- Name: conditions_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.conditions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.conditions_id_seq OWNER TO postgres;

--
-- TOC entry 5613 (class 0 OID 0)
-- Dependencies: 263
-- Name: conditions_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.conditions_id_seq OWNED BY ctgov.conditions.id;


--
-- TOC entry 264 (class 1259 OID 302970)
-- Name: countries_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.countries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.countries_id_seq OWNER TO postgres;

--
-- TOC entry 5614 (class 0 OID 0)
-- Dependencies: 264
-- Name: countries_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.countries_id_seq OWNED BY ctgov.countries.id;


--
-- TOC entry 265 (class 1259 OID 302971)
-- Name: design_group_interventions; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.design_group_interventions (
    id integer NOT NULL,
    nct_id character varying,
    design_group_id integer,
    intervention_id integer
);


ALTER TABLE ctgov.design_group_interventions OWNER TO postgres;

--
-- TOC entry 266 (class 1259 OID 302976)
-- Name: design_group_interventions_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.design_group_interventions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.design_group_interventions_id_seq OWNER TO postgres;

--
-- TOC entry 5615 (class 0 OID 0)
-- Dependencies: 266
-- Name: design_group_interventions_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.design_group_interventions_id_seq OWNED BY ctgov.design_group_interventions.id;


--
-- TOC entry 267 (class 1259 OID 302977)
-- Name: design_groups_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.design_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.design_groups_id_seq OWNER TO postgres;

--
-- TOC entry 5616 (class 0 OID 0)
-- Dependencies: 267
-- Name: design_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.design_groups_id_seq OWNED BY ctgov.design_groups.id;


--
-- TOC entry 268 (class 1259 OID 302978)
-- Name: design_outcomes_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.design_outcomes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.design_outcomes_id_seq OWNER TO postgres;

--
-- TOC entry 5617 (class 0 OID 0)
-- Dependencies: 268
-- Name: design_outcomes_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.design_outcomes_id_seq OWNED BY ctgov.design_outcomes.id;


--
-- TOC entry 269 (class 1259 OID 302979)
-- Name: designs; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.designs (
    id integer NOT NULL,
    nct_id character varying,
    allocation character varying,
    intervention_model character varying,
    observational_model character varying,
    primary_purpose character varying,
    time_perspective character varying,
    masking character varying,
    masking_description text,
    intervention_model_description text,
    subject_masked boolean,
    caregiver_masked boolean,
    investigator_masked boolean,
    outcomes_assessor_masked boolean
);


ALTER TABLE ctgov.designs OWNER TO postgres;

--
-- TOC entry 270 (class 1259 OID 302984)
-- Name: designs_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.designs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.designs_id_seq OWNER TO postgres;

--
-- TOC entry 5618 (class 0 OID 0)
-- Dependencies: 270
-- Name: designs_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.designs_id_seq OWNED BY ctgov.designs.id;


--
-- TOC entry 271 (class 1259 OID 302985)
-- Name: detailed_descriptions; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.detailed_descriptions (
    id integer NOT NULL,
    nct_id character varying,
    description text
);


ALTER TABLE ctgov.detailed_descriptions OWNER TO postgres;

--
-- TOC entry 272 (class 1259 OID 302990)
-- Name: detailed_descriptions_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.detailed_descriptions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.detailed_descriptions_id_seq OWNER TO postgres;

--
-- TOC entry 5619 (class 0 OID 0)
-- Dependencies: 272
-- Name: detailed_descriptions_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.detailed_descriptions_id_seq OWNED BY ctgov.detailed_descriptions.id;


--
-- TOC entry 273 (class 1259 OID 302991)
-- Name: documents; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.documents (
    id integer NOT NULL,
    nct_id character varying,
    document_id character varying,
    document_type character varying,
    url character varying,
    comment text
);


ALTER TABLE ctgov.documents OWNER TO postgres;

--
-- TOC entry 274 (class 1259 OID 302996)
-- Name: documents_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.documents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.documents_id_seq OWNER TO postgres;

--
-- TOC entry 5620 (class 0 OID 0)
-- Dependencies: 274
-- Name: documents_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.documents_id_seq OWNED BY ctgov.documents.id;


--
-- TOC entry 275 (class 1259 OID 302997)
-- Name: drop_withdrawals; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.drop_withdrawals (
    id integer NOT NULL,
    nct_id character varying,
    result_group_id integer,
    ctgov_group_code character varying,
    period character varying,
    reason character varying,
    count integer,
    drop_withdraw_comment character varying,
    reason_comment character varying,
    count_units integer
);


ALTER TABLE ctgov.drop_withdrawals OWNER TO postgres;

--
-- TOC entry 276 (class 1259 OID 303002)
-- Name: drop_withdrawals_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.drop_withdrawals_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.drop_withdrawals_id_seq OWNER TO postgres;

--
-- TOC entry 5621 (class 0 OID 0)
-- Dependencies: 276
-- Name: drop_withdrawals_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.drop_withdrawals_id_seq OWNED BY ctgov.drop_withdrawals.id;


--
-- TOC entry 277 (class 1259 OID 303003)
-- Name: eligibilities; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.eligibilities (
    id integer NOT NULL,
    nct_id character varying,
    sampling_method character varying,
    gender character varying,
    minimum_age character varying,
    maximum_age character varying,
    healthy_volunteers boolean,
    population text,
    criteria text,
    gender_description text,
    gender_based boolean,
    adult boolean,
    child boolean,
    older_adult boolean
);


ALTER TABLE ctgov.eligibilities OWNER TO postgres;

--
-- TOC entry 278 (class 1259 OID 303008)
-- Name: eligibilities_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.eligibilities_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.eligibilities_id_seq OWNER TO postgres;

--
-- TOC entry 5622 (class 0 OID 0)
-- Dependencies: 278
-- Name: eligibilities_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.eligibilities_id_seq OWNED BY ctgov.eligibilities.id;


--
-- TOC entry 279 (class 1259 OID 303009)
-- Name: facilities_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.facilities_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.facilities_id_seq OWNER TO postgres;

--
-- TOC entry 5623 (class 0 OID 0)
-- Dependencies: 279
-- Name: facilities_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.facilities_id_seq OWNED BY ctgov.facilities.id;


--
-- TOC entry 280 (class 1259 OID 303010)
-- Name: facility_contacts; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.facility_contacts (
    id integer NOT NULL,
    nct_id character varying,
    facility_id integer,
    contact_type character varying,
    name character varying,
    email character varying,
    phone character varying,
    phone_extension character varying
);


ALTER TABLE ctgov.facility_contacts OWNER TO postgres;

--
-- TOC entry 281 (class 1259 OID 303015)
-- Name: facility_contacts_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.facility_contacts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.facility_contacts_id_seq OWNER TO postgres;

--
-- TOC entry 5624 (class 0 OID 0)
-- Dependencies: 281
-- Name: facility_contacts_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.facility_contacts_id_seq OWNED BY ctgov.facility_contacts.id;


--
-- TOC entry 282 (class 1259 OID 303016)
-- Name: facility_investigators; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.facility_investigators (
    id integer NOT NULL,
    nct_id character varying,
    facility_id integer,
    role character varying,
    name character varying
);


ALTER TABLE ctgov.facility_investigators OWNER TO postgres;

--
-- TOC entry 283 (class 1259 OID 303021)
-- Name: facility_investigators_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.facility_investigators_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.facility_investigators_id_seq OWNER TO postgres;

--
-- TOC entry 5625 (class 0 OID 0)
-- Dependencies: 283
-- Name: facility_investigators_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.facility_investigators_id_seq OWNED BY ctgov.facility_investigators.id;


--
-- TOC entry 284 (class 1259 OID 303022)
-- Name: id_information_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.id_information_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.id_information_id_seq OWNER TO postgres;

--
-- TOC entry 5626 (class 0 OID 0)
-- Dependencies: 284
-- Name: id_information_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.id_information_id_seq OWNED BY ctgov.id_information.id;


--
-- TOC entry 285 (class 1259 OID 303023)
-- Name: intervention_other_names; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.intervention_other_names (
    id integer NOT NULL,
    nct_id character varying,
    intervention_id integer,
    name character varying
);


ALTER TABLE ctgov.intervention_other_names OWNER TO postgres;

--
-- TOC entry 286 (class 1259 OID 303028)
-- Name: intervention_other_names_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.intervention_other_names_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.intervention_other_names_id_seq OWNER TO postgres;

--
-- TOC entry 5627 (class 0 OID 0)
-- Dependencies: 286
-- Name: intervention_other_names_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.intervention_other_names_id_seq OWNED BY ctgov.intervention_other_names.id;


--
-- TOC entry 287 (class 1259 OID 303029)
-- Name: interventions_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.interventions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.interventions_id_seq OWNER TO postgres;

--
-- TOC entry 5628 (class 0 OID 0)
-- Dependencies: 287
-- Name: interventions_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.interventions_id_seq OWNED BY ctgov.interventions.id;


--
-- TOC entry 288 (class 1259 OID 303030)
-- Name: ipd_information_types; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.ipd_information_types (
    id integer NOT NULL,
    nct_id character varying,
    name character varying
);


ALTER TABLE ctgov.ipd_information_types OWNER TO postgres;

--
-- TOC entry 289 (class 1259 OID 303035)
-- Name: ipd_information_types_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.ipd_information_types_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.ipd_information_types_id_seq OWNER TO postgres;

--
-- TOC entry 5629 (class 0 OID 0)
-- Dependencies: 289
-- Name: ipd_information_types_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.ipd_information_types_id_seq OWNED BY ctgov.ipd_information_types.id;


--
-- TOC entry 290 (class 1259 OID 303036)
-- Name: keywords_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.keywords_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.keywords_id_seq OWNER TO postgres;

--
-- TOC entry 5630 (class 0 OID 0)
-- Dependencies: 290
-- Name: keywords_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.keywords_id_seq OWNED BY ctgov.keywords.id;


--
-- TOC entry 291 (class 1259 OID 303037)
-- Name: links; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.links (
    id integer NOT NULL,
    nct_id character varying,
    url character varying,
    description text
);


ALTER TABLE ctgov.links OWNER TO postgres;

--
-- TOC entry 292 (class 1259 OID 303042)
-- Name: links_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.links_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.links_id_seq OWNER TO postgres;

--
-- TOC entry 5631 (class 0 OID 0)
-- Dependencies: 292
-- Name: links_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.links_id_seq OWNED BY ctgov.links.id;


--
-- TOC entry 293 (class 1259 OID 303043)
-- Name: mesh_headings; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.mesh_headings (
    id integer NOT NULL,
    qualifier character varying,
    heading character varying,
    subcategory character varying
);


ALTER TABLE ctgov.mesh_headings OWNER TO postgres;

--
-- TOC entry 294 (class 1259 OID 303048)
-- Name: mesh_headings_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.mesh_headings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.mesh_headings_id_seq OWNER TO postgres;

--
-- TOC entry 5632 (class 0 OID 0)
-- Dependencies: 294
-- Name: mesh_headings_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.mesh_headings_id_seq OWNED BY ctgov.mesh_headings.id;


--
-- TOC entry 295 (class 1259 OID 303049)
-- Name: mesh_terms; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.mesh_terms (
    id integer NOT NULL,
    qualifier character varying,
    tree_number character varying,
    description character varying,
    mesh_term character varying,
    downcase_mesh_term character varying
);


ALTER TABLE ctgov.mesh_terms OWNER TO postgres;

--
-- TOC entry 296 (class 1259 OID 303054)
-- Name: mesh_terms_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.mesh_terms_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.mesh_terms_id_seq OWNER TO postgres;

--
-- TOC entry 5633 (class 0 OID 0)
-- Dependencies: 296
-- Name: mesh_terms_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.mesh_terms_id_seq OWNED BY ctgov.mesh_terms.id;


--
-- TOC entry 297 (class 1259 OID 303055)
-- Name: milestones; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.milestones (
    id integer NOT NULL,
    nct_id character varying,
    result_group_id integer,
    ctgov_group_code character varying,
    title character varying,
    period character varying,
    description text,
    count integer,
    milestone_description character varying,
    count_units character varying
);


ALTER TABLE ctgov.milestones OWNER TO postgres;

--
-- TOC entry 298 (class 1259 OID 303060)
-- Name: milestones_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.milestones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.milestones_id_seq OWNER TO postgres;

--
-- TOC entry 5634 (class 0 OID 0)
-- Dependencies: 298
-- Name: milestones_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.milestones_id_seq OWNED BY ctgov.milestones.id;


--
-- TOC entry 299 (class 1259 OID 303061)
-- Name: outcome_analyses; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.outcome_analyses (
    id integer NOT NULL,
    nct_id character varying,
    outcome_id integer,
    non_inferiority_type character varying,
    non_inferiority_description text,
    param_type character varying,
    param_value numeric,
    dispersion_type character varying,
    dispersion_value numeric,
    p_value_modifier character varying,
    p_value double precision,
    ci_n_sides character varying,
    ci_percent numeric,
    ci_lower_limit numeric,
    ci_upper_limit numeric,
    ci_upper_limit_na_comment character varying,
    p_value_description character varying,
    method character varying,
    method_description text,
    estimate_description text,
    groups_description text,
    other_analysis_description text,
    ci_upper_limit_raw character varying,
    ci_lower_limit_raw character varying,
    p_value_raw character varying
);


ALTER TABLE ctgov.outcome_analyses OWNER TO postgres;

--
-- TOC entry 300 (class 1259 OID 303066)
-- Name: outcome_analyses_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.outcome_analyses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.outcome_analyses_id_seq OWNER TO postgres;

--
-- TOC entry 5635 (class 0 OID 0)
-- Dependencies: 300
-- Name: outcome_analyses_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.outcome_analyses_id_seq OWNED BY ctgov.outcome_analyses.id;


--
-- TOC entry 301 (class 1259 OID 303067)
-- Name: outcome_analysis_groups; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.outcome_analysis_groups (
    id integer NOT NULL,
    nct_id character varying,
    outcome_analysis_id integer,
    result_group_id integer,
    ctgov_group_code character varying
);


ALTER TABLE ctgov.outcome_analysis_groups OWNER TO postgres;

--
-- TOC entry 302 (class 1259 OID 303072)
-- Name: outcome_analysis_groups_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.outcome_analysis_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.outcome_analysis_groups_id_seq OWNER TO postgres;

--
-- TOC entry 5636 (class 0 OID 0)
-- Dependencies: 302
-- Name: outcome_analysis_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.outcome_analysis_groups_id_seq OWNED BY ctgov.outcome_analysis_groups.id;


--
-- TOC entry 303 (class 1259 OID 303073)
-- Name: outcome_counts; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.outcome_counts (
    id integer NOT NULL,
    nct_id character varying,
    outcome_id integer,
    result_group_id integer,
    ctgov_group_code character varying,
    scope character varying,
    units character varying,
    count integer
);


ALTER TABLE ctgov.outcome_counts OWNER TO postgres;

--
-- TOC entry 304 (class 1259 OID 303078)
-- Name: outcome_counts_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.outcome_counts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.outcome_counts_id_seq OWNER TO postgres;

--
-- TOC entry 5637 (class 0 OID 0)
-- Dependencies: 304
-- Name: outcome_counts_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.outcome_counts_id_seq OWNED BY ctgov.outcome_counts.id;


--
-- TOC entry 305 (class 1259 OID 303079)
-- Name: outcome_measurements; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.outcome_measurements (
    id integer NOT NULL,
    nct_id character varying,
    outcome_id integer,
    result_group_id integer,
    ctgov_group_code character varying,
    classification character varying,
    category character varying,
    title character varying,
    description text,
    units character varying,
    param_type character varying,
    param_value character varying,
    param_value_num numeric,
    dispersion_type character varying,
    dispersion_value character varying,
    dispersion_value_num numeric,
    dispersion_lower_limit numeric,
    dispersion_upper_limit numeric,
    explanation_of_na text,
    dispersion_upper_limit_raw character varying,
    dispersion_lower_limit_raw character varying
);


ALTER TABLE ctgov.outcome_measurements OWNER TO postgres;

--
-- TOC entry 306 (class 1259 OID 303084)
-- Name: outcome_measurements_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.outcome_measurements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.outcome_measurements_id_seq OWNER TO postgres;

--
-- TOC entry 5638 (class 0 OID 0)
-- Dependencies: 306
-- Name: outcome_measurements_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.outcome_measurements_id_seq OWNED BY ctgov.outcome_measurements.id;


--
-- TOC entry 307 (class 1259 OID 303085)
-- Name: outcomes; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.outcomes (
    id integer NOT NULL,
    nct_id character varying,
    outcome_type character varying,
    title text,
    description text,
    time_frame text,
    population text,
    anticipated_posting_date date,
    anticipated_posting_month_year character varying,
    units character varying,
    units_analyzed character varying,
    dispersion_type character varying,
    param_type character varying
);


ALTER TABLE ctgov.outcomes OWNER TO postgres;

--
-- TOC entry 308 (class 1259 OID 303090)
-- Name: outcomes_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.outcomes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.outcomes_id_seq OWNER TO postgres;

--
-- TOC entry 5639 (class 0 OID 0)
-- Dependencies: 308
-- Name: outcomes_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.outcomes_id_seq OWNED BY ctgov.outcomes.id;


--
-- TOC entry 309 (class 1259 OID 303091)
-- Name: overall_officials_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.overall_officials_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.overall_officials_id_seq OWNER TO postgres;

--
-- TOC entry 5640 (class 0 OID 0)
-- Dependencies: 309
-- Name: overall_officials_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.overall_officials_id_seq OWNED BY ctgov.overall_officials.id;


--
-- TOC entry 310 (class 1259 OID 303092)
-- Name: participant_flows; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.participant_flows (
    id integer NOT NULL,
    nct_id character varying,
    recruitment_details text,
    pre_assignment_details text,
    units_analyzed character varying
);


ALTER TABLE ctgov.participant_flows OWNER TO postgres;

--
-- TOC entry 311 (class 1259 OID 303097)
-- Name: participant_flows_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.participant_flows_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.participant_flows_id_seq OWNER TO postgres;

--
-- TOC entry 5641 (class 0 OID 0)
-- Dependencies: 311
-- Name: participant_flows_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.participant_flows_id_seq OWNED BY ctgov.participant_flows.id;


--
-- TOC entry 312 (class 1259 OID 303098)
-- Name: pending_results; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.pending_results (
    id integer NOT NULL,
    nct_id character varying,
    event character varying,
    event_date_description character varying,
    event_date date
);


ALTER TABLE ctgov.pending_results OWNER TO postgres;

--
-- TOC entry 313 (class 1259 OID 303103)
-- Name: pending_results_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.pending_results_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.pending_results_id_seq OWNER TO postgres;

--
-- TOC entry 5642 (class 0 OID 0)
-- Dependencies: 313
-- Name: pending_results_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.pending_results_id_seq OWNED BY ctgov.pending_results.id;


--
-- TOC entry 314 (class 1259 OID 303104)
-- Name: provided_documents; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.provided_documents (
    id integer NOT NULL,
    nct_id character varying,
    document_type character varying,
    has_protocol boolean,
    has_icf boolean,
    has_sap boolean,
    document_date date,
    url character varying
);


ALTER TABLE ctgov.provided_documents OWNER TO postgres;

--
-- TOC entry 315 (class 1259 OID 303109)
-- Name: provided_documents_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.provided_documents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.provided_documents_id_seq OWNER TO postgres;

--
-- TOC entry 5643 (class 0 OID 0)
-- Dependencies: 315
-- Name: provided_documents_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.provided_documents_id_seq OWNED BY ctgov.provided_documents.id;


--
-- TOC entry 316 (class 1259 OID 303110)
-- Name: reported_event_totals; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.reported_event_totals (
    id integer NOT NULL,
    nct_id character varying NOT NULL,
    ctgov_group_code character varying NOT NULL,
    event_type character varying,
    classification character varying NOT NULL,
    subjects_affected integer,
    subjects_at_risk integer,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE ctgov.reported_event_totals OWNER TO postgres;

--
-- TOC entry 317 (class 1259 OID 303115)
-- Name: reported_event_totals_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.reported_event_totals_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.reported_event_totals_id_seq OWNER TO postgres;

--
-- TOC entry 5644 (class 0 OID 0)
-- Dependencies: 317
-- Name: reported_event_totals_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.reported_event_totals_id_seq OWNED BY ctgov.reported_event_totals.id;


--
-- TOC entry 318 (class 1259 OID 303116)
-- Name: reported_events; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.reported_events (
    id integer NOT NULL,
    nct_id character varying,
    result_group_id integer,
    ctgov_group_code character varying,
    time_frame text,
    event_type character varying,
    default_vocab character varying,
    default_assessment character varying,
    subjects_affected integer,
    subjects_at_risk integer,
    description text,
    event_count integer,
    organ_system character varying,
    adverse_event_term character varying,
    frequency_threshold integer,
    vocab character varying,
    assessment character varying
);


ALTER TABLE ctgov.reported_events OWNER TO postgres;

--
-- TOC entry 319 (class 1259 OID 303121)
-- Name: reported_events_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.reported_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.reported_events_id_seq OWNER TO postgres;

--
-- TOC entry 5645 (class 0 OID 0)
-- Dependencies: 319
-- Name: reported_events_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.reported_events_id_seq OWNED BY ctgov.reported_events.id;


--
-- TOC entry 320 (class 1259 OID 303122)
-- Name: responsible_parties; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.responsible_parties (
    id integer NOT NULL,
    nct_id character varying,
    responsible_party_type character varying,
    name character varying,
    title character varying,
    organization character varying,
    affiliation text,
    old_name_title character varying
);


ALTER TABLE ctgov.responsible_parties OWNER TO postgres;

--
-- TOC entry 321 (class 1259 OID 303127)
-- Name: responsible_parties_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.responsible_parties_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.responsible_parties_id_seq OWNER TO postgres;

--
-- TOC entry 5646 (class 0 OID 0)
-- Dependencies: 321
-- Name: responsible_parties_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.responsible_parties_id_seq OWNED BY ctgov.responsible_parties.id;


--
-- TOC entry 322 (class 1259 OID 303128)
-- Name: result_agreements; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.result_agreements (
    id integer NOT NULL,
    nct_id character varying,
    pi_employee boolean,
    agreement text,
    restriction_type character varying,
    other_details text,
    restrictive_agreement boolean
);


ALTER TABLE ctgov.result_agreements OWNER TO postgres;

--
-- TOC entry 323 (class 1259 OID 303133)
-- Name: result_agreements_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.result_agreements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.result_agreements_id_seq OWNER TO postgres;

--
-- TOC entry 5647 (class 0 OID 0)
-- Dependencies: 323
-- Name: result_agreements_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.result_agreements_id_seq OWNED BY ctgov.result_agreements.id;


--
-- TOC entry 324 (class 1259 OID 303134)
-- Name: result_contacts; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.result_contacts (
    id integer NOT NULL,
    nct_id character varying,
    organization character varying,
    name character varying,
    phone character varying,
    email character varying,
    extension character varying
);


ALTER TABLE ctgov.result_contacts OWNER TO postgres;

--
-- TOC entry 325 (class 1259 OID 303139)
-- Name: result_contacts_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.result_contacts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.result_contacts_id_seq OWNER TO postgres;

--
-- TOC entry 5648 (class 0 OID 0)
-- Dependencies: 325
-- Name: result_contacts_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.result_contacts_id_seq OWNED BY ctgov.result_contacts.id;


--
-- TOC entry 326 (class 1259 OID 303140)
-- Name: result_groups; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.result_groups (
    id integer NOT NULL,
    nct_id character varying,
    ctgov_group_code character varying,
    result_type character varying,
    title character varying,
    description text,
    outcome_id integer
);


ALTER TABLE ctgov.result_groups OWNER TO postgres;

--
-- TOC entry 327 (class 1259 OID 303145)
-- Name: result_groups_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.result_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.result_groups_id_seq OWNER TO postgres;

--
-- TOC entry 5649 (class 0 OID 0)
-- Dependencies: 327
-- Name: result_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.result_groups_id_seq OWNED BY ctgov.result_groups.id;


--
-- TOC entry 328 (class 1259 OID 303146)
-- Name: retractions; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.retractions (
    id bigint NOT NULL,
    reference_id integer,
    pmid character varying,
    source character varying,
    nct_id character varying
);


ALTER TABLE ctgov.retractions OWNER TO postgres;

--
-- TOC entry 329 (class 1259 OID 303151)
-- Name: retractions_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.retractions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.retractions_id_seq OWNER TO postgres;

--
-- TOC entry 5650 (class 0 OID 0)
-- Dependencies: 329
-- Name: retractions_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.retractions_id_seq OWNED BY ctgov.retractions.id;


--
-- TOC entry 330 (class 1259 OID 303152)
-- Name: search_results_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.search_results_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.search_results_id_seq OWNER TO postgres;

--
-- TOC entry 5651 (class 0 OID 0)
-- Dependencies: 330
-- Name: search_results_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.search_results_id_seq OWNED BY ctgov.search_results.id;


--
-- TOC entry 331 (class 1259 OID 303153)
-- Name: search_term_results; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.search_term_results (
    id bigint NOT NULL,
    nct_id character varying NOT NULL,
    search_term_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE ctgov.search_term_results OWNER TO postgres;

--
-- TOC entry 332 (class 1259 OID 303158)
-- Name: search_term_results_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.search_term_results_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.search_term_results_id_seq OWNER TO postgres;

--
-- TOC entry 5652 (class 0 OID 0)
-- Dependencies: 332
-- Name: search_term_results_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.search_term_results_id_seq OWNED BY ctgov.search_term_results.id;


--
-- TOC entry 333 (class 1259 OID 303159)
-- Name: search_terms; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.search_terms (
    id bigint NOT NULL,
    term character varying NOT NULL,
    "group" character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE ctgov.search_terms OWNER TO postgres;

--
-- TOC entry 334 (class 1259 OID 303164)
-- Name: search_terms_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.search_terms_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.search_terms_id_seq OWNER TO postgres;

--
-- TOC entry 5653 (class 0 OID 0)
-- Dependencies: 334
-- Name: search_terms_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.search_terms_id_seq OWNED BY ctgov.search_terms.id;


--
-- TOC entry 335 (class 1259 OID 303165)
-- Name: sponsors_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.sponsors_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.sponsors_id_seq OWNER TO postgres;

--
-- TOC entry 5654 (class 0 OID 0)
-- Dependencies: 335
-- Name: sponsors_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.sponsors_id_seq OWNED BY ctgov.sponsors.id;


--
-- TOC entry 336 (class 1259 OID 303166)
-- Name: studies; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.studies (
    nct_id character varying,
    nlm_download_date_description character varying,
    study_first_submitted_date date,
    results_first_submitted_date date,
    disposition_first_submitted_date date,
    last_update_submitted_date date,
    study_first_submitted_qc_date date,
    study_first_posted_date date,
    study_first_posted_date_type character varying,
    results_first_submitted_qc_date date,
    results_first_posted_date date,
    results_first_posted_date_type character varying,
    disposition_first_submitted_qc_date date,
    disposition_first_posted_date date,
    disposition_first_posted_date_type character varying,
    last_update_submitted_qc_date date,
    last_update_posted_date date,
    last_update_posted_date_type character varying,
    start_month_year character varying,
    start_date_type character varying,
    start_date date,
    verification_month_year character varying,
    verification_date date,
    completion_month_year character varying,
    completion_date_type character varying,
    completion_date date,
    primary_completion_month_year character varying,
    primary_completion_date_type character varying,
    primary_completion_date date,
    target_duration character varying,
    study_type character varying,
    acronym character varying,
    baseline_population text,
    brief_title text,
    official_title text,
    overall_status character varying,
    last_known_status character varying,
    phase character varying,
    enrollment integer,
    enrollment_type character varying,
    source character varying,
    limitations_and_caveats character varying,
    number_of_arms integer,
    number_of_groups integer,
    why_stopped character varying,
    has_expanded_access boolean,
    expanded_access_type_individual boolean,
    expanded_access_type_intermediate boolean,
    expanded_access_type_treatment boolean,
    has_dmc boolean,
    is_fda_regulated_drug boolean,
    is_fda_regulated_device boolean,
    is_unapproved_device boolean,
    is_ppsd boolean,
    is_us_export boolean,
    biospec_retention character varying,
    biospec_description text,
    ipd_time_frame character varying,
    ipd_access_criteria character varying,
    ipd_url character varying,
    plan_to_share_ipd character varying,
    plan_to_share_ipd_description character varying,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    source_class character varying,
    delayed_posting boolean,
    expanded_access_nctid character varying,
    expanded_access_status_for_nctid character varying,
    fdaaa801_violation boolean,
    baseline_type_units_analyzed character varying,
    patient_registry boolean
);


ALTER TABLE ctgov.studies OWNER TO postgres;

--
-- TOC entry 337 (class 1259 OID 303171)
-- Name: study_records_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.study_records_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.study_records_id_seq OWNER TO postgres;

--
-- TOC entry 338 (class 1259 OID 303172)
-- Name: study_references; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.study_references (
    id integer NOT NULL,
    nct_id character varying,
    pmid character varying,
    reference_type character varying,
    citation text
);


ALTER TABLE ctgov.study_references OWNER TO postgres;

--
-- TOC entry 339 (class 1259 OID 303177)
-- Name: study_references_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.study_references_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.study_references_id_seq OWNER TO postgres;

--
-- TOC entry 5655 (class 0 OID 0)
-- Dependencies: 339
-- Name: study_references_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.study_references_id_seq OWNED BY ctgov.study_references.id;


--
-- TOC entry 340 (class 1259 OID 303178)
-- Name: study_searches; Type: TABLE; Schema: ctgov; Owner: postgres
--

CREATE TABLE ctgov.study_searches (
    id integer NOT NULL,
    save_tsv boolean DEFAULT false NOT NULL,
    query character varying NOT NULL,
    "grouping" character varying DEFAULT ''::character varying NOT NULL,
    name character varying DEFAULT ''::character varying NOT NULL,
    beta_api boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL,
    active boolean
);


ALTER TABLE ctgov.study_searches OWNER TO postgres;

--
-- TOC entry 341 (class 1259 OID 303187)
-- Name: study_searches_id_seq; Type: SEQUENCE; Schema: ctgov; Owner: postgres
--

CREATE SEQUENCE ctgov.study_searches_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE ctgov.study_searches_id_seq OWNER TO postgres;

--
-- TOC entry 5656 (class 0 OID 0)
-- Dependencies: 341
-- Name: study_searches_id_seq; Type: SEQUENCE OWNED BY; Schema: ctgov; Owner: postgres
--

ALTER SEQUENCE ctgov.study_searches_id_seq OWNED BY ctgov.study_searches.id;


--
-- TOC entry 5091 (class 2604 OID 303188)
-- Name: baseline_counts id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.baseline_counts ALTER COLUMN id SET DEFAULT nextval('ctgov.baseline_counts_id_seq'::regclass);


--
-- TOC entry 5092 (class 2604 OID 303189)
-- Name: baseline_measurements id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.baseline_measurements ALTER COLUMN id SET DEFAULT nextval('ctgov.baseline_measurements_id_seq'::regclass);


--
-- TOC entry 5093 (class 2604 OID 303190)
-- Name: brief_summaries id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.brief_summaries ALTER COLUMN id SET DEFAULT nextval('ctgov.brief_summaries_id_seq'::regclass);


--
-- TOC entry 5079 (class 2604 OID 303191)
-- Name: browse_conditions id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.browse_conditions ALTER COLUMN id SET DEFAULT nextval('ctgov.browse_conditions_id_seq'::regclass);


--
-- TOC entry 5080 (class 2604 OID 303192)
-- Name: browse_interventions id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.browse_interventions ALTER COLUMN id SET DEFAULT nextval('ctgov.browse_interventions_id_seq'::regclass);


--
-- TOC entry 5094 (class 2604 OID 303193)
-- Name: calculated_values id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.calculated_values ALTER COLUMN id SET DEFAULT nextval('ctgov.calculated_values_id_seq'::regclass);


--
-- TOC entry 5099 (class 2604 OID 303194)
-- Name: central_contacts id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.central_contacts ALTER COLUMN id SET DEFAULT nextval('ctgov.central_contacts_id_seq'::regclass);


--
-- TOC entry 5082 (class 2604 OID 303195)
-- Name: conditions id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.conditions ALTER COLUMN id SET DEFAULT nextval('ctgov.conditions_id_seq'::regclass);


--
-- TOC entry 5083 (class 2604 OID 303196)
-- Name: countries id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.countries ALTER COLUMN id SET DEFAULT nextval('ctgov.countries_id_seq'::regclass);


--
-- TOC entry 5100 (class 2604 OID 303197)
-- Name: design_group_interventions id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_group_interventions ALTER COLUMN id SET DEFAULT nextval('ctgov.design_group_interventions_id_seq'::regclass);


--
-- TOC entry 5085 (class 2604 OID 303198)
-- Name: design_groups id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_groups ALTER COLUMN id SET DEFAULT nextval('ctgov.design_groups_id_seq'::regclass);


--
-- TOC entry 5084 (class 2604 OID 303199)
-- Name: design_outcomes id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_outcomes ALTER COLUMN id SET DEFAULT nextval('ctgov.design_outcomes_id_seq'::regclass);


--
-- TOC entry 5101 (class 2604 OID 303200)
-- Name: designs id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.designs ALTER COLUMN id SET DEFAULT nextval('ctgov.designs_id_seq'::regclass);


--
-- TOC entry 5102 (class 2604 OID 303201)
-- Name: detailed_descriptions id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.detailed_descriptions ALTER COLUMN id SET DEFAULT nextval('ctgov.detailed_descriptions_id_seq'::regclass);


--
-- TOC entry 5103 (class 2604 OID 303202)
-- Name: documents id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.documents ALTER COLUMN id SET DEFAULT nextval('ctgov.documents_id_seq'::regclass);


--
-- TOC entry 5104 (class 2604 OID 303203)
-- Name: drop_withdrawals id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.drop_withdrawals ALTER COLUMN id SET DEFAULT nextval('ctgov.drop_withdrawals_id_seq'::regclass);


--
-- TOC entry 5105 (class 2604 OID 303204)
-- Name: eligibilities id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.eligibilities ALTER COLUMN id SET DEFAULT nextval('ctgov.eligibilities_id_seq'::regclass);


--
-- TOC entry 5081 (class 2604 OID 303205)
-- Name: facilities id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facilities ALTER COLUMN id SET DEFAULT nextval('ctgov.facilities_id_seq'::regclass);


--
-- TOC entry 5106 (class 2604 OID 303206)
-- Name: facility_contacts id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facility_contacts ALTER COLUMN id SET DEFAULT nextval('ctgov.facility_contacts_id_seq'::regclass);


--
-- TOC entry 5107 (class 2604 OID 303207)
-- Name: facility_investigators id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facility_investigators ALTER COLUMN id SET DEFAULT nextval('ctgov.facility_investigators_id_seq'::regclass);


--
-- TOC entry 5086 (class 2604 OID 303208)
-- Name: id_information id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.id_information ALTER COLUMN id SET DEFAULT nextval('ctgov.id_information_id_seq'::regclass);


--
-- TOC entry 5108 (class 2604 OID 303209)
-- Name: intervention_other_names id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.intervention_other_names ALTER COLUMN id SET DEFAULT nextval('ctgov.intervention_other_names_id_seq'::regclass);


--
-- TOC entry 5087 (class 2604 OID 303210)
-- Name: interventions id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.interventions ALTER COLUMN id SET DEFAULT nextval('ctgov.interventions_id_seq'::regclass);


--
-- TOC entry 5109 (class 2604 OID 303211)
-- Name: ipd_information_types id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.ipd_information_types ALTER COLUMN id SET DEFAULT nextval('ctgov.ipd_information_types_id_seq'::regclass);


--
-- TOC entry 5088 (class 2604 OID 303212)
-- Name: keywords id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.keywords ALTER COLUMN id SET DEFAULT nextval('ctgov.keywords_id_seq'::regclass);


--
-- TOC entry 5110 (class 2604 OID 303213)
-- Name: links id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.links ALTER COLUMN id SET DEFAULT nextval('ctgov.links_id_seq'::regclass);


--
-- TOC entry 5111 (class 2604 OID 303214)
-- Name: mesh_headings id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.mesh_headings ALTER COLUMN id SET DEFAULT nextval('ctgov.mesh_headings_id_seq'::regclass);


--
-- TOC entry 5112 (class 2604 OID 303215)
-- Name: mesh_terms id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.mesh_terms ALTER COLUMN id SET DEFAULT nextval('ctgov.mesh_terms_id_seq'::regclass);


--
-- TOC entry 5113 (class 2604 OID 303216)
-- Name: milestones id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.milestones ALTER COLUMN id SET DEFAULT nextval('ctgov.milestones_id_seq'::regclass);


--
-- TOC entry 5114 (class 2604 OID 303217)
-- Name: outcome_analyses id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analyses ALTER COLUMN id SET DEFAULT nextval('ctgov.outcome_analyses_id_seq'::regclass);


--
-- TOC entry 5115 (class 2604 OID 303218)
-- Name: outcome_analysis_groups id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analysis_groups ALTER COLUMN id SET DEFAULT nextval('ctgov.outcome_analysis_groups_id_seq'::regclass);


--
-- TOC entry 5116 (class 2604 OID 303219)
-- Name: outcome_counts id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_counts ALTER COLUMN id SET DEFAULT nextval('ctgov.outcome_counts_id_seq'::regclass);


--
-- TOC entry 5117 (class 2604 OID 303220)
-- Name: outcome_measurements id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_measurements ALTER COLUMN id SET DEFAULT nextval('ctgov.outcome_measurements_id_seq'::regclass);


--
-- TOC entry 5118 (class 2604 OID 303221)
-- Name: outcomes id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcomes ALTER COLUMN id SET DEFAULT nextval('ctgov.outcomes_id_seq'::regclass);


--
-- TOC entry 5089 (class 2604 OID 303222)
-- Name: overall_officials id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.overall_officials ALTER COLUMN id SET DEFAULT nextval('ctgov.overall_officials_id_seq'::regclass);


--
-- TOC entry 5119 (class 2604 OID 303223)
-- Name: participant_flows id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.participant_flows ALTER COLUMN id SET DEFAULT nextval('ctgov.participant_flows_id_seq'::regclass);


--
-- TOC entry 5120 (class 2604 OID 303224)
-- Name: pending_results id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.pending_results ALTER COLUMN id SET DEFAULT nextval('ctgov.pending_results_id_seq'::regclass);


--
-- TOC entry 5121 (class 2604 OID 303225)
-- Name: provided_documents id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.provided_documents ALTER COLUMN id SET DEFAULT nextval('ctgov.provided_documents_id_seq'::regclass);


--
-- TOC entry 5122 (class 2604 OID 303226)
-- Name: reported_event_totals id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.reported_event_totals ALTER COLUMN id SET DEFAULT nextval('ctgov.reported_event_totals_id_seq'::regclass);


--
-- TOC entry 5123 (class 2604 OID 303227)
-- Name: reported_events id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.reported_events ALTER COLUMN id SET DEFAULT nextval('ctgov.reported_events_id_seq'::regclass);


--
-- TOC entry 5124 (class 2604 OID 303228)
-- Name: responsible_parties id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.responsible_parties ALTER COLUMN id SET DEFAULT nextval('ctgov.responsible_parties_id_seq'::regclass);


--
-- TOC entry 5125 (class 2604 OID 303229)
-- Name: result_agreements id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_agreements ALTER COLUMN id SET DEFAULT nextval('ctgov.result_agreements_id_seq'::regclass);


--
-- TOC entry 5126 (class 2604 OID 303230)
-- Name: result_contacts id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_contacts ALTER COLUMN id SET DEFAULT nextval('ctgov.result_contacts_id_seq'::regclass);


--
-- TOC entry 5127 (class 2604 OID 303231)
-- Name: result_groups id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_groups ALTER COLUMN id SET DEFAULT nextval('ctgov.result_groups_id_seq'::regclass);


--
-- TOC entry 5128 (class 2604 OID 303232)
-- Name: retractions id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.retractions ALTER COLUMN id SET DEFAULT nextval('ctgov.retractions_id_seq'::regclass);


--
-- TOC entry 5097 (class 2604 OID 303233)
-- Name: search_results id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.search_results ALTER COLUMN id SET DEFAULT nextval('ctgov.search_results_id_seq'::regclass);


--
-- TOC entry 5129 (class 2604 OID 303234)
-- Name: search_term_results id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.search_term_results ALTER COLUMN id SET DEFAULT nextval('ctgov.search_term_results_id_seq'::regclass);


--
-- TOC entry 5130 (class 2604 OID 303235)
-- Name: search_terms id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.search_terms ALTER COLUMN id SET DEFAULT nextval('ctgov.search_terms_id_seq'::regclass);


--
-- TOC entry 5090 (class 2604 OID 303236)
-- Name: sponsors id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.sponsors ALTER COLUMN id SET DEFAULT nextval('ctgov.sponsors_id_seq'::regclass);


--
-- TOC entry 5131 (class 2604 OID 303237)
-- Name: study_references id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.study_references ALTER COLUMN id SET DEFAULT nextval('ctgov.study_references_id_seq'::regclass);


--
-- TOC entry 5132 (class 2604 OID 303238)
-- Name: study_searches id; Type: DEFAULT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.study_searches ALTER COLUMN id SET DEFAULT nextval('ctgov.study_searches_id_seq'::regclass);


--
-- TOC entry 5195 (class 2606 OID 432674)
-- Name: baseline_counts baseline_counts_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.baseline_counts
    ADD CONSTRAINT baseline_counts_pkey PRIMARY KEY (id);


--
-- TOC entry 5198 (class 2606 OID 432676)
-- Name: baseline_measurements baseline_measurements_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.baseline_measurements
    ADD CONSTRAINT baseline_measurements_pkey PRIMARY KEY (id);


--
-- TOC entry 5205 (class 2606 OID 432678)
-- Name: brief_summaries brief_summaries_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.brief_summaries
    ADD CONSTRAINT brief_summaries_pkey PRIMARY KEY (id);


--
-- TOC entry 5138 (class 2606 OID 432681)
-- Name: browse_conditions browse_conditions_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.browse_conditions
    ADD CONSTRAINT browse_conditions_pkey PRIMARY KEY (id);


--
-- TOC entry 5143 (class 2606 OID 432683)
-- Name: browse_interventions browse_interventions_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.browse_interventions
    ADD CONSTRAINT browse_interventions_pkey PRIMARY KEY (id);


--
-- TOC entry 5208 (class 2606 OID 432685)
-- Name: calculated_values calculated_values_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.calculated_values
    ADD CONSTRAINT calculated_values_pkey PRIMARY KEY (id);


--
-- TOC entry 5217 (class 2606 OID 432687)
-- Name: central_contacts central_contacts_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.central_contacts
    ADD CONSTRAINT central_contacts_pkey PRIMARY KEY (id);


--
-- TOC entry 5156 (class 2606 OID 432689)
-- Name: conditions conditions_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.conditions
    ADD CONSTRAINT conditions_pkey PRIMARY KEY (id);


--
-- TOC entry 5161 (class 2606 OID 432691)
-- Name: countries countries_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.countries
    ADD CONSTRAINT countries_pkey PRIMARY KEY (id);


--
-- TOC entry 5221 (class 2606 OID 432693)
-- Name: design_group_interventions design_group_interventions_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_group_interventions
    ADD CONSTRAINT design_group_interventions_pkey PRIMARY KEY (id);


--
-- TOC entry 5169 (class 2606 OID 432695)
-- Name: design_groups design_groups_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_groups
    ADD CONSTRAINT design_groups_pkey PRIMARY KEY (id);


--
-- TOC entry 5164 (class 2606 OID 432697)
-- Name: design_outcomes design_outcomes_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_outcomes
    ADD CONSTRAINT design_outcomes_pkey PRIMARY KEY (id);


--
-- TOC entry 5226 (class 2606 OID 432699)
-- Name: designs designs_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.designs
    ADD CONSTRAINT designs_pkey PRIMARY KEY (id);


--
-- TOC entry 5234 (class 2606 OID 432701)
-- Name: detailed_descriptions detailed_descriptions_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.detailed_descriptions
    ADD CONSTRAINT detailed_descriptions_pkey PRIMARY KEY (id);


--
-- TOC entry 5237 (class 2606 OID 432703)
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- TOC entry 5242 (class 2606 OID 432705)
-- Name: drop_withdrawals drop_withdrawals_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.drop_withdrawals
    ADD CONSTRAINT drop_withdrawals_pkey PRIMARY KEY (id);


--
-- TOC entry 5246 (class 2606 OID 432707)
-- Name: eligibilities eligibilities_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.eligibilities
    ADD CONSTRAINT eligibilities_pkey PRIMARY KEY (id);


--
-- TOC entry 5148 (class 2606 OID 432709)
-- Name: facilities facilities_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facilities
    ADD CONSTRAINT facilities_pkey PRIMARY KEY (id);


--
-- TOC entry 5253 (class 2606 OID 432711)
-- Name: facility_contacts facility_contacts_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facility_contacts
    ADD CONSTRAINT facility_contacts_pkey PRIMARY KEY (id);


--
-- TOC entry 5257 (class 2606 OID 432713)
-- Name: facility_investigators facility_investigators_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facility_investigators
    ADD CONSTRAINT facility_investigators_pkey PRIMARY KEY (id);


--
-- TOC entry 5173 (class 2606 OID 432715)
-- Name: id_information id_information_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.id_information
    ADD CONSTRAINT id_information_pkey PRIMARY KEY (id);


--
-- TOC entry 5261 (class 2606 OID 432717)
-- Name: intervention_other_names intervention_other_names_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.intervention_other_names
    ADD CONSTRAINT intervention_other_names_pkey PRIMARY KEY (id);


--
-- TOC entry 5179 (class 2606 OID 432719)
-- Name: interventions interventions_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.interventions
    ADD CONSTRAINT interventions_pkey PRIMARY KEY (id);


--
-- TOC entry 5264 (class 2606 OID 432721)
-- Name: ipd_information_types ipd_information_types_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.ipd_information_types
    ADD CONSTRAINT ipd_information_types_pkey PRIMARY KEY (id);


--
-- TOC entry 5184 (class 2606 OID 432723)
-- Name: keywords keywords_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.keywords
    ADD CONSTRAINT keywords_pkey PRIMARY KEY (id);


--
-- TOC entry 5267 (class 2606 OID 432725)
-- Name: links links_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.links
    ADD CONSTRAINT links_pkey PRIMARY KEY (id);


--
-- TOC entry 5271 (class 2606 OID 432727)
-- Name: mesh_headings mesh_headings_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.mesh_headings
    ADD CONSTRAINT mesh_headings_pkey PRIMARY KEY (id);


--
-- TOC entry 5277 (class 2606 OID 432729)
-- Name: mesh_terms mesh_terms_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.mesh_terms
    ADD CONSTRAINT mesh_terms_pkey PRIMARY KEY (id);


--
-- TOC entry 5281 (class 2606 OID 432731)
-- Name: milestones milestones_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.milestones
    ADD CONSTRAINT milestones_pkey PRIMARY KEY (id);


--
-- TOC entry 5286 (class 2606 OID 432733)
-- Name: outcome_analyses outcome_analyses_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analyses
    ADD CONSTRAINT outcome_analyses_pkey PRIMARY KEY (id);


--
-- TOC entry 5289 (class 2606 OID 432735)
-- Name: outcome_analysis_groups outcome_analysis_groups_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analysis_groups
    ADD CONSTRAINT outcome_analysis_groups_pkey PRIMARY KEY (id);


--
-- TOC entry 5292 (class 2606 OID 432737)
-- Name: outcome_counts outcome_counts_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_counts
    ADD CONSTRAINT outcome_counts_pkey PRIMARY KEY (id);


--
-- TOC entry 5298 (class 2606 OID 432739)
-- Name: outcome_measurements outcome_measurements_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_measurements
    ADD CONSTRAINT outcome_measurements_pkey PRIMARY KEY (id);


--
-- TOC entry 5303 (class 2606 OID 432741)
-- Name: outcomes outcomes_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcomes
    ADD CONSTRAINT outcomes_pkey PRIMARY KEY (id);


--
-- TOC entry 5188 (class 2606 OID 432743)
-- Name: overall_officials overall_officials_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.overall_officials
    ADD CONSTRAINT overall_officials_pkey PRIMARY KEY (id);


--
-- TOC entry 5306 (class 2606 OID 432745)
-- Name: participant_flows participant_flows_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.participant_flows
    ADD CONSTRAINT participant_flows_pkey PRIMARY KEY (id);


--
-- TOC entry 5309 (class 2606 OID 432747)
-- Name: pending_results pending_results_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.pending_results
    ADD CONSTRAINT pending_results_pkey PRIMARY KEY (id);


--
-- TOC entry 5312 (class 2606 OID 432749)
-- Name: provided_documents provided_documents_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.provided_documents
    ADD CONSTRAINT provided_documents_pkey PRIMARY KEY (id);


--
-- TOC entry 5315 (class 2606 OID 432751)
-- Name: reported_event_totals reported_event_totals_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.reported_event_totals
    ADD CONSTRAINT reported_event_totals_pkey PRIMARY KEY (id);


--
-- TOC entry 5320 (class 2606 OID 432753)
-- Name: reported_events reported_events_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.reported_events
    ADD CONSTRAINT reported_events_pkey PRIMARY KEY (id);


--
-- TOC entry 5325 (class 2606 OID 432755)
-- Name: responsible_parties responsible_parties_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.responsible_parties
    ADD CONSTRAINT responsible_parties_pkey PRIMARY KEY (id);


--
-- TOC entry 5328 (class 2606 OID 432757)
-- Name: result_agreements result_agreements_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_agreements
    ADD CONSTRAINT result_agreements_pkey PRIMARY KEY (id);


--
-- TOC entry 5332 (class 2606 OID 432759)
-- Name: result_contacts result_contacts_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_contacts
    ADD CONSTRAINT result_contacts_pkey PRIMARY KEY (id);


--
-- TOC entry 5336 (class 2606 OID 432761)
-- Name: result_groups result_groups_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_groups
    ADD CONSTRAINT result_groups_pkey PRIMARY KEY (id);


--
-- TOC entry 5339 (class 2606 OID 432763)
-- Name: retractions retractions_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.retractions
    ADD CONSTRAINT retractions_pkey PRIMARY KEY (id);


--
-- TOC entry 5215 (class 2606 OID 432765)
-- Name: search_results search_results_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.search_results
    ADD CONSTRAINT search_results_pkey PRIMARY KEY (id);


--
-- TOC entry 5343 (class 2606 OID 432767)
-- Name: search_term_results search_term_results_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.search_term_results
    ADD CONSTRAINT search_term_results_pkey PRIMARY KEY (id);


--
-- TOC entry 5346 (class 2606 OID 432769)
-- Name: search_terms search_terms_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.search_terms
    ADD CONSTRAINT search_terms_pkey PRIMARY KEY (id);


--
-- TOC entry 5193 (class 2606 OID 432771)
-- Name: sponsors sponsors_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.sponsors
    ADD CONSTRAINT sponsors_pkey PRIMARY KEY (id);


--
-- TOC entry 5366 (class 2606 OID 432773)
-- Name: study_references study_references_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.study_references
    ADD CONSTRAINT study_references_pkey PRIMARY KEY (id);


--
-- TOC entry 5369 (class 2606 OID 432775)
-- Name: study_searches study_searches_pkey; Type: CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.study_searches
    ADD CONSTRAINT study_searches_pkey PRIMARY KEY (id);


--
-- TOC entry 5196 (class 1259 OID 432776)
-- Name: index_baseline_counts_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_baseline_counts_on_nct_id ON ctgov.baseline_counts USING btree (nct_id);


--
-- TOC entry 5199 (class 1259 OID 432777)
-- Name: index_baseline_measurements_on_category; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_baseline_measurements_on_category ON ctgov.baseline_measurements USING btree (category);


--
-- TOC entry 5200 (class 1259 OID 432778)
-- Name: index_baseline_measurements_on_classification; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_baseline_measurements_on_classification ON ctgov.baseline_measurements USING btree (classification);


--
-- TOC entry 5201 (class 1259 OID 432779)
-- Name: index_baseline_measurements_on_dispersion_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_baseline_measurements_on_dispersion_type ON ctgov.baseline_measurements USING btree (dispersion_type);


--
-- TOC entry 5202 (class 1259 OID 432780)
-- Name: index_baseline_measurements_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_baseline_measurements_on_nct_id ON ctgov.baseline_measurements USING btree (nct_id);


--
-- TOC entry 5203 (class 1259 OID 432781)
-- Name: index_baseline_measurements_on_param_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_baseline_measurements_on_param_type ON ctgov.baseline_measurements USING btree (param_type);


--
-- TOC entry 5206 (class 1259 OID 432782)
-- Name: index_brief_summaries_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_brief_summaries_on_nct_id ON ctgov.brief_summaries USING btree (nct_id);


--
-- TOC entry 5139 (class 1259 OID 432783)
-- Name: index_browse_conditions_on_downcase_mesh_term; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_browse_conditions_on_downcase_mesh_term ON ctgov.browse_conditions USING btree (downcase_mesh_term);


--
-- TOC entry 5140 (class 1259 OID 432784)
-- Name: index_browse_conditions_on_mesh_term; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_browse_conditions_on_mesh_term ON ctgov.browse_conditions USING btree (mesh_term);


--
-- TOC entry 5141 (class 1259 OID 432785)
-- Name: index_browse_conditions_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_browse_conditions_on_nct_id ON ctgov.browse_conditions USING btree (nct_id);


--
-- TOC entry 5144 (class 1259 OID 432790)
-- Name: index_browse_interventions_on_downcase_mesh_term; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_browse_interventions_on_downcase_mesh_term ON ctgov.browse_interventions USING btree (downcase_mesh_term);


--
-- TOC entry 5145 (class 1259 OID 432791)
-- Name: index_browse_interventions_on_mesh_term; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_browse_interventions_on_mesh_term ON ctgov.browse_interventions USING btree (mesh_term);


--
-- TOC entry 5146 (class 1259 OID 432792)
-- Name: index_browse_interventions_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_browse_interventions_on_nct_id ON ctgov.browse_interventions USING btree (nct_id);


--
-- TOC entry 5209 (class 1259 OID 432795)
-- Name: index_calculated_values_on_actual_duration; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_calculated_values_on_actual_duration ON ctgov.calculated_values USING btree (actual_duration);


--
-- TOC entry 5210 (class 1259 OID 432796)
-- Name: index_calculated_values_on_months_to_report_results; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_calculated_values_on_months_to_report_results ON ctgov.calculated_values USING btree (months_to_report_results);


--
-- TOC entry 5211 (class 1259 OID 432797)
-- Name: index_calculated_values_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_calculated_values_on_nct_id ON ctgov.calculated_values USING btree (nct_id);


--
-- TOC entry 5212 (class 1259 OID 432798)
-- Name: index_calculated_values_on_number_of_facilities; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_calculated_values_on_number_of_facilities ON ctgov.calculated_values USING btree (number_of_facilities);


--
-- TOC entry 5218 (class 1259 OID 432799)
-- Name: index_central_contacts_on_contact_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_central_contacts_on_contact_type ON ctgov.central_contacts USING btree (contact_type);


--
-- TOC entry 5219 (class 1259 OID 432800)
-- Name: index_central_contacts_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_central_contacts_on_nct_id ON ctgov.central_contacts USING btree (nct_id);


--
-- TOC entry 5157 (class 1259 OID 432801)
-- Name: index_conditions_on_downcase_name; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_conditions_on_downcase_name ON ctgov.conditions USING btree (downcase_name);


--
-- TOC entry 5158 (class 1259 OID 432803)
-- Name: index_conditions_on_name; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_conditions_on_name ON ctgov.conditions USING btree (name);


--
-- TOC entry 5159 (class 1259 OID 432804)
-- Name: index_conditions_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_conditions_on_nct_id ON ctgov.conditions USING btree (nct_id);


--
-- TOC entry 5162 (class 1259 OID 432805)
-- Name: index_countries_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_countries_on_nct_id ON ctgov.countries USING btree (nct_id);


--
-- TOC entry 5340 (class 1259 OID 432806)
-- Name: index_ctgov.search_term_results_on_search_term_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX "index_ctgov.search_term_results_on_search_term_id" ON ctgov.search_term_results USING btree (search_term_id);


--
-- TOC entry 5341 (class 1259 OID 432807)
-- Name: index_ctgov_search_term_results_on_nct_id_and_search_term_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_ctgov_search_term_results_on_nct_id_and_search_term_id ON ctgov.search_term_results USING btree (nct_id, search_term_id);


--
-- TOC entry 5344 (class 1259 OID 432808)
-- Name: index_ctgov_search_terms_on_term; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_ctgov_search_terms_on_term ON ctgov.search_terms USING btree (term);


--
-- TOC entry 5222 (class 1259 OID 432809)
-- Name: index_design_group_interventions_on_design_group_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_design_group_interventions_on_design_group_id ON ctgov.design_group_interventions USING btree (design_group_id);


--
-- TOC entry 5223 (class 1259 OID 432810)
-- Name: index_design_group_interventions_on_intervention_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_design_group_interventions_on_intervention_id ON ctgov.design_group_interventions USING btree (intervention_id);


--
-- TOC entry 5224 (class 1259 OID 432811)
-- Name: index_design_group_interventions_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_design_group_interventions_on_nct_id ON ctgov.design_group_interventions USING btree (nct_id);


--
-- TOC entry 5170 (class 1259 OID 432812)
-- Name: index_design_groups_on_group_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_design_groups_on_group_type ON ctgov.design_groups USING btree (group_type);


--
-- TOC entry 5171 (class 1259 OID 432815)
-- Name: index_design_groups_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_design_groups_on_nct_id ON ctgov.design_groups USING btree (nct_id);


--
-- TOC entry 5165 (class 1259 OID 432816)
-- Name: index_design_outcomes_on_measure; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_design_outcomes_on_measure ON ctgov.design_outcomes USING btree (measure);


--
-- TOC entry 5166 (class 1259 OID 432819)
-- Name: index_design_outcomes_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_design_outcomes_on_nct_id ON ctgov.design_outcomes USING btree (nct_id);


--
-- TOC entry 5167 (class 1259 OID 432820)
-- Name: index_design_outcomes_on_outcome_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_design_outcomes_on_outcome_type ON ctgov.design_outcomes USING btree (outcome_type);


--
-- TOC entry 5227 (class 1259 OID 432821)
-- Name: index_designs_on_caregiver_masked; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_designs_on_caregiver_masked ON ctgov.designs USING btree (caregiver_masked);


--
-- TOC entry 5228 (class 1259 OID 432822)
-- Name: index_designs_on_investigator_masked; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_designs_on_investigator_masked ON ctgov.designs USING btree (investigator_masked);


--
-- TOC entry 5229 (class 1259 OID 432823)
-- Name: index_designs_on_masking; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_designs_on_masking ON ctgov.designs USING btree (masking);


--
-- TOC entry 5230 (class 1259 OID 432824)
-- Name: index_designs_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_designs_on_nct_id ON ctgov.designs USING btree (nct_id);


--
-- TOC entry 5231 (class 1259 OID 432825)
-- Name: index_designs_on_outcomes_assessor_masked; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_designs_on_outcomes_assessor_masked ON ctgov.designs USING btree (outcomes_assessor_masked);


--
-- TOC entry 5232 (class 1259 OID 432826)
-- Name: index_designs_on_subject_masked; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_designs_on_subject_masked ON ctgov.designs USING btree (subject_masked);


--
-- TOC entry 5235 (class 1259 OID 432827)
-- Name: index_detailed_descriptions_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_detailed_descriptions_on_nct_id ON ctgov.detailed_descriptions USING btree (nct_id);


--
-- TOC entry 5238 (class 1259 OID 432833)
-- Name: index_documents_on_document_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_documents_on_document_id ON ctgov.documents USING btree (document_id);


--
-- TOC entry 5239 (class 1259 OID 432834)
-- Name: index_documents_on_document_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_documents_on_document_type ON ctgov.documents USING btree (document_type);


--
-- TOC entry 5240 (class 1259 OID 432835)
-- Name: index_documents_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_documents_on_nct_id ON ctgov.documents USING btree (nct_id);


--
-- TOC entry 5243 (class 1259 OID 432836)
-- Name: index_drop_withdrawals_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_drop_withdrawals_on_nct_id ON ctgov.drop_withdrawals USING btree (nct_id);


--
-- TOC entry 5244 (class 1259 OID 432837)
-- Name: index_drop_withdrawals_on_period; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_drop_withdrawals_on_period ON ctgov.drop_withdrawals USING btree (period);


--
-- TOC entry 5247 (class 1259 OID 432838)
-- Name: index_eligibilities_on_gender; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_eligibilities_on_gender ON ctgov.eligibilities USING btree (gender);


--
-- TOC entry 5248 (class 1259 OID 432839)
-- Name: index_eligibilities_on_healthy_volunteers; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_eligibilities_on_healthy_volunteers ON ctgov.eligibilities USING btree (healthy_volunteers);


--
-- TOC entry 5249 (class 1259 OID 432840)
-- Name: index_eligibilities_on_maximum_age; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_eligibilities_on_maximum_age ON ctgov.eligibilities USING btree (maximum_age);


--
-- TOC entry 5250 (class 1259 OID 432841)
-- Name: index_eligibilities_on_minimum_age; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_eligibilities_on_minimum_age ON ctgov.eligibilities USING btree (minimum_age);


--
-- TOC entry 5251 (class 1259 OID 432842)
-- Name: index_eligibilities_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_eligibilities_on_nct_id ON ctgov.eligibilities USING btree (nct_id);


--
-- TOC entry 5149 (class 1259 OID 432843)
-- Name: index_facilities_on_city; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facilities_on_city ON ctgov.facilities USING btree (city);


--
-- TOC entry 5150 (class 1259 OID 432844)
-- Name: index_facilities_on_country; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facilities_on_country ON ctgov.facilities USING btree (country);


--
-- TOC entry 5151 (class 1259 OID 432845)
-- Name: index_facilities_on_name; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facilities_on_name ON ctgov.facilities USING btree (name);


--
-- TOC entry 5152 (class 1259 OID 432853)
-- Name: index_facilities_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facilities_on_nct_id ON ctgov.facilities USING btree (nct_id);


--
-- TOC entry 5153 (class 1259 OID 432854)
-- Name: index_facilities_on_state; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facilities_on_state ON ctgov.facilities USING btree (state);


--
-- TOC entry 5154 (class 1259 OID 432855)
-- Name: index_facilities_on_status; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facilities_on_status ON ctgov.facilities USING btree (status);


--
-- TOC entry 5254 (class 1259 OID 432856)
-- Name: index_facility_contacts_on_contact_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facility_contacts_on_contact_type ON ctgov.facility_contacts USING btree (contact_type);


--
-- TOC entry 5255 (class 1259 OID 432857)
-- Name: index_facility_contacts_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facility_contacts_on_nct_id ON ctgov.facility_contacts USING btree (nct_id);


--
-- TOC entry 5258 (class 1259 OID 432859)
-- Name: index_facility_investigators_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_facility_investigators_on_nct_id ON ctgov.facility_investigators USING btree (nct_id);


--
-- TOC entry 5174 (class 1259 OID 432860)
-- Name: index_id_information_on_id_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_id_information_on_id_type ON ctgov.id_information USING btree (id_type);


--
-- TOC entry 5175 (class 1259 OID 432861)
-- Name: index_id_information_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_id_information_on_nct_id ON ctgov.id_information USING btree (nct_id);


--
-- TOC entry 5259 (class 1259 OID 432862)
-- Name: index_intervention_other_names_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_intervention_other_names_on_nct_id ON ctgov.intervention_other_names USING btree (nct_id);


--
-- TOC entry 5176 (class 1259 OID 432868)
-- Name: index_interventions_on_intervention_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_interventions_on_intervention_type ON ctgov.interventions USING btree (intervention_type);


--
-- TOC entry 5177 (class 1259 OID 432869)
-- Name: index_interventions_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_interventions_on_nct_id ON ctgov.interventions USING btree (nct_id);


--
-- TOC entry 5262 (class 1259 OID 432874)
-- Name: index_ipd_information_types_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_ipd_information_types_on_nct_id ON ctgov.ipd_information_types USING btree (nct_id);


--
-- TOC entry 5180 (class 1259 OID 432875)
-- Name: index_keywords_on_downcase_name; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_keywords_on_downcase_name ON ctgov.keywords USING btree (downcase_name);


--
-- TOC entry 5181 (class 1259 OID 432876)
-- Name: index_keywords_on_name; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_keywords_on_name ON ctgov.keywords USING btree (name);


--
-- TOC entry 5182 (class 1259 OID 432877)
-- Name: index_keywords_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_keywords_on_nct_id ON ctgov.keywords USING btree (nct_id);


--
-- TOC entry 5265 (class 1259 OID 432878)
-- Name: index_links_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_links_on_nct_id ON ctgov.links USING btree (nct_id);


--
-- TOC entry 5268 (class 1259 OID 432879)
-- Name: index_mesh_headings_on_qualifier; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_mesh_headings_on_qualifier ON ctgov.mesh_headings USING btree (qualifier);


--
-- TOC entry 5269 (class 1259 OID 432880)
-- Name: index_mesh_headings_on_qualifier_heading_subcategory; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_mesh_headings_on_qualifier_heading_subcategory ON ctgov.mesh_headings USING btree (qualifier, heading, subcategory);


--
-- TOC entry 5272 (class 1259 OID 432881)
-- Name: index_mesh_terms_on_description; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_mesh_terms_on_description ON ctgov.mesh_terms USING btree (description);


--
-- TOC entry 5273 (class 1259 OID 432882)
-- Name: index_mesh_terms_on_downcase_mesh_term; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_mesh_terms_on_downcase_mesh_term ON ctgov.mesh_terms USING btree (downcase_mesh_term);


--
-- TOC entry 5274 (class 1259 OID 432883)
-- Name: index_mesh_terms_on_mesh_term; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_mesh_terms_on_mesh_term ON ctgov.mesh_terms USING btree (mesh_term);


--
-- TOC entry 5275 (class 1259 OID 432884)
-- Name: index_mesh_terms_on_qualifier; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_mesh_terms_on_qualifier ON ctgov.mesh_terms USING btree (qualifier);


--
-- TOC entry 5278 (class 1259 OID 432885)
-- Name: index_milestones_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_milestones_on_nct_id ON ctgov.milestones USING btree (nct_id);


--
-- TOC entry 5279 (class 1259 OID 432886)
-- Name: index_milestones_on_period; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_milestones_on_period ON ctgov.milestones USING btree (period);


--
-- TOC entry 5282 (class 1259 OID 432887)
-- Name: index_outcome_analyses_on_dispersion_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_analyses_on_dispersion_type ON ctgov.outcome_analyses USING btree (dispersion_type);


--
-- TOC entry 5283 (class 1259 OID 432888)
-- Name: index_outcome_analyses_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_analyses_on_nct_id ON ctgov.outcome_analyses USING btree (nct_id);


--
-- TOC entry 5284 (class 1259 OID 432889)
-- Name: index_outcome_analyses_on_param_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_analyses_on_param_type ON ctgov.outcome_analyses USING btree (param_type);


--
-- TOC entry 5287 (class 1259 OID 432890)
-- Name: index_outcome_analysis_groups_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_analysis_groups_on_nct_id ON ctgov.outcome_analysis_groups USING btree (nct_id);


--
-- TOC entry 5290 (class 1259 OID 432891)
-- Name: index_outcome_counts_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_counts_on_nct_id ON ctgov.outcome_counts USING btree (nct_id);


--
-- TOC entry 5293 (class 1259 OID 432892)
-- Name: index_outcome_measurements_on_category; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_measurements_on_category ON ctgov.outcome_measurements USING btree (category);


--
-- TOC entry 5294 (class 1259 OID 432893)
-- Name: index_outcome_measurements_on_classification; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_measurements_on_classification ON ctgov.outcome_measurements USING btree (classification);


--
-- TOC entry 5295 (class 1259 OID 432894)
-- Name: index_outcome_measurements_on_dispersion_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_measurements_on_dispersion_type ON ctgov.outcome_measurements USING btree (dispersion_type);


--
-- TOC entry 5296 (class 1259 OID 432895)
-- Name: index_outcome_measurements_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcome_measurements_on_nct_id ON ctgov.outcome_measurements USING btree (nct_id);


--
-- TOC entry 5299 (class 1259 OID 432896)
-- Name: index_outcomes_on_dispersion_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcomes_on_dispersion_type ON ctgov.outcomes USING btree (dispersion_type);


--
-- TOC entry 5300 (class 1259 OID 432897)
-- Name: index_outcomes_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcomes_on_nct_id ON ctgov.outcomes USING btree (nct_id);


--
-- TOC entry 5301 (class 1259 OID 432898)
-- Name: index_outcomes_on_param_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_outcomes_on_param_type ON ctgov.outcomes USING btree (param_type);


--
-- TOC entry 5185 (class 1259 OID 432899)
-- Name: index_overall_officials_on_affiliation; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_overall_officials_on_affiliation ON ctgov.overall_officials USING btree (affiliation);


--
-- TOC entry 5186 (class 1259 OID 432900)
-- Name: index_overall_officials_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_overall_officials_on_nct_id ON ctgov.overall_officials USING btree (nct_id);


--
-- TOC entry 5304 (class 1259 OID 432903)
-- Name: index_participant_flows_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_participant_flows_on_nct_id ON ctgov.participant_flows USING btree (nct_id);


--
-- TOC entry 5307 (class 1259 OID 432904)
-- Name: index_pending_results_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_pending_results_on_nct_id ON ctgov.pending_results USING btree (nct_id);


--
-- TOC entry 5310 (class 1259 OID 432905)
-- Name: index_provided_documents_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_provided_documents_on_nct_id ON ctgov.provided_documents USING btree (nct_id);


--
-- TOC entry 5313 (class 1259 OID 432906)
-- Name: index_reported_event_totals_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_reported_event_totals_on_nct_id ON ctgov.reported_event_totals USING btree (nct_id);


--
-- TOC entry 5316 (class 1259 OID 432907)
-- Name: index_reported_events_on_event_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_reported_events_on_event_type ON ctgov.reported_events USING btree (event_type);


--
-- TOC entry 5317 (class 1259 OID 432908)
-- Name: index_reported_events_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_reported_events_on_nct_id ON ctgov.reported_events USING btree (nct_id);


--
-- TOC entry 5318 (class 1259 OID 432924)
-- Name: index_reported_events_on_subjects_affected; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_reported_events_on_subjects_affected ON ctgov.reported_events USING btree (subjects_affected);


--
-- TOC entry 5321 (class 1259 OID 432927)
-- Name: index_responsible_parties_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_responsible_parties_on_nct_id ON ctgov.responsible_parties USING btree (nct_id);


--
-- TOC entry 5322 (class 1259 OID 432928)
-- Name: index_responsible_parties_on_organization; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_responsible_parties_on_organization ON ctgov.responsible_parties USING btree (organization);


--
-- TOC entry 5323 (class 1259 OID 432929)
-- Name: index_responsible_parties_on_responsible_party_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_responsible_parties_on_responsible_party_type ON ctgov.responsible_parties USING btree (responsible_party_type);


--
-- TOC entry 5326 (class 1259 OID 432930)
-- Name: index_result_agreements_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_result_agreements_on_nct_id ON ctgov.result_agreements USING btree (nct_id);


--
-- TOC entry 5329 (class 1259 OID 432931)
-- Name: index_result_contacts_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_result_contacts_on_nct_id ON ctgov.result_contacts USING btree (nct_id);


--
-- TOC entry 5330 (class 1259 OID 432932)
-- Name: index_result_contacts_on_organization; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_result_contacts_on_organization ON ctgov.result_contacts USING btree (organization);


--
-- TOC entry 5333 (class 1259 OID 432933)
-- Name: index_result_groups_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_result_groups_on_nct_id ON ctgov.result_groups USING btree (nct_id);


--
-- TOC entry 5334 (class 1259 OID 432936)
-- Name: index_result_groups_on_result_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_result_groups_on_result_type ON ctgov.result_groups USING btree (result_type);


--
-- TOC entry 5337 (class 1259 OID 432937)
-- Name: index_retractions_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_retractions_on_nct_id ON ctgov.retractions USING btree (nct_id);


--
-- TOC entry 5213 (class 1259 OID 432938)
-- Name: index_search_results_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_search_results_on_nct_id ON ctgov.search_results USING btree (nct_id);


--
-- TOC entry 5189 (class 1259 OID 432939)
-- Name: index_sponsors_on_agency_class; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_sponsors_on_agency_class ON ctgov.sponsors USING btree (agency_class);


--
-- TOC entry 5190 (class 1259 OID 432940)
-- Name: index_sponsors_on_name; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_sponsors_on_name ON ctgov.sponsors USING btree (name);


--
-- TOC entry 5191 (class 1259 OID 432941)
-- Name: index_sponsors_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_sponsors_on_nct_id ON ctgov.sponsors USING btree (nct_id);


--
-- TOC entry 5347 (class 1259 OID 432943)
-- Name: index_studies_on_disposition_first_submitted_date; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_disposition_first_submitted_date ON ctgov.studies USING btree (disposition_first_submitted_date);


--
-- TOC entry 5348 (class 1259 OID 432944)
-- Name: index_studies_on_enrollment_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_enrollment_type ON ctgov.studies USING btree (enrollment_type);


--
-- TOC entry 5349 (class 1259 OID 432945)
-- Name: index_studies_on_last_known_status; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_last_known_status ON ctgov.studies USING btree (last_known_status);


--
-- TOC entry 5350 (class 1259 OID 432946)
-- Name: index_studies_on_last_update_submitted_date; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_last_update_submitted_date ON ctgov.studies USING btree (last_update_submitted_date);


--
-- TOC entry 5351 (class 1259 OID 432947)
-- Name: index_studies_on_last_update_submitted_qc_date; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_last_update_submitted_qc_date ON ctgov.studies USING btree (last_update_submitted_qc_date);


--
-- TOC entry 5352 (class 1259 OID 432948)
-- Name: index_studies_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_studies_on_nct_id ON ctgov.studies USING btree (nct_id);


--
-- TOC entry 5353 (class 1259 OID 432949)
-- Name: index_studies_on_overall_status; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_overall_status ON ctgov.studies USING btree (overall_status);


--
-- TOC entry 5354 (class 1259 OID 432950)
-- Name: index_studies_on_phase; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_phase ON ctgov.studies USING btree (phase);


--
-- TOC entry 5355 (class 1259 OID 432951)
-- Name: index_studies_on_primary_completion_date_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_primary_completion_date_type ON ctgov.studies USING btree (primary_completion_date_type);


--
-- TOC entry 5356 (class 1259 OID 432952)
-- Name: index_studies_on_results_first_submitted_date; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_results_first_submitted_date ON ctgov.studies USING btree (results_first_submitted_date);


--
-- TOC entry 5357 (class 1259 OID 432953)
-- Name: index_studies_on_results_first_submitted_qc_date; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_results_first_submitted_qc_date ON ctgov.studies USING btree (results_first_submitted_qc_date);


--
-- TOC entry 5358 (class 1259 OID 432954)
-- Name: index_studies_on_source; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_source ON ctgov.studies USING btree (source);


--
-- TOC entry 5359 (class 1259 OID 432955)
-- Name: index_studies_on_study_first_submitted_date; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_study_first_submitted_date ON ctgov.studies USING btree (study_first_submitted_date);


--
-- TOC entry 5360 (class 1259 OID 432956)
-- Name: index_studies_on_study_first_submitted_qc_date; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_study_first_submitted_qc_date ON ctgov.studies USING btree (study_first_submitted_qc_date);


--
-- TOC entry 5361 (class 1259 OID 432957)
-- Name: index_studies_on_study_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_studies_on_study_type ON ctgov.studies USING btree (study_type);


--
-- TOC entry 5362 (class 1259 OID 432958)
-- Name: index_study_references_on_nct_id; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_study_references_on_nct_id ON ctgov.study_references USING btree (nct_id);


--
-- TOC entry 5363 (class 1259 OID 432959)
-- Name: index_study_references_on_pmid; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_study_references_on_pmid ON ctgov.study_references USING btree (pmid);


--
-- TOC entry 5364 (class 1259 OID 432960)
-- Name: index_study_references_on_reference_type; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE INDEX index_study_references_on_reference_type ON ctgov.study_references USING btree (reference_type);


--
-- TOC entry 5367 (class 1259 OID 432961)
-- Name: index_study_searches_on_query_and_grouping; Type: INDEX; Schema: ctgov; Owner: postgres
--

CREATE UNIQUE INDEX index_study_searches_on_query_and_grouping ON ctgov.study_searches USING btree (query, "grouping");


--
-- TOC entry 5436 (class 2620 OID 432962)
-- Name: categories category_insert_trigger; Type: TRIGGER; Schema: ctgov; Owner: postgres
--

CREATE TRIGGER category_insert_trigger INSTEAD OF INSERT ON ctgov.categories FOR EACH ROW EXECUTE FUNCTION ctgov.category_insert_function();


--
-- TOC entry 5382 (class 2606 OID 432963)
-- Name: baseline_counts baseline_counts_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.baseline_counts
    ADD CONSTRAINT baseline_counts_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5383 (class 2606 OID 432968)
-- Name: baseline_counts baseline_counts_result_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.baseline_counts
    ADD CONSTRAINT baseline_counts_result_group_id_fkey FOREIGN KEY (result_group_id) REFERENCES ctgov.result_groups(id);


--
-- TOC entry 5384 (class 2606 OID 432973)
-- Name: baseline_measurements baseline_measurements_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.baseline_measurements
    ADD CONSTRAINT baseline_measurements_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5385 (class 2606 OID 432978)
-- Name: baseline_measurements baseline_measurements_result_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.baseline_measurements
    ADD CONSTRAINT baseline_measurements_result_group_id_fkey FOREIGN KEY (result_group_id) REFERENCES ctgov.result_groups(id);


--
-- TOC entry 5386 (class 2606 OID 432983)
-- Name: brief_summaries brief_summaries_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.brief_summaries
    ADD CONSTRAINT brief_summaries_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5370 (class 2606 OID 432988)
-- Name: browse_conditions browse_conditions_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.browse_conditions
    ADD CONSTRAINT browse_conditions_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5371 (class 2606 OID 432993)
-- Name: browse_interventions browse_interventions_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.browse_interventions
    ADD CONSTRAINT browse_interventions_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5387 (class 2606 OID 432998)
-- Name: calculated_values calculated_values_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.calculated_values
    ADD CONSTRAINT calculated_values_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5389 (class 2606 OID 433003)
-- Name: central_contacts central_contacts_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.central_contacts
    ADD CONSTRAINT central_contacts_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5373 (class 2606 OID 433008)
-- Name: conditions conditions_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.conditions
    ADD CONSTRAINT conditions_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5374 (class 2606 OID 433013)
-- Name: countries countries_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.countries
    ADD CONSTRAINT countries_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5390 (class 2606 OID 433018)
-- Name: design_group_interventions design_group_interventions_design_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_group_interventions
    ADD CONSTRAINT design_group_interventions_design_group_id_fkey FOREIGN KEY (design_group_id) REFERENCES ctgov.design_groups(id);


--
-- TOC entry 5391 (class 2606 OID 433023)
-- Name: design_group_interventions design_group_interventions_intervention_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_group_interventions
    ADD CONSTRAINT design_group_interventions_intervention_id_fkey FOREIGN KEY (intervention_id) REFERENCES ctgov.interventions(id);


--
-- TOC entry 5392 (class 2606 OID 433028)
-- Name: design_group_interventions design_group_interventions_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_group_interventions
    ADD CONSTRAINT design_group_interventions_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5376 (class 2606 OID 433033)
-- Name: design_groups design_groups_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_groups
    ADD CONSTRAINT design_groups_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5375 (class 2606 OID 433038)
-- Name: design_outcomes design_outcomes_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.design_outcomes
    ADD CONSTRAINT design_outcomes_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5393 (class 2606 OID 433043)
-- Name: designs designs_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.designs
    ADD CONSTRAINT designs_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5394 (class 2606 OID 433048)
-- Name: detailed_descriptions detailed_descriptions_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.detailed_descriptions
    ADD CONSTRAINT detailed_descriptions_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5395 (class 2606 OID 433053)
-- Name: documents documents_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.documents
    ADD CONSTRAINT documents_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5396 (class 2606 OID 433058)
-- Name: drop_withdrawals drop_withdrawals_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.drop_withdrawals
    ADD CONSTRAINT drop_withdrawals_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5397 (class 2606 OID 433063)
-- Name: drop_withdrawals drop_withdrawals_result_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.drop_withdrawals
    ADD CONSTRAINT drop_withdrawals_result_group_id_fkey FOREIGN KEY (result_group_id) REFERENCES ctgov.result_groups(id);


--
-- TOC entry 5398 (class 2606 OID 433068)
-- Name: eligibilities eligibilities_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.eligibilities
    ADD CONSTRAINT eligibilities_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5372 (class 2606 OID 433073)
-- Name: facilities facilities_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facilities
    ADD CONSTRAINT facilities_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5399 (class 2606 OID 433078)
-- Name: facility_contacts facility_contacts_facility_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facility_contacts
    ADD CONSTRAINT facility_contacts_facility_id_fkey FOREIGN KEY (facility_id) REFERENCES ctgov.facilities(id);


--
-- TOC entry 5400 (class 2606 OID 433085)
-- Name: facility_contacts facility_contacts_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facility_contacts
    ADD CONSTRAINT facility_contacts_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5401 (class 2606 OID 433090)
-- Name: facility_investigators facility_investigators_facility_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facility_investigators
    ADD CONSTRAINT facility_investigators_facility_id_fkey FOREIGN KEY (facility_id) REFERENCES ctgov.facilities(id);


--
-- TOC entry 5402 (class 2606 OID 433095)
-- Name: facility_investigators facility_investigators_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.facility_investigators
    ADD CONSTRAINT facility_investigators_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5433 (class 2606 OID 433100)
-- Name: search_term_results fk_rails_079d8b7607; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.search_term_results
    ADD CONSTRAINT fk_rails_079d8b7607 FOREIGN KEY (search_term_id) REFERENCES ctgov.search_terms(id);


--
-- TOC entry 5377 (class 2606 OID 433105)
-- Name: id_information id_information_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.id_information
    ADD CONSTRAINT id_information_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5403 (class 2606 OID 433110)
-- Name: intervention_other_names intervention_other_names_intervention_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.intervention_other_names
    ADD CONSTRAINT intervention_other_names_intervention_id_fkey FOREIGN KEY (intervention_id) REFERENCES ctgov.interventions(id);


--
-- TOC entry 5404 (class 2606 OID 433115)
-- Name: intervention_other_names intervention_other_names_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.intervention_other_names
    ADD CONSTRAINT intervention_other_names_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5378 (class 2606 OID 433120)
-- Name: interventions interventions_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.interventions
    ADD CONSTRAINT interventions_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5405 (class 2606 OID 433125)
-- Name: ipd_information_types ipd_information_types_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.ipd_information_types
    ADD CONSTRAINT ipd_information_types_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5379 (class 2606 OID 433130)
-- Name: keywords keywords_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.keywords
    ADD CONSTRAINT keywords_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5406 (class 2606 OID 433135)
-- Name: links links_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.links
    ADD CONSTRAINT links_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5407 (class 2606 OID 433140)
-- Name: milestones milestones_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.milestones
    ADD CONSTRAINT milestones_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5408 (class 2606 OID 433145)
-- Name: milestones milestones_result_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.milestones
    ADD CONSTRAINT milestones_result_group_id_fkey FOREIGN KEY (result_group_id) REFERENCES ctgov.result_groups(id);


--
-- TOC entry 5409 (class 2606 OID 433150)
-- Name: outcome_analyses outcome_analyses_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analyses
    ADD CONSTRAINT outcome_analyses_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5410 (class 2606 OID 433155)
-- Name: outcome_analyses outcome_analyses_outcome_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analyses
    ADD CONSTRAINT outcome_analyses_outcome_id_fkey FOREIGN KEY (outcome_id) REFERENCES ctgov.outcomes(id);


--
-- TOC entry 5411 (class 2606 OID 433160)
-- Name: outcome_analysis_groups outcome_analysis_groups_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analysis_groups
    ADD CONSTRAINT outcome_analysis_groups_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5412 (class 2606 OID 433165)
-- Name: outcome_analysis_groups outcome_analysis_groups_outcome_analysis_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analysis_groups
    ADD CONSTRAINT outcome_analysis_groups_outcome_analysis_id_fkey FOREIGN KEY (outcome_analysis_id) REFERENCES ctgov.outcome_analyses(id);


--
-- TOC entry 5413 (class 2606 OID 433170)
-- Name: outcome_analysis_groups outcome_analysis_groups_result_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_analysis_groups
    ADD CONSTRAINT outcome_analysis_groups_result_group_id_fkey FOREIGN KEY (result_group_id) REFERENCES ctgov.result_groups(id);


--
-- TOC entry 5414 (class 2606 OID 433175)
-- Name: outcome_counts outcome_counts_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_counts
    ADD CONSTRAINT outcome_counts_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5415 (class 2606 OID 433180)
-- Name: outcome_counts outcome_counts_outcome_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_counts
    ADD CONSTRAINT outcome_counts_outcome_id_fkey FOREIGN KEY (outcome_id) REFERENCES ctgov.outcomes(id);


--
-- TOC entry 5416 (class 2606 OID 433185)
-- Name: outcome_counts outcome_counts_result_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_counts
    ADD CONSTRAINT outcome_counts_result_group_id_fkey FOREIGN KEY (result_group_id) REFERENCES ctgov.result_groups(id);


--
-- TOC entry 5417 (class 2606 OID 433190)
-- Name: outcome_measurements outcome_measurements_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_measurements
    ADD CONSTRAINT outcome_measurements_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5418 (class 2606 OID 433195)
-- Name: outcome_measurements outcome_measurements_outcome_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_measurements
    ADD CONSTRAINT outcome_measurements_outcome_id_fkey FOREIGN KEY (outcome_id) REFERENCES ctgov.outcomes(id);


--
-- TOC entry 5419 (class 2606 OID 433200)
-- Name: outcome_measurements outcome_measurements_result_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcome_measurements
    ADD CONSTRAINT outcome_measurements_result_group_id_fkey FOREIGN KEY (result_group_id) REFERENCES ctgov.result_groups(id);


--
-- TOC entry 5420 (class 2606 OID 433205)
-- Name: outcomes outcomes_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.outcomes
    ADD CONSTRAINT outcomes_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5380 (class 2606 OID 433213)
-- Name: overall_officials overall_officials_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.overall_officials
    ADD CONSTRAINT overall_officials_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5421 (class 2606 OID 433218)
-- Name: participant_flows participant_flows_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.participant_flows
    ADD CONSTRAINT participant_flows_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5422 (class 2606 OID 433223)
-- Name: pending_results pending_results_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.pending_results
    ADD CONSTRAINT pending_results_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5423 (class 2606 OID 433228)
-- Name: provided_documents provided_documents_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.provided_documents
    ADD CONSTRAINT provided_documents_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5424 (class 2606 OID 433233)
-- Name: reported_event_totals reported_event_totals_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.reported_event_totals
    ADD CONSTRAINT reported_event_totals_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5425 (class 2606 OID 433238)
-- Name: reported_events reported_events_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.reported_events
    ADD CONSTRAINT reported_events_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5426 (class 2606 OID 433243)
-- Name: reported_events reported_events_result_group_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.reported_events
    ADD CONSTRAINT reported_events_result_group_id_fkey FOREIGN KEY (result_group_id) REFERENCES ctgov.result_groups(id);


--
-- TOC entry 5427 (class 2606 OID 433248)
-- Name: responsible_parties responsible_parties_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.responsible_parties
    ADD CONSTRAINT responsible_parties_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5428 (class 2606 OID 433253)
-- Name: result_agreements result_agreements_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_agreements
    ADD CONSTRAINT result_agreements_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5429 (class 2606 OID 433258)
-- Name: result_contacts result_contacts_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_contacts
    ADD CONSTRAINT result_contacts_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5430 (class 2606 OID 433263)
-- Name: result_groups result_groups_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_groups
    ADD CONSTRAINT result_groups_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5431 (class 2606 OID 433268)
-- Name: result_groups result_groups_outcome_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.result_groups
    ADD CONSTRAINT result_groups_outcome_id_fkey FOREIGN KEY (outcome_id) REFERENCES ctgov.outcomes(id);


--
-- TOC entry 5432 (class 2606 OID 433273)
-- Name: retractions retractions_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.retractions
    ADD CONSTRAINT retractions_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5388 (class 2606 OID 433278)
-- Name: search_results search_results_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.search_results
    ADD CONSTRAINT search_results_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5381 (class 2606 OID 433283)
-- Name: sponsors sponsors_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.sponsors
    ADD CONSTRAINT sponsors_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5434 (class 2606 OID 433288)
-- Name: studies studies_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.studies
    ADD CONSTRAINT studies_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


--
-- TOC entry 5435 (class 2606 OID 433293)
-- Name: study_references study_references_nct_id_fkey; Type: FK CONSTRAINT; Schema: ctgov; Owner: postgres
--

ALTER TABLE ONLY ctgov.study_references
    ADD CONSTRAINT study_references_nct_id_fkey FOREIGN KEY (nct_id) REFERENCES ctgov.studies(nct_id);


-- Completed on 2025-10-26 00:48:01

--
-- PostgreSQL database dump complete
--

\unrestrict a5fIqThwdbjBvYYqjCpZlH7dNn8VDZ5QRqpZeQdfScuofZltAzPAqu0O2xjTNxq

