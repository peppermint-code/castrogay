--
-- PostgreSQL database dump
--

\restrict epbZfMW4c277xfvMrrzwXQQmA5b0DODPW8274N0aeEGQlUJbQfgtWYlfU0OK41E

-- Dumped from database version 17.6
-- Dumped by pg_dump version 18.0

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
-- Name: auth; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA auth;


--
-- Name: extensions; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA extensions;


--
-- Name: graphql; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql;


--
-- Name: graphql_public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql_public;


--
-- Name: pgbouncer; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA pgbouncer;


--
-- Name: realtime; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA realtime;


--
-- Name: storage; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA storage;


--
-- Name: vault; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA vault;


--
-- Name: pg_graphql; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_graphql WITH SCHEMA graphql;


--
-- Name: EXTENSION pg_graphql; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_graphql IS 'pg_graphql: GraphQL support';


--
-- Name: pg_stat_statements; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;


--
-- Name: EXTENSION pg_stat_statements; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_stat_statements IS 'track planning and execution statistics of all SQL statements executed';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: supabase_vault; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;


--
-- Name: EXTENSION supabase_vault; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION supabase_vault IS 'Supabase Vault Extension';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: aal_level; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.aal_level AS ENUM (
    'aal1',
    'aal2',
    'aal3'
);


--
-- Name: code_challenge_method; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.code_challenge_method AS ENUM (
    's256',
    'plain'
);


--
-- Name: factor_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_status AS ENUM (
    'unverified',
    'verified'
);


--
-- Name: factor_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_type AS ENUM (
    'totp',
    'webauthn',
    'phone'
);


--
-- Name: oauth_authorization_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_authorization_status AS ENUM (
    'pending',
    'approved',
    'denied',
    'expired'
);


--
-- Name: oauth_client_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_client_type AS ENUM (
    'public',
    'confidential'
);


--
-- Name: oauth_registration_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_registration_type AS ENUM (
    'dynamic',
    'manual'
);


--
-- Name: oauth_response_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_response_type AS ENUM (
    'code'
);


--
-- Name: one_time_token_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.one_time_token_type AS ENUM (
    'confirmation_token',
    'reauthentication_token',
    'recovery_token',
    'email_change_token_new',
    'email_change_token_current',
    'phone_change_token'
);


--
-- Name: action; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.action AS ENUM (
    'INSERT',
    'UPDATE',
    'DELETE',
    'TRUNCATE',
    'ERROR'
);


--
-- Name: equality_op; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.equality_op AS ENUM (
    'eq',
    'neq',
    'lt',
    'lte',
    'gt',
    'gte',
    'in'
);


--
-- Name: user_defined_filter; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.user_defined_filter AS (
	column_name text,
	op realtime.equality_op,
	value text
);


--
-- Name: wal_column; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_column AS (
	name text,
	type_name text,
	type_oid oid,
	value jsonb,
	is_pkey boolean,
	is_selectable boolean
);


--
-- Name: wal_rls; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_rls AS (
	wal jsonb,
	is_rls_enabled boolean,
	subscription_ids uuid[],
	errors text[]
);


--
-- Name: buckettype; Type: TYPE; Schema: storage; Owner: -
--

CREATE TYPE storage.buckettype AS ENUM (
    'STANDARD',
    'ANALYTICS',
    'VECTOR'
);


--
-- Name: email(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.email() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.email', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email')
  )::text
$$;


--
-- Name: FUNCTION email(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.email() IS 'Deprecated. Use auth.jwt() -> ''email'' instead.';


--
-- Name: jwt(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.jwt() RETURNS jsonb
    LANGUAGE sql STABLE
    AS $$
  select 
    coalesce(
        nullif(current_setting('request.jwt.claim', true), ''),
        nullif(current_setting('request.jwt.claims', true), '')
    )::jsonb
$$;


--
-- Name: role(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.role() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role')
  )::text
$$;


--
-- Name: FUNCTION role(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.role() IS 'Deprecated. Use auth.jwt() -> ''role'' instead.';


--
-- Name: uid(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.uid() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$$;


--
-- Name: FUNCTION uid(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.uid() IS 'Deprecated. Use auth.jwt() -> ''sub'' instead.';


--
-- Name: grant_pg_cron_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_cron_access() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF EXISTS (
    SELECT
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_cron'
  )
  THEN
    grant usage on schema cron to postgres with grant option;

    alter default privileges in schema cron grant all on tables to postgres with grant option;
    alter default privileges in schema cron grant all on functions to postgres with grant option;
    alter default privileges in schema cron grant all on sequences to postgres with grant option;

    alter default privileges for user supabase_admin in schema cron grant all
        on sequences to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on tables to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on functions to postgres with grant option;

    grant all privileges on all tables in schema cron to postgres with grant option;
    revoke all on table cron.job from postgres;
    grant select on table cron.job to postgres with grant option;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_cron_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_cron_access() IS 'Grants access to pg_cron';


--
-- Name: grant_pg_graphql_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_graphql_access() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $_$
DECLARE
    func_is_graphql_resolve bool;
BEGIN
    func_is_graphql_resolve = (
        SELECT n.proname = 'resolve'
        FROM pg_event_trigger_ddl_commands() AS ev
        LEFT JOIN pg_catalog.pg_proc AS n
        ON ev.objid = n.oid
    );

    IF func_is_graphql_resolve
    THEN
        -- Update public wrapper to pass all arguments through to the pg_graphql resolve func
        DROP FUNCTION IF EXISTS graphql_public.graphql;
        create or replace function graphql_public.graphql(
            "operationName" text default null,
            query text default null,
            variables jsonb default null,
            extensions jsonb default null
        )
            returns jsonb
            language sql
        as $$
            select graphql.resolve(
                query := query,
                variables := coalesce(variables, '{}'),
                "operationName" := "operationName",
                extensions := extensions
            );
        $$;

        -- This hook executes when `graphql.resolve` is created. That is not necessarily the last
        -- function in the extension so we need to grant permissions on existing entities AND
        -- update default permissions to any others that are created after `graphql.resolve`
        grant usage on schema graphql to postgres, anon, authenticated, service_role;
        grant select on all tables in schema graphql to postgres, anon, authenticated, service_role;
        grant execute on all functions in schema graphql to postgres, anon, authenticated, service_role;
        grant all on all sequences in schema graphql to postgres, anon, authenticated, service_role;
        alter default privileges in schema graphql grant all on tables to postgres, anon, authenticated, service_role;
        alter default privileges in schema graphql grant all on functions to postgres, anon, authenticated, service_role;
        alter default privileges in schema graphql grant all on sequences to postgres, anon, authenticated, service_role;

        -- Allow postgres role to allow granting usage on graphql and graphql_public schemas to custom roles
        grant usage on schema graphql_public to postgres with grant option;
        grant usage on schema graphql to postgres with grant option;
    END IF;

END;
$_$;


--
-- Name: FUNCTION grant_pg_graphql_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_graphql_access() IS 'Grants access to pg_graphql';


--
-- Name: grant_pg_net_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_net_access() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_net'
  )
  THEN
    IF NOT EXISTS (
      SELECT 1
      FROM pg_roles
      WHERE rolname = 'supabase_functions_admin'
    )
    THEN
      CREATE USER supabase_functions_admin NOINHERIT CREATEROLE LOGIN NOREPLICATION;
    END IF;

    GRANT USAGE ON SCHEMA net TO supabase_functions_admin, postgres, anon, authenticated, service_role;

    IF EXISTS (
      SELECT FROM pg_extension
      WHERE extname = 'pg_net'
      -- all versions in use on existing projects as of 2025-02-20
      -- version 0.12.0 onwards don't need these applied
      AND extversion IN ('0.2', '0.6', '0.7', '0.7.1', '0.8', '0.10.0', '0.11.0')
    ) THEN
      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;

      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;

      REVOKE ALL ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;
      REVOKE ALL ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;

      GRANT EXECUTE ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
      GRANT EXECUTE ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
    END IF;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_net_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_net_access() IS 'Grants access to pg_net';


--
-- Name: pgrst_ddl_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_ddl_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN SELECT * FROM pg_event_trigger_ddl_commands()
  LOOP
    IF cmd.command_tag IN (
      'CREATE SCHEMA', 'ALTER SCHEMA'
    , 'CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO', 'ALTER TABLE'
    , 'CREATE FOREIGN TABLE', 'ALTER FOREIGN TABLE'
    , 'CREATE VIEW', 'ALTER VIEW'
    , 'CREATE MATERIALIZED VIEW', 'ALTER MATERIALIZED VIEW'
    , 'CREATE FUNCTION', 'ALTER FUNCTION'
    , 'CREATE TRIGGER'
    , 'CREATE TYPE', 'ALTER TYPE'
    , 'CREATE RULE'
    , 'COMMENT'
    )
    -- don't notify in case of CREATE TEMP table or other objects created on pg_temp
    AND cmd.schema_name is distinct from 'pg_temp'
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: pgrst_drop_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_drop_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  obj record;
BEGIN
  FOR obj IN SELECT * FROM pg_event_trigger_dropped_objects()
  LOOP
    IF obj.object_type IN (
      'schema'
    , 'table'
    , 'foreign table'
    , 'view'
    , 'materialized view'
    , 'function'
    , 'trigger'
    , 'type'
    , 'rule'
    )
    AND obj.is_temporary IS false -- no pg_temp objects
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: set_graphql_placeholder(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.set_graphql_placeholder() RETURNS event_trigger
    LANGUAGE plpgsql
    AS $_$
    DECLARE
    graphql_is_dropped bool;
    BEGIN
    graphql_is_dropped = (
        SELECT ev.schema_name = 'graphql_public'
        FROM pg_event_trigger_dropped_objects() AS ev
        WHERE ev.schema_name = 'graphql_public'
    );

    IF graphql_is_dropped
    THEN
        create or replace function graphql_public.graphql(
            "operationName" text default null,
            query text default null,
            variables jsonb default null,
            extensions jsonb default null
        )
            returns jsonb
            language plpgsql
        as $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;
    END IF;

    END;
$_$;


--
-- Name: FUNCTION set_graphql_placeholder(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.set_graphql_placeholder() IS 'Reintroduces placeholder function for graphql_public.graphql';


--
-- Name: get_auth(text); Type: FUNCTION; Schema: pgbouncer; Owner: -
--

CREATE FUNCTION pgbouncer.get_auth(p_usename text) RETURNS TABLE(username text, password text)
    LANGUAGE plpgsql SECURITY DEFINER
    AS $_$
begin
    raise debug 'PgBouncer auth request: %', p_usename;

    return query
    select 
        rolname::text, 
        case when rolvaliduntil < now() 
            then null 
            else rolpassword::text 
        end 
    from pg_authid 
    where rolname=$1 and rolcanlogin;
end;
$_$;


--
-- Name: calcular_horas_maestro_periodo(uuid, uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.calcular_horas_maestro_periodo(p_maestro_id uuid, p_periodo_id uuid) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    total_horas INTEGER;
BEGIN
    SELECT COALESCE(SUM(horas_semanales), 0)
    INTO total_horas
    FROM public.asignaciones_carga
    WHERE maestro_id = p_maestro_id
    AND periodo_id = p_periodo_id;
    
    RETURN total_horas;
END;
$$;


--
-- Name: check_single_admin(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_single_admin() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    admin_count INTEGER;
BEGIN
    -- Si el nuevo usuario es administrador
    IF NEW.role = 'administrador' THEN
        -- Contar cuántos administradores existen (excluyendo el actual)
        SELECT COUNT(*)
        INTO admin_count
        FROM public.usuarios
        WHERE role = 'administrador'
        AND id != NEW.id;

        -- Si ya existe un admin, lanzar error
        IF admin_count > 0 THEN
            RAISE EXCEPTION 'Ya existe un administrador en el sistema. Solo se permite un administrador.';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: cleanup_orphan_user(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.cleanup_orphan_user(user_email text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    DELETE FROM auth.users
    WHERE email = user_email
    AND id NOT IN (SELECT id FROM public.usuarios);
END;
$$;


--
-- Name: delete_auth_user(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.delete_auth_user() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    -- Eliminar el usuario de auth.users
    DELETE FROM auth.users WHERE id = OLD.id;
    RETURN OLD;
END;
$$;


--
-- Name: ensure_single_active_periodo(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ensure_single_active_periodo() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Si estamos activando este período, desactivar todos los demás
    IF NEW.activo = true THEN
        UPDATE public.periodos_academicos
        SET activo = false
        WHERE id != NEW.id AND activo = true;
    END IF;
    
    RETURN NEW;
END;
$$;


--
-- Name: get_asignaciones_periodo(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_asignaciones_periodo(p_periodo_id uuid) RETURNS TABLE(asignacion_id uuid, maestro_nombre character varying, asignatura_nombre character varying, carrera_nombre character varying, semestre integer, grupo character varying, horas_semanales integer, estado character varying)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    SELECT 
        ac.id,
        m.nombre,
        a.nombre,
        c.nombre,
        ac.semestre,
        ac.grupo,
        ac.horas_semanales,
        ac.estado
    FROM public.asignaciones_carga ac
    JOIN public.maestros m ON ac.maestro_id = m.id
    JOIN public.asignaturas a ON ac.asignatura_id = a.id
    JOIN public.carreras c ON ac.carrera_id = c.id
    WHERE ac.periodo_id = p_periodo_id
    ORDER BY c.nombre, ac.semestre, a.nombre, ac.grupo;
END;
$$;


--
-- Name: get_disponibilidad_horas(uuid, uuid, uuid, uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_disponibilidad_horas(p_maestro_id uuid, p_periodo_id uuid, p_asignatura_id uuid DEFAULT NULL::uuid, p_asignacion_id uuid DEFAULT NULL::uuid) RETURNS TABLE(maestro_max_horas integer, maestro_horas_asignadas numeric, maestro_horas_disponibles numeric, asignatura_total_horas integer, asignatura_horas_asignadas numeric, asignatura_horas_disponibles numeric)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    WITH maestro_info AS (
        SELECT 
            m.max_horas_semanales,
            COALESCE(SUM(ac.horas_semanales), 0) as horas_usadas
        FROM public.maestros m
        LEFT JOIN public.asignaciones_carga ac 
            ON ac.maestro_id = m.id 
            AND ac.periodo_id = p_periodo_id
            AND (p_asignacion_id IS NULL OR ac.id != p_asignacion_id)
        WHERE m.id = p_maestro_id
        GROUP BY m.id, m.max_horas_semanales
    ),
    asignatura_info AS (
        SELECT 
            a.horas_semanales as total_horas,
            COALESCE(SUM(ac.horas_semanales), 0) as horas_usadas
        FROM public.asignaturas a
        LEFT JOIN public.asignaciones_carga ac 
            ON ac.asignatura_id = a.id 
            AND ac.periodo_id = p_periodo_id
            AND (p_asignacion_id IS NULL OR ac.id != p_asignacion_id)
        WHERE a.id = p_asignatura_id OR p_asignatura_id IS NULL
        GROUP BY a.id, a.horas_semanales
        LIMIT 1
    )
    SELECT 
        mi.max_horas_semanales::INTEGER,
        mi.horas_usadas,
        (COALESCE(mi.max_horas_semanales, 0) - mi.horas_usadas),
        ai.total_horas::INTEGER,
        ai.horas_usadas,
        (COALESCE(ai.total_horas, 0) - ai.horas_usadas)
    FROM maestro_info mi
    CROSS JOIN asignatura_info ai;
END;
$$;


--
-- Name: get_user_role(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_user_role() RETURNS text
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    RETURN (SELECT role FROM public.usuarios WHERE id = auth.uid());
END;
$$;


--
-- Name: FUNCTION get_user_role(); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.get_user_role() IS 'Obtiene el rol del usuario autenticado actual desde la base de datos';


--
-- Name: handle_new_user(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.handle_new_user() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE
    v_nombre TEXT;
    v_role TEXT;
BEGIN
    -- Extraer valores de metadatos
    v_nombre := COALESCE(NEW.raw_user_meta_data->>'nombre', NEW.email);
    v_role := COALESCE(NEW.raw_user_meta_data->>'role', 'maestro');
    
    -- Insertar en tabla usuarios
    INSERT INTO public.usuarios (id, email, nombre, role, created_at, updated_at)
    VALUES (
        NEW.id,
        NEW.email,
        v_nombre,
        v_role,
        NOW(),
        NOW()
    );
    
    -- 🆕 SIEMPRE crear registro en maestros (para todos los roles)
    INSERT INTO public.maestros (
        email,
        nombre,
        especialidad,
        dias_disponibles,
        horas_disponibilidad,
        created_at,
        updated_at
    )
    SELECT 
        NEW.email,
        v_nombre,
        CASE 
            WHEN v_role = 'administrador' THEN 'Administración'
            WHEN v_role = 'jefe_academico' THEN 'Gestión Académica'
            WHEN v_role = 'supervisor' THEN 'Supervisión'
            ELSE 'Sin especificar'
        END,
        ARRAY[]::text[],
        '[]'::jsonb,
        NOW(),
        NOW()
    WHERE NOT EXISTS (
        SELECT 1 FROM public.maestros WHERE email = NEW.email
    );
    
    RETURN NEW;
EXCEPTION
    WHEN OTHERS THEN
        RAISE WARNING 'Error en handle_new_user: % %', SQLERRM, SQLSTATE;
        RAISE;
END;
$$;


--
-- Name: has_permission(text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.has_permission(module text, action text) RETURNS boolean
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    user_role TEXT;
BEGIN
    user_role := get_user_role();
    
    -- Administrador tiene todos los permisos
    IF user_role = 'administrador' THEN
        RETURN TRUE;
    END IF;
    
    -- Jefe Académico
    IF user_role = 'jefe_academico' THEN
        RETURN module IN ('maestros', 'carreras', 'reticula', 'periodos', 'carga', 'horarios') 
               AND action IN ('view', 'create', 'edit');
    END IF;
    
    -- Supervisor (solo lectura)
    IF user_role = 'supervisor' THEN
        RETURN action = 'view';
    END IF;
    
    -- Maestro (solo sus propios datos)
    IF user_role = 'maestro' THEN
        RETURN module IN ('dashboard', 'mi-perfil', 'horarios', 'reportes') 
               AND action = 'view';
    END IF;
    
    RETURN FALSE;
END;
$$;


--
-- Name: FUNCTION has_permission(module text, action text); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.has_permission(module text, action text) IS 'Verifica si el usuario actual tiene permiso para realizar una acción en un módulo';


--
-- Name: log_role_change(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.log_role_change() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    prev_role TEXT;
BEGIN
    -- Obtener el rol anterior dependiendo de la operación
    IF TG_OP = 'INSERT' THEN
        prev_role := NULL;
    ELSE
        prev_role := OLD.role;
    END IF;
    
    -- Registrar cambio si es INSERT o si el rol cambió en UPDATE
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND OLD.role != NEW.role) THEN
        INSERT INTO public.audit_role_changes (user_id, changed_by, old_role, new_role)
        VALUES (NEW.id, auth.uid(), prev_role, NEW.role);
    END IF;
    
    RETURN NEW;
END;
$$;


--
-- Name: FUNCTION log_role_change(); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.log_role_change() IS 'Registra todos los cambios de roles en la tabla de auditoría';


--
-- Name: obtener_limite_horas_maestro(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.obtener_limite_horas_maestro(p_maestro_id uuid) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_limite INTEGER;
BEGIN
    SELECT COALESCE(p.horas_semanales, m.max_horas_semanales, 40)
    INTO v_limite
    FROM public.maestros m
    LEFT JOIN public.plazas p ON m.plaza_id = p.id
    WHERE m.id = p_maestro_id;
    
    RETURN v_limite;
END;
$$;


--
-- Name: FUNCTION obtener_limite_horas_maestro(p_maestro_id uuid); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.obtener_limite_horas_maestro(p_maestro_id uuid) IS 'Obtiene el límite de horas semanales de un maestro. Prioriza plaza_id, luego max_horas_semanales, default 40.';


--
-- Name: prevent_privilege_escalation(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.prevent_privilege_escalation() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    current_user_role TEXT;
    role_changed BOOLEAN;
BEGIN
    current_user_role := (SELECT role FROM public.usuarios WHERE id = auth.uid());
    
    -- Determinar si el rol cambió
    IF TG_OP = 'INSERT' THEN
        role_changed := TRUE;
    ELSE
        role_changed := (NEW.role != OLD.role);
    END IF;
    
    -- Un usuario no puede asignarse un rol superior a sí mismo
    IF NEW.id = auth.uid() AND role_changed THEN
        -- Solo administradores pueden cambiar roles a administrador o jefe_academico
        IF NEW.role IN ('administrador', 'jefe_academico') 
           AND current_user_role != 'administrador' THEN
            RAISE EXCEPTION 'No puedes asignarte un rol superior';
        END IF;
    END IF;
    
    RETURN NEW;
END;
$$;


--
-- Name: FUNCTION prevent_privilege_escalation(); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.prevent_privilege_escalation() IS 'Previene que usuarios se asignen roles superiores a sí mismos';


--
-- Name: update_asignacion_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_asignacion_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;


--
-- Name: update_configuracion_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_configuracion_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;


--
-- Name: update_periodo_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_periodo_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;


--
-- Name: update_plazas_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_plazas_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


--
-- Name: validar_horas_asignatura(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_horas_asignatura() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_horas_asignatura INTEGER;
    v_horas_asignadas NUMERIC;
    v_horas_nuevas INTEGER;
BEGIN
    -- Obtener las horas semanales de la asignatura
    SELECT horas_semanales INTO v_horas_asignatura
    FROM public.asignaturas
    WHERE id = NEW.asignatura_id;

    -- Si no tiene horas definidas, permitir
    IF v_horas_asignatura IS NULL OR v_horas_asignatura = 0 THEN
        RETURN NEW;
    END IF;

    -- Calcular horas ya asignadas a esta asignatura en este período (excluyendo la asignación actual si es UPDATE)
    SELECT COALESCE(SUM(horas_semanales), 0) INTO v_horas_asignadas
    FROM public.asignaciones_carga
    WHERE asignatura_id = NEW.asignatura_id
      AND periodo_id = NEW.periodo_id
      AND (TG_OP = 'INSERT' OR id != NEW.id);

    -- Calcular horas nuevas totales
    v_horas_nuevas := v_horas_asignadas + NEW.horas_semanales;

    -- Validar que no exceda el total de horas de la asignatura
    IF v_horas_nuevas > v_horas_asignatura THEN
        RAISE EXCEPTION 'La asignatura tiene % horas semanales definidas. Ya hay % horas asignadas en grupos. Asignar % horas más excedería el total.',
            v_horas_asignatura, v_horas_asignadas, NEW.horas_semanales
            USING HINT = 'Reduce las horas de esta asignación o elimina otros grupos de esta asignatura.';
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: validar_horas_maestro(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validar_horas_maestro() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_max_horas INTEGER;
    v_horas_actuales NUMERIC;
    v_horas_nuevas INTEGER;
BEGIN
    -- Obtener el máximo de horas del maestro
    SELECT max_horas_semanales INTO v_max_horas
    FROM public.maestros
    WHERE id = NEW.maestro_id;

    -- Si no tiene límite, permitir
    IF v_max_horas IS NULL OR v_max_horas = 0 THEN
        RETURN NEW;
    END IF;

    -- Calcular horas actuales del maestro en este período (excluyendo la asignación actual si es UPDATE)
    SELECT COALESCE(SUM(horas_semanales), 0) INTO v_horas_actuales
    FROM public.asignaciones_carga
    WHERE maestro_id = NEW.maestro_id
      AND periodo_id = NEW.periodo_id
      AND (TG_OP = 'INSERT' OR id != NEW.id);

    -- Calcular horas nuevas totales
    v_horas_nuevas := v_horas_actuales + NEW.horas_semanales;

    -- Validar que no exceda el máximo
    IF v_horas_nuevas > v_max_horas THEN
        RAISE EXCEPTION 'El maestro ya tiene % horas asignadas. Asignar % horas más excedería su límite de % horas semanales.',
            v_horas_actuales, NEW.horas_semanales, v_max_horas
            USING HINT = 'Reduce las horas de esta asignación o elimina otras asignaciones del maestro.';
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: apply_rls(jsonb, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.apply_rls(wal jsonb, max_record_bytes integer DEFAULT (1024 * 1024)) RETURNS SETOF realtime.wal_rls
    LANGUAGE plpgsql
    AS $$
declare
-- Regclass of the table e.g. public.notes
entity_ regclass = (quote_ident(wal ->> 'schema') || '.' || quote_ident(wal ->> 'table'))::regclass;

-- I, U, D, T: insert, update ...
action realtime.action = (
    case wal ->> 'action'
        when 'I' then 'INSERT'
        when 'U' then 'UPDATE'
        when 'D' then 'DELETE'
        else 'ERROR'
    end
);

-- Is row level security enabled for the table
is_rls_enabled bool = relrowsecurity from pg_class where oid = entity_;

subscriptions realtime.subscription[] = array_agg(subs)
    from
        realtime.subscription subs
    where
        subs.entity = entity_;

-- Subscription vars
roles regrole[] = array_agg(distinct us.claims_role::text)
    from
        unnest(subscriptions) us;

working_role regrole;
claimed_role regrole;
claims jsonb;

subscription_id uuid;
subscription_has_access bool;
visible_to_subscription_ids uuid[] = '{}';

-- structured info for wal's columns
columns realtime.wal_column[];
-- previous identity values for update/delete
old_columns realtime.wal_column[];

error_record_exceeds_max_size boolean = octet_length(wal::text) > max_record_bytes;

-- Primary jsonb output for record
output jsonb;

begin
perform set_config('role', null, true);

columns =
    array_agg(
        (
            x->>'name',
            x->>'type',
            x->>'typeoid',
            realtime.cast(
                (x->'value') #>> '{}',
                coalesce(
                    (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                    (x->>'type')::regtype
                )
            ),
            (pks ->> 'name') is not null,
            true
        )::realtime.wal_column
    )
    from
        jsonb_array_elements(wal -> 'columns') x
        left join jsonb_array_elements(wal -> 'pk') pks
            on (x ->> 'name') = (pks ->> 'name');

old_columns =
    array_agg(
        (
            x->>'name',
            x->>'type',
            x->>'typeoid',
            realtime.cast(
                (x->'value') #>> '{}',
                coalesce(
                    (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                    (x->>'type')::regtype
                )
            ),
            (pks ->> 'name') is not null,
            true
        )::realtime.wal_column
    )
    from
        jsonb_array_elements(wal -> 'identity') x
        left join jsonb_array_elements(wal -> 'pk') pks
            on (x ->> 'name') = (pks ->> 'name');

for working_role in select * from unnest(roles) loop

    -- Update `is_selectable` for columns and old_columns
    columns =
        array_agg(
            (
                c.name,
                c.type_name,
                c.type_oid,
                c.value,
                c.is_pkey,
                pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
            )::realtime.wal_column
        )
        from
            unnest(columns) c;

    old_columns =
            array_agg(
                (
                    c.name,
                    c.type_name,
                    c.type_oid,
                    c.value,
                    c.is_pkey,
                    pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                )::realtime.wal_column
            )
            from
                unnest(old_columns) c;

    if action <> 'DELETE' and count(1) = 0 from unnest(columns) c where c.is_pkey then
        return next (
            jsonb_build_object(
                'schema', wal ->> 'schema',
                'table', wal ->> 'table',
                'type', action
            ),
            is_rls_enabled,
            -- subscriptions is already filtered by entity
            (select array_agg(s.subscription_id) from unnest(subscriptions) as s where claims_role = working_role),
            array['Error 400: Bad Request, no primary key']
        )::realtime.wal_rls;

    -- The claims role does not have SELECT permission to the primary key of entity
    elsif action <> 'DELETE' and sum(c.is_selectable::int) <> count(1) from unnest(columns) c where c.is_pkey then
        return next (
            jsonb_build_object(
                'schema', wal ->> 'schema',
                'table', wal ->> 'table',
                'type', action
            ),
            is_rls_enabled,
            (select array_agg(s.subscription_id) from unnest(subscriptions) as s where claims_role = working_role),
            array['Error 401: Unauthorized']
        )::realtime.wal_rls;

    else
        output = jsonb_build_object(
            'schema', wal ->> 'schema',
            'table', wal ->> 'table',
            'type', action,
            'commit_timestamp', to_char(
                ((wal ->> 'timestamp')::timestamptz at time zone 'utc'),
                'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'
            ),
            'columns', (
                select
                    jsonb_agg(
                        jsonb_build_object(
                            'name', pa.attname,
                            'type', pt.typname
                        )
                        order by pa.attnum asc
                    )
                from
                    pg_attribute pa
                    join pg_type pt
                        on pa.atttypid = pt.oid
                where
                    attrelid = entity_
                    and attnum > 0
                    and pg_catalog.has_column_privilege(working_role, entity_, pa.attname, 'SELECT')
            )
        )
        -- Add "record" key for insert and update
        || case
            when action in ('INSERT', 'UPDATE') then
                jsonb_build_object(
                    'record',
                    (
                        select
                            jsonb_object_agg(
                                -- if unchanged toast, get column name and value from old record
                                coalesce((c).name, (oc).name),
                                case
                                    when (c).name is null then (oc).value
                                    else (c).value
                                end
                            )
                        from
                            unnest(columns) c
                            full outer join unnest(old_columns) oc
                                on (c).name = (oc).name
                        where
                            coalesce((c).is_selectable, (oc).is_selectable)
                            and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                    )
                )
            else '{}'::jsonb
        end
        -- Add "old_record" key for update and delete
        || case
            when action = 'UPDATE' then
                jsonb_build_object(
                        'old_record',
                        (
                            select jsonb_object_agg((c).name, (c).value)
                            from unnest(old_columns) c
                            where
                                (c).is_selectable
                                and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                        )
                    )
            when action = 'DELETE' then
                jsonb_build_object(
                    'old_record',
                    (
                        select jsonb_object_agg((c).name, (c).value)
                        from unnest(old_columns) c
                        where
                            (c).is_selectable
                            and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                            and ( not is_rls_enabled or (c).is_pkey ) -- if RLS enabled, we can't secure deletes so filter to pkey
                    )
                )
            else '{}'::jsonb
        end;

        -- Create the prepared statement
        if is_rls_enabled and action <> 'DELETE' then
            if (select 1 from pg_prepared_statements where name = 'walrus_rls_stmt' limit 1) > 0 then
                deallocate walrus_rls_stmt;
            end if;
            execute realtime.build_prepared_statement_sql('walrus_rls_stmt', entity_, columns);
        end if;

        visible_to_subscription_ids = '{}';

        for subscription_id, claims in (
                select
                    subs.subscription_id,
                    subs.claims
                from
                    unnest(subscriptions) subs
                where
                    subs.entity = entity_
                    and subs.claims_role = working_role
                    and (
                        realtime.is_visible_through_filters(columns, subs.filters)
                        or (
                          action = 'DELETE'
                          and realtime.is_visible_through_filters(old_columns, subs.filters)
                        )
                    )
        ) loop

            if not is_rls_enabled or action = 'DELETE' then
                visible_to_subscription_ids = visible_to_subscription_ids || subscription_id;
            else
                -- Check if RLS allows the role to see the record
                perform
                    -- Trim leading and trailing quotes from working_role because set_config
                    -- doesn't recognize the role as valid if they are included
                    set_config('role', trim(both '"' from working_role::text), true),
                    set_config('request.jwt.claims', claims::text, true);

                execute 'execute walrus_rls_stmt' into subscription_has_access;

                if subscription_has_access then
                    visible_to_subscription_ids = visible_to_subscription_ids || subscription_id;
                end if;
            end if;
        end loop;

        perform set_config('role', null, true);

        return next (
            output,
            is_rls_enabled,
            visible_to_subscription_ids,
            case
                when error_record_exceeds_max_size then array['Error 413: Payload Too Large']
                else '{}'
            end
        )::realtime.wal_rls;

    end if;
end loop;

perform set_config('role', null, true);
end;
$$;


--
-- Name: broadcast_changes(text, text, text, text, text, record, record, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.broadcast_changes(topic_name text, event_name text, operation text, table_name text, table_schema text, new record, old record, level text DEFAULT 'ROW'::text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    -- Declare a variable to hold the JSONB representation of the row
    row_data jsonb := '{}'::jsonb;
BEGIN
    IF level = 'STATEMENT' THEN
        RAISE EXCEPTION 'function can only be triggered for each row, not for each statement';
    END IF;
    -- Check the operation type and handle accordingly
    IF operation = 'INSERT' OR operation = 'UPDATE' OR operation = 'DELETE' THEN
        row_data := jsonb_build_object('old_record', OLD, 'record', NEW, 'operation', operation, 'table', table_name, 'schema', table_schema);
        PERFORM realtime.send (row_data, event_name, topic_name);
    ELSE
        RAISE EXCEPTION 'Unexpected operation type: %', operation;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to process the row: %', SQLERRM;
END;

$$;


--
-- Name: build_prepared_statement_sql(text, regclass, realtime.wal_column[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.build_prepared_statement_sql(prepared_statement_name text, entity regclass, columns realtime.wal_column[]) RETURNS text
    LANGUAGE sql
    AS $$
      /*
      Builds a sql string that, if executed, creates a prepared statement to
      tests retrive a row from *entity* by its primary key columns.
      Example
          select realtime.build_prepared_statement_sql('public.notes', '{"id"}'::text[], '{"bigint"}'::text[])
      */
          select
      'prepare ' || prepared_statement_name || ' as
          select
              exists(
                  select
                      1
                  from
                      ' || entity || '
                  where
                      ' || string_agg(quote_ident(pkc.name) || '=' || quote_nullable(pkc.value #>> '{}') , ' and ') || '
              )'
          from
              unnest(columns) pkc
          where
              pkc.is_pkey
          group by
              entity
      $$;


--
-- Name: cast(text, regtype); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime."cast"(val text, type_ regtype) RETURNS jsonb
    LANGUAGE plpgsql IMMUTABLE
    AS $$
    declare
      res jsonb;
    begin
      execute format('select to_jsonb(%L::'|| type_::text || ')', val)  into res;
      return res;
    end
    $$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text) RETURNS boolean
    LANGUAGE plpgsql IMMUTABLE
    AS $$
      /*
      Casts *val_1* and *val_2* as type *type_* and check the *op* condition for truthiness
      */
      declare
          op_symbol text = (
              case
                  when op = 'eq' then '='
                  when op = 'neq' then '!='
                  when op = 'lt' then '<'
                  when op = 'lte' then '<='
                  when op = 'gt' then '>'
                  when op = 'gte' then '>='
                  when op = 'in' then '= any'
                  else 'UNKNOWN OP'
              end
          );
          res boolean;
      begin
          execute format(
              'select %L::'|| type_::text || ' ' || op_symbol
              || ' ( %L::'
              || (
                  case
                      when op = 'in' then type_::text || '[]'
                      else type_::text end
              )
              || ')', val_1, val_2) into res;
          return res;
      end;
      $$;


--
-- Name: is_visible_through_filters(realtime.wal_column[], realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.is_visible_through_filters(columns realtime.wal_column[], filters realtime.user_defined_filter[]) RETURNS boolean
    LANGUAGE sql IMMUTABLE
    AS $_$
    /*
    Should the record be visible (true) or filtered out (false) after *filters* are applied
    */
        select
            -- Default to allowed when no filters present
            $2 is null -- no filters. this should not happen because subscriptions has a default
            or array_length($2, 1) is null -- array length of an empty array is null
            or bool_and(
                coalesce(
                    realtime.check_equality_op(
                        op:=f.op,
                        type_:=coalesce(
                            col.type_oid::regtype, -- null when wal2json version <= 2.4
                            col.type_name::regtype
                        ),
                        -- cast jsonb to text
                        val_1:=col.value #>> '{}',
                        val_2:=f.value
                    ),
                    false -- if null, filter does not match
                )
            )
        from
            unnest(filters) f
            join unnest(columns) col
                on f.column_name = col.name;
    $_$;


--
-- Name: list_changes(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS SETOF realtime.wal_rls
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
      with pub as (
        select
          concat_ws(
            ',',
            case when bool_or(pubinsert) then 'insert' else null end,
            case when bool_or(pubupdate) then 'update' else null end,
            case when bool_or(pubdelete) then 'delete' else null end
          ) as w2j_actions,
          coalesce(
            string_agg(
              realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
              ','
            ) filter (where ppt.tablename is not null and ppt.tablename not like '% %'),
            ''
          ) w2j_add_tables
        from
          pg_publication pp
          left join pg_publication_tables ppt
            on pp.pubname = ppt.pubname
        where
          pp.pubname = publication
        group by
          pp.pubname
        limit 1
      ),
      w2j as (
        select
          x.*, pub.w2j_add_tables
        from
          pub,
          pg_logical_slot_get_changes(
            slot_name, null, max_changes,
            'include-pk', 'true',
            'include-transaction', 'false',
            'include-timestamp', 'true',
            'include-type-oids', 'true',
            'format-version', '2',
            'actions', pub.w2j_actions,
            'add-tables', pub.w2j_add_tables
          ) x
      )
      select
        xyz.wal,
        xyz.is_rls_enabled,
        xyz.subscription_ids,
        xyz.errors
      from
        w2j,
        realtime.apply_rls(
          wal := w2j.data::jsonb,
          max_record_bytes := max_record_bytes
        ) xyz(wal, is_rls_enabled, subscription_ids, errors)
      where
        w2j.w2j_add_tables <> ''
        and xyz.subscription_ids[1] is not null
    $$;


--
-- Name: quote_wal2json(regclass); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.quote_wal2json(entity regclass) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
      select
        (
          select string_agg('' || ch,'')
          from unnest(string_to_array(nsp.nspname::text, null)) with ordinality x(ch, idx)
          where
            not (x.idx = 1 and x.ch = '"')
            and not (
              x.idx = array_length(string_to_array(nsp.nspname::text, null), 1)
              and x.ch = '"'
            )
        )
        || '.'
        || (
          select string_agg('' || ch,'')
          from unnest(string_to_array(pc.relname::text, null)) with ordinality x(ch, idx)
          where
            not (x.idx = 1 and x.ch = '"')
            and not (
              x.idx = array_length(string_to_array(nsp.nspname::text, null), 1)
              and x.ch = '"'
            )
          )
      from
        pg_class pc
        join pg_namespace nsp
          on pc.relnamespace = nsp.oid
      where
        pc.oid = entity
    $$;


--
-- Name: send(jsonb, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send(payload jsonb, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
  final_payload jsonb;
BEGIN
  BEGIN
    -- Generate a new UUID for the id
    generated_id := gen_random_uuid();

    -- Check if payload has an 'id' key, if not, add the generated UUID
    IF payload ? 'id' THEN
      final_payload := payload;
    ELSE
      final_payload := jsonb_set(payload, '{id}', to_jsonb(generated_id));
    END IF;

    -- Set the topic configuration
    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    -- Attempt to insert the message
    INSERT INTO realtime.messages (id, payload, event, topic, private, extension)
    VALUES (generated_id, final_payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      -- Capture and notify the error
      RAISE WARNING 'ErrorSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: subscription_check_filters(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.subscription_check_filters() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    /*
    Validates that the user defined filters for a subscription:
    - refer to valid columns that the claimed role may access
    - values are coercable to the correct column type
    */
    declare
        col_names text[] = coalesce(
                array_agg(c.column_name order by c.ordinal_position),
                '{}'::text[]
            )
            from
                information_schema.columns c
            where
                format('%I.%I', c.table_schema, c.table_name)::regclass = new.entity
                and pg_catalog.has_column_privilege(
                    (new.claims ->> 'role'),
                    format('%I.%I', c.table_schema, c.table_name)::regclass,
                    c.column_name,
                    'SELECT'
                );
        filter realtime.user_defined_filter;
        col_type regtype;

        in_val jsonb;
    begin
        for filter in select * from unnest(new.filters) loop
            -- Filtered column is valid
            if not filter.column_name = any(col_names) then
                raise exception 'invalid column for filter %', filter.column_name;
            end if;

            -- Type is sanitized and safe for string interpolation
            col_type = (
                select atttypid::regtype
                from pg_catalog.pg_attribute
                where attrelid = new.entity
                      and attname = filter.column_name
            );
            if col_type is null then
                raise exception 'failed to lookup type for column %', filter.column_name;
            end if;

            -- Set maximum number of entries for in filter
            if filter.op = 'in'::realtime.equality_op then
                in_val = realtime.cast(filter.value, (col_type::text || '[]')::regtype);
                if coalesce(jsonb_array_length(in_val), 0) > 100 then
                    raise exception 'too many values for `in` filter. Maximum 100';
                end if;
            else
                -- raises an exception if value is not coercable to type
                perform realtime.cast(filter.value, col_type);
            end if;

        end loop;

        -- Apply consistent order to filters so the unique constraint on
        -- (subscription_id, entity, filters) can't be tricked by a different filter order
        new.filters = coalesce(
            array_agg(f order by f.column_name, f.op, f.value),
            '{}'
        ) from unnest(new.filters) f;

        return new;
    end;
    $$;


--
-- Name: to_regrole(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.to_regrole(role_name text) RETURNS regrole
    LANGUAGE sql IMMUTABLE
    AS $$ select role_name::regrole $$;


--
-- Name: topic(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.topic() RETURNS text
    LANGUAGE sql STABLE
    AS $$
select nullif(current_setting('realtime.topic', true), '')::text;
$$;


--
-- Name: add_prefixes(text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.add_prefixes(_bucket_id text, _name text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    prefixes text[];
BEGIN
    prefixes := "storage"."get_prefixes"("_name");

    IF array_length(prefixes, 1) > 0 THEN
        INSERT INTO storage.prefixes (name, bucket_id)
        SELECT UNNEST(prefixes) as name, "_bucket_id" ON CONFLICT DO NOTHING;
    END IF;
END;
$$;


--
-- Name: can_insert_object(text, text, uuid, jsonb); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.can_insert_object(bucketid text, name text, owner uuid, metadata jsonb) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO "storage"."objects" ("bucket_id", "name", "owner", "metadata") VALUES (bucketid, name, owner, metadata);
  -- hack to rollback the successful insert
  RAISE sqlstate 'PT200' using
  message = 'ROLLBACK',
  detail = 'rollback successful insert';
END
$$;


--
-- Name: delete_leaf_prefixes(text[], text[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_leaf_prefixes(bucket_ids text[], names text[]) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_rows_deleted integer;
BEGIN
    LOOP
        WITH candidates AS (
            SELECT DISTINCT
                t.bucket_id,
                unnest(storage.get_prefixes(t.name)) AS name
            FROM unnest(bucket_ids, names) AS t(bucket_id, name)
        ),
        uniq AS (
             SELECT
                 bucket_id,
                 name,
                 storage.get_level(name) AS level
             FROM candidates
             WHERE name <> ''
             GROUP BY bucket_id, name
        ),
        leaf AS (
             SELECT
                 p.bucket_id,
                 p.name,
                 p.level
             FROM storage.prefixes AS p
                  JOIN uniq AS u
                       ON u.bucket_id = p.bucket_id
                           AND u.name = p.name
                           AND u.level = p.level
             WHERE NOT EXISTS (
                 SELECT 1
                 FROM storage.objects AS o
                 WHERE o.bucket_id = p.bucket_id
                   AND o.level = p.level + 1
                   AND o.name COLLATE "C" LIKE p.name || '/%'
             )
             AND NOT EXISTS (
                 SELECT 1
                 FROM storage.prefixes AS c
                 WHERE c.bucket_id = p.bucket_id
                   AND c.level = p.level + 1
                   AND c.name COLLATE "C" LIKE p.name || '/%'
             )
        )
        DELETE
        FROM storage.prefixes AS p
            USING leaf AS l
        WHERE p.bucket_id = l.bucket_id
          AND p.name = l.name
          AND p.level = l.level;

        GET DIAGNOSTICS v_rows_deleted = ROW_COUNT;
        EXIT WHEN v_rows_deleted = 0;
    END LOOP;
END;
$$;


--
-- Name: delete_prefix(text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_prefix(_bucket_id text, _name text) RETURNS boolean
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
BEGIN
    -- Check if we can delete the prefix
    IF EXISTS(
        SELECT FROM "storage"."prefixes"
        WHERE "prefixes"."bucket_id" = "_bucket_id"
          AND level = "storage"."get_level"("_name") + 1
          AND "prefixes"."name" COLLATE "C" LIKE "_name" || '/%'
        LIMIT 1
    )
    OR EXISTS(
        SELECT FROM "storage"."objects"
        WHERE "objects"."bucket_id" = "_bucket_id"
          AND "storage"."get_level"("objects"."name") = "storage"."get_level"("_name") + 1
          AND "objects"."name" COLLATE "C" LIKE "_name" || '/%'
        LIMIT 1
    ) THEN
    -- There are sub-objects, skip deletion
    RETURN false;
    ELSE
        DELETE FROM "storage"."prefixes"
        WHERE "prefixes"."bucket_id" = "_bucket_id"
          AND level = "storage"."get_level"("_name")
          AND "prefixes"."name" = "_name";
        RETURN true;
    END IF;
END;
$$;


--
-- Name: delete_prefix_hierarchy_trigger(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_prefix_hierarchy_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    prefix text;
BEGIN
    prefix := "storage"."get_prefix"(OLD."name");

    IF coalesce(prefix, '') != '' THEN
        PERFORM "storage"."delete_prefix"(OLD."bucket_id", prefix);
    END IF;

    RETURN OLD;
END;
$$;


--
-- Name: enforce_bucket_name_length(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_name_length() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    if length(new.name) > 100 then
        raise exception 'bucket name "%" is too long (% characters). Max is 100.', new.name, length(new.name);
    end if;
    return new;
end;
$$;


--
-- Name: extension(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.extension(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
    _filename text;
BEGIN
    SELECT string_to_array(name, '/') INTO _parts;
    SELECT _parts[array_length(_parts,1)] INTO _filename;
    RETURN reverse(split_part(reverse(_filename), '.', 1));
END
$$;


--
-- Name: filename(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.filename(name text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
_parts text[];
BEGIN
	select string_to_array(name, '/') into _parts;
	return _parts[array_length(_parts,1)];
END
$$;


--
-- Name: foldername(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.foldername(name text) RETURNS text[]
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Return everything except the last segment
    RETURN _parts[1 : array_length(_parts,1) - 1];
END
$$;


--
-- Name: get_level(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_level(name text) RETURNS integer
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
SELECT array_length(string_to_array("name", '/'), 1);
$$;


--
-- Name: get_prefix(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_prefix(name text) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $_$
SELECT
    CASE WHEN strpos("name", '/') > 0 THEN
             regexp_replace("name", '[\/]{1}[^\/]+\/?$', '')
         ELSE
             ''
        END;
$_$;


--
-- Name: get_prefixes(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_prefixes(name text) RETURNS text[]
    LANGUAGE plpgsql IMMUTABLE STRICT
    AS $$
DECLARE
    parts text[];
    prefixes text[];
    prefix text;
BEGIN
    -- Split the name into parts by '/'
    parts := string_to_array("name", '/');
    prefixes := '{}';

    -- Construct the prefixes, stopping one level below the last part
    FOR i IN 1..array_length(parts, 1) - 1 LOOP
            prefix := array_to_string(parts[1:i], '/');
            prefixes := array_append(prefixes, prefix);
    END LOOP;

    RETURN prefixes;
END;
$$;


--
-- Name: get_size_by_bucket(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_size_by_bucket() RETURNS TABLE(size bigint, bucket_id text)
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    return query
        select sum((metadata->>'size')::bigint) as size, obj.bucket_id
        from "storage".objects as obj
        group by obj.bucket_id;
END
$$;


--
-- Name: list_multipart_uploads_with_delimiter(text, text, text, integer, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_multipart_uploads_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, next_key_token text DEFAULT ''::text, next_upload_token text DEFAULT ''::text) RETURNS TABLE(key text, id text, created_at timestamp with time zone)
    LANGUAGE plpgsql
    AS $_$
BEGIN
    RETURN QUERY EXECUTE
        'SELECT DISTINCT ON(key COLLATE "C") * from (
            SELECT
                CASE
                    WHEN position($2 IN substring(key from length($1) + 1)) > 0 THEN
                        substring(key from 1 for length($1) + position($2 IN substring(key from length($1) + 1)))
                    ELSE
                        key
                END AS key, id, created_at
            FROM
                storage.s3_multipart_uploads
            WHERE
                bucket_id = $5 AND
                key ILIKE $1 || ''%'' AND
                CASE
                    WHEN $4 != '''' AND $6 = '''' THEN
                        CASE
                            WHEN position($2 IN substring(key from length($1) + 1)) > 0 THEN
                                substring(key from 1 for length($1) + position($2 IN substring(key from length($1) + 1))) COLLATE "C" > $4
                            ELSE
                                key COLLATE "C" > $4
                            END
                    ELSE
                        true
                END AND
                CASE
                    WHEN $6 != '''' THEN
                        id COLLATE "C" > $6
                    ELSE
                        true
                    END
            ORDER BY
                key COLLATE "C" ASC, created_at ASC) as e order by key COLLATE "C" LIMIT $3'
        USING prefix_param, delimiter_param, max_keys, next_key_token, bucket_id, next_upload_token;
END;
$_$;


--
-- Name: list_objects_with_delimiter(text, text, text, integer, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_objects_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, start_after text DEFAULT ''::text, next_token text DEFAULT ''::text) RETURNS TABLE(name text, id uuid, metadata jsonb, updated_at timestamp with time zone)
    LANGUAGE plpgsql
    AS $_$
BEGIN
    RETURN QUERY EXECUTE
        'SELECT DISTINCT ON(name COLLATE "C") * from (
            SELECT
                CASE
                    WHEN position($2 IN substring(name from length($1) + 1)) > 0 THEN
                        substring(name from 1 for length($1) + position($2 IN substring(name from length($1) + 1)))
                    ELSE
                        name
                END AS name, id, metadata, updated_at
            FROM
                storage.objects
            WHERE
                bucket_id = $5 AND
                name ILIKE $1 || ''%'' AND
                CASE
                    WHEN $6 != '''' THEN
                    name COLLATE "C" > $6
                ELSE true END
                AND CASE
                    WHEN $4 != '''' THEN
                        CASE
                            WHEN position($2 IN substring(name from length($1) + 1)) > 0 THEN
                                substring(name from 1 for length($1) + position($2 IN substring(name from length($1) + 1))) COLLATE "C" > $4
                            ELSE
                                name COLLATE "C" > $4
                            END
                    ELSE
                        true
                END
            ORDER BY
                name COLLATE "C" ASC) as e order by name COLLATE "C" LIMIT $3'
        USING prefix_param, delimiter_param, max_keys, next_token, bucket_id, start_after;
END;
$_$;


--
-- Name: lock_top_prefixes(text[], text[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.lock_top_prefixes(bucket_ids text[], names text[]) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_bucket text;
    v_top text;
BEGIN
    FOR v_bucket, v_top IN
        SELECT DISTINCT t.bucket_id,
            split_part(t.name, '/', 1) AS top
        FROM unnest(bucket_ids, names) AS t(bucket_id, name)
        WHERE t.name <> ''
        ORDER BY 1, 2
        LOOP
            PERFORM pg_advisory_xact_lock(hashtextextended(v_bucket || '/' || v_top, 0));
        END LOOP;
END;
$$;


--
-- Name: objects_delete_cleanup(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.objects_delete_cleanup() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_bucket_ids text[];
    v_names      text[];
BEGIN
    IF current_setting('storage.gc.prefixes', true) = '1' THEN
        RETURN NULL;
    END IF;

    PERFORM set_config('storage.gc.prefixes', '1', true);

    SELECT COALESCE(array_agg(d.bucket_id), '{}'),
           COALESCE(array_agg(d.name), '{}')
    INTO v_bucket_ids, v_names
    FROM deleted AS d
    WHERE d.name <> '';

    PERFORM storage.lock_top_prefixes(v_bucket_ids, v_names);
    PERFORM storage.delete_leaf_prefixes(v_bucket_ids, v_names);

    RETURN NULL;
END;
$$;


--
-- Name: objects_insert_prefix_trigger(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.objects_insert_prefix_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM "storage"."add_prefixes"(NEW."bucket_id", NEW."name");
    NEW.level := "storage"."get_level"(NEW."name");

    RETURN NEW;
END;
$$;


--
-- Name: objects_update_cleanup(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.objects_update_cleanup() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    -- NEW - OLD (destinations to create prefixes for)
    v_add_bucket_ids text[];
    v_add_names      text[];

    -- OLD - NEW (sources to prune)
    v_src_bucket_ids text[];
    v_src_names      text[];
BEGIN
    IF TG_OP <> 'UPDATE' THEN
        RETURN NULL;
    END IF;

    -- 1) Compute NEW−OLD (added paths) and OLD−NEW (moved-away paths)
    WITH added AS (
        SELECT n.bucket_id, n.name
        FROM new_rows n
        WHERE n.name <> '' AND position('/' in n.name) > 0
        EXCEPT
        SELECT o.bucket_id, o.name FROM old_rows o WHERE o.name <> ''
    ),
    moved AS (
         SELECT o.bucket_id, o.name
         FROM old_rows o
         WHERE o.name <> ''
         EXCEPT
         SELECT n.bucket_id, n.name FROM new_rows n WHERE n.name <> ''
    )
    SELECT
        -- arrays for ADDED (dest) in stable order
        COALESCE( (SELECT array_agg(a.bucket_id ORDER BY a.bucket_id, a.name) FROM added a), '{}' ),
        COALESCE( (SELECT array_agg(a.name      ORDER BY a.bucket_id, a.name) FROM added a), '{}' ),
        -- arrays for MOVED (src) in stable order
        COALESCE( (SELECT array_agg(m.bucket_id ORDER BY m.bucket_id, m.name) FROM moved m), '{}' ),
        COALESCE( (SELECT array_agg(m.name      ORDER BY m.bucket_id, m.name) FROM moved m), '{}' )
    INTO v_add_bucket_ids, v_add_names, v_src_bucket_ids, v_src_names;

    -- Nothing to do?
    IF (array_length(v_add_bucket_ids, 1) IS NULL) AND (array_length(v_src_bucket_ids, 1) IS NULL) THEN
        RETURN NULL;
    END IF;

    -- 2) Take per-(bucket, top) locks: ALL prefixes in consistent global order to prevent deadlocks
    DECLARE
        v_all_bucket_ids text[];
        v_all_names text[];
    BEGIN
        -- Combine source and destination arrays for consistent lock ordering
        v_all_bucket_ids := COALESCE(v_src_bucket_ids, '{}') || COALESCE(v_add_bucket_ids, '{}');
        v_all_names := COALESCE(v_src_names, '{}') || COALESCE(v_add_names, '{}');

        -- Single lock call ensures consistent global ordering across all transactions
        IF array_length(v_all_bucket_ids, 1) IS NOT NULL THEN
            PERFORM storage.lock_top_prefixes(v_all_bucket_ids, v_all_names);
        END IF;
    END;

    -- 3) Create destination prefixes (NEW−OLD) BEFORE pruning sources
    IF array_length(v_add_bucket_ids, 1) IS NOT NULL THEN
        WITH candidates AS (
            SELECT DISTINCT t.bucket_id, unnest(storage.get_prefixes(t.name)) AS name
            FROM unnest(v_add_bucket_ids, v_add_names) AS t(bucket_id, name)
            WHERE name <> ''
        )
        INSERT INTO storage.prefixes (bucket_id, name)
        SELECT c.bucket_id, c.name
        FROM candidates c
        ON CONFLICT DO NOTHING;
    END IF;

    -- 4) Prune source prefixes bottom-up for OLD−NEW
    IF array_length(v_src_bucket_ids, 1) IS NOT NULL THEN
        -- re-entrancy guard so DELETE on prefixes won't recurse
        IF current_setting('storage.gc.prefixes', true) <> '1' THEN
            PERFORM set_config('storage.gc.prefixes', '1', true);
        END IF;

        PERFORM storage.delete_leaf_prefixes(v_src_bucket_ids, v_src_names);
    END IF;

    RETURN NULL;
END;
$$;


--
-- Name: objects_update_level_trigger(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.objects_update_level_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Ensure this is an update operation and the name has changed
    IF TG_OP = 'UPDATE' AND (NEW."name" <> OLD."name" OR NEW."bucket_id" <> OLD."bucket_id") THEN
        -- Set the new level
        NEW."level" := "storage"."get_level"(NEW."name");
    END IF;
    RETURN NEW;
END;
$$;


--
-- Name: objects_update_prefix_trigger(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.objects_update_prefix_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    old_prefixes TEXT[];
BEGIN
    -- Ensure this is an update operation and the name has changed
    IF TG_OP = 'UPDATE' AND (NEW."name" <> OLD."name" OR NEW."bucket_id" <> OLD."bucket_id") THEN
        -- Retrieve old prefixes
        old_prefixes := "storage"."get_prefixes"(OLD."name");

        -- Remove old prefixes that are only used by this object
        WITH all_prefixes as (
            SELECT unnest(old_prefixes) as prefix
        ),
        can_delete_prefixes as (
             SELECT prefix
             FROM all_prefixes
             WHERE NOT EXISTS (
                 SELECT 1 FROM "storage"."objects"
                 WHERE "bucket_id" = OLD."bucket_id"
                   AND "name" <> OLD."name"
                   AND "name" LIKE (prefix || '%')
             )
         )
        DELETE FROM "storage"."prefixes" WHERE name IN (SELECT prefix FROM can_delete_prefixes);

        -- Add new prefixes
        PERFORM "storage"."add_prefixes"(NEW."bucket_id", NEW."name");
    END IF;
    -- Set the new level
    NEW."level" := "storage"."get_level"(NEW."name");

    RETURN NEW;
END;
$$;


--
-- Name: operation(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.operation() RETURNS text
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    RETURN current_setting('storage.operation', true);
END;
$$;


--
-- Name: prefixes_delete_cleanup(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.prefixes_delete_cleanup() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    AS $$
DECLARE
    v_bucket_ids text[];
    v_names      text[];
BEGIN
    IF current_setting('storage.gc.prefixes', true) = '1' THEN
        RETURN NULL;
    END IF;

    PERFORM set_config('storage.gc.prefixes', '1', true);

    SELECT COALESCE(array_agg(d.bucket_id), '{}'),
           COALESCE(array_agg(d.name), '{}')
    INTO v_bucket_ids, v_names
    FROM deleted AS d
    WHERE d.name <> '';

    PERFORM storage.lock_top_prefixes(v_bucket_ids, v_names);
    PERFORM storage.delete_leaf_prefixes(v_bucket_ids, v_names);

    RETURN NULL;
END;
$$;


--
-- Name: prefixes_insert_trigger(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.prefixes_insert_trigger() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM "storage"."add_prefixes"(NEW."bucket_id", NEW."name");
    RETURN NEW;
END;
$$;


--
-- Name: search(text, text, integer, integer, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb)
    LANGUAGE plpgsql
    AS $$
declare
    can_bypass_rls BOOLEAN;
begin
    SELECT rolbypassrls
    INTO can_bypass_rls
    FROM pg_roles
    WHERE rolname = coalesce(nullif(current_setting('role', true), 'none'), current_user);

    IF can_bypass_rls THEN
        RETURN QUERY SELECT * FROM storage.search_v1_optimised(prefix, bucketname, limits, levels, offsets, search, sortcolumn, sortorder);
    ELSE
        RETURN QUERY SELECT * FROM storage.search_legacy_v1(prefix, bucketname, limits, levels, offsets, search, sortcolumn, sortorder);
    END IF;
end;
$$;


--
-- Name: search_legacy_v1(text, text, integer, integer, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_legacy_v1(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb)
    LANGUAGE plpgsql STABLE
    AS $_$
declare
    v_order_by text;
    v_sort_order text;
begin
    case
        when sortcolumn = 'name' then
            v_order_by = 'name';
        when sortcolumn = 'updated_at' then
            v_order_by = 'updated_at';
        when sortcolumn = 'created_at' then
            v_order_by = 'created_at';
        when sortcolumn = 'last_accessed_at' then
            v_order_by = 'last_accessed_at';
        else
            v_order_by = 'name';
        end case;

    case
        when sortorder = 'asc' then
            v_sort_order = 'asc';
        when sortorder = 'desc' then
            v_sort_order = 'desc';
        else
            v_sort_order = 'asc';
        end case;

    v_order_by = v_order_by || ' ' || v_sort_order;

    return query execute
        'with folders as (
           select path_tokens[$1] as folder
           from storage.objects
             where objects.name ilike $2 || $3 || ''%''
               and bucket_id = $4
               and array_length(objects.path_tokens, 1) <> $1
           group by folder
           order by folder ' || v_sort_order || '
     )
     (select folder as "name",
            null as id,
            null as updated_at,
            null as created_at,
            null as last_accessed_at,
            null as metadata from folders)
     union all
     (select path_tokens[$1] as "name",
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata
     from storage.objects
     where objects.name ilike $2 || $3 || ''%''
       and bucket_id = $4
       and array_length(objects.path_tokens, 1) = $1
     order by ' || v_order_by || ')
     limit $5
     offset $6' using levels, prefix, search, bucketname, limits, offsets;
end;
$_$;


--
-- Name: search_v1_optimised(text, text, integer, integer, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_v1_optimised(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb)
    LANGUAGE plpgsql STABLE
    AS $_$
declare
    v_order_by text;
    v_sort_order text;
begin
    case
        when sortcolumn = 'name' then
            v_order_by = 'name';
        when sortcolumn = 'updated_at' then
            v_order_by = 'updated_at';
        when sortcolumn = 'created_at' then
            v_order_by = 'created_at';
        when sortcolumn = 'last_accessed_at' then
            v_order_by = 'last_accessed_at';
        else
            v_order_by = 'name';
        end case;

    case
        when sortorder = 'asc' then
            v_sort_order = 'asc';
        when sortorder = 'desc' then
            v_sort_order = 'desc';
        else
            v_sort_order = 'asc';
        end case;

    v_order_by = v_order_by || ' ' || v_sort_order;

    return query execute
        'with folders as (
           select (string_to_array(name, ''/''))[level] as name
           from storage.prefixes
             where lower(prefixes.name) like lower($2 || $3) || ''%''
               and bucket_id = $4
               and level = $1
           order by name ' || v_sort_order || '
     )
     (select name,
            null as id,
            null as updated_at,
            null as created_at,
            null as last_accessed_at,
            null as metadata from folders)
     union all
     (select path_tokens[level] as "name",
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata
     from storage.objects
     where lower(objects.name) like lower($2 || $3) || ''%''
       and bucket_id = $4
       and level = $1
     order by ' || v_order_by || ')
     limit $5
     offset $6' using levels, prefix, search, bucketname, limits, offsets;
end;
$_$;


--
-- Name: search_v2(text, text, integer, integer, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_v2(prefix text, bucket_name text, limits integer DEFAULT 100, levels integer DEFAULT 1, start_after text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, sort_column text DEFAULT 'name'::text, sort_column_after text DEFAULT ''::text) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    sort_col text;
    sort_ord text;
    cursor_op text;
    cursor_expr text;
    sort_expr text;
BEGIN
    -- Validate sort_order
    sort_ord := lower(sort_order);
    IF sort_ord NOT IN ('asc', 'desc') THEN
        sort_ord := 'asc';
    END IF;

    -- Determine cursor comparison operator
    IF sort_ord = 'asc' THEN
        cursor_op := '>';
    ELSE
        cursor_op := '<';
    END IF;
    
    sort_col := lower(sort_column);
    -- Validate sort column  
    IF sort_col IN ('updated_at', 'created_at') THEN
        cursor_expr := format(
            '($5 = '''' OR ROW(date_trunc(''milliseconds'', %I), name COLLATE "C") %s ROW(COALESCE(NULLIF($6, '''')::timestamptz, ''epoch''::timestamptz), $5))',
            sort_col, cursor_op
        );
        sort_expr := format(
            'COALESCE(date_trunc(''milliseconds'', %I), ''epoch''::timestamptz) %s, name COLLATE "C" %s',
            sort_col, sort_ord, sort_ord
        );
    ELSE
        cursor_expr := format('($5 = '''' OR name COLLATE "C" %s $5)', cursor_op);
        sort_expr := format('name COLLATE "C" %s', sort_ord);
    END IF;

    RETURN QUERY EXECUTE format(
        $sql$
        SELECT * FROM (
            (
                SELECT
                    split_part(name, '/', $4) AS key,
                    name,
                    NULL::uuid AS id,
                    updated_at,
                    created_at,
                    NULL::timestamptz AS last_accessed_at,
                    NULL::jsonb AS metadata
                FROM storage.prefixes
                WHERE name COLLATE "C" LIKE $1 || '%%'
                    AND bucket_id = $2
                    AND level = $4
                    AND %s
                ORDER BY %s
                LIMIT $3
            )
            UNION ALL
            (
                SELECT
                    split_part(name, '/', $4) AS key,
                    name,
                    id,
                    updated_at,
                    created_at,
                    last_accessed_at,
                    metadata
                FROM storage.objects
                WHERE name COLLATE "C" LIKE $1 || '%%'
                    AND bucket_id = $2
                    AND level = $4
                    AND %s
                ORDER BY %s
                LIMIT $3
            )
        ) obj
        ORDER BY %s
        LIMIT $3
        $sql$,
        cursor_expr,    -- prefixes WHERE
        sort_expr,      -- prefixes ORDER BY
        cursor_expr,    -- objects WHERE
        sort_expr,      -- objects ORDER BY
        sort_expr       -- final ORDER BY
    )
    USING prefix, bucket_name, limits, levels, start_after, sort_column_after;
END;
$_$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW; 
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_log_entries; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.audit_log_entries (
    instance_id uuid,
    id uuid NOT NULL,
    payload json,
    created_at timestamp with time zone,
    ip_address character varying(64) DEFAULT ''::character varying NOT NULL
);


--
-- Name: TABLE audit_log_entries; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.audit_log_entries IS 'Auth: Audit trail for user actions.';


--
-- Name: flow_state; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.flow_state (
    id uuid NOT NULL,
    user_id uuid,
    auth_code text NOT NULL,
    code_challenge_method auth.code_challenge_method NOT NULL,
    code_challenge text NOT NULL,
    provider_type text NOT NULL,
    provider_access_token text,
    provider_refresh_token text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    authentication_method text NOT NULL,
    auth_code_issued_at timestamp with time zone
);


--
-- Name: TABLE flow_state; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.flow_state IS 'stores metadata for pkce logins';


--
-- Name: identities; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.identities (
    provider_id text NOT NULL,
    user_id uuid NOT NULL,
    identity_data jsonb NOT NULL,
    provider text NOT NULL,
    last_sign_in_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    email text GENERATED ALWAYS AS (lower((identity_data ->> 'email'::text))) STORED,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: TABLE identities; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.identities IS 'Auth: Stores identities associated to a user.';


--
-- Name: COLUMN identities.email; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.identities.email IS 'Auth: Email is a generated column that references the optional email property in the identity_data';


--
-- Name: instances; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.instances (
    id uuid NOT NULL,
    uuid uuid,
    raw_base_config text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: TABLE instances; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.instances IS 'Auth: Manages users across multiple sites.';


--
-- Name: mfa_amr_claims; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_amr_claims (
    session_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    authentication_method text NOT NULL,
    id uuid NOT NULL
);


--
-- Name: TABLE mfa_amr_claims; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_amr_claims IS 'auth: stores authenticator method reference claims for multi factor authentication';


--
-- Name: mfa_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_challenges (
    id uuid NOT NULL,
    factor_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    verified_at timestamp with time zone,
    ip_address inet NOT NULL,
    otp_code text,
    web_authn_session_data jsonb
);


--
-- Name: TABLE mfa_challenges; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_challenges IS 'auth: stores metadata about challenge requests made';


--
-- Name: mfa_factors; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_factors (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    friendly_name text,
    factor_type auth.factor_type NOT NULL,
    status auth.factor_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    secret text,
    phone text,
    last_challenged_at timestamp with time zone,
    web_authn_credential jsonb,
    web_authn_aaguid uuid,
    last_webauthn_challenge_data jsonb
);


--
-- Name: TABLE mfa_factors; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_factors IS 'auth: stores metadata about factors';


--
-- Name: COLUMN mfa_factors.last_webauthn_challenge_data; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.mfa_factors.last_webauthn_challenge_data IS 'Stores the latest WebAuthn challenge data including attestation/assertion for customer verification';


--
-- Name: oauth_authorizations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_authorizations (
    id uuid NOT NULL,
    authorization_id text NOT NULL,
    client_id uuid NOT NULL,
    user_id uuid,
    redirect_uri text NOT NULL,
    scope text NOT NULL,
    state text,
    resource text,
    code_challenge text,
    code_challenge_method auth.code_challenge_method,
    response_type auth.oauth_response_type DEFAULT 'code'::auth.oauth_response_type NOT NULL,
    status auth.oauth_authorization_status DEFAULT 'pending'::auth.oauth_authorization_status NOT NULL,
    authorization_code text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '00:03:00'::interval) NOT NULL,
    approved_at timestamp with time zone,
    nonce text,
    CONSTRAINT oauth_authorizations_authorization_code_length CHECK ((char_length(authorization_code) <= 255)),
    CONSTRAINT oauth_authorizations_code_challenge_length CHECK ((char_length(code_challenge) <= 128)),
    CONSTRAINT oauth_authorizations_expires_at_future CHECK ((expires_at > created_at)),
    CONSTRAINT oauth_authorizations_nonce_length CHECK ((char_length(nonce) <= 255)),
    CONSTRAINT oauth_authorizations_redirect_uri_length CHECK ((char_length(redirect_uri) <= 2048)),
    CONSTRAINT oauth_authorizations_resource_length CHECK ((char_length(resource) <= 2048)),
    CONSTRAINT oauth_authorizations_scope_length CHECK ((char_length(scope) <= 4096)),
    CONSTRAINT oauth_authorizations_state_length CHECK ((char_length(state) <= 4096))
);


--
-- Name: oauth_clients; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_clients (
    id uuid NOT NULL,
    client_secret_hash text,
    registration_type auth.oauth_registration_type NOT NULL,
    redirect_uris text NOT NULL,
    grant_types text NOT NULL,
    client_name text,
    client_uri text,
    logo_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    client_type auth.oauth_client_type DEFAULT 'confidential'::auth.oauth_client_type NOT NULL,
    CONSTRAINT oauth_clients_client_name_length CHECK ((char_length(client_name) <= 1024)),
    CONSTRAINT oauth_clients_client_uri_length CHECK ((char_length(client_uri) <= 2048)),
    CONSTRAINT oauth_clients_logo_uri_length CHECK ((char_length(logo_uri) <= 2048))
);


--
-- Name: oauth_consents; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_consents (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    client_id uuid NOT NULL,
    scopes text NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone,
    CONSTRAINT oauth_consents_revoked_after_granted CHECK (((revoked_at IS NULL) OR (revoked_at >= granted_at))),
    CONSTRAINT oauth_consents_scopes_length CHECK ((char_length(scopes) <= 2048)),
    CONSTRAINT oauth_consents_scopes_not_empty CHECK ((char_length(TRIM(BOTH FROM scopes)) > 0))
);


--
-- Name: one_time_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.one_time_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token_type auth.one_time_token_type NOT NULL,
    token_hash text NOT NULL,
    relates_to text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT one_time_tokens_token_hash_check CHECK ((char_length(token_hash) > 0))
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.refresh_tokens (
    instance_id uuid,
    id bigint NOT NULL,
    token character varying(255),
    user_id character varying(255),
    revoked boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    parent character varying(255),
    session_id uuid
);


--
-- Name: TABLE refresh_tokens; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.refresh_tokens IS 'Auth: Store of tokens used to refresh JWT tokens once they expire.';


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: auth; Owner: -
--

CREATE SEQUENCE auth.refresh_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: -
--

ALTER SEQUENCE auth.refresh_tokens_id_seq OWNED BY auth.refresh_tokens.id;


--
-- Name: saml_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_providers (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    entity_id text NOT NULL,
    metadata_xml text NOT NULL,
    metadata_url text,
    attribute_mapping jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    name_id_format text,
    CONSTRAINT "entity_id not empty" CHECK ((char_length(entity_id) > 0)),
    CONSTRAINT "metadata_url not empty" CHECK (((metadata_url = NULL::text) OR (char_length(metadata_url) > 0))),
    CONSTRAINT "metadata_xml not empty" CHECK ((char_length(metadata_xml) > 0))
);


--
-- Name: TABLE saml_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_providers IS 'Auth: Manages SAML Identity Provider connections.';


--
-- Name: saml_relay_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_relay_states (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    request_id text NOT NULL,
    for_email text,
    redirect_to text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    flow_state_id uuid,
    CONSTRAINT "request_id not empty" CHECK ((char_length(request_id) > 0))
);


--
-- Name: TABLE saml_relay_states; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_relay_states IS 'Auth: Contains SAML Relay State information for each Service Provider initiated login.';


--
-- Name: schema_migrations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.schema_migrations (
    version character varying(255) NOT NULL
);


--
-- Name: TABLE schema_migrations; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.schema_migrations IS 'Auth: Manages updates to the auth system.';


--
-- Name: sessions; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sessions (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    factor_id uuid,
    aal auth.aal_level,
    not_after timestamp with time zone,
    refreshed_at timestamp without time zone,
    user_agent text,
    ip inet,
    tag text,
    oauth_client_id uuid,
    refresh_token_hmac_key text,
    refresh_token_counter bigint,
    scopes text,
    CONSTRAINT sessions_scopes_length CHECK ((char_length(scopes) <= 4096))
);


--
-- Name: TABLE sessions; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sessions IS 'Auth: Stores session data associated to a user.';


--
-- Name: COLUMN sessions.not_after; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.not_after IS 'Auth: Not after is a nullable column that contains a timestamp after which the session should be regarded as expired.';


--
-- Name: COLUMN sessions.refresh_token_hmac_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.refresh_token_hmac_key IS 'Holds a HMAC-SHA256 key used to sign refresh tokens for this session.';


--
-- Name: COLUMN sessions.refresh_token_counter; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.refresh_token_counter IS 'Holds the ID (counter) of the last issued refresh token.';


--
-- Name: sso_domains; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_domains (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    domain text NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    CONSTRAINT "domain not empty" CHECK ((char_length(domain) > 0))
);


--
-- Name: TABLE sso_domains; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_domains IS 'Auth: Manages SSO email address domain mapping to an SSO Identity Provider.';


--
-- Name: sso_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_providers (
    id uuid NOT NULL,
    resource_id text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    disabled boolean,
    CONSTRAINT "resource_id not empty" CHECK (((resource_id = NULL::text) OR (char_length(resource_id) > 0)))
);


--
-- Name: TABLE sso_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_providers IS 'Auth: Manages SSO identity provider information; see saml_providers for SAML.';


--
-- Name: COLUMN sso_providers.resource_id; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sso_providers.resource_id IS 'Auth: Uniquely identifies a SSO provider according to a user-chosen resource ID (case insensitive), useful in infrastructure as code.';


--
-- Name: users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.users (
    instance_id uuid,
    id uuid NOT NULL,
    aud character varying(255),
    role character varying(255),
    email character varying(255),
    encrypted_password character varying(255),
    email_confirmed_at timestamp with time zone,
    invited_at timestamp with time zone,
    confirmation_token character varying(255),
    confirmation_sent_at timestamp with time zone,
    recovery_token character varying(255),
    recovery_sent_at timestamp with time zone,
    email_change_token_new character varying(255),
    email_change character varying(255),
    email_change_sent_at timestamp with time zone,
    last_sign_in_at timestamp with time zone,
    raw_app_meta_data jsonb,
    raw_user_meta_data jsonb,
    is_super_admin boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    phone text DEFAULT NULL::character varying,
    phone_confirmed_at timestamp with time zone,
    phone_change text DEFAULT ''::character varying,
    phone_change_token character varying(255) DEFAULT ''::character varying,
    phone_change_sent_at timestamp with time zone,
    confirmed_at timestamp with time zone GENERATED ALWAYS AS (LEAST(email_confirmed_at, phone_confirmed_at)) STORED,
    email_change_token_current character varying(255) DEFAULT ''::character varying,
    email_change_confirm_status smallint DEFAULT 0,
    banned_until timestamp with time zone,
    reauthentication_token character varying(255) DEFAULT ''::character varying,
    reauthentication_sent_at timestamp with time zone,
    is_sso_user boolean DEFAULT false NOT NULL,
    deleted_at timestamp with time zone,
    is_anonymous boolean DEFAULT false NOT NULL,
    CONSTRAINT users_email_change_confirm_status_check CHECK (((email_change_confirm_status >= 0) AND (email_change_confirm_status <= 2)))
);


--
-- Name: TABLE users; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.users IS 'Auth: Stores user login data within a secure schema.';


--
-- Name: COLUMN users.is_sso_user; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.users.is_sso_user IS 'Auth: Set this column to true when the account comes from SSO. These accounts can have duplicate emails.';


--
-- Name: asignaciones_carga; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.asignaciones_carga (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    periodo_id uuid NOT NULL,
    maestro_id uuid NOT NULL,
    asignatura_id uuid NOT NULL,
    carrera_id uuid NOT NULL,
    semestre integer NOT NULL,
    grupo character varying(10) NOT NULL,
    horas_semanales integer DEFAULT 0 NOT NULL,
    estado character varying(20) DEFAULT 'pendiente'::character varying,
    notas text,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT asignaciones_carga_estado_check CHECK (((estado)::text = ANY ((ARRAY['pendiente'::character varying, 'programado'::character varying, 'completado'::character varying])::text[]))),
    CONSTRAINT asignaciones_carga_semestre_check CHECK (((semestre >= 1) AND (semestre <= 12))),
    CONSTRAINT check_horas_positivas CHECK ((horas_semanales > 0))
);


--
-- Name: asignaturas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.asignaturas (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    codigo text NOT NULL,
    nombre text NOT NULL,
    carrera text,
    modalidad text,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    carrera_id uuid,
    semestre integer DEFAULT 1,
    creditos integer DEFAULT 0,
    horas_semanales integer DEFAULT 0,
    tipo character varying(50) DEFAULT 'Obligatoria'::character varying,
    activa boolean DEFAULT true,
    CONSTRAINT check_creditos_valido CHECK ((creditos >= 0)),
    CONSTRAINT check_horas_validas CHECK ((horas_semanales >= 0)),
    CONSTRAINT check_semestre_valido CHECK (((semestre >= 0) AND (semestre <= 12)))
);


--
-- Name: COLUMN asignaturas.carrera_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.asignaturas.carrera_id IS 'ID de la carrera a la que pertenece la asignatura';


--
-- Name: COLUMN asignaturas.semestre; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.asignaturas.semestre IS 'Semestre en el que se cursa la asignatura (1-12, 0 = sin asignar)';


--
-- Name: COLUMN asignaturas.creditos; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.asignaturas.creditos IS 'Número de créditos que otorga la asignatura';


--
-- Name: COLUMN asignaturas.horas_semanales; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.asignaturas.horas_semanales IS 'Horas semanales de la asignatura';


--
-- Name: COLUMN asignaturas.tipo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.asignaturas.tipo IS 'Tipo de asignatura: Obligatoria, Optativa, Complementaria';


--
-- Name: COLUMN asignaturas.activa; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.asignaturas.activa IS 'Indica si la asignatura está activa y disponible';


--
-- Name: audit_role_changes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_role_changes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    changed_by uuid NOT NULL,
    old_role text,
    new_role text NOT NULL,
    changed_at timestamp with time zone DEFAULT now()
);


--
-- Name: aulas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.aulas (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    nombre text NOT NULL,
    edificio text,
    capacidad integer,
    tipo text,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: carreras; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.carreras (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    codigo character varying(20) NOT NULL,
    nombre character varying(200) NOT NULL,
    nivel_academico character varying(50) NOT NULL,
    departamento character varying(200),
    activo boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT check_nivel_academico CHECK (((nivel_academico)::text = ANY ((ARRAY['Licenciatura'::character varying, 'Ingeniería'::character varying, 'Maestría'::character varying, 'Doctorado'::character varying])::text[])))
);


--
-- Name: configuracion; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.configuracion (
    clave text NOT NULL,
    valor jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: horarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.horarios (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    maestro_id uuid,
    asignatura_id uuid,
    aula_id uuid,
    dia text NOT NULL,
    hora_inicio time without time zone NOT NULL,
    hora_fin time without time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    periodo_id uuid
);


--
-- Name: maestros; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.maestros (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    nombre text NOT NULL,
    email text,
    especialidad text,
    dias_disponibles text[],
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    horas_disponibilidad jsonb DEFAULT '[]'::jsonb,
    max_horas_semanales integer DEFAULT 40,
    carreras_asignadas uuid[] DEFAULT ARRAY[]::uuid[],
    plaza_id integer,
    horas_extra integer DEFAULT 0,
    tipo_contratacion character varying(50),
    CONSTRAINT check_horas_extra_no_negativas CHECK ((horas_extra >= 0))
);


--
-- Name: COLUMN maestros.max_horas_semanales; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros.max_horas_semanales IS 'Máximo de horas semanales que puede tener asignadas un maestro';


--
-- Name: COLUMN maestros.plaza_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros.plaza_id IS 'Referencia a la plaza/contrato actual del maestro. NULL permite usar max_horas_semanales legacy.';


--
-- Name: COLUMN maestros.horas_extra; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros.horas_extra IS 'Horas adicionales que el maestro puede trabajar más allá de su carga regular';


--
-- Name: COLUMN maestros.tipo_contratacion; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros.tipo_contratacion IS 'Tipo de contratación del maestro (Tiempo Completo, Asignatura, Medio Tiempo, Por Horas)';


--
-- Name: maestros_plazas_historial; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.maestros_plazas_historial (
    id integer NOT NULL,
    maestro_id uuid NOT NULL,
    plaza_id integer NOT NULL,
    fecha_inicio date NOT NULL,
    fecha_fin date,
    activo boolean DEFAULT true,
    notas text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT check_fechas_validas CHECK (((fecha_fin IS NULL) OR (fecha_fin >= fecha_inicio)))
);


--
-- Name: TABLE maestros_plazas_historial; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.maestros_plazas_historial IS 'Historial de contratos/plazas asignadas a maestros con vigencia temporal';


--
-- Name: COLUMN maestros_plazas_historial.maestro_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros_plazas_historial.maestro_id IS 'Referencia al maestro';


--
-- Name: COLUMN maestros_plazas_historial.plaza_id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros_plazas_historial.plaza_id IS 'Referencia a la plaza asignada';


--
-- Name: COLUMN maestros_plazas_historial.fecha_inicio; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros_plazas_historial.fecha_inicio IS 'Fecha de inicio del contrato';


--
-- Name: COLUMN maestros_plazas_historial.fecha_fin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros_plazas_historial.fecha_fin IS 'Fecha de fin del contrato (NULL = indefinido/activo)';


--
-- Name: COLUMN maestros_plazas_historial.activo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros_plazas_historial.activo IS 'Indica si es el contrato actual del maestro';


--
-- Name: COLUMN maestros_plazas_historial.notas; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.maestros_plazas_historial.notas IS 'Notas adicionales sobre el contrato';


--
-- Name: maestros_plazas_historial_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.maestros_plazas_historial_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: maestros_plazas_historial_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.maestros_plazas_historial_id_seq OWNED BY public.maestros_plazas_historial.id;


--
-- Name: periodos_academicos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.periodos_academicos (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    nombre character varying(100) NOT NULL,
    codigo character varying(20) NOT NULL,
    fecha_inicio date NOT NULL,
    fecha_fin date NOT NULL,
    activo boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: plazas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plazas (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion text,
    horas_semanales integer NOT NULL,
    tipo character varying(50) NOT NULL,
    activo boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT plazas_horas_semanales_check CHECK (((horas_semanales > 0) AND (horas_semanales <= 48))),
    CONSTRAINT plazas_tipo_check CHECK (((tipo)::text = ANY ((ARRAY['Tiempo Completo'::character varying, 'Asignatura'::character varying, 'Medio Tiempo'::character varying, 'Por Horas'::character varying])::text[])))
);


--
-- Name: TABLE plazas; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.plazas IS 'Catálogo de tipos de plaza/contratación con límites de horas semanales';


--
-- Name: COLUMN plazas.nombre; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.plazas.nombre IS 'Nombre único de la plaza (ej: "TC-40H", "Asignatura-30H")';


--
-- Name: COLUMN plazas.descripcion; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.plazas.descripcion IS 'Descripción detallada del tipo de contrato';


--
-- Name: COLUMN plazas.horas_semanales; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.plazas.horas_semanales IS 'Límite máximo de horas semanales permitidas';


--
-- Name: COLUMN plazas.tipo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.plazas.tipo IS 'Categoría general: Tiempo Completo, Asignatura, Medio Tiempo, Por Horas';


--
-- Name: COLUMN plazas.activo; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.plazas.activo IS 'Indica si la plaza está disponible para nuevas asignaciones';


--
-- Name: plazas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.plazas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: plazas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.plazas_id_seq OWNED BY public.plazas.id;


--
-- Name: usuarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuarios (
    id uuid NOT NULL,
    nombre text NOT NULL,
    email text NOT NULL,
    role text NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    foto_perfil text
);


--
-- Name: COLUMN usuarios.foto_perfil; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.usuarios.foto_perfil IS 'URL de la foto de perfil del usuario (puede ser una URL de Supabase Storage o externa)';


--
-- Name: vista_carga_maestros; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_carga_maestros AS
 SELECT m.id AS maestro_id,
    m.nombre AS maestro_nombre,
    m.email AS maestro_email,
    pl.id AS plaza_id,
    pl.nombre AS plaza_nombre,
    pl.tipo AS plaza_tipo,
    pl.horas_semanales AS plaza_horas_semanales,
    m.max_horas_semanales AS maestro_max_horas,
    per.id AS periodo_id,
    per.nombre AS periodo_nombre,
    per.codigo AS periodo_codigo,
    per.activo AS periodo_activo,
    COALESCE(sum(ac.horas_semanales), (0)::bigint) AS horas_asignadas,
    count(ac.id) AS total_asignaturas,
    COALESCE(pl.horas_semanales, m.max_horas_semanales, 40) AS horas_disponibles,
    (COALESCE(pl.horas_semanales, m.max_horas_semanales, 40) - COALESCE(sum(ac.horas_semanales), (0)::bigint)) AS horas_restantes
   FROM (((public.maestros m
     CROSS JOIN public.periodos_academicos per)
     LEFT JOIN public.plazas pl ON ((m.plaza_id = pl.id)))
     LEFT JOIN public.asignaciones_carga ac ON (((m.id = ac.maestro_id) AND (per.id = ac.periodo_id))))
  GROUP BY m.id, m.nombre, m.email, pl.id, pl.nombre, pl.tipo, pl.horas_semanales, m.max_horas_semanales, per.id, per.nombre, per.codigo, per.activo
  ORDER BY per.activo DESC, m.nombre;


--
-- Name: vista_maestros_plazas; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_maestros_plazas AS
 SELECT m.id,
    m.nombre,
    m.email,
    m.especialidad,
    m.dias_disponibles,
    m.horas_disponibilidad,
    m.max_horas_semanales AS limite_legacy,
    m.carreras_asignadas,
    p.id AS plaza_id,
    p.nombre AS plaza_nombre,
    p.tipo AS plaza_tipo,
    p.horas_semanales AS limite_actual,
    COALESCE(p.horas_semanales, m.max_horas_semanales, 40) AS limite_efectivo,
    m.created_at,
    m.updated_at
   FROM (public.maestros m
     LEFT JOIN public.plazas p ON ((m.plaza_id = p.id)));


--
-- Name: VIEW vista_maestros_plazas; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public.vista_maestros_plazas IS 'Vista consolidada de maestros con información de su plaza actual y límites de horas';


--
-- Name: messages; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    inserted_at timestamp without time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL
)
PARTITION BY RANGE (inserted_at);


--
-- Name: schema_migrations; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone
);


--
-- Name: subscription; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.subscription (
    id bigint NOT NULL,
    subscription_id uuid NOT NULL,
    entity regclass NOT NULL,
    filters realtime.user_defined_filter[] DEFAULT '{}'::realtime.user_defined_filter[] NOT NULL,
    claims jsonb NOT NULL,
    claims_role regrole GENERATED ALWAYS AS (realtime.to_regrole((claims ->> 'role'::text))) STORED NOT NULL,
    created_at timestamp without time zone DEFAULT timezone('utc'::text, now()) NOT NULL
);


--
-- Name: subscription_id_seq; Type: SEQUENCE; Schema: realtime; Owner: -
--

ALTER TABLE realtime.subscription ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME realtime.subscription_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: buckets; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets (
    id text NOT NULL,
    name text NOT NULL,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    public boolean DEFAULT false,
    avif_autodetection boolean DEFAULT false,
    file_size_limit bigint,
    allowed_mime_types text[],
    owner_id text,
    type storage.buckettype DEFAULT 'STANDARD'::storage.buckettype NOT NULL
);


--
-- Name: COLUMN buckets.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.buckets.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: buckets_analytics; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_analytics (
    name text NOT NULL,
    type storage.buckettype DEFAULT 'ANALYTICS'::storage.buckettype NOT NULL,
    format text DEFAULT 'ICEBERG'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: buckets_vectors; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_vectors (
    id text NOT NULL,
    type storage.buckettype DEFAULT 'VECTOR'::storage.buckettype NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: migrations; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.migrations (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    hash character varying(40) NOT NULL,
    executed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: objects; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.objects (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    bucket_id text,
    name text,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    last_accessed_at timestamp with time zone DEFAULT now(),
    metadata jsonb,
    path_tokens text[] GENERATED ALWAYS AS (string_to_array(name, '/'::text)) STORED,
    version text,
    owner_id text,
    user_metadata jsonb,
    level integer
);


--
-- Name: COLUMN objects.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.objects.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: prefixes; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.prefixes (
    bucket_id text NOT NULL,
    name text NOT NULL COLLATE pg_catalog."C",
    level integer GENERATED ALWAYS AS (storage.get_level(name)) STORED NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: s3_multipart_uploads; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads (
    id text NOT NULL,
    in_progress_size bigint DEFAULT 0 NOT NULL,
    upload_signature text NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    version text NOT NULL,
    owner_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    user_metadata jsonb
);


--
-- Name: s3_multipart_uploads_parts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads_parts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    upload_id text NOT NULL,
    size bigint DEFAULT 0 NOT NULL,
    part_number integer NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    etag text NOT NULL,
    owner_id text,
    version text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: vector_indexes; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.vector_indexes (
    id text DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL COLLATE pg_catalog."C",
    bucket_id text NOT NULL,
    data_type text NOT NULL,
    dimension integer NOT NULL,
    distance_metric text NOT NULL,
    metadata_configuration jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('auth.refresh_tokens_id_seq'::regclass);


--
-- Name: maestros_plazas_historial id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maestros_plazas_historial ALTER COLUMN id SET DEFAULT nextval('public.maestros_plazas_historial_id_seq'::regclass);


--
-- Name: plazas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plazas ALTER COLUMN id SET DEFAULT nextval('public.plazas_id_seq'::regclass);


--
-- Data for Name: audit_log_entries; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.audit_log_entries (instance_id, id, payload, created_at, ip_address) FROM stdin;
00000000-0000-0000-0000-000000000000	af29ae80-eeea-4750-a165-3608d6f384b8	{"action":"user_confirmation_requested","actor_id":"7a21ed97-c78f-463f-9ba7-96d94d264549","actor_username":"admin@uas.edu.mx","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-10-16 07:02:59.618405+00	
00000000-0000-0000-0000-000000000000	5fdbceba-3056-405f-ba5c-52bc7d951ca9	{"action":"user_confirmation_requested","actor_id":"7a21ed97-c78f-463f-9ba7-96d94d264549","actor_username":"admin@uas.edu.mx","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-10-16 07:06:03.236816+00	
00000000-0000-0000-0000-000000000000	6bbdaab1-bbf8-476f-8aa0-70f5d014b151	{"action":"user_confirmation_requested","actor_id":"7a21ed97-c78f-463f-9ba7-96d94d264549","actor_username":"admin@uas.edu.mx","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-10-16 07:14:18.996265+00	
00000000-0000-0000-0000-000000000000	a4d7cb06-406b-4e80-9c8f-fae8765724ff	{"action":"user_confirmation_requested","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-10-16 07:24:08.925277+00	
00000000-0000-0000-0000-000000000000	74201bc9-1368-4b72-9a94-6cc2e9762ff4	{"action":"user_signedup","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-16 07:24:30.938652+00	
00000000-0000-0000-0000-000000000000	5d4b07f1-12ae-418f-9319-26c521e4639d	{"action":"login","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 07:25:12.929896+00	
00000000-0000-0000-0000-000000000000	9068649f-0fd3-4463-8227-2e38d84751d2	{"action":"logout","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 07:39:13.378109+00	
00000000-0000-0000-0000-000000000000	33d16615-002f-43bd-8f66-2173aac97cf8	{"action":"login","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 08:01:59.492116+00	
00000000-0000-0000-0000-000000000000	4057f56f-7fcd-4b57-a65d-882a34bfe67d	{"action":"token_refreshed","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"token"}	2025-10-16 09:00:25.657991+00	
00000000-0000-0000-0000-000000000000	15636b4e-7850-4779-9663-7ccfc01869fd	{"action":"token_revoked","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"token"}	2025-10-16 09:00:25.677903+00	
00000000-0000-0000-0000-000000000000	4f5e2474-f41f-4633-9d09-50b923d6918e	{"action":"login","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 09:19:28.34163+00	
00000000-0000-0000-0000-000000000000	95bf467b-6646-45f3-9ac8-f1f8a466ca35	{"action":"token_refreshed","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"token"}	2025-10-16 09:58:45.451052+00	
00000000-0000-0000-0000-000000000000	f87fa8b9-29ed-4b9e-b54a-f0b5f878ab68	{"action":"token_revoked","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"token"}	2025-10-16 09:58:45.470154+00	
00000000-0000-0000-0000-000000000000	aa3ca2ec-cc30-4a1b-b1ce-ff4019f920c7	{"action":"token_refreshed","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"token"}	2025-10-16 10:18:35.128565+00	
00000000-0000-0000-0000-000000000000	ada89b56-3eee-4d79-a718-037b4f49a09a	{"action":"token_revoked","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"token"}	2025-10-16 10:18:35.14355+00	
00000000-0000-0000-0000-000000000000	39e2415a-4a24-4648-bb42-35358702a7f4	{"action":"logout","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 10:29:39.024873+00	
00000000-0000-0000-0000-000000000000	04627709-ecb0-4f51-bf56-a01e2be2a87a	{"action":"login","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 10:29:57.974899+00	
00000000-0000-0000-0000-000000000000	2758284d-e476-4796-b2da-5841f6a3bd82	{"action":"token_refreshed","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"token"}	2025-10-16 20:53:38.14166+00	
00000000-0000-0000-0000-000000000000	cdc600c5-fc14-4a07-be02-9033d55e4855	{"action":"token_revoked","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"token"}	2025-10-16 20:53:38.167757+00	
00000000-0000-0000-0000-000000000000	9001c48b-0d37-40be-8a2a-2b394f6697c8	{"action":"logout","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 20:53:58.100937+00	
00000000-0000-0000-0000-000000000000	dde5dee4-680c-4ff6-b774-b9a85270ff96	{"action":"login","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 20:54:31.686987+00	
00000000-0000-0000-0000-000000000000	47843c38-777d-49ac-9db7-8a981061dc03	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"admin@uas.edu.mx","user_id":"7a21ed97-c78f-463f-9ba7-96d94d264549","user_phone":""}}	2025-10-16 20:55:57.408437+00	
00000000-0000-0000-0000-000000000000	8cbb69e3-1889-454b-afab-ebbd5e481f64	{"action":"logout","actor_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 20:57:11.017258+00	
00000000-0000-0000-0000-000000000000	3a921633-1362-4196-8088-cec164b0520d	{"action":"user_confirmation_requested","actor_id":"d989ddd6-0e05-4b15-80b7-7ed8ff7ec794","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-10-16 20:57:42.949214+00	
00000000-0000-0000-0000-000000000000	6437144e-c6a5-4528-bfaa-d9864a713d47	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"admin@admin.com","user_id":"d989ddd6-0e05-4b15-80b7-7ed8ff7ec794","user_phone":""}}	2025-10-16 21:00:36.381684+00	
00000000-0000-0000-0000-000000000000	2e80939c-5f2c-414f-9439-9eb73d049ea6	{"action":"user_signedup","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-16 21:00:55.843971+00	
00000000-0000-0000-0000-000000000000	c7873612-50a9-4557-9864-6525c965f055	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 21:00:55.847587+00	
00000000-0000-0000-0000-000000000000	d76c1b80-2b0f-4baf-9bf5-c4fd1d25c4c8	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 21:08:52.568285+00	
00000000-0000-0000-0000-000000000000	420dbe11-b121-44af-93a1-9ba3d8716503	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 21:09:15.649791+00	
00000000-0000-0000-0000-000000000000	d0475eb5-7c8b-42a5-a5c7-f431648d9537	{"action":"logout","actor_id":"b7307944-6f35-4931-9d16-853b348cb646","actor_username":"este@g.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 01:08:25.68293+00	
00000000-0000-0000-0000-000000000000	1bb51851-a23a-4257-8eb0-1d7528ef1fcf	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 21:17:04.635015+00	
00000000-0000-0000-0000-000000000000	7821dbef-4871-4418-9df2-566a0f76b7b1	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 21:17:09.273012+00	
00000000-0000-0000-0000-000000000000	c6f7684d-4715-4f45-bc9b-36df0f27870d	{"action":"user_signedup","actor_id":"b81a561b-6214-41a5-83a6-ee4720246c0e","actor_username":"ere@s.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-16 21:17:54.732066+00	
00000000-0000-0000-0000-000000000000	ca101c05-caaa-47d8-9d67-ae180df153c3	{"action":"login","actor_id":"b81a561b-6214-41a5-83a6-ee4720246c0e","actor_username":"ere@s.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 21:17:54.740976+00	
00000000-0000-0000-0000-000000000000	151ab7b0-2580-4de9-8df3-8793fa83fc27	{"action":"user_repeated_signup","actor_id":"b81a561b-6214-41a5-83a6-ee4720246c0e","actor_username":"ere@s.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-10-16 21:17:58.911561+00	
00000000-0000-0000-0000-000000000000	2d1c9d69-a08b-4529-a6db-fd1263ef41f1	{"action":"logout","actor_id":"b81a561b-6214-41a5-83a6-ee4720246c0e","actor_username":"ere@s.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 21:20:57.467921+00	
00000000-0000-0000-0000-000000000000	8bd0c598-b247-4046-be62-67d126ef0f7d	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 23:22:58.954472+00	
00000000-0000-0000-0000-000000000000	5be61114-befa-47b7-84c3-3adcd8d93746	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 23:24:13.099369+00	
00000000-0000-0000-0000-000000000000	c6726412-1803-4f8c-ae90-3db35028844b	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 23:26:27.535601+00	
00000000-0000-0000-0000-000000000000	19ff314f-0d34-48fe-94db-09fefb5d144a	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-16 23:28:29.66923+00	
00000000-0000-0000-0000-000000000000	da4dfd68-6e4e-4d2e-95c6-982d44604454	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-16 23:32:39.955406+00	
00000000-0000-0000-0000-000000000000	a02ebbf6-433c-41cc-b3e0-41fec6135cf2	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 08:57:48.540719+00	
00000000-0000-0000-0000-000000000000	c07ac3ef-6767-4791-8d01-b06c9e27aa54	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 08:59:36.905876+00	
00000000-0000-0000-0000-000000000000	b86cd55d-2984-4767-89e1-671f5ec4f790	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 08:59:48.21133+00	
00000000-0000-0000-0000-000000000000	a2eb9a64-dd66-4bef-b18c-ded44247cb86	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 09:32:07.485014+00	
00000000-0000-0000-0000-000000000000	61d7579a-4330-4fa5-81c1-bd81bbe03a72	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 10:01:54.695326+00	
00000000-0000-0000-0000-000000000000	5455d926-bc77-47df-b8ea-ae85f5d9b772	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 10:01:54.709247+00	
00000000-0000-0000-0000-000000000000	7e50e907-2790-41e8-acd4-3640f54f1970	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 10:30:25.551907+00	
00000000-0000-0000-0000-000000000000	eb4ead65-f8bc-44d5-904e-ddb14ec32557	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 10:30:25.556812+00	
00000000-0000-0000-0000-000000000000	c7c5444b-bf25-42e5-9eb6-9d68bcc5991a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 11:01:59.07743+00	
00000000-0000-0000-0000-000000000000	69f9490e-458f-4c9a-bdcf-8cac3c04b6ff	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 11:01:59.088046+00	
00000000-0000-0000-0000-000000000000	88519762-4510-4320-950e-ed4b1de69290	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 11:26:00.083558+00	
00000000-0000-0000-0000-000000000000	6ac859f8-f704-45f7-a7c8-6b698215f9d9	{"action":"user_repeated_signup","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-10-19 11:26:30.099157+00	
00000000-0000-0000-0000-000000000000	d52a5614-0b2e-45f6-a55b-c8164d870c14	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 11:56:09.016848+00	
00000000-0000-0000-0000-000000000000	3402b77c-6136-44af-8c93-29f2685dfe98	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 11:56:21.996052+00	
00000000-0000-0000-0000-000000000000	1116287d-8193-45b8-bfcf-30fbbed5f7d0	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 12:01:28.321516+00	
00000000-0000-0000-0000-000000000000	e91be95f-745e-4063-9653-10720bb5422a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 12:54:48.245673+00	
00000000-0000-0000-0000-000000000000	52418b56-3e6a-40b0-8548-4a0428f8d57b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 12:54:48.261849+00	
00000000-0000-0000-0000-000000000000	583b2a41-58ce-448f-b032-ea29f870b1c6	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 13:12:34.753305+00	
00000000-0000-0000-0000-000000000000	fe3fde0c-5c7c-453d-ab80-94ab3139b345	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 13:12:34.761118+00	
00000000-0000-0000-0000-000000000000	02dfff1c-9599-4321-88be-8f18b1c5d965	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 13:50:56.216893+00	
00000000-0000-0000-0000-000000000000	ab0afc84-8742-42e1-8fd1-97d33a364258	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 13:51:17.612059+00	
00000000-0000-0000-0000-000000000000	dc276605-bfdf-4d79-97f7-a41c7e8c781f	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 14:11:26.990639+00	
00000000-0000-0000-0000-000000000000	55d11090-570b-4364-ad5d-1931b53a6c64	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 20:03:56.674603+00	
00000000-0000-0000-0000-000000000000	352f6201-2c20-4deb-aaed-f8863c9e9a74	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 20:03:56.705781+00	
00000000-0000-0000-0000-000000000000	3adbae31-94c1-455c-a94c-adf87610163f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 20:04:21.805902+00	
00000000-0000-0000-0000-000000000000	288e9b0a-fe3e-4b11-9617-6903be786589	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 20:04:21.807121+00	
00000000-0000-0000-0000-000000000000	2e5e51ee-e14c-4f12-85ee-9c1d72d9c970	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 20:43:15.197604+00	
00000000-0000-0000-0000-000000000000	430493b6-7d5f-4f4d-a23d-b754acb4126a	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 20:46:19.422709+00	
00000000-0000-0000-0000-000000000000	e91f734d-af05-41e0-be92-dab720b39592	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 20:52:47.793761+00	
00000000-0000-0000-0000-000000000000	d61e066e-47df-476e-87a5-0e20283d80dc	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 20:53:24.427205+00	
00000000-0000-0000-0000-000000000000	209d39a5-3ba4-46d4-ac6f-4a747b0bb31e	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 20:55:13.455024+00	
00000000-0000-0000-0000-000000000000	14b166d0-1fb8-4222-b6ab-f4d6e934518d	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 20:55:19.181192+00	
00000000-0000-0000-0000-000000000000	2e36e99e-002f-4587-ab75-7e0c821d1e50	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 20:56:32.310397+00	
00000000-0000-0000-0000-000000000000	45f70108-6f0f-45a6-bc18-6ac59e6b1afd	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 20:56:41.861063+00	
00000000-0000-0000-0000-000000000000	1f8f4091-1441-471a-9f8f-d23138cdc392	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 21:00:16.641318+00	
00000000-0000-0000-0000-000000000000	a18ea745-c8a2-4b2b-b59c-48a7f15dac1e	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 21:01:45.216769+00	
00000000-0000-0000-0000-000000000000	63e58857-aa34-4dba-a570-2ce7efb30835	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 21:04:00.301888+00	
00000000-0000-0000-0000-000000000000	2d99303e-9065-4d72-8c75-7d483eb5b817	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 21:50:44.236288+00	
00000000-0000-0000-0000-000000000000	13ca2a84-9fff-471f-a2a3-67f0e1bbb1e7	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 21:55:39.056353+00	
00000000-0000-0000-0000-000000000000	6c403ee7-68ff-4622-919c-f52f55cca926	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 21:56:38.567746+00	
00000000-0000-0000-0000-000000000000	67fc5968-8029-46e6-93de-45e355693299	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-19 22:38:20.975165+00	
00000000-0000-0000-0000-000000000000	4ecfcccc-9a3f-48f5-b93e-36f08ce94e9d	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 22:41:53.529053+00	
00000000-0000-0000-0000-000000000000	4a555f82-6b7e-4830-9735-058ee48ec183	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-19 22:56:29.809015+00	
00000000-0000-0000-0000-000000000000	536236d5-0a2b-47be-8a67-42f3df81b9f8	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 23:40:10.885201+00	
00000000-0000-0000-0000-000000000000	f94c4fb9-4170-4163-9299-3d5477332a64	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 23:40:10.90139+00	
00000000-0000-0000-0000-000000000000	da82b2c5-f70a-4ebc-9128-0d441fd96589	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 23:55:22.036748+00	
00000000-0000-0000-0000-000000000000	05fed0a3-ae0b-46d1-8c02-730b7ab5f0df	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-19 23:55:22.049901+00	
00000000-0000-0000-0000-000000000000	db379f7b-dc6d-4f21-a9ae-c62826eb3097	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 00:38:27.611738+00	
00000000-0000-0000-0000-000000000000	125b125c-2639-485a-a1af-5f5300aa7895	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 00:38:27.631751+00	
00000000-0000-0000-0000-000000000000	656c93a5-02e7-47cc-a413-8ba8774b15cf	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 00:54:13.695919+00	
00000000-0000-0000-0000-000000000000	c6b40239-2737-4f11-8d34-1de648991e14	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 00:54:13.702773+00	
00000000-0000-0000-0000-000000000000	b6c57013-20bd-46b2-be65-b780841f6c2f	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:07:43.390289+00	
00000000-0000-0000-0000-000000000000	b07e5496-0ee9-476d-a806-2a89190904de	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 01:07:49.524055+00	
00000000-0000-0000-0000-000000000000	9d4c5f1a-574b-4093-adc2-712d27ab2b7b	{"action":"user_signedup","actor_id":"b7307944-6f35-4931-9d16-853b348cb646","actor_username":"este@g.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 01:08:14.059459+00	
00000000-0000-0000-0000-000000000000	a77f806e-77b5-4b7f-9391-1ebdf5c4ddc9	{"action":"login","actor_id":"b7307944-6f35-4931-9d16-853b348cb646","actor_username":"este@g.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:08:14.067489+00	
00000000-0000-0000-0000-000000000000	c5e87ad3-1ed3-4a8a-a151-056418454ad0	{"action":"user_signedup","actor_id":"fbca730d-adb6-4efd-8465-a8fa05bbe78e","actor_username":"admin1@admin.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 01:15:28.124298+00	
00000000-0000-0000-0000-000000000000	29fca7e5-2fd6-4809-93d1-bcddcbdaf119	{"action":"login","actor_id":"fbca730d-adb6-4efd-8465-a8fa05bbe78e","actor_username":"admin1@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:15:28.142222+00	
00000000-0000-0000-0000-000000000000	f1582ecb-1852-4665-9a82-2562dc05c884	{"action":"logout","actor_id":"fbca730d-adb6-4efd-8465-a8fa05bbe78e","actor_username":"admin1@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 01:15:35.074018+00	
00000000-0000-0000-0000-000000000000	2a092525-3557-4c0c-9e99-bd0eba3b122a	{"action":"login","actor_id":"fbca730d-adb6-4efd-8465-a8fa05bbe78e","actor_username":"admin1@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:15:57.270132+00	
00000000-0000-0000-0000-000000000000	da05a616-415e-4377-b3d9-efb9b68649db	{"action":"logout","actor_id":"fbca730d-adb6-4efd-8465-a8fa05bbe78e","actor_username":"admin1@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 01:18:27.970964+00	
00000000-0000-0000-0000-000000000000	2a0709c8-3957-4960-9456-139ac4b76e37	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"francisco.ecs97@gmail.com","user_id":"16fb42c2-7726-44d5-b59d-1bb4e4866ea0","user_phone":""}}	2025-10-20 01:19:29.740601+00	
00000000-0000-0000-0000-000000000000	93151c4b-f27e-4369-9314-ec1ef437acc8	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"admin1@admin.com","user_id":"fbca730d-adb6-4efd-8465-a8fa05bbe78e","user_phone":""}}	2025-10-20 01:19:29.825067+00	
00000000-0000-0000-0000-000000000000	add3cbc7-28df-49a1-b53d-8a6d0ba6993c	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"este@g.com","user_id":"b7307944-6f35-4931-9d16-853b348cb646","user_phone":""}}	2025-10-20 01:19:39.706099+00	
00000000-0000-0000-0000-000000000000	20d38ebe-ca8d-490d-98d1-abe22cd571c5	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"ere@s.com","user_id":"b81a561b-6214-41a5-83a6-ee4720246c0e","user_phone":""}}	2025-10-20 01:19:39.719047+00	
00000000-0000-0000-0000-000000000000	25ce129e-b685-455b-8412-dee39e2d4502	{"action":"user_signedup","actor_id":"40a9f685-8eff-481c-b5d8-3d38eb4a388f","actor_username":"test@e.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 01:33:55.83321+00	
00000000-0000-0000-0000-000000000000	bc915d74-a499-4fce-be65-ef5f0fa27024	{"action":"login","actor_id":"40a9f685-8eff-481c-b5d8-3d38eb4a388f","actor_username":"test@e.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:33:55.843969+00	
00000000-0000-0000-0000-000000000000	cfad3ca1-e752-4c8e-a9a1-217ed02a5a99	{"action":"user_signedup","actor_id":"27530b53-f4be-4bad-8987-8a98e3084c14","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 01:35:51.514336+00	
00000000-0000-0000-0000-000000000000	cc9a2ba7-457d-4a5a-a2ce-ca2d7dfcc7b0	{"action":"login","actor_id":"27530b53-f4be-4bad-8987-8a98e3084c14","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:35:51.536809+00	
00000000-0000-0000-0000-000000000000	2f368c3c-ad83-490a-87ac-26255734d02d	{"action":"logout","actor_id":"27530b53-f4be-4bad-8987-8a98e3084c14","actor_username":"francisco.ecs97@gmail.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 01:35:56.805357+00	
00000000-0000-0000-0000-000000000000	3e3a9652-cf5e-40b3-8c17-862fea8166f1	{"action":"logout","actor_id":"40a9f685-8eff-481c-b5d8-3d38eb4a388f","actor_username":"test@e.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 01:41:14.708298+00	
00000000-0000-0000-0000-000000000000	b2ab33f3-b3b8-4fe8-ab8b-93389558fd01	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"francisco.ecs97@gmail.com","user_id":"27530b53-f4be-4bad-8987-8a98e3084c14","user_phone":""}}	2025-10-20 01:48:21.184015+00	
00000000-0000-0000-0000-000000000000	bad7f73f-f5e6-4ae1-88c3-5769dc05c417	{"action":"user_repeated_signup","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-10-20 01:52:30.933022+00	
00000000-0000-0000-0000-000000000000	4339463c-f9f3-4f8e-8c7e-1f9c1f30a68c	{"action":"user_signedup","actor_id":"355419e3-134a-4ad4-ae09-0e6cf1e44c36","actor_username":"admin1@admin.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 01:52:37.287477+00	
00000000-0000-0000-0000-000000000000	b9692edd-e698-45c9-ab03-982faf5d4fc9	{"action":"login","actor_id":"355419e3-134a-4ad4-ae09-0e6cf1e44c36","actor_username":"admin1@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:52:37.297726+00	
00000000-0000-0000-0000-000000000000	e23bad6b-61b8-498d-89d0-fb1106abed6c	{"action":"user_signedup","actor_id":"5a1aa9ee-9200-48e8-a6ef-eabd45901ebf","actor_username":"test3@g.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 01:55:46.323679+00	
00000000-0000-0000-0000-000000000000	abed0aa4-1f56-494e-a3b4-809aad1aaa46	{"action":"login","actor_id":"5a1aa9ee-9200-48e8-a6ef-eabd45901ebf","actor_username":"test3@g.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:55:46.32877+00	
00000000-0000-0000-0000-000000000000	a58e9169-fad2-4817-934e-eb3ab3be4a5d	{"action":"logout","actor_id":"5a1aa9ee-9200-48e8-a6ef-eabd45901ebf","actor_username":"test3@g.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 01:57:38.639378+00	
00000000-0000-0000-0000-000000000000	6c051126-8f04-4f77-a863-2e86ed6401a0	{"action":"user_signedup","actor_id":"c64d1524-38df-4add-a1a0-2b6ceb152e4f","actor_username":"test4@admin.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 01:57:57.064767+00	
00000000-0000-0000-0000-000000000000	74a60404-6352-4ede-87a7-acfde564412f	{"action":"login","actor_id":"c64d1524-38df-4add-a1a0-2b6ceb152e4f","actor_username":"test4@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 01:57:57.068535+00	
00000000-0000-0000-0000-000000000000	600e17d2-3e29-404a-851b-cb6133918d36	{"action":"user_signedup","actor_id":"dc8aa1c6-e6c7-404b-8638-7a98bcc9b456","actor_username":"admin3@admin","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 02:07:14.087095+00	
00000000-0000-0000-0000-000000000000	c51fc698-e750-45dd-875b-d275b15e07fb	{"action":"login","actor_id":"dc8aa1c6-e6c7-404b-8638-7a98bcc9b456","actor_username":"admin3@admin","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 02:07:14.094664+00	
00000000-0000-0000-0000-000000000000	596b5b87-1089-4068-97e1-b52dafc2b145	{"action":"user_signedup","actor_id":"1e168b64-07f4-460c-8050-10f9f22e606d","actor_username":"admintest@test.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 02:09:46.876903+00	
00000000-0000-0000-0000-000000000000	e99028a5-0fa1-4f8a-b9db-16ed8ef0c67b	{"action":"login","actor_id":"1e168b64-07f4-460c-8050-10f9f22e606d","actor_username":"admintest@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 02:09:46.882956+00	
00000000-0000-0000-0000-000000000000	74ea4036-e3ff-4348-b189-bfa8f5a1e983	{"action":"user_signedup","actor_id":"01bf6c7a-3c88-44dc-8613-d861429efc32","actor_username":"tadmin@etst2.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 02:11:47.542816+00	
00000000-0000-0000-0000-000000000000	f18d11dd-fca4-48d8-bbbb-29dc2afb1b89	{"action":"login","actor_id":"01bf6c7a-3c88-44dc-8613-d861429efc32","actor_username":"tadmin@etst2.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 02:11:47.54851+00	
00000000-0000-0000-0000-000000000000	7a38a8da-1cdb-4e9f-8450-c1f744806ba1	{"action":"logout","actor_id":"01bf6c7a-3c88-44dc-8613-d861429efc32","actor_username":"tadmin@etst2.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 02:12:02.939235+00	
00000000-0000-0000-0000-000000000000	985fe3c3-f549-479a-9f94-5250f2d05525	{"action":"logout","actor_id":"1e168b64-07f4-460c-8050-10f9f22e606d","actor_username":"admintest@test.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 02:14:04.921709+00	
00000000-0000-0000-0000-000000000000	a5d5f7b3-7559-4ae2-b4b6-9399b1f95f68	{"action":"logout","actor_id":"dc8aa1c6-e6c7-404b-8638-7a98bcc9b456","actor_username":"admin3@admin","actor_via_sso":false,"log_type":"account"}	2025-10-20 02:19:37.15637+00	
00000000-0000-0000-0000-000000000000	3e20c1e2-8e07-4a5c-95fa-6a4f4e11d8b6	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 02:22:48.634738+00	
00000000-0000-0000-0000-000000000000	0700d385-fbbb-4b38-b34d-a1c7aa682ea5	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 02:23:06.443404+00	
00000000-0000-0000-0000-000000000000	85b3a502-debe-4e7b-96cf-a89621214ddb	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 02:23:31.33892+00	
00000000-0000-0000-0000-000000000000	65bf5719-5ba8-4a5d-8227-a46ab7c6cc8f	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 02:23:35.058345+00	
00000000-0000-0000-0000-000000000000	7b48123e-9f9d-4eef-815b-97763311a068	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 03:32:07.787436+00	
00000000-0000-0000-0000-000000000000	1f39758a-191e-4559-9caa-89e0533b359a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 04:39:39.448197+00	
00000000-0000-0000-0000-000000000000	d5a472e1-5d3d-4286-ae52-35421ef29771	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 04:39:39.469146+00	
00000000-0000-0000-0000-000000000000	3c2701d6-0a99-445d-8306-ff0c46e84bf3	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:18:27.515116+00	
00000000-0000-0000-0000-000000000000	8db7b7f8-5300-4b41-9b26-03b3a0b02364	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 05:18:52.657398+00	
00000000-0000-0000-0000-000000000000	76636db6-49af-4809-8287-845c01a6ab18	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:19:04.858342+00	
00000000-0000-0000-0000-000000000000	0fdb4b9c-f045-452c-830d-61221b65e262	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:23:56.71449+00	
00000000-0000-0000-0000-000000000000	0e2dc8ac-42a3-4f0e-af26-1a9766157392	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 05:24:23.2483+00	
00000000-0000-0000-0000-000000000000	c9f66858-c2df-4e7c-87f2-166d721574fe	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:26:50.597533+00	
00000000-0000-0000-0000-000000000000	a28c8500-05b3-4c4c-a842-b5fb02fcc59a	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:36:20.743067+00	
00000000-0000-0000-0000-000000000000	c0866562-c549-49cc-85de-682fb1f2116b	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:37:25.206296+00	
00000000-0000-0000-0000-000000000000	aba7a8af-1d84-47c4-94ca-666e6f020ec3	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:48:25.053207+00	
00000000-0000-0000-0000-000000000000	37514c78-8570-486b-a62c-b2b5e6d2087f	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:49:24.857285+00	
00000000-0000-0000-0000-000000000000	b3489ce4-2dee-49b1-87ca-f9881fb120e4	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:55:22.644308+00	
00000000-0000-0000-0000-000000000000	75442677-218f-4c5b-b470-3ca46521540a	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 05:55:48.805109+00	
00000000-0000-0000-0000-000000000000	9720b315-d1ea-4346-92c3-0541470357b5	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 06:17:48.339882+00	
00000000-0000-0000-0000-000000000000	b3abca9b-c7b6-4bc9-81e1-bcde6c4532ed	{"action":"user_signedup","actor_id":"82065180-6909-4292-9c6a-5eae73504787","actor_username":"castro@uas.edu.mx","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 06:40:14.068743+00	
00000000-0000-0000-0000-000000000000	d7e93613-e177-437e-9e8c-27d76ecb852c	{"action":"login","actor_id":"82065180-6909-4292-9c6a-5eae73504787","actor_username":"castro@uas.edu.mx","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 06:40:14.094503+00	
00000000-0000-0000-0000-000000000000	22987078-85d2-4ef6-aff3-9a02b9d65c2c	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 07:18:02.817433+00	
00000000-0000-0000-0000-000000000000	7f7b9800-ae7e-4c42-867f-78a2e7f59988	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 07:36:35.259601+00	
00000000-0000-0000-0000-000000000000	fea7c2d0-87ac-4b41-9eed-588d78893baf	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 07:48:02.575471+00	
00000000-0000-0000-0000-000000000000	6141ef3b-4a59-4c1f-a4a6-584b1fba5abe	{"action":"user_signedup","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-20 07:48:31.799052+00	
00000000-0000-0000-0000-000000000000	ab299662-8307-4815-b073-7a7d36a8f6f6	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 07:48:31.810142+00	
00000000-0000-0000-0000-000000000000	7d753db9-e698-44a9-ba90-e969ef1c5067	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 07:51:36.606286+00	
00000000-0000-0000-0000-000000000000	89c9b8d5-57f3-4571-b1e8-a184a7c372b0	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 07:52:02.536401+00	
00000000-0000-0000-0000-000000000000	ab3e7a3b-d38c-4317-b030-5174da93a0ef	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 07:52:17.643393+00	
00000000-0000-0000-0000-000000000000	9d5fe4cb-4638-4bc6-b9b4-bb7c9d1e2ef0	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 08:02:14.318601+00	
00000000-0000-0000-0000-000000000000	05aa55e5-77cc-4d72-9557-71b3a53fe9de	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 08:04:10.10238+00	
00000000-0000-0000-0000-000000000000	06ebc881-1ed4-4399-9534-b93d521e5991	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 08:04:23.271208+00	
00000000-0000-0000-0000-000000000000	2c95e890-8613-46a1-8b20-d9d1816b0b66	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 08:04:30.36437+00	
00000000-0000-0000-0000-000000000000	d44aa25e-b586-45d2-9985-522ac8245065	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 08:04:45.346194+00	
00000000-0000-0000-0000-000000000000	6996e02f-e4d2-4573-b015-442cee10d192	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 08:54:49.313461+00	
00000000-0000-0000-0000-000000000000	080c4679-61ad-40c7-bccf-c1de63abd1dd	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 09:02:54.661181+00	
00000000-0000-0000-0000-000000000000	fcc3b77b-7ce5-41f3-b783-41f2eb59203b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 09:02:54.675364+00	
00000000-0000-0000-0000-000000000000	465f03f5-5ed5-4e08-9c67-14d6e23adec3	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 09:20:44.298466+00	
00000000-0000-0000-0000-000000000000	5296cfc8-24b7-42be-967e-053bd4b26ba2	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 09:21:30.007124+00	
00000000-0000-0000-0000-000000000000	0a13e239-b24e-424c-9333-060ae7f76581	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 09:21:57.21835+00	
00000000-0000-0000-0000-000000000000	00eb70cb-f5a4-4577-8b12-19b1ddf4e0b0	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 09:40:15.10507+00	
00000000-0000-0000-0000-000000000000	2b483930-3827-48a3-85e1-41753aae3c3e	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 09:59:32.000962+00	
00000000-0000-0000-0000-000000000000	d92dfb8b-658a-43ea-917c-577b7f2dcf27	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 09:59:42.612857+00	
00000000-0000-0000-0000-000000000000	e16a62f4-9240-4a3e-9fb2-fee7358dfdf1	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 10:38:25.501547+00	
00000000-0000-0000-0000-000000000000	63dd6a94-7a0d-4461-bbd9-825a844c49ed	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 10:38:25.512146+00	
00000000-0000-0000-0000-000000000000	ec2ebf65-5ebd-4eea-93ab-81d633a9b3cf	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 11:01:40.424243+00	
00000000-0000-0000-0000-000000000000	8229361f-643f-4cc7-8263-d545c578f84c	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 11:01:40.437008+00	
00000000-0000-0000-0000-000000000000	8ed37a4f-2e6f-48a3-a359-1b62e52dc6fe	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 11:40:22.165739+00	
00000000-0000-0000-0000-000000000000	b0b3bd64-8f2a-49e1-84ee-f34f7ab28a32	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 11:42:22.364265+00	
00000000-0000-0000-0000-000000000000	7626f77f-1775-4b4e-b7bc-c56cccfc8827	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 11:42:22.37389+00	
00000000-0000-0000-0000-000000000000	0cc09791-d802-4fc0-9e13-889d93b5841c	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 11:48:09.839053+00	
00000000-0000-0000-0000-000000000000	64ca05ce-370c-4a9f-8848-fbe1ef7984a6	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 11:48:23.728442+00	
00000000-0000-0000-0000-000000000000	209c1ed3-4eef-491f-9d88-e771a84b470f	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 11:48:27.070025+00	
00000000-0000-0000-0000-000000000000	afe83db1-9460-4796-ba5a-1dfea666587f	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 11:48:34.893644+00	
00000000-0000-0000-0000-000000000000	7588e350-f04b-4123-adb2-27b63092680c	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 11:48:37.65889+00	
00000000-0000-0000-0000-000000000000	82048051-d35d-4cd3-9d7f-841e86a6dee8	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 11:48:57.497579+00	
00000000-0000-0000-0000-000000000000	9c46dc08-4275-412b-bde1-06d124c62985	{"action":"token_refreshed","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 20:08:47.933656+00	
00000000-0000-0000-0000-000000000000	5b3b2c85-2d19-46b2-8dfc-b0c66d1dd452	{"action":"token_revoked","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"token"}	2025-10-20 20:08:47.95431+00	
00000000-0000-0000-0000-000000000000	5b0211ef-b640-4d40-8f21-02b82a12ca36	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 20:08:57.512745+00	
00000000-0000-0000-0000-000000000000	d3ec9452-cbac-4e17-beb4-ac2ece8b33f7	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 20:09:08.921016+00	
00000000-0000-0000-0000-000000000000	b3c13555-e364-40d9-9181-8eee20de6b84	{"action":"token_refreshed","actor_id":"82065180-6909-4292-9c6a-5eae73504787","actor_username":"castro@uas.edu.mx","actor_via_sso":false,"log_type":"token"}	2025-10-20 20:21:07.936022+00	
00000000-0000-0000-0000-000000000000	86c5b5e1-f87b-452b-b302-c832810123d0	{"action":"token_revoked","actor_id":"82065180-6909-4292-9c6a-5eae73504787","actor_username":"castro@uas.edu.mx","actor_via_sso":false,"log_type":"token"}	2025-10-20 20:21:07.941527+00	
00000000-0000-0000-0000-000000000000	8a621d1e-32c0-4ecd-a271-1e7b9ecb6651	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 20:27:49.373982+00	
00000000-0000-0000-0000-000000000000	cbf46282-e569-4531-b9a0-c239284bd33c	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 20:28:17.935594+00	
00000000-0000-0000-0000-000000000000	82bea00a-cc58-4411-a2bd-9e27db629f9b	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"admintest@test.com","user_id":"1e168b64-07f4-460c-8050-10f9f22e606d","user_phone":""}}	2025-10-20 21:38:57.628045+00	
00000000-0000-0000-0000-000000000000	a9b8fd22-e4dd-4f66-b204-c725b90335cb	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"admin3@admin","user_id":"dc8aa1c6-e6c7-404b-8638-7a98bcc9b456","user_phone":""}}	2025-10-20 21:38:57.634162+00	
00000000-0000-0000-0000-000000000000	c25aae4f-768f-406e-ac23-0ac1008ee3a9	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"tadmin@etst2.com","user_id":"01bf6c7a-3c88-44dc-8613-d861429efc32","user_phone":""}}	2025-10-20 21:38:57.648048+00	
00000000-0000-0000-0000-000000000000	f008ab1e-a581-4bdc-b1ad-e501c2e3c647	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"test@e.com","user_id":"40a9f685-8eff-481c-b5d8-3d38eb4a388f","user_phone":""}}	2025-10-20 21:38:57.652244+00	
00000000-0000-0000-0000-000000000000	77609f53-b462-411f-8c18-0173b5e2a035	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"test3@g.com","user_id":"5a1aa9ee-9200-48e8-a6ef-eabd45901ebf","user_phone":""}}	2025-10-20 21:38:57.655855+00	
00000000-0000-0000-0000-000000000000	60bc56e1-83c3-46d0-a651-ad1680e8cea6	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 21:47:31.799536+00	
00000000-0000-0000-0000-000000000000	e6f378bc-055c-4828-81a7-e539c5f6e6d7	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-20 21:52:20.989592+00	
00000000-0000-0000-0000-000000000000	5d53d097-945a-4638-af6d-de084d3e74d4	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-20 23:44:47.102882+00	
00000000-0000-0000-0000-000000000000	1c7cf973-940f-4e60-b0be-74a6768f74a6	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-21 00:18:17.424834+00	
00000000-0000-0000-0000-000000000000	2aa65892-b214-4bd3-895b-e9ea4987bd9e	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-21 00:27:25.997243+00	
00000000-0000-0000-0000-000000000000	b21fa29e-7aa0-4ab0-8816-c864fe323944	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-21 00:30:47.209256+00	
00000000-0000-0000-0000-000000000000	b96ebcea-57f9-48d0-88f0-e6224267a246	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-21 00:32:09.668451+00	
00000000-0000-0000-0000-000000000000	385959f9-11b0-4eef-a8e3-ea57a8171097	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-10-21 01:00:30.903238+00	
00000000-0000-0000-0000-000000000000	dd3a3292-89f3-4c83-a6df-44728b1f53fb	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-21 01:00:36.928137+00	
00000000-0000-0000-0000-000000000000	09c751d1-b866-49ba-9d9b-c620b274defe	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-21 02:04:01.016369+00	
00000000-0000-0000-0000-000000000000	38847056-7b55-4d75-ac2b-7deeadc0ac09	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-21 02:04:01.03254+00	
00000000-0000-0000-0000-000000000000	3b8401ba-b5bc-48e8-b7a7-b308661ba4a3	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-21 02:16:39.311477+00	
00000000-0000-0000-0000-000000000000	d5dde15e-cea7-4384-a6a8-8c96022222e8	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-21 23:51:49.854505+00	
00000000-0000-0000-0000-000000000000	ebeea990-7670-4c34-a386-3ca7b7b255b3	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-22 00:02:59.80551+00	
00000000-0000-0000-0000-000000000000	7e8f774c-679f-4b5b-a148-2a330d0e8984	{"action":"user_signedup","actor_id":"c301758a-192d-4c90-a0e7-ff573df8ab3b","actor_username":"frankzroom@gmail.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-22 00:21:52.921157+00	
00000000-0000-0000-0000-000000000000	c71ea288-39a6-4bf1-beb7-ba857ec00077	{"action":"login","actor_id":"c301758a-192d-4c90-a0e7-ff573df8ab3b","actor_username":"frankzroom@gmail.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-22 00:21:52.93851+00	
00000000-0000-0000-0000-000000000000	1e2a1730-1a33-4927-be1b-749fd711973a	{"action":"logout","actor_id":"c301758a-192d-4c90-a0e7-ff573df8ab3b","actor_username":"frankzroom@gmail.com","actor_via_sso":false,"log_type":"account"}	2025-10-22 00:24:24.328582+00	
00000000-0000-0000-0000-000000000000	790a9081-af2f-4506-a40c-acccc9a996c4	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-22 00:24:29.623226+00	
00000000-0000-0000-0000-000000000000	65355fd8-15ea-4f7a-8a4b-83a6827b97fd	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-22 00:30:31.325808+00	
00000000-0000-0000-0000-000000000000	fb1724d9-d7ab-472b-bbf4-6b50d4415817	{"action":"user_signedup","actor_id":"1d87da08-74fd-4320-a636-18533a13b7cb","actor_username":"hentai@monaschinas.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-10-22 00:31:22.373559+00	
00000000-0000-0000-0000-000000000000	42edbff7-5728-4ace-86da-9ea905fa3e0d	{"action":"login","actor_id":"1d87da08-74fd-4320-a636-18533a13b7cb","actor_username":"hentai@monaschinas.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-22 00:31:22.378111+00	
00000000-0000-0000-0000-000000000000	6d76626c-2ed1-44d0-9630-727e7606e12d	{"action":"logout","actor_id":"1d87da08-74fd-4320-a636-18533a13b7cb","actor_username":"hentai@monaschinas.com","actor_via_sso":false,"log_type":"account"}	2025-10-22 00:32:52.723606+00	
00000000-0000-0000-0000-000000000000	17b67abe-8342-4542-8c2f-502e5fedf254	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-22 00:33:06.11803+00	
00000000-0000-0000-0000-000000000000	16f918ac-06fd-4c6d-af10-ee0f75ef362f	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-22 00:33:07.340022+00	
00000000-0000-0000-0000-000000000000	74a552ae-1a0a-49c5-9048-4de3eef43b45	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-22 00:37:21.496586+00	
00000000-0000-0000-0000-000000000000	907913f0-d199-4963-bd1b-58dd042e265c	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-22 00:38:19.459063+00	
00000000-0000-0000-0000-000000000000	82ce8829-e21b-4d5e-953c-4c621d990d27	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-28 00:22:04.999501+00	
00000000-0000-0000-0000-000000000000	568eaea0-e985-4b94-9ddc-8c4a64c8067a	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-28 00:22:05.030494+00	
00000000-0000-0000-0000-000000000000	02da165a-6d7a-40be-ba55-8fda0f308537	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-30 00:25:37.411195+00	
00000000-0000-0000-0000-000000000000	23965155-a859-4f86-b861-38a775636d40	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-10-30 00:25:37.43937+00	
00000000-0000-0000-0000-000000000000	f8d747f8-f317-4821-80cb-80350f339bf1	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-30 00:25:49.079839+00	
00000000-0000-0000-0000-000000000000	4ef53f78-3b28-41a1-9448-2030b5011812	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-30 00:26:30.058985+00	
00000000-0000-0000-0000-000000000000	35f6aed5-1f28-4f2b-a586-91913a0da8d0	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-10-30 00:28:26.968286+00	
00000000-0000-0000-0000-000000000000	dac413ef-7b56-42c3-b727-ac5788810f5d	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-30 00:28:32.636807+00	
00000000-0000-0000-0000-000000000000	274d55c4-47fc-4085-8a37-fb455b922284	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-30 00:55:28.628496+00	
00000000-0000-0000-0000-000000000000	de36837d-51fe-4d87-a457-0620ec74f172	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-30 01:38:42.721004+00	
00000000-0000-0000-0000-000000000000	6e2bd226-bfa9-4440-9032-b9c8f46b8c31	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-30 01:38:43.811042+00	
00000000-0000-0000-0000-000000000000	6137d7a3-398c-49f7-9d3d-d45d7872c6db	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-10-30 01:45:46.949148+00	
00000000-0000-0000-0000-000000000000	b4b41292-257a-4423-a923-23f85c76f1c0	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-30 01:46:16.476825+00	
00000000-0000-0000-0000-000000000000	6f1f3647-3389-4d8d-a814-a27d45fb930b	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-30 01:47:43.504043+00	
00000000-0000-0000-0000-000000000000	bb00e13d-fce9-4fd9-8328-1a4858a73478	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-10-30 01:53:19.258871+00	
00000000-0000-0000-0000-000000000000	092e1205-ef51-4e9c-bd62-c73802005b1b	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-30 01:54:16.419228+00	
00000000-0000-0000-0000-000000000000	baa1617c-d108-4654-8aea-67278760bca2	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-10-30 01:54:17.716146+00	
00000000-0000-0000-0000-000000000000	f3002af7-1de8-4fbe-b1cd-25a6162a911f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-01 21:19:48.166812+00	
00000000-0000-0000-0000-000000000000	4ca47529-f93d-4f7a-bae0-37698f223779	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-01 21:19:48.193526+00	
00000000-0000-0000-0000-000000000000	db8a1f67-1336-4366-acd7-a16a3b099a09	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 03:58:25.93652+00	
00000000-0000-0000-0000-000000000000	ade65631-658b-404b-9c6d-189949dad2d3	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 03:58:47.224887+00	
00000000-0000-0000-0000-000000000000	9fa86783-67c1-46a2-b322-1b1f75e166f9	{"action":"user_signedup","actor_id":"a1b9ca52-405b-4a1c-85ff-eb952d79528f","actor_username":"testrod@test.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-11-02 03:59:09.85205+00	
00000000-0000-0000-0000-000000000000	0c84a677-0e0b-4d7e-b088-c8b96dd9018a	{"action":"login","actor_id":"a1b9ca52-405b-4a1c-85ff-eb952d79528f","actor_username":"testrod@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 03:59:09.863114+00	
00000000-0000-0000-0000-000000000000	fef9af41-8ad9-485a-a52c-672ea46f91dc	{"action":"logout","actor_id":"a1b9ca52-405b-4a1c-85ff-eb952d79528f","actor_username":"testrod@test.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 03:59:58.380205+00	
00000000-0000-0000-0000-000000000000	acea2edc-cd13-4a4a-be0b-fb61810b47b7	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 04:11:49.972112+00	
00000000-0000-0000-0000-000000000000	14da61d8-62ac-44bb-8cc1-d25200fc45da	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"hentai@monaschinas.com","user_id":"1d87da08-74fd-4320-a636-18533a13b7cb","user_phone":""}}	2025-11-02 04:23:29.387311+00	
00000000-0000-0000-0000-000000000000	038a5d98-91d6-4484-8767-393ce6af64ed	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"testrod@test.com","user_id":"a1b9ca52-405b-4a1c-85ff-eb952d79528f","user_phone":""}}	2025-11-02 04:23:29.381217+00	
00000000-0000-0000-0000-000000000000	c13f429b-bac6-42ff-b394-964b03cf0c8b	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"castro@uas.edu.mx","user_id":"82065180-6909-4292-9c6a-5eae73504787","user_phone":""}}	2025-11-02 04:31:46.594082+00	
00000000-0000-0000-0000-000000000000	6ab97196-aff8-4ebc-a238-f096b512c0e1	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"frankzroom@gmail.com","user_id":"c301758a-192d-4c90-a0e7-ff573df8ab3b","user_phone":""}}	2025-11-02 04:33:10.956562+00	
00000000-0000-0000-0000-000000000000	21471407-1d9e-49d8-b010-69c580bae029	{"action":"user_signedup","actor_id":"5dca88d4-4ad5-4b4a-acaf-b9fecb4b927e","actor_username":"nicogod@test.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-11-02 04:34:40.366932+00	
00000000-0000-0000-0000-000000000000	aeec805f-edee-427c-8648-066c32340682	{"action":"login","actor_id":"5dca88d4-4ad5-4b4a-acaf-b9fecb4b927e","actor_username":"nicogod@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 04:34:40.387915+00	
00000000-0000-0000-0000-000000000000	2891e250-d1f4-42f7-9d7b-a4b316439c15	{"action":"logout","actor_id":"5dca88d4-4ad5-4b4a-acaf-b9fecb4b927e","actor_username":"nicogod@test.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 04:34:49.231753+00	
00000000-0000-0000-0000-000000000000	60e16792-6319-4666-a9cc-ba171c7e45d0	{"action":"login","actor_id":"5dca88d4-4ad5-4b4a-acaf-b9fecb4b927e","actor_username":"nicogod@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 04:34:57.792589+00	
00000000-0000-0000-0000-000000000000	92b976ff-c0ae-4352-abe7-880b011e1bc8	{"action":"logout","actor_id":"5dca88d4-4ad5-4b4a-acaf-b9fecb4b927e","actor_username":"nicogod@test.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 04:36:10.722479+00	
00000000-0000-0000-0000-000000000000	9b5ce0ba-d2e5-4f3e-9e15-90981ce451ab	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 04:36:36.312298+00	
00000000-0000-0000-0000-000000000000	351a97ee-b22b-48c5-a89e-5ce1715957e3	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 05:33:02.407206+00	
00000000-0000-0000-0000-000000000000	3c43b98e-dbe3-41b6-b236-987915f91e34	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 05:33:55.125651+00	
00000000-0000-0000-0000-000000000000	666a7647-6714-4fc3-88ee-15b4b3172194	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 06:11:50.595775+00	
00000000-0000-0000-0000-000000000000	93e4d0df-5654-47f2-87e2-4a3d598cbe31	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 06:14:22.036863+00	
00000000-0000-0000-0000-000000000000	124ca0fb-eea8-46c6-a5f7-ef372c1b368a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-02 07:22:40.511749+00	
00000000-0000-0000-0000-000000000000	9a3cd035-1142-48ca-b91a-bea0a1469ab4	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-02 07:22:40.532443+00	
00000000-0000-0000-0000-000000000000	1e651f7d-0df2-4979-b787-790962d858ed	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 07:54:37.844668+00	
00000000-0000-0000-0000-000000000000	a066507f-616d-4bfb-9cc7-4fe2aa52474b	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 07:54:43.744652+00	
00000000-0000-0000-0000-000000000000	e1c69dd8-7737-49e7-8d05-d21e99fb855a	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 07:54:58.158964+00	
00000000-0000-0000-0000-000000000000	d0f74679-3a9c-468e-9dd4-19a174980130	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 08:41:06.166426+00	
00000000-0000-0000-0000-000000000000	b1bfd465-ad8f-4699-9238-1be3981cd581	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 08:41:23.685153+00	
00000000-0000-0000-0000-000000000000	4526b700-7eec-4d4d-af48-ea27c17df493	{"action":"login","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 08:41:31.499117+00	
00000000-0000-0000-0000-000000000000	b5da458e-95b3-4613-9562-97fce1e7bd16	{"action":"logout","actor_id":"27197020-9fac-4172-9d46-99e824878faa","actor_username":"test@test.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 08:52:24.88227+00	
00000000-0000-0000-0000-000000000000	281174b0-5a32-45e0-8ccf-9c9825814aa1	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 08:58:20.372564+00	
00000000-0000-0000-0000-000000000000	9c8fefcc-7db6-43a5-8340-2572166af07c	{"action":"user_signedup","actor_id":"681d8676-d94f-4f71-a731-ab3f1fe1d78f","actor_username":"test2@test.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-11-02 09:15:22.162738+00	
00000000-0000-0000-0000-000000000000	38d1875e-07fe-4ae0-8227-a4c84d265d6d	{"action":"login","actor_id":"681d8676-d94f-4f71-a731-ab3f1fe1d78f","actor_username":"test2@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 09:15:22.186296+00	
00000000-0000-0000-0000-000000000000	e69b408c-a905-46c5-a376-03a1a1576680	{"action":"user_signedup","actor_id":"828700ae-23c2-44e4-96d0-c033d0b0a502","actor_username":"test3@test.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-11-02 09:26:29.658482+00	
00000000-0000-0000-0000-000000000000	a05158e4-65b7-4b3c-8894-faae124da79c	{"action":"login","actor_id":"828700ae-23c2-44e4-96d0-c033d0b0a502","actor_username":"test3@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 09:26:29.678495+00	
00000000-0000-0000-0000-000000000000	0bfe892b-0805-4bca-988b-78da59e4725f	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 09:31:54.193314+00	
00000000-0000-0000-0000-000000000000	0ae6affa-f9e6-4e42-9b9f-a21eab64f914	{"action":"logout","actor_id":"828700ae-23c2-44e4-96d0-c033d0b0a502","actor_username":"test3@test.com","actor_via_sso":false,"log_type":"account"}	2025-11-02 09:40:54.198264+00	
00000000-0000-0000-0000-000000000000	cb631716-bdab-48d4-a982-0b4519220af6	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-02 09:41:04.229503+00	
00000000-0000-0000-0000-000000000000	7f6f12f2-9946-43ca-94a8-02207ac68a2b	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-03 22:29:13.511518+00	
00000000-0000-0000-0000-000000000000	6ef79e8f-1c10-4bce-8fd3-ed5407e91d88	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-03 22:29:13.536966+00	
00000000-0000-0000-0000-000000000000	0457e324-3f82-468d-aa22-b9b8147060da	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-10 10:17:44.165065+00	
00000000-0000-0000-0000-000000000000	0f3aae41-de0d-40f2-97eb-cf730cc6a66d	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-10 10:17:44.188158+00	
00000000-0000-0000-0000-000000000000	9aee5cfc-c424-4341-a262-c42571b7433a	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-13 01:55:53.442007+00	
00000000-0000-0000-0000-000000000000	7d86f838-fb90-4cbf-8465-f51cde199cff	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-13 01:55:56.419179+00	
00000000-0000-0000-0000-000000000000	d1a0748d-9d5c-4c13-909f-47513c953b68	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-13 01:56:23.59926+00	
00000000-0000-0000-0000-000000000000	e7eea7a7-9917-4343-b907-b608c8db8ad3	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-13 23:58:45.389208+00	
00000000-0000-0000-0000-000000000000	695d66b9-2973-4f3c-9994-9883ab2d5332	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-13 23:58:45.414318+00	
00000000-0000-0000-0000-000000000000	63f090b2-96a1-4d72-bdf4-7fef774303b4	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-15 01:11:29.297463+00	
00000000-0000-0000-0000-000000000000	5324b3d8-c55f-44c7-896c-9175a143aa35	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-15 06:32:13.104336+00	
00000000-0000-0000-0000-000000000000	3eabd584-0611-4c5d-9028-d6ffef634992	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-15 07:36:39.098891+00	
00000000-0000-0000-0000-000000000000	09db7057-2b9a-4854-9ba9-bf4cab039b64	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-15 07:36:39.121836+00	
00000000-0000-0000-0000-000000000000	c43a4716-86b4-406f-b50f-730a30ce53ba	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-15 09:15:49.274258+00	
00000000-0000-0000-0000-000000000000	8411a077-66b8-4fb2-99b0-29a7ddda4921	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-15 09:15:49.296143+00	
00000000-0000-0000-0000-000000000000	e8972d39-6f2a-4b43-8bce-49fc6ff552e1	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-15 09:54:00.690662+00	
00000000-0000-0000-0000-000000000000	1d92802d-1529-412d-a4dd-803116a69f90	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-15 09:54:00.701603+00	
00000000-0000-0000-0000-000000000000	cdef9101-0374-40f6-befc-c59f7324b765	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-16 01:45:39.695539+00	
00000000-0000-0000-0000-000000000000	bd5ace25-3d12-4c5b-a2f6-81cb74065dae	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-16 01:45:39.722339+00	
00000000-0000-0000-0000-000000000000	0c21da33-1803-410b-93e3-e11e50473bdb	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-17 11:57:11.54336+00	
00000000-0000-0000-0000-000000000000	d7379124-c142-49cd-9559-44fc47b74f65	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-20 04:04:13.754933+00	
00000000-0000-0000-0000-000000000000	c47fe12c-868e-4c3f-bf4f-8bd7d6469da1	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-20 04:04:13.7818+00	
00000000-0000-0000-0000-000000000000	82fc88f7-ca20-43eb-9886-da60170075e0	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-11-20 04:04:17.475322+00	
00000000-0000-0000-0000-000000000000	a642a6ed-b244-491e-ac3d-de34519b67b0	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-25 02:00:54.043423+00	
00000000-0000-0000-0000-000000000000	577f6539-1dc5-495a-a303-8cec4b742e64	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-11-25 02:03:55.489243+00	
00000000-0000-0000-0000-000000000000	49823d69-1db3-456d-98e6-0bce8d52eda9	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-25 02:04:01.877914+00	
00000000-0000-0000-0000-000000000000	a0e05a04-bbca-426e-bda4-7098323bf977	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-25 04:14:11.766696+00	
00000000-0000-0000-0000-000000000000	36fde89d-b38b-4e33-a227-843cbb0fa832	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-25 05:18:59.335679+00	
00000000-0000-0000-0000-000000000000	c9343c46-4e84-443a-80fd-1bac19197ab3	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-25 05:18:59.358697+00	
00000000-0000-0000-0000-000000000000	02b4c81b-0154-40e2-8822-bc73652ea103	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-25 16:34:41.073292+00	
00000000-0000-0000-0000-000000000000	8c12f651-cad7-4ca1-a9f4-c5d359c7e7b7	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-25 16:34:41.101868+00	
00000000-0000-0000-0000-000000000000	aea55454-af72-4ac8-a6bf-0b1a0a6a0f88	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 03:09:19.458429+00	
00000000-0000-0000-0000-000000000000	f031c052-add4-40c5-94e9-1c3c46f8e9ff	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 03:09:19.483532+00	
00000000-0000-0000-0000-000000000000	02fe3188-9461-4a4f-bd70-3dfcf31d933a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 04:07:23.378659+00	
00000000-0000-0000-0000-000000000000	92751621-e36f-40e2-816e-be640cf4fa7a	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 04:07:23.389886+00	
00000000-0000-0000-0000-000000000000	5783a4d8-d4fd-46a5-8c8e-4e99fa77e50e	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-26 04:47:33.674803+00	
00000000-0000-0000-0000-000000000000	a7a4cb06-b3bb-4438-9c8a-3c913654a167	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 05:06:03.326267+00	
00000000-0000-0000-0000-000000000000	c9150bae-4c6d-448e-ac83-72325d4663bc	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 05:06:03.345313+00	
00000000-0000-0000-0000-000000000000	a9ae01c2-06d4-4f42-825a-3460bc066784	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 06:01:20.631671+00	
00000000-0000-0000-0000-000000000000	1ce58994-8baf-4c17-80a0-ee150a930976	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 06:01:20.658127+00	
00000000-0000-0000-0000-000000000000	c9b91b67-ad91-4533-856d-54643e1f0394	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 06:04:07.716766+00	
00000000-0000-0000-0000-000000000000	f58d5b53-f084-47ad-be4d-324325a8085b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 06:04:07.719635+00	
00000000-0000-0000-0000-000000000000	f3f79653-ab21-45a5-a61c-20cdccbfad3c	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 07:02:10.656769+00	
00000000-0000-0000-0000-000000000000	bad7e2f3-5415-4d66-911e-d8181117f151	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 07:02:10.675098+00	
00000000-0000-0000-0000-000000000000	fdbe6299-bac9-4ea4-afdd-d768ccba6ff3	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 07:06:51.84637+00	
00000000-0000-0000-0000-000000000000	4b7f4c5f-6638-4db9-9289-a5d7bb77d069	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 07:06:51.850744+00	
00000000-0000-0000-0000-000000000000	f5d23ff8-7156-4433-be81-f3210efb925a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 08:11:20.333862+00	
00000000-0000-0000-0000-000000000000	35d1641b-0930-4643-a31f-1913b20d7f3d	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-26 08:11:20.35866+00	
00000000-0000-0000-0000-000000000000	81b6d46a-d57d-4fcd-a6c8-27c6c17b9e47	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-27 01:02:55.771593+00	
00000000-0000-0000-0000-000000000000	b98c7bf9-4eba-4fcd-ae0e-d6d552ec4a2a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:02:56.481767+00	
00000000-0000-0000-0000-000000000000	62d7dd90-1d71-4cbe-8eec-4a43c400a106	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:02:56.483327+00	
00000000-0000-0000-0000-000000000000	09e4ac50-49ae-4b96-8db8-401145ecf464	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:02:59.643755+00	
00000000-0000-0000-0000-000000000000	1c74736c-d695-449e-b1b1-c7ee2b62d1af	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:02:59.64518+00	
00000000-0000-0000-0000-000000000000	2d44a077-b0fe-4112-a394-a5953bcd0e9f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:01.868409+00	
00000000-0000-0000-0000-000000000000	5ffee1bb-e34c-4fa2-917b-4e458e68a663	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:01.870135+00	
00000000-0000-0000-0000-000000000000	e057fed2-557a-4df9-a0c3-b91c29cb7174	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:02.225224+00	
00000000-0000-0000-0000-000000000000	867e6c13-764c-44de-aaa7-902587001651	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:02.228229+00	
00000000-0000-0000-0000-000000000000	c1bfd8a8-db23-4036-b6af-81b515b12d66	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:02.639187+00	
00000000-0000-0000-0000-000000000000	21117cf9-6b91-4fec-9d68-d7714ff488cc	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:02.640596+00	
00000000-0000-0000-0000-000000000000	9f2f93cf-3a8e-4338-970d-8b96b0e07034	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:04.118236+00	
00000000-0000-0000-0000-000000000000	d6a69d8c-bf5e-47cc-a42a-cb675c31d160	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:04.118841+00	
00000000-0000-0000-0000-000000000000	db7f6285-58dc-4ff3-808b-2daeb52c8515	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:07.177583+00	
00000000-0000-0000-0000-000000000000	47e99d62-81a9-40db-88f4-26ddc4d068d6	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:07.178694+00	
00000000-0000-0000-0000-000000000000	ccd4a18a-d20d-4b49-9d55-b58f99d7e5ae	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:07.70125+00	
00000000-0000-0000-0000-000000000000	f35b5c3a-94bd-4fe9-a71d-965560816386	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:07.701936+00	
00000000-0000-0000-0000-000000000000	72c47b92-4d76-4fb2-941d-0487972b8779	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:08.922075+00	
00000000-0000-0000-0000-000000000000	c1590105-fe0b-447c-a6c6-72a8b241b0d8	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:08.922803+00	
00000000-0000-0000-0000-000000000000	327241ae-91c5-4aed-b765-038e5584ed5a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:10.170193+00	
00000000-0000-0000-0000-000000000000	cf7fc47d-24ff-49e3-a610-eda0c357bb2b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:10.170959+00	
00000000-0000-0000-0000-000000000000	22575a9e-5c85-4477-ba99-6884e38f9e4c	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:11.215125+00	
00000000-0000-0000-0000-000000000000	8a8bb1f8-c5bf-4b13-aa3b-2aff407d848e	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:11.216823+00	
00000000-0000-0000-0000-000000000000	560675ac-4c72-4508-a638-da3c3c0d3e45	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:11.595026+00	
00000000-0000-0000-0000-000000000000	bcf9b6ed-5bfa-427c-a6b2-1c7f53e5654d	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:11.602109+00	
00000000-0000-0000-0000-000000000000	99763b2e-9093-42de-b25e-ae7639e47083	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:12.230409+00	
00000000-0000-0000-0000-000000000000	2f18f660-777d-4cce-a4a3-a575c864f1f1	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:12.231113+00	
00000000-0000-0000-0000-000000000000	332a169e-50b1-4cd5-8a40-897872bc06d7	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:12.836712+00	
00000000-0000-0000-0000-000000000000	565263ad-2b61-4801-b72c-9040db021a83	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:12.837391+00	
00000000-0000-0000-0000-000000000000	ec30535e-0827-4242-bf2d-79ceda77fda2	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:13.241891+00	
00000000-0000-0000-0000-000000000000	8ff2303e-fa8c-4e74-b6a7-850560dc35e4	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:13.242586+00	
00000000-0000-0000-0000-000000000000	f5f079cd-c78f-4fc3-b35e-f88b469109ce	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:13.674543+00	
00000000-0000-0000-0000-000000000000	475f5b00-faa6-485b-a877-7c025d95f067	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:13.675966+00	
00000000-0000-0000-0000-000000000000	2b0620e1-b0d3-47c8-a195-9516ff2e38d5	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:13.836832+00	
00000000-0000-0000-0000-000000000000	4047d71d-6d05-48f7-a506-620ab3ecd2cc	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:13.837679+00	
00000000-0000-0000-0000-000000000000	acb59d29-5415-40a4-beff-0f830ee6045a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:14.339943+00	
00000000-0000-0000-0000-000000000000	e70e22bb-d43c-46d0-9afc-2cb02c292ff0	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:14.340537+00	
00000000-0000-0000-0000-000000000000	b6476096-7b15-4ff6-a9ba-4d49ab8dfda2	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:14.547998+00	
00000000-0000-0000-0000-000000000000	d64ee1fd-3d0b-45dd-86a0-e8365687cbd6	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:14.548834+00	
00000000-0000-0000-0000-000000000000	866231a7-b213-4aa4-b2a5-dd9c0ad70b13	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:14.912107+00	
00000000-0000-0000-0000-000000000000	73f1ca7a-baf1-4fca-8968-988e6e8f256e	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:14.912879+00	
00000000-0000-0000-0000-000000000000	fba87fa0-7446-46b0-99fb-225f4249ffee	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:58.906068+00	
00000000-0000-0000-0000-000000000000	169fc656-0552-4e82-b8ed-259b502b6ece	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:03:58.90953+00	
00000000-0000-0000-0000-000000000000	8b8bf040-1e39-46ed-bc9f-5d0eb7726857	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:07:58.800243+00	
00000000-0000-0000-0000-000000000000	fcf80c17-4ae7-405e-9c2c-7cec5e844e67	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:07:58.802446+00	
00000000-0000-0000-0000-000000000000	a834ce0b-0a3c-49fb-b41f-a97039f647a3	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:08:28.50919+00	
00000000-0000-0000-0000-000000000000	985fcf5b-6e0e-4bcc-8686-5bcf949ce42f	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:08:28.509816+00	
00000000-0000-0000-0000-000000000000	8526a1d2-1041-4cfc-ab07-30457fd33f73	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:08:28.644238+00	
00000000-0000-0000-0000-000000000000	a93f746d-5e33-4a0b-8f50-531fb436b31a	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:08:28.644859+00	
00000000-0000-0000-0000-000000000000	358a7702-d373-448c-8bc1-9b56263b9047	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:08:58.462327+00	
00000000-0000-0000-0000-000000000000	7c24eba9-1414-45f8-bf38-d7d35a58cfc1	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:08:58.463097+00	
00000000-0000-0000-0000-000000000000	073a62d8-2430-41d9-9810-df4d484a9182	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:08:58.701727+00	
00000000-0000-0000-0000-000000000000	c5029186-516e-4713-93e0-68529ba91331	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:08:58.702425+00	
00000000-0000-0000-0000-000000000000	043704f4-c796-42d3-acd7-263beae714bb	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:09:14.85076+00	
00000000-0000-0000-0000-000000000000	5a121c3b-3712-44f5-9f75-694b23e08e4e	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:09:14.851774+00	
00000000-0000-0000-0000-000000000000	0770c186-67b1-4daa-b8d6-daeb19fb0f1f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:09:45.079326+00	
00000000-0000-0000-0000-000000000000	f11aa058-e9d5-4f34-8ea4-8a63b02839d6	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:09:45.080498+00	
00000000-0000-0000-0000-000000000000	86ac8f45-4980-411f-a953-8d028bfd0a1a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:09:45.303745+00	
00000000-0000-0000-0000-000000000000	8c0226c7-5474-4eac-b0a2-c615a72ca09b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:09:45.30519+00	
00000000-0000-0000-0000-000000000000	9a8a0770-1857-4af0-80e4-513308a94346	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:10:14.922815+00	
00000000-0000-0000-0000-000000000000	483562c4-dab6-49a2-be72-825ca3e2b682	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:10:14.923879+00	
00000000-0000-0000-0000-000000000000	e54aab76-0109-42e6-b6fd-181b8fada03a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:10:15.345679+00	
00000000-0000-0000-0000-000000000000	0b875234-03dc-41c4-b834-18f5cdff3bb4	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:10:15.347378+00	
00000000-0000-0000-0000-000000000000	adb5fe00-854f-4178-8b2b-00456bba2045	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:10:45.170762+00	
00000000-0000-0000-0000-000000000000	8ca0dd60-c63a-48e1-9624-bc098e4317b8	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:10:45.171392+00	
00000000-0000-0000-0000-000000000000	bb6ebac4-5808-4901-87d0-d288bfe0f210	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:10:45.422322+00	
00000000-0000-0000-0000-000000000000	640fed2f-1c9e-4653-9000-7cf1e71d206b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:10:45.424045+00	
00000000-0000-0000-0000-000000000000	20e6abca-dc42-47f6-990f-f3ee366f1930	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:11:14.829746+00	
00000000-0000-0000-0000-000000000000	ef88ba42-0efa-41ec-a5a0-873975d3e0f0	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:11:14.830658+00	
00000000-0000-0000-0000-000000000000	c1151f22-6421-43b1-a1ad-78f9c0d9c65e	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:11:14.985508+00	
00000000-0000-0000-0000-000000000000	669d55a0-522c-4785-96ad-37152be2b435	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:11:14.986283+00	
00000000-0000-0000-0000-000000000000	410e32bd-63ed-4696-8c89-f7107ec25300	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:11:45.039296+00	
00000000-0000-0000-0000-000000000000	aee5ffec-6d2a-4ada-a6dc-cf2e2a0fc53e	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:11:45.041284+00	
00000000-0000-0000-0000-000000000000	63f01729-cba9-4171-a0c9-291da019fb44	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:11:45.205053+00	
00000000-0000-0000-0000-000000000000	a2d5a307-8e5c-4df7-b394-0415ffd60601	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:11:45.206023+00	
00000000-0000-0000-0000-000000000000	ad01eab2-220e-4d2d-b123-28222898e574	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:12:15.064084+00	
00000000-0000-0000-0000-000000000000	36b585ce-c94a-4c5a-9d33-eda7b6eb9d27	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:12:15.064826+00	
00000000-0000-0000-0000-000000000000	ec9529fe-a07b-45f1-84b0-19fb50919487	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:12:15.23816+00	
00000000-0000-0000-0000-000000000000	b7dc5b95-16c3-435b-a249-ad4106fbcab0	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:12:15.239065+00	
00000000-0000-0000-0000-000000000000	87f828c7-be16-4695-9e20-d9b4a01933eb	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:12:44.942139+00	
00000000-0000-0000-0000-000000000000	2b056506-ba13-43be-a8fa-9e6a49385403	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:12:44.942768+00	
00000000-0000-0000-0000-000000000000	db32d1db-909d-4558-a021-311efe5e88b2	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:12:45.131582+00	
00000000-0000-0000-0000-000000000000	87d72639-4edc-48f1-a02b-1e23de914136	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:12:45.132362+00	
00000000-0000-0000-0000-000000000000	7d252328-a516-4b5a-85f8-0f2dba9e8d58	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:13:14.924276+00	
00000000-0000-0000-0000-000000000000	ffef9aa6-a1a0-458b-96b4-700d422d881b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:13:14.924994+00	
00000000-0000-0000-0000-000000000000	2f9c8960-264c-4e6c-8dc4-056d5bed5cc9	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:13:15.208969+00	
00000000-0000-0000-0000-000000000000	d11abd0e-9cab-4bd7-a1f3-e124c9c4b9a6	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:13:15.210598+00	
00000000-0000-0000-0000-000000000000	9970aa3f-3bd5-4fda-af1e-0c4380b97707	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:13:45.131613+00	
00000000-0000-0000-0000-000000000000	77cba253-3c43-42f7-97e4-32fbbb8ad190	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:13:45.132696+00	
00000000-0000-0000-0000-000000000000	67d4c80e-0864-41ed-8fd2-15c57e5081c8	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:13:45.32153+00	
00000000-0000-0000-0000-000000000000	1f2d16c1-604b-4b6a-96a9-2b6914dc3abc	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:13:45.322206+00	
00000000-0000-0000-0000-000000000000	61255bf5-2d29-4b5d-896a-9215498374b3	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:14:14.84628+00	
00000000-0000-0000-0000-000000000000	345519c5-8ec8-4245-915f-fd98ef867516	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:14:14.848747+00	
00000000-0000-0000-0000-000000000000	b9dc0ca1-5834-4e73-95c3-41f4728f22e5	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:14:15.011787+00	
00000000-0000-0000-0000-000000000000	a4994b30-a9d4-4b13-b583-d8815aac5e8c	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:14:15.012711+00	
00000000-0000-0000-0000-000000000000	705fe12c-9510-4a87-855b-eb7e6fb9a607	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:14:53.75049+00	
00000000-0000-0000-0000-000000000000	a98d99ee-48af-4ccb-b8d8-e26ec0f9943b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:14:53.771138+00	
00000000-0000-0000-0000-000000000000	854e6edc-f459-4616-a45d-01a498510207	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:07.287562+00	
00000000-0000-0000-0000-000000000000	ddc4cc1b-27c4-4506-b130-2069b0ed2d95	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:07.288466+00	
00000000-0000-0000-0000-000000000000	61bf0e1a-d4e8-4986-be2f-632d5868a09f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:27.239742+00	
00000000-0000-0000-0000-000000000000	23b43057-5f49-4767-8042-fcc866e8f254	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:27.240845+00	
00000000-0000-0000-0000-000000000000	09b75313-257f-4803-b4cd-d514563134d9	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:48.450493+00	
00000000-0000-0000-0000-000000000000	92e866b7-a5f7-43cc-bf99-5cd6c516553a	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:48.451527+00	
00000000-0000-0000-0000-000000000000	25559e0b-29c2-4f95-8359-ec869dab5861	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:48.646563+00	
00000000-0000-0000-0000-000000000000	17f335fd-fed6-42a8-93a6-536056c2d7c2	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:48.64736+00	
00000000-0000-0000-0000-000000000000	a799ef0e-9d47-419a-99c0-a07e9f3620d8	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:48.809425+00	
00000000-0000-0000-0000-000000000000	f5e56d9e-2646-4c75-a1b7-90df7ebecfe2	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:15:48.81118+00	
00000000-0000-0000-0000-000000000000	3a9f718b-e7e3-4636-bb93-846d3b716fa9	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:16:14.955833+00	
00000000-0000-0000-0000-000000000000	66e7a98e-9704-4d14-b926-d2dbd210c4f7	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:16:14.956904+00	
00000000-0000-0000-0000-000000000000	29aa9463-83ce-4433-9534-a4a9c59cedf4	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:16:15.250098+00	
00000000-0000-0000-0000-000000000000	88067cdc-26e6-4556-93fe-31641a8ed507	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:16:15.251927+00	
00000000-0000-0000-0000-000000000000	d7f9cd69-75ff-41f4-aef5-817a5494297f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:16:45.689854+00	
00000000-0000-0000-0000-000000000000	32458650-87c9-458b-ad58-95a02ad5519f	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:16:45.691096+00	
00000000-0000-0000-0000-000000000000	2fef58a1-4471-4c21-839a-dfbb98538792	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:16:46.767541+00	
00000000-0000-0000-0000-000000000000	fbc5e19b-371a-403a-aa93-bea22c5b9d12	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:16:46.768584+00	
00000000-0000-0000-0000-000000000000	4c5138af-6b73-42ff-aa5c-17a7052aee3c	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:17:14.888006+00	
00000000-0000-0000-0000-000000000000	99758a83-08e6-4590-a9a5-71424b4f7362	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:17:14.889054+00	
00000000-0000-0000-0000-000000000000	a3430791-558f-4a71-b144-2c6f9f97386e	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:17:15.059573+00	
00000000-0000-0000-0000-000000000000	022c721e-75dd-4acb-a25d-491582b77ba6	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:17:15.060247+00	
00000000-0000-0000-0000-000000000000	3b675b18-f3ca-43b5-be39-e87fe1d7a961	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:17:45.057207+00	
00000000-0000-0000-0000-000000000000	94f3e3fa-ee10-46ac-b2a9-40369eaf3a80	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:17:45.058425+00	
00000000-0000-0000-0000-000000000000	5f340ff6-ae97-4dc5-b63d-a2a097bd68e7	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:17:45.20026+00	
00000000-0000-0000-0000-000000000000	33eac44f-ae5a-43e5-ac4e-770ae9bde0db	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:17:45.201092+00	
00000000-0000-0000-0000-000000000000	bb67b463-f360-4e7d-8e5c-9528804a3064	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:18:14.996693+00	
00000000-0000-0000-0000-000000000000	96b2d3b4-9c63-4223-9651-136dd4a532bb	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:18:14.997387+00	
00000000-0000-0000-0000-000000000000	43a5e81b-ff02-4cf6-850a-3d2f5c7158df	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:18:15.288263+00	
00000000-0000-0000-0000-000000000000	c27c6310-7d88-4032-ab55-2e37ef01b5fb	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:18:15.291485+00	
00000000-0000-0000-0000-000000000000	91b9cbda-5760-486d-9fcf-b2def6fd50ec	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:18:44.871052+00	
00000000-0000-0000-0000-000000000000	9f570bc0-b6cf-4a62-b902-172c1726ca03	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:18:44.872192+00	
00000000-0000-0000-0000-000000000000	67aeb59d-6a70-4a44-a991-043dc6667185	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:18:45.077497+00	
00000000-0000-0000-0000-000000000000	2c50adc7-5a9c-4e77-a5d0-9020c68df412	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:18:45.078162+00	
00000000-0000-0000-0000-000000000000	46e8e005-5f7b-47be-8bd1-c860d1371707	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:19:14.975528+00	
00000000-0000-0000-0000-000000000000	78724ba5-02fd-404e-ac9c-12868f388b1b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:19:14.976474+00	
00000000-0000-0000-0000-000000000000	f5d58fb5-5d8b-4b75-9fb4-0bf250fe7d47	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:19:15.161134+00	
00000000-0000-0000-0000-000000000000	4c817fb5-cd63-4075-98fd-0d1237faf94c	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:19:15.161936+00	
00000000-0000-0000-0000-000000000000	ee9a5d5f-fdf6-4bc4-9bcf-992f2dd799c0	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:19:44.928484+00	
00000000-0000-0000-0000-000000000000	9142985f-75f7-4590-8440-e227657b2370	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:19:44.929587+00	
00000000-0000-0000-0000-000000000000	a26e6d1e-d6f8-4a9a-848c-ad0f472a6066	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:19:45.175323+00	
00000000-0000-0000-0000-000000000000	37412532-87ad-4a9c-b63e-6fec404f4c00	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:19:45.176207+00	
00000000-0000-0000-0000-000000000000	06750fe2-0a23-49a8-bef9-38f197d7b280	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:20:14.800737+00	
00000000-0000-0000-0000-000000000000	acc6678d-99b3-4eb0-a2a0-a85cdab4f15e	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:20:14.801755+00	
00000000-0000-0000-0000-000000000000	f3f27262-e40a-40f0-b16d-86cb0568465f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:20:15.149975+00	
00000000-0000-0000-0000-000000000000	ade03bde-f29d-4f13-9963-7b38965f6010	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:20:15.150736+00	
00000000-0000-0000-0000-000000000000	251d827f-d4df-4292-b221-d1199ce703f3	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:20:44.823565+00	
00000000-0000-0000-0000-000000000000	7f1c1a1a-e3ed-44d7-bd7b-f2efdf7800b9	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:20:44.824471+00	
00000000-0000-0000-0000-000000000000	f774720e-9574-43bd-a236-154576ba471d	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:20:45.078158+00	
00000000-0000-0000-0000-000000000000	04da698e-3a2b-4c3f-98ad-47c4414866d9	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:20:45.079372+00	
00000000-0000-0000-0000-000000000000	f42e7839-b549-425e-8fa2-3cc361156581	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:21:17.662948+00	
00000000-0000-0000-0000-000000000000	f403566a-5604-4f68-bc22-8fdcebcfe098	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:21:17.663784+00	
00000000-0000-0000-0000-000000000000	7451b62b-ac47-4b27-8dae-415094094fcd	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:21:17.841403+00	
00000000-0000-0000-0000-000000000000	b4be2aa4-3708-488a-8685-7ed746095f09	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:21:17.842271+00	
00000000-0000-0000-0000-000000000000	ac646a17-2053-446b-9a58-03468998761e	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:21:52.208101+00	
00000000-0000-0000-0000-000000000000	e781fab7-5e91-402c-82b4-3fe7e6cbe8f3	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:21:52.210007+00	
00000000-0000-0000-0000-000000000000	7074b2f1-fd4d-4017-86b7-71cdc2dd0702	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:22:39.892355+00	
00000000-0000-0000-0000-000000000000	5f8c38a3-8074-4feb-9d87-5c0b86d3a78d	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:22:39.892954+00	
00000000-0000-0000-0000-000000000000	bb8d9bf9-a25a-49d8-8d6c-fdaa186fbd1b	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:23:15.168279+00	
00000000-0000-0000-0000-000000000000	b1dccf1a-d321-4643-8827-d2f0e5fb8a5e	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:23:15.169578+00	
00000000-0000-0000-0000-000000000000	ef1996fe-9d58-45af-a0a7-7dd91f60ab6a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:23:15.326318+00	
00000000-0000-0000-0000-000000000000	40997df9-d492-40a7-9d3b-27c11741723c	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:23:15.326961+00	
00000000-0000-0000-0000-000000000000	48fb18e7-77af-42cb-96d2-1b99e99daf8e	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:23:39.877941+00	
00000000-0000-0000-0000-000000000000	4257912a-dba7-4e85-a60f-b27336488b58	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:23:39.880054+00	
00000000-0000-0000-0000-000000000000	70ab9074-8b33-4a21-8d55-073111aeb7f6	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:23:40.084655+00	
00000000-0000-0000-0000-000000000000	ce0acd0a-1d86-4a67-b65e-af7db0c7dbc9	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:23:40.085323+00	
00000000-0000-0000-0000-000000000000	3c5dcf37-4b0d-4fcd-a53c-cc5b99378f6c	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:15.267914+00	
00000000-0000-0000-0000-000000000000	49551299-665b-4923-a1ac-f7502d60af78	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:15.289445+00	
00000000-0000-0000-0000-000000000000	1925284b-24f3-4d2c-a88f-72eafd0c1619	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:15.851147+00	
00000000-0000-0000-0000-000000000000	3bcc0966-79a3-4185-bfe0-d1c5807fb8e2	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:15.855046+00	
00000000-0000-0000-0000-000000000000	9ae498bd-cce7-4477-94a6-6b036efbd4a9	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:16.052426+00	
00000000-0000-0000-0000-000000000000	90c38e6f-8c9a-45c1-b44c-1871f18aa187	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:16.053139+00	
00000000-0000-0000-0000-000000000000	84560c30-579e-4905-b749-8ec6b59ec8f1	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:16.253564+00	
00000000-0000-0000-0000-000000000000	d97d4420-58a1-48f7-b1b6-a2c474784feb	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:16.255527+00	
00000000-0000-0000-0000-000000000000	5ccd6d87-5026-4614-af36-c25b7be724d6	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:18.116646+00	
00000000-0000-0000-0000-000000000000	4aa3c1e5-ba97-49f6-8b34-c0675edd3c13	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:18.117386+00	
00000000-0000-0000-0000-000000000000	5e29436d-6ff8-494e-b487-3da4b19457fa	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:18.351535+00	
00000000-0000-0000-0000-000000000000	b37aee8c-06f6-4b24-ae19-07f331c48ff0	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:18.352232+00	
00000000-0000-0000-0000-000000000000	c1dc7436-9302-4299-b98f-ef82a8fab505	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:18.550783+00	
00000000-0000-0000-0000-000000000000	1158360b-e0e8-4f70-a62e-e52e6a3b3005	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:18.553466+00	
00000000-0000-0000-0000-000000000000	cd2730fe-8f98-4bf9-b009-ef9b029fcc28	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:18.703847+00	
00000000-0000-0000-0000-000000000000	4b0c3bf8-5a94-4eba-955a-a3fbbb72b5fa	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:18.704676+00	
00000000-0000-0000-0000-000000000000	0df93078-b06c-43a5-b430-f19cb1b008c2	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.073583+00	
00000000-0000-0000-0000-000000000000	e11b9230-cc78-4ec2-92e1-760569a78975	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.074322+00	
00000000-0000-0000-0000-000000000000	dcfc48d9-7009-48b8-8ec2-2bd514cd56dd	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.328945+00	
00000000-0000-0000-0000-000000000000	3bb0d9bd-e0e3-4b02-b8c7-b5cf60ed63a0	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.331241+00	
00000000-0000-0000-0000-000000000000	234159b5-f46f-49ba-95ce-2b35be80effa	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.466073+00	
00000000-0000-0000-0000-000000000000	bd57a931-3196-4766-97b7-8a1c9e3b0d09	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.46678+00	
00000000-0000-0000-0000-000000000000	7c392fe4-54c3-4851-981a-cc572df4d818	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.616338+00	
00000000-0000-0000-0000-000000000000	043b0a00-a4d8-4435-a10e-a236d8202665	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.617984+00	
00000000-0000-0000-0000-000000000000	a2b0f2e7-64f3-4dd2-b674-f0059b4c99bf	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.787881+00	
00000000-0000-0000-0000-000000000000	df429218-69bb-4fc6-b996-ae2467305706	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.788751+00	
00000000-0000-0000-0000-000000000000	61f38ad7-2372-4db0-b499-b03e69608d9f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.943098+00	
00000000-0000-0000-0000-000000000000	71838f0e-cbf9-4c71-af96-564414b81452	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:19.945516+00	
00000000-0000-0000-0000-000000000000	606f91b4-9ff6-4668-80b0-b152b976f1bf	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:20.08749+00	
00000000-0000-0000-0000-000000000000	e6943e7e-6984-490e-8935-9d2d4504d114	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:20.08825+00	
00000000-0000-0000-0000-000000000000	32dc036c-8e70-4194-adf2-756f121d9953	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:48.397248+00	
00000000-0000-0000-0000-000000000000	538699e5-1532-4566-90ff-0d37427a4027	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:48.399973+00	
00000000-0000-0000-0000-000000000000	d6a7305c-5d41-49eb-9960-ef39d1ba3381	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:48.578413+00	
00000000-0000-0000-0000-000000000000	4222d887-2233-46d5-86bf-f8238187df03	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:24:48.579127+00	
00000000-0000-0000-0000-000000000000	a985155b-3cce-49b9-91b4-3c772c257671	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:18.599116+00	
00000000-0000-0000-0000-000000000000	74f0eebb-f5a7-4e7e-8918-fd4c315c9a0b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:18.599851+00	
00000000-0000-0000-0000-000000000000	161ec177-b795-4cab-b2fa-1d2a58013db7	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:18.848789+00	
00000000-0000-0000-0000-000000000000	59f70db7-e9fc-48a5-89b0-16d4d3329b6b	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:18.850302+00	
00000000-0000-0000-0000-000000000000	9849cd39-44dc-4d19-bfee-1e9c7560c610	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:20.592973+00	
00000000-0000-0000-0000-000000000000	4c729743-90f4-4ed5-9363-7d6711f73d84	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:20.593622+00	
00000000-0000-0000-0000-000000000000	423a7706-dd17-4aa2-bc71-0434dbd2e437	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:21.718195+00	
00000000-0000-0000-0000-000000000000	27172a73-2af9-4d7c-bcb6-198249f718ec	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:21.718847+00	
00000000-0000-0000-0000-000000000000	a41d39e1-8849-4559-9b8e-624638205f91	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:48.580437+00	
00000000-0000-0000-0000-000000000000	93b49f49-4682-48d2-961f-2f0f9e04b3b7	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:48.58109+00	
00000000-0000-0000-0000-000000000000	2cb551d7-9274-418d-a132-f21d97017047	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:49.238163+00	
00000000-0000-0000-0000-000000000000	ce94899c-1f03-4b69-9d79-80f9438b6322	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:25:49.238794+00	
00000000-0000-0000-0000-000000000000	183347f4-cd56-45c1-9743-183b41cd84f6	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:26:17.047025+00	
00000000-0000-0000-0000-000000000000	8fdcceab-800d-4673-bdd5-3babee7d7087	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-27 01:26:17.047677+00	
00000000-0000-0000-0000-000000000000	ca2df6b0-8c76-4022-a6d2-254c569aa073	{"action":"user_signedup","actor_id":"167332b5-7969-45be-a445-6eadeec0c1eb","actor_username":"prueba@prueba.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-11-27 01:52:33.472662+00	
00000000-0000-0000-0000-000000000000	cd990027-55a7-45d5-acd5-634a649f5c12	{"action":"login","actor_id":"167332b5-7969-45be-a445-6eadeec0c1eb","actor_username":"prueba@prueba.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-11-27 01:52:33.491535+00	
00000000-0000-0000-0000-000000000000	89327371-6b74-4e85-bc21-39ac25b712a4	{"action":"token_refreshed","actor_id":"167332b5-7969-45be-a445-6eadeec0c1eb","actor_username":"prueba@prueba.com","actor_via_sso":false,"log_type":"token"}	2025-11-30 02:23:39.21489+00	
00000000-0000-0000-0000-000000000000	7838ef0a-5946-44b1-ade3-7d7e0cc494ee	{"action":"token_revoked","actor_id":"167332b5-7969-45be-a445-6eadeec0c1eb","actor_username":"prueba@prueba.com","actor_via_sso":false,"log_type":"token"}	2025-11-30 02:23:39.247638+00	
00000000-0000-0000-0000-000000000000	dacd881e-ecaf-4c62-a615-9b3257d57b99	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-30 04:35:01.842555+00	
00000000-0000-0000-0000-000000000000	c7b0c334-c45f-40d3-a494-20ac2ac1cf3f	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-11-30 04:35:01.862827+00	
00000000-0000-0000-0000-000000000000	362e10b1-4b3d-4588-8099-8180d2918f28	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 00:15:59.823728+00	
00000000-0000-0000-0000-000000000000	80a2db2f-129a-4928-84e5-2431f3e0b9bc	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 00:15:59.85294+00	
00000000-0000-0000-0000-000000000000	c22be38d-ad28-4c63-bde0-cb09e175ff79	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 00:27:49.408669+00	
00000000-0000-0000-0000-000000000000	4a03439e-0461-4a98-93ac-ffd58b429991	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 00:27:49.416777+00	
00000000-0000-0000-0000-000000000000	40274b58-79e0-48d7-8f16-73ab9d190522	{"action":"user_signedup","actor_id":"850e5353-839b-4810-9025-1aa2f01353e3","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 00:28:28.277197+00	
00000000-0000-0000-0000-000000000000	44dfcb63-30ca-4425-803b-36b186fe4db2	{"action":"login","actor_id":"850e5353-839b-4810-9025-1aa2f01353e3","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 00:28:28.286648+00	
00000000-0000-0000-0000-000000000000	1afc66a1-3454-477e-9475-b50f79807337	{"action":"user_signedup","actor_id":"299a9829-28fe-4c96-8ecc-f5575b8aae6d","actor_username":"hola@test.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 00:29:47.740267+00	
00000000-0000-0000-0000-000000000000	59a4d358-48c2-42a4-949a-3a330f4cada2	{"action":"login","actor_id":"299a9829-28fe-4c96-8ecc-f5575b8aae6d","actor_username":"hola@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 00:29:47.744957+00	
00000000-0000-0000-0000-000000000000	b41732e0-0d42-4c53-879c-8ada447718f7	{"action":"logout","actor_id":"299a9829-28fe-4c96-8ecc-f5575b8aae6d","actor_username":"hola@test.com","actor_via_sso":false,"log_type":"account"}	2025-12-01 00:30:26.351181+00	
00000000-0000-0000-0000-000000000000	f89dc4d8-b5ae-4f58-b55a-0587010396b4	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 00:30:41.655672+00	
00000000-0000-0000-0000-000000000000	46a6110a-a4bb-43c5-978c-155c1d5b9e45	{"action":"user_signedup","actor_id":"b0ac4ded-b371-4e90-8fcc-7d760c076e0a","actor_username":"base@supa.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 00:36:07.263002+00	
00000000-0000-0000-0000-000000000000	f210ca33-4229-4ee1-92fa-d164b9d3d2f6	{"action":"login","actor_id":"b0ac4ded-b371-4e90-8fcc-7d760c076e0a","actor_username":"base@supa.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 00:36:07.27278+00	
00000000-0000-0000-0000-000000000000	9e763c85-5804-4938-930b-0bde56ddecbc	{"action":"logout","actor_id":"b0ac4ded-b371-4e90-8fcc-7d760c076e0a","actor_username":"base@supa.com","actor_via_sso":false,"log_type":"account"}	2025-12-01 01:03:09.812856+00	
00000000-0000-0000-0000-000000000000	bbc00f36-5da2-408b-b405-c8b6cce30016	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 01:03:25.50746+00	
00000000-0000-0000-0000-000000000000	d950bfb9-2ae1-47d5-9188-45bdb8b94dbe	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 01:14:01.632458+00	
00000000-0000-0000-0000-000000000000	6ce6cf3e-1890-4281-9f14-edaa8474d29f	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 01:14:01.648342+00	
00000000-0000-0000-0000-000000000000	b7c08aef-201e-4d56-9b92-a4ac5a977204	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 02:12:09.011723+00	
00000000-0000-0000-0000-000000000000	e8592bdb-199d-4535-986e-97adeb01fba0	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 02:12:09.029273+00	
00000000-0000-0000-0000-000000000000	f30dec8b-3208-4e88-9cc3-ca9b00a61888	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 02:20:20.690392+00	
00000000-0000-0000-0000-000000000000	48291dd5-59c0-4b9a-b966-14f00995e656	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 02:20:20.698727+00	
00000000-0000-0000-0000-000000000000	10693805-364b-43fd-b0a9-35d81fedf1e8	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 03:10:30.492999+00	
00000000-0000-0000-0000-000000000000	6b562503-6357-4a05-8de6-8c3eae98dc66	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 03:10:30.51493+00	
00000000-0000-0000-0000-000000000000	b2ead954-e7ee-40cc-8fea-df8822a63e28	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 03:23:22.966181+00	
00000000-0000-0000-0000-000000000000	d7e410e5-5abe-4dca-86bc-595ab455b7a8	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 03:23:22.974032+00	
00000000-0000-0000-0000-000000000000	4c5b08e2-d6c1-4d9f-99ab-252de7eb5ee1	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 04:08:36.856458+00	
00000000-0000-0000-0000-000000000000	ee21a471-5328-4945-a537-b7d2ed969177	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 04:08:36.880126+00	
00000000-0000-0000-0000-000000000000	b3da3163-4ac8-4f19-b501-e4dbff1906b5	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 04:27:01.2727+00	
00000000-0000-0000-0000-000000000000	b23ce727-c46e-4671-975e-f6032d8d63ff	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 04:27:01.290282+00	
00000000-0000-0000-0000-000000000000	1bbf8107-bbb8-4b26-a5f9-6a8c818f739b	{"action":"user_signedup","actor_id":"d67898d9-b240-4a18-a661-f59a5c374720","actor_username":"jefe@jefe.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 04:29:04.91485+00	
00000000-0000-0000-0000-000000000000	0d461344-5d0a-48ce-af1a-2671baa8d326	{"action":"login","actor_id":"d67898d9-b240-4a18-a661-f59a5c374720","actor_username":"jefe@jefe.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 04:29:04.923418+00	
00000000-0000-0000-0000-000000000000	fdd2309d-84a8-465d-abcd-5fbf28a87bc0	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"hola@test.com","user_id":"299a9829-28fe-4c96-8ecc-f5575b8aae6d","user_phone":""}}	2025-12-01 04:33:12.786099+00	
00000000-0000-0000-0000-000000000000	8ccc9784-ca6c-43b9-ad4b-de5ddcdbbb66	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"nicogod@uas.com","user_id":"850e5353-839b-4810-9025-1aa2f01353e3","user_phone":""}}	2025-12-01 04:33:12.795995+00	
00000000-0000-0000-0000-000000000000	ca66a238-bb03-443c-ac41-32be8a32c229	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"nicogod@test.com","user_id":"5dca88d4-4ad5-4b4a-acaf-b9fecb4b927e","user_phone":""}}	2025-12-01 04:33:12.79787+00	
00000000-0000-0000-0000-000000000000	48904159-45fd-4de3-b506-3989fc0abd08	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"test2@test.com","user_id":"681d8676-d94f-4f71-a731-ab3f1fe1d78f","user_phone":""}}	2025-12-01 04:33:12.799157+00	
00000000-0000-0000-0000-000000000000	15b027d8-aab7-4ff5-8654-cf4c187262c5	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"base@supa.com","user_id":"b0ac4ded-b371-4e90-8fcc-7d760c076e0a","user_phone":""}}	2025-12-01 04:33:12.801357+00	
00000000-0000-0000-0000-000000000000	93177ac8-b7ce-457e-a3fd-f08f859a974d	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"test@test.com","user_id":"27197020-9fac-4172-9d46-99e824878faa","user_phone":""}}	2025-12-01 04:33:12.803401+00	
00000000-0000-0000-0000-000000000000	207ea355-35c3-43ce-97fb-ba11d65b51e6	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"prueba@prueba.com","user_id":"167332b5-7969-45be-a445-6eadeec0c1eb","user_phone":""}}	2025-12-01 04:33:12.803765+00	
00000000-0000-0000-0000-000000000000	4f4e4590-b099-4170-aad6-e169377d5e61	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"test3@test.com","user_id":"828700ae-23c2-44e4-96d0-c033d0b0a502","user_phone":""}}	2025-12-01 04:33:12.803658+00	
00000000-0000-0000-0000-000000000000	cab0a631-ded5-4fe6-824e-0deb4c345772	{"action":"logout","actor_id":"d67898d9-b240-4a18-a661-f59a5c374720","actor_username":"jefe@jefe.com","actor_via_sso":false,"log_type":"account"}	2025-12-01 04:37:10.92259+00	
00000000-0000-0000-0000-000000000000	e61fd52d-bda2-42b0-8f62-bbca53eb1671	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 04:37:23.600073+00	
00000000-0000-0000-0000-000000000000	43440d30-661c-4dbe-bfcf-bab08a54dfaf	{"action":"user_signedup","actor_id":"84491f5a-3552-431e-91b9-63db28c2f2e8","actor_username":"super@visor.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 04:42:08.426707+00	
00000000-0000-0000-0000-000000000000	adba6f7e-5802-4362-8fd3-e00a1af242ed	{"action":"login","actor_id":"84491f5a-3552-431e-91b9-63db28c2f2e8","actor_username":"super@visor.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 04:42:08.455735+00	
00000000-0000-0000-0000-000000000000	e8664a73-b835-4a4c-8c4e-d6d5ae9a8e4b	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 04:45:48.036576+00	
00000000-0000-0000-0000-000000000000	c4caf503-745d-4b25-b1d7-b20689710f9a	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"super@visor.com","user_id":"84491f5a-3552-431e-91b9-63db28c2f2e8","user_phone":""}}	2025-12-01 04:50:40.447773+00	
00000000-0000-0000-0000-000000000000	9b61857e-0eef-4d64-8438-6ce0557ac305	{"action":"user_signedup","actor_id":"69cc6ea4-f8ac-4d5c-9253-99a6a0be935a","actor_username":"super@visor","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 04:55:14.294299+00	
00000000-0000-0000-0000-000000000000	11c2e39d-525d-4605-95ba-b7a2ac5736a5	{"action":"login","actor_id":"69cc6ea4-f8ac-4d5c-9253-99a6a0be935a","actor_username":"super@visor","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 04:55:14.301897+00	
00000000-0000-0000-0000-000000000000	93f101bd-8914-4b43-8660-6aabf0543129	{"action":"user_signedup","actor_id":"61da6454-8bb5-43c8-93d5-40f11907ea1b","actor_username":"super@visor.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 05:05:11.651605+00	
00000000-0000-0000-0000-000000000000	7f2babf6-fcf9-47b6-a1c6-59a8271e1339	{"action":"login","actor_id":"61da6454-8bb5-43c8-93d5-40f11907ea1b","actor_username":"super@visor.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 05:05:11.65729+00	
00000000-0000-0000-0000-000000000000	fb9303a6-7b44-4410-b791-b2d868b09c6c	{"action":"user_repeated_signup","actor_id":"61da6454-8bb5-43c8-93d5-40f11907ea1b","actor_username":"super@visor.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-12-01 05:06:35.649295+00	
00000000-0000-0000-0000-000000000000	286273c6-9302-4805-b299-f04c99ac3fb2	{"action":"user_repeated_signup","actor_id":"61da6454-8bb5-43c8-93d5-40f11907ea1b","actor_username":"super@visor.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-12-01 05:10:44.859773+00	
00000000-0000-0000-0000-000000000000	1b34a257-8edb-496e-b3f8-3d5f0030a0de	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 05:25:13.290645+00	
00000000-0000-0000-0000-000000000000	77662eee-7aff-4000-a68c-099f906d4026	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 05:25:13.312379+00	
00000000-0000-0000-0000-000000000000	7da5edd8-2b51-44cb-9d1b-31aeacfa76ef	{"action":"user_signedup","actor_id":"c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf","actor_username":"super@visor.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 05:42:23.853976+00	
00000000-0000-0000-0000-000000000000	d237293a-d0ba-449f-aa17-c67b4c5ce372	{"action":"login","actor_id":"c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf","actor_username":"super@visor.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 05:42:23.864958+00	
00000000-0000-0000-0000-000000000000	ca5a1ffc-202d-41f9-ad02-58addfa9f137	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 05:44:06.565513+00	
00000000-0000-0000-0000-000000000000	9e5e936b-d369-4d06-b1bb-996e6aeeccef	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 05:44:06.570012+00	
00000000-0000-0000-0000-000000000000	29fd667f-343e-4e9d-9c52-42f468c4ce1c	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 06:30:19.099811+00	
00000000-0000-0000-0000-000000000000	e0a7bab5-9a8f-44a2-9411-226b4b9473c9	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 06:30:19.130142+00	
00000000-0000-0000-0000-000000000000	4794efc5-5730-4ff4-9b1a-e2ae68e866bc	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 06:57:51.329004+00	
00000000-0000-0000-0000-000000000000	1943365c-9f77-4143-9e32-524bedffece3	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 06:57:51.337666+00	
00000000-0000-0000-0000-000000000000	2b715632-1cbd-4e33-947d-5d55973a0095	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 07:28:47.533814+00	
00000000-0000-0000-0000-000000000000	756c485d-2594-4c51-b9ff-3d170ef67c4a	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 07:28:47.558157+00	
00000000-0000-0000-0000-000000000000	e2778f4c-f4d0-4a41-aa1b-03441c14ecb9	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 07:56:09.19806+00	
00000000-0000-0000-0000-000000000000	2f659111-e511-4939-9324-7f8c5328358c	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 07:56:09.216207+00	
00000000-0000-0000-0000-000000000000	26ce7d63-dfa9-4d63-b9b2-467f685302c6	{"action":"user_signedup","actor_id":"84aecef8-f972-432f-a25a-146274ee5d7d","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 08:16:58.190898+00	
00000000-0000-0000-0000-000000000000	5c73ca04-ae38-48e3-9040-35d664a67c06	{"action":"login","actor_id":"84aecef8-f972-432f-a25a-146274ee5d7d","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 08:16:58.214878+00	
00000000-0000-0000-0000-000000000000	ac0c5fb7-6195-4887-b378-5846f225a8f7	{"action":"logout","actor_id":"84aecef8-f972-432f-a25a-146274ee5d7d","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"account"}	2025-12-01 08:21:28.23056+00	
00000000-0000-0000-0000-000000000000	b785a1f4-7e2d-4423-80e8-8ea1e20838c4	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 08:21:39.551815+00	
00000000-0000-0000-0000-000000000000	1dec2fd6-ed2b-40f1-a455-1e0eca9674f0	{"action":"user_repeated_signup","actor_id":"84aecef8-f972-432f-a25a-146274ee5d7d","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-12-01 08:25:43.757695+00	
00000000-0000-0000-0000-000000000000	a07ffba0-93b3-44fb-84c1-4fced20e4429	{"action":"user_repeated_signup","actor_id":"84aecef8-f972-432f-a25a-146274ee5d7d","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-12-01 08:26:05.403601+00	
00000000-0000-0000-0000-000000000000	907a3b53-bae0-4cb0-93fd-14f412f30c25	{"action":"user_repeated_signup","actor_id":"84aecef8-f972-432f-a25a-146274ee5d7d","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-12-01 08:29:19.712225+00	
00000000-0000-0000-0000-000000000000	7209048a-9e10-4a28-be02-af07993c6740	{"action":"user_repeated_signup","actor_id":"84aecef8-f972-432f-a25a-146274ee5d7d","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-12-01 08:29:37.013455+00	
00000000-0000-0000-0000-000000000000	abb717e1-2122-47fe-80f4-bab0c727fc5f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 08:54:27.949522+00	
00000000-0000-0000-0000-000000000000	664c6204-131b-48bd-a2a0-d17ec19c8db2	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 08:54:27.974464+00	
00000000-0000-0000-0000-000000000000	065b9e14-0f1f-40bd-8dd3-3bfb9ba0266a	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 09:52:45.989041+00	
00000000-0000-0000-0000-000000000000	a55ee0d9-2389-4375-b11c-568476e5cb22	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 09:52:46.007879+00	
00000000-0000-0000-0000-000000000000	ca2e41d0-53fa-4bdb-aef1-1b222c8dd984	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 09:54:18.010047+00	
00000000-0000-0000-0000-000000000000	19c86812-3d5d-42f6-ad15-3ae891ceb1e1	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 09:54:18.012497+00	
00000000-0000-0000-0000-000000000000	6280ede8-8fe3-40ca-9d70-55cfd41b2d76	{"action":"user_repeated_signup","actor_id":"84aecef8-f972-432f-a25a-146274ee5d7d","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-12-01 09:59:23.408347+00	
00000000-0000-0000-0000-000000000000	c2206182-40bb-496d-9b3d-7cc7bfec8e13	{"action":"user_signedup","actor_id":"bfb81a2c-4808-4cb6-86c1-3c52f6afab55","actor_username":"nicogod2@uas.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 09:59:37.332271+00	
00000000-0000-0000-0000-000000000000	8dcb3541-1e20-493d-9405-371a9cf22d30	{"action":"login","actor_id":"bfb81a2c-4808-4cb6-86c1-3c52f6afab55","actor_username":"nicogod2@uas.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 09:59:37.34591+00	
00000000-0000-0000-0000-000000000000	5f38b9ca-219d-4844-b304-5e1df8888bf9	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"super@visor","user_id":"69cc6ea4-f8ac-4d5c-9253-99a6a0be935a","user_phone":""}}	2025-12-01 10:00:13.468945+00	
00000000-0000-0000-0000-000000000000	68ad5ec1-1a04-4066-92f3-315333634247	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"nicogod@uas.com","user_id":"84aecef8-f972-432f-a25a-146274ee5d7d","user_phone":""}}	2025-12-01 10:00:13.481345+00	
00000000-0000-0000-0000-000000000000	ffb77026-9597-4615-8136-bda17f9a4a66	{"action":"logout","actor_id":"bfb81a2c-4808-4cb6-86c1-3c52f6afab55","actor_username":"nicogod2@uas.com","actor_via_sso":false,"log_type":"account"}	2025-12-01 10:00:48.782747+00	
00000000-0000-0000-0000-000000000000	02f10db3-f4d4-4b52-94a6-a798f9fcb219	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 10:02:00.338686+00	
00000000-0000-0000-0000-000000000000	71d3053e-ef01-4837-a4f4-322ac518ea59	{"action":"user_deleted","actor_id":"00000000-0000-0000-0000-000000000000","actor_username":"service_role","actor_via_sso":false,"log_type":"team","traits":{"user_email":"nicogod2@uas.com","user_id":"bfb81a2c-4808-4cb6-86c1-3c52f6afab55","user_phone":""}}	2025-12-01 10:39:30.699682+00	
00000000-0000-0000-0000-000000000000	b9a435bb-6d06-47fc-9b33-479fe83e5c88	{"action":"user_signedup","actor_id":"014282b8-730c-46d8-ad7f-06e94b4c05a7","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 10:40:00.202034+00	
00000000-0000-0000-0000-000000000000	9df895bd-b247-463c-8f27-080c1d570901	{"action":"login","actor_id":"014282b8-730c-46d8-ad7f-06e94b4c05a7","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 10:40:00.215476+00	
00000000-0000-0000-0000-000000000000	47c16649-16b6-40ab-8a1b-2203fc9537af	{"action":"logout","actor_id":"014282b8-730c-46d8-ad7f-06e94b4c05a7","actor_username":"nicogod@uas.com","actor_via_sso":false,"log_type":"account"}	2025-12-01 10:44:14.527316+00	
00000000-0000-0000-0000-000000000000	1026e368-fe86-4325-9daa-63d25e422024	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 10:44:29.266382+00	
00000000-0000-0000-0000-000000000000	03013281-57b0-45a8-bb6b-912c2e8e7cd9	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 10:51:10.379283+00	
00000000-0000-0000-0000-000000000000	297cf747-54cf-4d32-99d1-444a1003baa7	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 10:51:10.381823+00	
00000000-0000-0000-0000-000000000000	c270d41b-6952-43ee-a795-b376c0942a65	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 11:43:00.465908+00	
00000000-0000-0000-0000-000000000000	7f2e51c5-8df1-4648-b2ee-b6661c2f60f6	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 11:43:00.477982+00	
00000000-0000-0000-0000-000000000000	64ff4a63-e015-4c5a-9882-e3da2375f97e	{"action":"user_signedup","actor_id":"5adf5ea6-b8fa-4479-b417-e6ad9bb2833d","actor_username":"hola@test.com","actor_via_sso":false,"log_type":"team","traits":{"provider":"email"}}	2025-12-01 11:43:36.324556+00	
00000000-0000-0000-0000-000000000000	3494893b-e752-469f-9827-a3a03c9a7cb7	{"action":"login","actor_id":"5adf5ea6-b8fa-4479-b417-e6ad9bb2833d","actor_username":"hola@test.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 11:43:36.335441+00	
00000000-0000-0000-0000-000000000000	fe2f1efd-2157-40d4-8cc4-8fe55fd7f30f	{"action":"logout","actor_id":"5adf5ea6-b8fa-4479-b417-e6ad9bb2833d","actor_username":"hola@test.com","actor_via_sso":false,"log_type":"account"}	2025-12-01 11:49:33.563432+00	
00000000-0000-0000-0000-000000000000	c4b5a0e4-1e21-4098-ac04-7270a57a7a9f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 11:49:34.418536+00	
00000000-0000-0000-0000-000000000000	8bba47a4-5101-418d-8e0c-86d12a9a8da5	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 11:49:34.419337+00	
00000000-0000-0000-0000-000000000000	47bec5c1-fa83-4c15-9ee0-8f57afb25cdf	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-01 11:49:42.601757+00	
00000000-0000-0000-0000-000000000000	d45d6d9c-079e-4816-bc46-3dcbcb762172	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 19:54:29.695595+00	
00000000-0000-0000-0000-000000000000	6bfa96cf-0e6f-4615-8ea8-3be147b8e197	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-01 19:54:29.72297+00	
00000000-0000-0000-0000-000000000000	b4b3ad5a-d41b-43bc-95f1-3561f66c1bf0	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-02 02:05:37.254978+00	
00000000-0000-0000-0000-000000000000	e7fda46b-40e3-4544-81a3-c9aef7226897	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 05:18:29.915864+00	
00000000-0000-0000-0000-000000000000	ddf1c76e-1496-4ade-93d3-648a7abc8dd5	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 05:18:29.95362+00	
00000000-0000-0000-0000-000000000000	c5b1fc51-3b07-4901-93d2-e7d70b0ae617	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 06:16:44.621398+00	
00000000-0000-0000-0000-000000000000	2055a68e-76a3-459f-82ed-13c15e4dc4fd	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 06:16:44.640506+00	
00000000-0000-0000-0000-000000000000	80081215-434b-4d8a-bd29-af2ce5da9903	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 07:15:14.634237+00	
00000000-0000-0000-0000-000000000000	41d9a4ee-3b51-4278-ac89-82476c2255f2	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 07:15:14.663541+00	
00000000-0000-0000-0000-000000000000	c5c59542-8562-41d8-8245-b5dc8c327176	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 08:13:44.577184+00	
00000000-0000-0000-0000-000000000000	35c5e0a6-663f-4afb-92a6-f8bb5e66540d	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 08:13:44.607495+00	
00000000-0000-0000-0000-000000000000	482e0a46-0363-4e38-ab69-963de2cafade	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 09:12:14.523772+00	
00000000-0000-0000-0000-000000000000	40eb3cfe-dc1d-4507-af96-674fc44af380	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 09:12:14.545348+00	
00000000-0000-0000-0000-000000000000	71a79626-c4c8-4e23-8f5c-431f037cb5d7	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 10:10:44.501726+00	
00000000-0000-0000-0000-000000000000	aac4f744-72cf-4d2e-898e-42350c8ca7dc	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 10:10:44.520242+00	
00000000-0000-0000-0000-000000000000	8a181625-edb4-4b72-8d3f-52316f1d287d	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 11:09:14.568414+00	
00000000-0000-0000-0000-000000000000	47e53ace-0acd-4023-b304-6f486730f3f5	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 11:09:14.58662+00	
00000000-0000-0000-0000-000000000000	438381d1-6112-4013-96d6-16a734118055	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 12:07:44.762797+00	
00000000-0000-0000-0000-000000000000	4c0adb15-81ea-4254-94d0-cc782a45b07f	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 12:07:44.784152+00	
00000000-0000-0000-0000-000000000000	02225d1c-64c1-40e5-b190-d112796760a4	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 13:06:14.669124+00	
00000000-0000-0000-0000-000000000000	4019fb39-81b2-4dcb-b3fe-2237d5052150	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 13:06:14.683643+00	
00000000-0000-0000-0000-000000000000	a200a131-7672-45d3-927e-3f86d253f863	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 14:04:44.448821+00	
00000000-0000-0000-0000-000000000000	9252da10-34ea-41f5-8651-b47080d754cf	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 14:04:44.467256+00	
00000000-0000-0000-0000-000000000000	0286a3d9-a93d-4861-9bfc-0237a7423a18	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 15:03:14.446721+00	
00000000-0000-0000-0000-000000000000	12a2821d-db29-42eb-854d-554e0428f3c0	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 15:03:14.46363+00	
00000000-0000-0000-0000-000000000000	75ea7acb-3009-4ea9-96ca-8d56547549b7	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 16:01:44.294487+00	
00000000-0000-0000-0000-000000000000	3f14b260-43f4-4421-8005-3b58be938a4f	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 16:01:44.313907+00	
00000000-0000-0000-0000-000000000000	c031600a-4306-4ebb-97c5-dd69d5cf685b	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 17:00:14.461212+00	
00000000-0000-0000-0000-000000000000	4ee6a2c5-c457-4fa0-ab92-5040cc96f7a3	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 17:00:14.481293+00	
00000000-0000-0000-0000-000000000000	02678083-bf1e-4c47-a364-2aa5547bbd85	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 17:58:44.30166+00	
00000000-0000-0000-0000-000000000000	3301bee1-2e53-495a-a7f6-85028f9eb094	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 17:58:44.323475+00	
00000000-0000-0000-0000-000000000000	097e9522-e92a-4319-a4db-0c67413a62fe	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 18:57:14.336698+00	
00000000-0000-0000-0000-000000000000	5417703a-18b4-4a7d-9a50-b242cbceed14	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 18:57:14.35184+00	
00000000-0000-0000-0000-000000000000	abd34307-ed9e-4f06-84e7-fe23252dbfed	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 19:55:44.270376+00	
00000000-0000-0000-0000-000000000000	e923ff19-4af6-4d66-aeba-0489ef8db6d2	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 19:55:44.285414+00	
00000000-0000-0000-0000-000000000000	41f40688-8884-4a22-80ee-0a06e4ad018f	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 20:54:14.245983+00	
00000000-0000-0000-0000-000000000000	1baec847-c501-4c8d-a3e2-8c8c5b79d473	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-02 20:54:14.260724+00	
00000000-0000-0000-0000-000000000000	ecedde6b-d9bd-492e-8916-b9c68b915dae	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-04 23:20:08.339393+00	
00000000-0000-0000-0000-000000000000	afb34efa-5710-42de-a771-79991fcc1cd9	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-04 23:20:08.377637+00	
00000000-0000-0000-0000-000000000000	901561ac-e63b-49e7-a5d7-9d27e19d40f0	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-04 23:33:57.832237+00	
00000000-0000-0000-0000-000000000000	3a63765c-0038-4473-8e55-d5db3be4f72e	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-04 23:33:57.84333+00	
00000000-0000-0000-0000-000000000000	a073ee97-bbc3-4596-aa9f-e34fb81a4721	{"action":"user_repeated_signup","actor_id":"5adf5ea6-b8fa-4479-b417-e6ad9bb2833d","actor_username":"hola@test.com","actor_via_sso":false,"log_type":"user","traits":{"provider":"email"}}	2025-12-04 23:35:38.1818+00	
00000000-0000-0000-0000-000000000000	9f00a8bf-8948-4ba2-b62d-3ebc7589d299	{"action":"logout","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account"}	2025-12-04 23:36:08.096972+00	
00000000-0000-0000-0000-000000000000	d6a0aa8d-1875-4bcf-b111-0f3c16a971be	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-04 23:36:20.378115+00	
00000000-0000-0000-0000-000000000000	d271973f-598c-4751-bb44-d275eeb0ff76	{"action":"login","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"account","traits":{"provider":"email"}}	2025-12-05 00:19:39.75001+00	
00000000-0000-0000-0000-000000000000	0d7ef7de-8d23-492b-a6cb-9454ad9a8f56	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-05 00:35:00.05135+00	
00000000-0000-0000-0000-000000000000	38feee94-746e-4378-9207-483c500a29c9	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-05 00:35:00.063791+00	
00000000-0000-0000-0000-000000000000	a43ca022-98c0-4500-a31d-ba2384501fa1	{"action":"token_refreshed","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-05 01:17:45.054343+00	
00000000-0000-0000-0000-000000000000	6c6375e3-eecd-4c59-a7f5-95f72cc2f7af	{"action":"token_revoked","actor_id":"e3914921-5cde-4a2b-98de-e1ff8382bcde","actor_username":"admin@admin.com","actor_via_sso":false,"log_type":"token"}	2025-12-05 01:17:45.066586+00	
\.


--
-- Data for Name: flow_state; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.flow_state (id, user_id, auth_code, code_challenge_method, code_challenge, provider_type, provider_access_token, provider_refresh_token, created_at, updated_at, authentication_method, auth_code_issued_at) FROM stdin;
\.


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at, id) FROM stdin;
e3914921-5cde-4a2b-98de-e1ff8382bcde	e3914921-5cde-4a2b-98de-e1ff8382bcde	{"sub": "e3914921-5cde-4a2b-98de-e1ff8382bcde", "role": "administrador", "email": "admin@admin.com", "nombre": "admin", "email_verified": false, "phone_verified": false}	email	2025-10-16 21:00:55.841378+00	2025-10-16 21:00:55.841429+00	2025-10-16 21:00:55.841429+00	e2c5eeb2-c0a1-45e5-98f6-14a2a563f320
d67898d9-b240-4a18-a661-f59a5c374720	d67898d9-b240-4a18-a661-f59a5c374720	{"sub": "d67898d9-b240-4a18-a661-f59a5c374720", "role": "jefe_academico", "email": "jefe@jefe.com", "nombre": "jefe academico", "email_verified": false, "phone_verified": false}	email	2025-12-01 04:29:04.908118+00	2025-12-01 04:29:04.908177+00	2025-12-01 04:29:04.908177+00	87d653dd-db2a-4416-ba3b-d8d3d3f6713c
c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf	c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf	{"sub": "c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf", "role": "supervisor", "email": "super@visor.com", "nombre": "weqwe", "email_verified": false, "phone_verified": false}	email	2025-12-01 05:42:23.839557+00	2025-12-01 05:42:23.839612+00	2025-12-01 05:42:23.839612+00	072c0435-7af4-448e-9403-4b32d3171dc0
014282b8-730c-46d8-ad7f-06e94b4c05a7	014282b8-730c-46d8-ad7f-06e94b4c05a7	{"sub": "014282b8-730c-46d8-ad7f-06e94b4c05a7", "role": "maestro", "email": "nicogod@uas.com", "nombre": "Nicolaz", "email_verified": false, "phone_verified": false}	email	2025-12-01 10:40:00.194298+00	2025-12-01 10:40:00.194941+00	2025-12-01 10:40:00.194941+00	d325b72a-dc6d-4224-a06f-c385b3073e5a
5adf5ea6-b8fa-4479-b417-e6ad9bb2833d	5adf5ea6-b8fa-4479-b417-e6ad9bb2833d	{"sub": "5adf5ea6-b8fa-4479-b417-e6ad9bb2833d", "role": "maestro", "email": "hola@test.com", "nombre": "zurita", "email_verified": false, "phone_verified": false}	email	2025-12-01 11:43:36.309183+00	2025-12-01 11:43:36.309235+00	2025-12-01 11:43:36.309235+00	f5b9fa61-8224-49a3-a3a7-42bd34683576
\.


--
-- Data for Name: instances; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.instances (id, uuid, raw_base_config, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_amr_claims (session_id, created_at, updated_at, authentication_method, id) FROM stdin;
e569af75-9065-4ecf-8638-52fb9d44abcd	2025-12-01 05:42:23.884481+00	2025-12-01 05:42:23.884481+00	password	49f41a44-ba82-42a0-a743-6da27e3b89fc
29526b7f-7d9c-45f4-91f9-1e3c35cf87ee	2025-12-04 23:36:20.393684+00	2025-12-04 23:36:20.393684+00	password	798829b3-e77d-48c2-a187-166a92e3e7bd
0e1d9015-810e-4a28-8d82-e2c24472ca85	2025-12-05 00:19:39.82688+00	2025-12-05 00:19:39.82688+00	password	4488c9f5-cfc9-45c6-aeb8-042b63940712
\.


--
-- Data for Name: mfa_challenges; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_challenges (id, factor_id, created_at, verified_at, ip_address, otp_code, web_authn_session_data) FROM stdin;
\.


--
-- Data for Name: mfa_factors; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret, phone, last_challenged_at, web_authn_credential, web_authn_aaguid, last_webauthn_challenge_data) FROM stdin;
\.


--
-- Data for Name: oauth_authorizations; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_authorizations (id, authorization_id, client_id, user_id, redirect_uri, scope, state, resource, code_challenge, code_challenge_method, response_type, status, authorization_code, created_at, expires_at, approved_at, nonce) FROM stdin;
\.


--
-- Data for Name: oauth_clients; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_clients (id, client_secret_hash, registration_type, redirect_uris, grant_types, client_name, client_uri, logo_uri, created_at, updated_at, deleted_at, client_type) FROM stdin;
\.


--
-- Data for Name: oauth_consents; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_consents (id, user_id, client_id, scopes, granted_at, revoked_at) FROM stdin;
\.


--
-- Data for Name: one_time_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.one_time_tokens (id, user_id, token_type, token_hash, relates_to, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.refresh_tokens (instance_id, id, token, user_id, revoked, created_at, updated_at, parent, session_id) FROM stdin;
00000000-0000-0000-0000-000000000000	343	l454lcxkm2vj	e3914921-5cde-4a2b-98de-e1ff8382bcde	t	2025-12-05 00:19:39.79599+00	2025-12-05 01:17:45.070799+00	\N	0e1d9015-810e-4a28-8d82-e2c24472ca85
00000000-0000-0000-0000-000000000000	344	r7ipomg7ouw5	e3914921-5cde-4a2b-98de-e1ff8382bcde	f	2025-12-05 00:35:00.075977+00	2025-12-05 00:35:00.075977+00	2wu7a2qhh7oz	29526b7f-7d9c-45f4-91f9-1e3c35cf87ee
00000000-0000-0000-0000-000000000000	345	34mcxhketo7v	e3914921-5cde-4a2b-98de-e1ff8382bcde	f	2025-12-05 01:17:45.082032+00	2025-12-05 01:17:45.082032+00	l454lcxkm2vj	0e1d9015-810e-4a28-8d82-e2c24472ca85
00000000-0000-0000-0000-000000000000	301	3e6ikjce2djv	c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf	f	2025-12-01 05:42:23.877007+00	2025-12-01 05:42:23.877007+00	\N	e569af75-9065-4ecf-8638-52fb9d44abcd
00000000-0000-0000-0000-000000000000	342	2wu7a2qhh7oz	e3914921-5cde-4a2b-98de-e1ff8382bcde	t	2025-12-04 23:36:20.387586+00	2025-12-05 00:35:00.066483+00	\N	29526b7f-7d9c-45f4-91f9-1e3c35cf87ee
\.


--
-- Data for Name: saml_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.saml_providers (id, sso_provider_id, entity_id, metadata_xml, metadata_url, attribute_mapping, created_at, updated_at, name_id_format) FROM stdin;
\.


--
-- Data for Name: saml_relay_states; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.saml_relay_states (id, sso_provider_id, request_id, for_email, redirect_to, created_at, updated_at, flow_state_id) FROM stdin;
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.schema_migrations (version) FROM stdin;
20171026211738
20171026211808
20171026211834
20180103212743
20180108183307
20180119214651
20180125194653
00
20210710035447
20210722035447
20210730183235
20210909172000
20210927181326
20211122151130
20211124214934
20211202183645
20220114185221
20220114185340
20220224000811
20220323170000
20220429102000
20220531120530
20220614074223
20220811173540
20221003041349
20221003041400
20221011041400
20221020193600
20221021073300
20221021082433
20221027105023
20221114143122
20221114143410
20221125140132
20221208132122
20221215195500
20221215195800
20221215195900
20230116124310
20230116124412
20230131181311
20230322519590
20230402418590
20230411005111
20230508135423
20230523124323
20230818113222
20230914180801
20231027141322
20231114161723
20231117164230
20240115144230
20240214120130
20240306115329
20240314092811
20240427152123
20240612123726
20240729123726
20240802193726
20240806073726
20241009103726
20250717082212
20250731150234
20250804100000
20250901200500
20250903112500
20250904133000
20250925093508
20251007112900
20251104100000
20251111201300
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sessions (id, user_id, created_at, updated_at, factor_id, aal, not_after, refreshed_at, user_agent, ip, tag, oauth_client_id, refresh_token_hmac_key, refresh_token_counter, scopes) FROM stdin;
0e1d9015-810e-4a28-8d82-e2c24472ca85	e3914921-5cde-4a2b-98de-e1ff8382bcde	2025-12-05 00:19:39.768819+00	2025-12-05 01:17:45.100272+00	\N	aal1	\N	2025-12-05 01:17:45.096249	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Code/1.106.3 Chrome/138.0.7204.251 Electron/37.7.0 Safari/537.36	187.188.253.239	\N	\N	\N	\N	\N
e569af75-9065-4ecf-8638-52fb9d44abcd	c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf	2025-12-01 05:42:23.866406+00	2025-12-01 05:42:23.866406+00	\N	aal1	\N	\N	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36	187.190.141.235	\N	\N	\N	\N	\N
29526b7f-7d9c-45f4-91f9-1e3c35cf87ee	e3914921-5cde-4a2b-98de-e1ff8382bcde	2025-12-04 23:36:20.380252+00	2025-12-05 00:35:00.089351+00	\N	aal1	\N	2025-12-05 00:35:00.088593	Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36	187.188.253.239	\N	\N	\N	\N	\N
\.


--
-- Data for Name: sso_domains; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sso_domains (id, sso_provider_id, domain, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: sso_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sso_providers (id, resource_id, created_at, updated_at, disabled) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, invited_at, confirmation_token, confirmation_sent_at, recovery_token, recovery_sent_at, email_change_token_new, email_change, email_change_sent_at, last_sign_in_at, raw_app_meta_data, raw_user_meta_data, is_super_admin, created_at, updated_at, phone, phone_confirmed_at, phone_change, phone_change_token, phone_change_sent_at, email_change_token_current, email_change_confirm_status, banned_until, reauthentication_token, reauthentication_sent_at, is_sso_user, deleted_at, is_anonymous) FROM stdin;
00000000-0000-0000-0000-000000000000	5adf5ea6-b8fa-4479-b417-e6ad9bb2833d	authenticated	authenticated	hola@test.com	$2a$10$cqwjibWoX9kpKIpNY0oJ4.z9Ik6w8TsEsiMZmo0HMhM7/YP4vCxnm	2025-12-01 11:43:36.325783+00	\N		\N		\N			\N	2025-12-01 11:43:36.336055+00	{"provider": "email", "providers": ["email"]}	{"sub": "5adf5ea6-b8fa-4479-b417-e6ad9bb2833d", "role": "maestro", "email": "hola@test.com", "nombre": "zurita", "email_verified": true, "phone_verified": false}	\N	2025-12-01 11:43:36.278371+00	2025-12-01 11:43:36.351016+00	\N	\N			\N		0	\N		\N	f	\N	f
00000000-0000-0000-0000-000000000000	014282b8-730c-46d8-ad7f-06e94b4c05a7	authenticated	authenticated	nicogod@uas.com	$2a$10$NZ8wNIOT5lkvSaF9n8YuJepw60Y3nRB3aaj/g4MJ/mhh9pX9EpQl6	2025-12-01 10:40:00.203505+00	\N		\N		\N			\N	2025-12-01 10:40:00.219346+00	{"provider": "email", "providers": ["email"]}	{"sub": "014282b8-730c-46d8-ad7f-06e94b4c05a7", "role": "maestro", "email": "nicogod@uas.com", "nombre": "Nicolaz", "email_verified": true, "phone_verified": false}	\N	2025-12-01 10:40:00.174121+00	2025-12-01 10:40:00.248782+00	\N	\N			\N		0	\N		\N	f	\N	f
00000000-0000-0000-0000-000000000000	d67898d9-b240-4a18-a661-f59a5c374720	authenticated	authenticated	jefe@jefe.com	$2a$10$Lz3d6UGdRO5Bx/qH7EpsS.bKwgcPnFq5z/cABMtnsTD7rnlE0OTjy	2025-12-01 04:29:04.916771+00	\N		\N		\N			\N	2025-12-01 04:29:04.923987+00	{"provider": "email", "providers": ["email"]}	{"sub": "d67898d9-b240-4a18-a661-f59a5c374720", "role": "jefe_academico", "email": "jefe@jefe.com", "nombre": "jefe academico", "email_verified": true, "phone_verified": false}	\N	2025-12-01 04:29:04.876327+00	2025-12-01 04:29:04.938087+00	\N	\N			\N		0	\N		\N	f	\N	f
00000000-0000-0000-0000-000000000000	c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf	authenticated	authenticated	super@visor.com	$2a$10$1xkgE2eXKLCOWtDRkEpedudv7jLp9HLGM2g5Trt2X/EYXh5FkB.ci	2025-12-01 05:42:23.856887+00	\N		\N		\N			\N	2025-12-01 05:42:23.865603+00	{"provider": "email", "providers": ["email"]}	{"sub": "c8c33d1d-65c9-4fde-94f7-2a56f48b9ebf", "role": "supervisor", "email": "super@visor.com", "nombre": "weqwe", "email_verified": true, "phone_verified": false}	\N	2025-12-01 05:42:23.807645+00	2025-12-01 05:42:23.883806+00	\N	\N			\N		0	\N		\N	f	\N	f
00000000-0000-0000-0000-000000000000	e3914921-5cde-4a2b-98de-e1ff8382bcde	authenticated	authenticated	admin@admin.com	$2a$10$yr9RfVt8x8BrKvReBO1chO7ETTju33sH.8uo8.7X9tcrThSzwhnbW	2025-10-16 21:00:55.844457+00	\N		\N		\N			\N	2025-12-05 00:19:39.766574+00	{"provider": "email", "providers": ["email"]}	{"sub": "e3914921-5cde-4a2b-98de-e1ff8382bcde", "role": "administrador", "email": "admin@admin.com", "nombre": "admin", "email_verified": true, "phone_verified": false}	\N	2025-10-16 21:00:55.834665+00	2025-12-05 01:17:45.08918+00	\N	\N			\N		0	\N		\N	f	\N	f
\.


--
-- Data for Name: asignaciones_carga; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.asignaciones_carga (id, periodo_id, maestro_id, asignatura_id, carrera_id, semestre, grupo, horas_semanales, estado, notas, created_at, updated_at) FROM stdin;
a30d4921-4692-44dd-8c65-9f287d4faced	d25120bd-dc48-4154-82b6-7af192f66967	cf5843c9-19e4-41cc-b98b-7cf707cf52c8	b9982fec-e4af-46bd-86f6-57584eb734ed	c1584b2e-7750-476e-ae61-2c3a4142aecc	1	LISI 1-2	5	pendiente	\N	2025-12-01 10:51:53.600783+00	2025-12-01 10:51:53.600783+00
4e61e157-fed1-497f-ae7b-144c0a484548	d25120bd-dc48-4154-82b6-7af192f66967	cf5843c9-19e4-41cc-b98b-7cf707cf52c8	243637bc-8033-4441-a69a-f6d2562841d9	c1584b2e-7750-476e-ae61-2c3a4142aecc	2	LISI 1-2	5	pendiente	\N	2025-12-01 11:27:27.975796+00	2025-12-01 11:27:27.975796+00
377eb519-6421-4022-8c68-97fc7612b76b	d25120bd-dc48-4154-82b6-7af192f66967	cf5843c9-19e4-41cc-b98b-7cf707cf52c8	74aa2a30-5071-45ee-b4dd-949ea8473b2b	c1584b2e-7750-476e-ae61-2c3a4142aecc	1	LISI 1-2	5	pendiente	\N	2025-12-01 11:27:47.690022+00	2025-12-01 11:27:47.690022+00
12b21c90-e8ba-4e90-8c75-bea9cc587243	d25120bd-dc48-4154-82b6-7af192f66967	cf5843c9-19e4-41cc-b98b-7cf707cf52c8	7e148f3c-ffaf-4f6b-9b6a-f77c1a036067	c1584b2e-7750-476e-ae61-2c3a4142aecc	2	LISI 1-2	5	pendiente	\N	2025-12-01 11:34:21.344744+00	2025-12-01 11:34:21.344744+00
\.


--
-- Data for Name: asignaturas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.asignaturas (id, codigo, nombre, carrera, modalidad, created_at, updated_at, carrera_id, semestre, creditos, horas_semanales, tipo, activa) FROM stdin;
3eb46b2d-cf14-46bb-a75c-d8010c850f27	med3	lol	\N	Presencial	2025-11-02 09:51:52.990346+00	2025-11-02 09:51:52.990346+00	0dfd1d37-32dc-4225-898f-bae2063f2d75	1	5	5	Obligatoria	t
74aa2a30-5071-45ee-b4dd-949ea8473b2b	gh12	nueva	\N	Presencial	2025-11-02 06:46:02.625078+00	2025-11-02 06:46:02.625078+00	c1584b2e-7750-476e-ae61-2c3a4142aecc	1	5	5	Obligatoria	t
b9982fec-e4af-46bd-86f6-57584eb734ed	mat01	matematicas	\N	Presencial	2025-12-01 10:15:51.794541+00	2025-12-01 10:15:51.794541+00	c1584b2e-7750-476e-ae61-2c3a4142aecc	1	0	5	Obligatoria	t
243637bc-8033-4441-a69a-f6d2562841d9	MAT02	calculo	\N	Presencial	2025-12-01 10:16:35.655057+00	2025-12-01 10:16:35.655057+00	c1584b2e-7750-476e-ae61-2c3a4142aecc	2	0	5	Obligatoria	t
7e148f3c-ffaf-4f6b-9b6a-f77c1a036067	ESP01	Español	\N	Presencial	2025-12-01 10:24:40.165943+00	2025-12-01 10:24:40.165943+00	c1584b2e-7750-476e-ae61-2c3a4142aecc	2	0	5	Obligatoria	t
d0949a27-9f80-42bd-987b-6db0e033f4f8	MAT3	Integral	\N	Presencial	2025-12-01 10:25:06.951312+00	2025-12-01 10:25:06.951312+00	c1584b2e-7750-476e-ae61-2c3a4142aecc	3	0	5	Obligatoria	t
\.


--
-- Data for Name: audit_role_changes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_role_changes (id, user_id, changed_by, old_role, new_role, changed_at) FROM stdin;
\.


--
-- Data for Name: aulas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.aulas (id, nombre, edificio, capacidad, tipo, created_at, updated_at) FROM stdin;
562ce85e-8929-4536-ba50-729de4c9deca	4A	2	30	Salón	2025-10-16 10:15:03.800258+00	2025-10-16 10:15:03.800258+00
8caa3611-14e0-40e1-8766-6a5bf2f18c81	5A	2	32	Salón	2025-10-16 09:29:29.151043+00	2025-10-16 09:29:29.151043+00
be506783-174c-479c-9652-b8a8f1ad4645	A1	3	30	Salón	2025-10-20 00:13:40.445354+00	2025-10-20 00:13:40.445354+00
\.


--
-- Data for Name: carreras; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.carreras (id, codigo, nombre, nivel_academico, departamento, activo, created_at, updated_at) FROM stdin;
f82caa41-74ed-42db-b255-f2dd9f3b03fe	ISC	Ingeniería en Sistemas Computacionales	Ingeniería	Facultad de Ingeniería	t	2025-10-20 08:58:15.069709+00	2025-10-20 08:58:15.069709+00
0dfd1d37-32dc-4225-898f-bae2063f2d75	MED	Medicina General	Licenciatura	Facultad de Ciencias de la Salud	t	2025-10-20 08:58:15.069709+00	2025-10-20 08:58:15.069709+00
c1584b2e-7750-476e-ae61-2c3a4142aecc	IF23	Informatica	Licenciatura	Programacion	t	2025-11-02 06:34:01.329238+00	2025-11-02 06:34:01.329238+00
\.


--
-- Data for Name: configuracion; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.configuracion (clave, valor, created_at, updated_at) FROM stdin;
system_config	{"horaFin": "22:00", "carreras": ["Licenciatura en Informática", "Ingeniería en Sistemas de la Información"], "diasSemana": ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes"], "horaInicio": "07:00", "modalidades": ["Presencial", "Virtual"]}	2025-10-19 12:02:43.181276+00	2025-10-19 12:02:43.181276+00
horarios	{"hora_fin": "21:00", "hora_inicio": "07:00", "duracion_bloque": 40, "intervalo_entre_bloques": 0}	2025-10-19 12:02:43.181276+00	2025-10-20 09:29:32.802673+00
validaciones	{"max_alumnos_por_aula": 30, "max_horas_maestro_dia": 8, "permitir_solapamiento": false, "tiempo_minimo_descanso": 0}	2025-10-19 12:02:43.181276+00	2025-10-20 09:29:32.951618+00
institucion	{"nombre": "Universidad Autónoma de Sinaloa", "logo_url": "data:image/png;base64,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", "telefono": "669 981 1560", "direccion": "Av. Universidad, Av. Leonismo Internacional y, Tellería, 82000 Mazatlán, Sin.", "coordinador": "", "email_contacto": "sa.fimaz@uas.edu.mx"}	2025-10-19 12:02:43.181276+00	2025-10-20 09:29:33.230909+00
interfaz	{"tema": "light", "items_por_pagina": 12, "mostrar_tooltips": true}	2025-10-19 12:02:43.181276+00	2025-11-26 04:47:39.58549+00
\.


--
-- Data for Name: horarios; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.horarios (id, maestro_id, asignatura_id, aula_id, dia, hora_inicio, hora_fin, created_at, updated_at, periodo_id) FROM stdin;
\.


--
-- Data for Name: maestros; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.maestros (id, nombre, email, especialidad, dias_disponibles, created_at, updated_at, horas_disponibilidad, max_horas_semanales, carreras_asignadas, plaza_id, horas_extra, tipo_contratacion) FROM stdin;
d9c39208-7ae4-4f92-bc5e-6bfd3f8b08dc	zurita	hola@test.com	timo	{Lunes,Miércoles,Viernes}	2025-12-01 11:43:36.275527+00	2025-12-01 11:43:36.275527+00	[{"fin": "14:00", "inicio": "07:00"}]	\N	{}	7	0	\N
cf5843c9-19e4-41cc-b98b-7cf707cf52c8	Nicolaz	nicogod@uas.com	Fundamentos de Programacion	{Lunes,Miércoles,Viernes}	2025-12-01 10:40:00.173766+00	2025-12-01 10:40:00.173766+00	[{"fin": "14:00", "inicio": "07:00"}]	20	{}	5	0	Medio Tiempo
2e61a153-4ab5-4bae-a1ab-9131fb263c2d	admin	admin@admin.com	Administración	{lunes,martes,miercoles,jueves,viernes}	2025-12-05 00:44:07.711683+00	2025-12-05 00:44:07.711683+00	[]	40	{}	\N	0	\N
\.


--
-- Data for Name: maestros_plazas_historial; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.maestros_plazas_historial (id, maestro_id, plaza_id, fecha_inicio, fecha_fin, activo, notas, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: periodos_academicos; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.periodos_academicos (id, nombre, codigo, fecha_inicio, fecha_fin, activo, created_at, updated_at) FROM stdin;
5338441d-9fda-415d-9e4f-7c6d2a60bcb9	Agosto - Diciembre 2024	2024-2	2024-08-12	2024-12-13	f	2025-12-01 06:30:26.812533+00	2025-12-01 09:56:50.132946+00
d25120bd-dc48-4154-82b6-7af192f66967	Enero - Junio 2025	2025-1	2025-01-13	2025-06-20	t	2025-12-01 06:30:26.812533+00	2025-12-01 11:51:16.814838+00
\.


--
-- Data for Name: plazas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.plazas (id, nombre, descripcion, horas_semanales, tipo, activo, created_at, updated_at) FROM stdin;
1	TC-40H	Tiempo Completo - 40 horas semanales	40	Tiempo Completo	t	2025-11-26 04:14:12.133251+00	2025-11-26 04:14:12.133251+00
4	Asignatura-30H	Plaza por Asignatura - hasta 30 horas	30	Asignatura	t	2025-11-26 04:14:12.133251+00	2025-11-26 04:14:12.133251+00
5	MT-20H	Medio Tiempo - 20 horas semanales	20	Medio Tiempo	t	2025-11-26 04:14:12.133251+00	2025-11-26 04:14:12.133251+00
7	PH-10H	Por Horas - 10 horas semanales	10	Por Horas	t	2025-11-26 04:14:12.133251+00	2025-11-26 04:14:12.133251+00
\.


--
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuarios (id, nombre, email, role, created_at, foto_perfil) FROM stdin;
e3914921-5cde-4a2b-98de-e1ff8382bcde	admin	admin@admin.com	administrador	2025-10-20 01:48:27.763149+00	https://fbdazvqqbpzwenoyycuf.supabase.co/storage/v1/object/public/profile-photos/avatars/e3914921-5cde-4a2b-98de-e1ff8382bcde-1760956581455.jpg
d67898d9-b240-4a18-a661-f59a5c374720	jefe academico	jefe@jefe.com	jefe_academico	2025-12-01 04:29:04.875356+00	\N
014282b8-730c-46d8-ad7f-06e94b4c05a7	Nicolaz	nicogod@uas.com	maestro	2025-12-01 10:40:00.173766+00	\N
5adf5ea6-b8fa-4479-b417-e6ad9bb2833d	zurita	hola@test.com	maestro	2025-12-01 11:43:36.275527+00	\N
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.schema_migrations (version, inserted_at) FROM stdin;
20211116024918	2025-10-16 04:15:20
20211116045059	2025-10-16 04:15:23
20211116050929	2025-10-16 04:15:25
20211116051442	2025-10-16 04:15:26
20211116212300	2025-10-16 04:15:28
20211116213355	2025-10-16 04:15:30
20211116213934	2025-10-16 04:15:32
20211116214523	2025-10-16 04:15:34
20211122062447	2025-10-16 04:15:36
20211124070109	2025-10-16 04:15:38
20211202204204	2025-10-16 04:15:39
20211202204605	2025-10-16 04:15:41
20211210212804	2025-10-16 04:15:47
20211228014915	2025-10-16 04:15:49
20220107221237	2025-10-16 04:15:50
20220228202821	2025-10-16 04:15:52
20220312004840	2025-10-16 04:15:54
20220603231003	2025-10-16 04:15:56
20220603232444	2025-10-16 04:15:58
20220615214548	2025-10-16 04:16:00
20220712093339	2025-10-16 04:16:02
20220908172859	2025-10-16 04:16:04
20220916233421	2025-10-16 04:16:05
20230119133233	2025-10-16 04:16:07
20230128025114	2025-10-16 04:16:09
20230128025212	2025-10-16 04:16:11
20230227211149	2025-10-16 04:16:13
20230228184745	2025-10-16 04:16:15
20230308225145	2025-10-16 04:16:16
20230328144023	2025-10-16 04:16:18
20231018144023	2025-10-16 04:16:20
20231204144023	2025-10-16 04:16:23
20231204144024	2025-10-16 04:16:25
20231204144025	2025-10-16 04:16:26
20240108234812	2025-10-16 04:16:28
20240109165339	2025-10-16 04:16:30
20240227174441	2025-10-16 04:16:33
20240311171622	2025-10-16 04:16:35
20240321100241	2025-10-16 04:16:39
20240401105812	2025-10-16 04:16:44
20240418121054	2025-10-16 04:16:46
20240523004032	2025-10-16 04:16:52
20240618124746	2025-10-16 04:16:54
20240801235015	2025-10-16 04:16:56
20240805133720	2025-10-16 04:16:57
20240827160934	2025-10-16 04:16:59
20240919163303	2025-10-16 04:17:02
20240919163305	2025-10-16 04:17:03
20241019105805	2025-10-16 04:17:05
20241030150047	2025-10-16 04:17:12
20241108114728	2025-10-16 04:17:14
20241121104152	2025-10-16 04:17:16
20241130184212	2025-10-16 04:17:18
20241220035512	2025-10-16 04:17:19
20241220123912	2025-10-16 04:17:21
20241224161212	2025-10-16 04:17:23
20250107150512	2025-10-16 04:17:25
20250110162412	2025-10-16 04:17:26
20250123174212	2025-10-16 04:17:28
20250128220012	2025-10-16 04:17:30
20250506224012	2025-10-16 04:17:31
20250523164012	2025-10-16 04:17:33
20250714121412	2025-10-16 04:17:35
20250905041441	2025-10-16 04:17:36
20251103001201	2025-11-15 12:57:59
\.


--
-- Data for Name: subscription; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.subscription (id, subscription_id, entity, filters, claims, created_at) FROM stdin;
\.


--
-- Data for Name: buckets; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets (id, name, owner, created_at, updated_at, public, avif_autodetection, file_size_limit, allowed_mime_types, owner_id, type) FROM stdin;
profile-photos	profile-photos	\N	2025-10-20 09:52:40.762317+00	2025-10-20 09:52:40.762317+00	t	f	512000	\N	\N	STANDARD
\.


--
-- Data for Name: buckets_analytics; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets_analytics (name, type, format, created_at, updated_at, id, deleted_at) FROM stdin;
\.


--
-- Data for Name: buckets_vectors; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets_vectors (id, type, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.migrations (id, name, hash, executed_at) FROM stdin;
0	create-migrations-table	e18db593bcde2aca2a408c4d1100f6abba2195df	2025-10-16 04:15:18.191525
1	initialmigration	6ab16121fbaa08bbd11b712d05f358f9b555d777	2025-10-16 04:15:18.203779
2	storage-schema	5c7968fd083fcea04050c1b7f6253c9771b99011	2025-10-16 04:15:18.21655
3	pathtoken-column	2cb1b0004b817b29d5b0a971af16bafeede4b70d	2025-10-16 04:15:18.259709
4	add-migrations-rls	427c5b63fe1c5937495d9c635c263ee7a5905058	2025-10-16 04:15:18.307223
5	add-size-functions	79e081a1455b63666c1294a440f8ad4b1e6a7f84	2025-10-16 04:15:18.311093
6	change-column-name-in-get-size	f93f62afdf6613ee5e7e815b30d02dc990201044	2025-10-16 04:15:18.315951
7	add-rls-to-buckets	e7e7f86adbc51049f341dfe8d30256c1abca17aa	2025-10-16 04:15:18.319817
8	add-public-to-buckets	fd670db39ed65f9d08b01db09d6202503ca2bab3	2025-10-16 04:15:18.323524
9	fix-search-function	3a0af29f42e35a4d101c259ed955b67e1bee6825	2025-10-16 04:15:18.326841
10	search-files-search-function	68dc14822daad0ffac3746a502234f486182ef6e	2025-10-16 04:15:18.330157
11	add-trigger-to-auto-update-updated_at-column	7425bdb14366d1739fa8a18c83100636d74dcaa2	2025-10-16 04:15:18.33787
12	add-automatic-avif-detection-flag	8e92e1266eb29518b6a4c5313ab8f29dd0d08df9	2025-10-16 04:15:18.345704
13	add-bucket-custom-limits	cce962054138135cd9a8c4bcd531598684b25e7d	2025-10-16 04:15:18.351911
14	use-bytes-for-max-size	941c41b346f9802b411f06f30e972ad4744dad27	2025-10-16 04:15:18.355553
15	add-can-insert-object-function	934146bc38ead475f4ef4b555c524ee5d66799e5	2025-10-16 04:15:18.383226
16	add-version	76debf38d3fd07dcfc747ca49096457d95b1221b	2025-10-16 04:15:18.389212
17	drop-owner-foreign-key	f1cbb288f1b7a4c1eb8c38504b80ae2a0153d101	2025-10-16 04:15:18.392792
18	add_owner_id_column_deprecate_owner	e7a511b379110b08e2f214be852c35414749fe66	2025-10-16 04:15:18.397337
19	alter-default-value-objects-id	02e5e22a78626187e00d173dc45f58fa66a4f043	2025-10-16 04:15:18.403481
20	list-objects-with-delimiter	cd694ae708e51ba82bf012bba00caf4f3b6393b7	2025-10-16 04:15:18.407109
21	s3-multipart-uploads	8c804d4a566c40cd1e4cc5b3725a664a9303657f	2025-10-16 04:15:18.41515
22	s3-multipart-uploads-big-ints	9737dc258d2397953c9953d9b86920b8be0cdb73	2025-10-16 04:15:18.431118
23	optimize-search-function	9d7e604cddc4b56a5422dc68c9313f4a1b6f132c	2025-10-16 04:15:18.444102
24	operation-function	8312e37c2bf9e76bbe841aa5fda889206d2bf8aa	2025-10-16 04:15:18.451218
25	custom-metadata	d974c6057c3db1c1f847afa0e291e6165693b990	2025-10-16 04:15:18.457325
26	objects-prefixes	ef3f7871121cdc47a65308e6702519e853422ae2	2025-10-16 04:15:18.462407
27	search-v2	33b8f2a7ae53105f028e13e9fcda9dc4f356b4a2	2025-10-16 04:15:18.474603
28	object-bucket-name-sorting	ba85ec41b62c6a30a3f136788227ee47f311c436	2025-10-16 04:15:19.013961
29	create-prefixes	a7b1a22c0dc3ab630e3055bfec7ce7d2045c5b7b	2025-10-16 04:15:19.023366
30	update-object-levels	6c6f6cc9430d570f26284a24cf7b210599032db7	2025-10-16 04:15:19.032135
31	objects-level-index	33f1fef7ec7fea08bb892222f4f0f5d79bab5eb8	2025-10-16 04:15:19.03836
32	backward-compatible-index-on-objects	2d51eeb437a96868b36fcdfb1ddefdf13bef1647	2025-10-16 04:15:19.045298
33	backward-compatible-index-on-prefixes	fe473390e1b8c407434c0e470655945b110507bf	2025-10-16 04:15:19.053765
34	optimize-search-function-v1	82b0e469a00e8ebce495e29bfa70a0797f7ebd2c	2025-10-16 04:15:19.056123
35	add-insert-trigger-prefixes	63bb9fd05deb3dc5e9fa66c83e82b152f0caf589	2025-10-16 04:15:19.06212
36	optimise-existing-functions	81cf92eb0c36612865a18016a38496c530443899	2025-10-16 04:15:19.066055
37	add-bucket-name-length-trigger	3944135b4e3e8b22d6d4cbb568fe3b0b51df15c1	2025-10-16 04:15:19.072774
38	iceberg-catalog-flag-on-buckets	19a8bd89d5dfa69af7f222a46c726b7c41e462c5	2025-10-16 04:15:19.078584
39	add-search-v2-sort-support	39cf7d1e6bf515f4b02e41237aba845a7b492853	2025-10-16 04:15:19.0931
40	fix-prefix-race-conditions-optimized	fd02297e1c67df25a9fc110bf8c8a9af7fb06d1f	2025-10-16 04:15:19.097163
41	add-object-level-update-trigger	44c22478bf01744b2129efc480cd2edc9a7d60e9	2025-10-16 04:15:19.106756
42	rollback-prefix-triggers	f2ab4f526ab7f979541082992593938c05ee4b47	2025-10-16 04:15:19.114081
43	fix-object-level	ab837ad8f1c7d00cc0b7310e989a23388ff29fc6	2025-10-16 04:15:19.119647
44	vector-bucket-type	99c20c0ffd52bb1ff1f32fb992f3b351e3ef8fb3	2025-11-20 04:04:19.748296
45	vector-buckets	049e27196d77a7cb76497a85afae669d8b230953	2025-11-20 04:04:19.785206
46	buckets-objects-grants	fedeb96d60fefd8e02ab3ded9fbde05632f84aed	2025-11-20 04:04:19.937651
47	iceberg-table-metadata	649df56855c24d8b36dd4cc1aeb8251aa9ad42c2	2025-11-20 04:04:19.943162
48	iceberg-catalog-ids	2666dff93346e5d04e0a878416be1d5fec345d6f	2025-11-20 04:04:19.946581
\.


--
-- Data for Name: objects; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.objects (id, bucket_id, name, owner, created_at, updated_at, last_accessed_at, metadata, version, owner_id, user_metadata, level) FROM stdin;
32d4eb2a-d390-4fc5-b17f-d0329b3aa89b	profile-photos	avatars/e3914921-5cde-4a2b-98de-e1ff8382bcde-1760954345633.jpg	e3914921-5cde-4a2b-98de-e1ff8382bcde	2025-10-20 09:59:06.204194+00	2025-10-20 09:59:06.204194+00	2025-10-20 09:59:06.204194+00	{"eTag": "\\"3be4fc652ca77eb9d8ab0f9e7b5224a9\\"", "size": 90214, "mimetype": "image/jpeg", "cacheControl": "max-age=3600", "lastModified": "2025-10-20T09:59:07.000Z", "contentLength": 90214, "httpStatusCode": 200}	89ab51b4-389c-41b4-91a7-2278b19de8fd	e3914921-5cde-4a2b-98de-e1ff8382bcde	{}	2
88c83679-1540-47e0-acbb-263ea0ecdbc8	profile-photos	avatars/e3914921-5cde-4a2b-98de-e1ff8382bcde-1760954402207.jpg	e3914921-5cde-4a2b-98de-e1ff8382bcde	2025-10-20 10:00:02.838666+00	2025-10-20 10:00:02.838666+00	2025-10-20 10:00:02.838666+00	{"eTag": "\\"754868c2f1e33b9d5f34e01d03a5a156\\"", "size": 94050, "mimetype": "image/jpeg", "cacheControl": "max-age=3600", "lastModified": "2025-10-20T10:00:03.000Z", "contentLength": 94050, "httpStatusCode": 200}	31ed8433-0996-46a1-9e4f-03a9cf6544ee	e3914921-5cde-4a2b-98de-e1ff8382bcde	{}	2
e999231c-0988-493c-ba2d-fee466a7f9a0	profile-photos	avatars/e3914921-5cde-4a2b-98de-e1ff8382bcde-1760954929588.jpg	e3914921-5cde-4a2b-98de-e1ff8382bcde	2025-10-20 10:08:50.171488+00	2025-10-20 10:08:50.171488+00	2025-10-20 10:08:50.171488+00	{"eTag": "\\"3d8c7c9f8486dbfe8e8c38b592c9a253\\"", "size": 22344, "mimetype": "image/jpeg", "cacheControl": "max-age=3600", "lastModified": "2025-10-20T10:08:51.000Z", "contentLength": 22344, "httpStatusCode": 200}	c54e380c-102c-4e2f-b46d-c05044271b60	e3914921-5cde-4a2b-98de-e1ff8382bcde	{}	2
754f42b7-f3b1-4ff1-a3a2-110286f9acc0	profile-photos	avatars/e3914921-5cde-4a2b-98de-e1ff8382bcde-1760956581455.jpg	e3914921-5cde-4a2b-98de-e1ff8382bcde	2025-10-20 10:36:21.844424+00	2025-10-20 10:36:21.844424+00	2025-10-20 10:36:21.844424+00	{"eTag": "\\"754868c2f1e33b9d5f34e01d03a5a156\\"", "size": 94050, "mimetype": "image/jpeg", "cacheControl": "max-age=3600", "lastModified": "2025-10-20T10:36:22.000Z", "contentLength": 94050, "httpStatusCode": 200}	1d48d95a-34a9-4aea-9fae-f35036cab1ed	e3914921-5cde-4a2b-98de-e1ff8382bcde	{}	2
216f4dc3-496e-41d7-b4f4-277ef9fff152	profile-photos	avatars/c301758a-192d-4c90-a0e7-ff573df8ab3b-1761092596795.jpg	c301758a-192d-4c90-a0e7-ff573df8ab3b	2025-10-22 00:23:15.961843+00	2025-10-22 00:23:15.961843+00	2025-10-22 00:23:15.961843+00	{"eTag": "\\"5dc2a0707032f7b6dad629cd876907bc\\"", "size": 69254, "mimetype": "image/jpeg", "cacheControl": "max-age=3600", "lastModified": "2025-10-22T00:23:16.000Z", "contentLength": 69254, "httpStatusCode": 200}	2937e834-30ad-4f29-a8f9-4c009268d47d	c301758a-192d-4c90-a0e7-ff573df8ab3b	{}	2
d7f62201-9bfa-4b47-831c-40c31565780e	profile-photos	avatars/27197020-9fac-4172-9d46-99e824878faa-1761788891423.jpg	27197020-9fac-4172-9d46-99e824878faa	2025-10-30 01:48:12.964395+00	2025-10-30 01:48:12.964395+00	2025-10-30 01:48:12.964395+00	{"eTag": "\\"a218d16071204f30d0420505493f3e31\\"", "size": 91020, "mimetype": "image/jpeg", "cacheControl": "max-age=3600", "lastModified": "2025-10-30T01:48:13.000Z", "contentLength": 91020, "httpStatusCode": 200}	4ef6c06c-a928-4103-9548-8af189c85c27	27197020-9fac-4172-9d46-99e824878faa	{}	2
\.


--
-- Data for Name: prefixes; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.prefixes (bucket_id, name, created_at, updated_at) FROM stdin;
profile-photos	avatars	2025-10-20 09:56:09.979195+00	2025-10-20 09:56:09.979195+00
\.


--
-- Data for Name: s3_multipart_uploads; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.s3_multipart_uploads (id, in_progress_size, upload_signature, bucket_id, key, version, owner_id, created_at, user_metadata) FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads_parts; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.s3_multipart_uploads_parts (id, upload_id, size, part_number, bucket_id, key, etag, owner_id, version, created_at) FROM stdin;
\.


--
-- Data for Name: vector_indexes; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.vector_indexes (id, name, bucket_id, data_type, dimension, distance_metric, metadata_configuration, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: secrets; Type: TABLE DATA; Schema: vault; Owner: -
--

COPY vault.secrets (id, name, description, secret, key_id, nonce, created_at, updated_at) FROM stdin;
\.


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: -
--

SELECT pg_catalog.setval('auth.refresh_tokens_id_seq', 345, true);


--
-- Name: maestros_plazas_historial_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.maestros_plazas_historial_id_seq', 4, true);


--
-- Name: plazas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.plazas_id_seq', 7, true);


--
-- Name: subscription_id_seq; Type: SEQUENCE SET; Schema: realtime; Owner: -
--

SELECT pg_catalog.setval('realtime.subscription_id_seq', 1, false);


--
-- Name: mfa_amr_claims amr_id_pk; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT amr_id_pk PRIMARY KEY (id);


--
-- Name: audit_log_entries audit_log_entries_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.audit_log_entries
    ADD CONSTRAINT audit_log_entries_pkey PRIMARY KEY (id);


--
-- Name: flow_state flow_state_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.flow_state
    ADD CONSTRAINT flow_state_pkey PRIMARY KEY (id);


--
-- Name: identities identities_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_pkey PRIMARY KEY (id);


--
-- Name: identities identities_provider_id_provider_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_provider_id_provider_unique UNIQUE (provider_id, provider);


--
-- Name: instances instances_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.instances
    ADD CONSTRAINT instances_pkey PRIMARY KEY (id);


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_authentication_method_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_authentication_method_pkey UNIQUE (session_id, authentication_method);


--
-- Name: mfa_challenges mfa_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_pkey PRIMARY KEY (id);


--
-- Name: mfa_factors mfa_factors_last_challenged_at_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_last_challenged_at_key UNIQUE (last_challenged_at);


--
-- Name: mfa_factors mfa_factors_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_pkey PRIMARY KEY (id);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_code_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_code_key UNIQUE (authorization_code);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_id_key UNIQUE (authorization_id);


--
-- Name: oauth_authorizations oauth_authorizations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_pkey PRIMARY KEY (id);


--
-- Name: oauth_clients oauth_clients_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_clients
    ADD CONSTRAINT oauth_clients_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_user_client_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_client_unique UNIQUE (user_id, client_id);


--
-- Name: one_time_tokens one_time_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_unique UNIQUE (token);


--
-- Name: saml_providers saml_providers_entity_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_entity_id_key UNIQUE (entity_id);


--
-- Name: saml_providers saml_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_pkey PRIMARY KEY (id);


--
-- Name: saml_relay_states saml_relay_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: sso_domains sso_domains_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_pkey PRIMARY KEY (id);


--
-- Name: sso_providers sso_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_providers
    ADD CONSTRAINT sso_providers_pkey PRIMARY KEY (id);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: asignaciones_carga asignaciones_carga_periodo_id_maestro_id_asignatura_id_grup_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaciones_carga
    ADD CONSTRAINT asignaciones_carga_periodo_id_maestro_id_asignatura_id_grup_key UNIQUE (periodo_id, maestro_id, asignatura_id, grupo);


--
-- Name: asignaciones_carga asignaciones_carga_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaciones_carga
    ADD CONSTRAINT asignaciones_carga_pkey PRIMARY KEY (id);


--
-- Name: asignaturas asignaturas_codigo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaturas
    ADD CONSTRAINT asignaturas_codigo_key UNIQUE (codigo);


--
-- Name: asignaturas asignaturas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaturas
    ADD CONSTRAINT asignaturas_pkey PRIMARY KEY (id);


--
-- Name: audit_role_changes audit_role_changes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_role_changes
    ADD CONSTRAINT audit_role_changes_pkey PRIMARY KEY (id);


--
-- Name: aulas aulas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aulas
    ADD CONSTRAINT aulas_pkey PRIMARY KEY (id);


--
-- Name: carreras carreras_codigo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carreras
    ADD CONSTRAINT carreras_codigo_key UNIQUE (codigo);


--
-- Name: carreras carreras_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carreras
    ADD CONSTRAINT carreras_pkey PRIMARY KEY (id);


--
-- Name: configuracion configuracion_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.configuracion
    ADD CONSTRAINT configuracion_pkey PRIMARY KEY (clave);


--
-- Name: horarios horarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.horarios
    ADD CONSTRAINT horarios_pkey PRIMARY KEY (id);


--
-- Name: maestros maestros_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maestros
    ADD CONSTRAINT maestros_pkey PRIMARY KEY (id);


--
-- Name: maestros_plazas_historial maestros_plazas_historial_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maestros_plazas_historial
    ADD CONSTRAINT maestros_plazas_historial_pkey PRIMARY KEY (id);


--
-- Name: periodos_academicos periodos_academicos_codigo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.periodos_academicos
    ADD CONSTRAINT periodos_academicos_codigo_key UNIQUE (codigo);


--
-- Name: periodos_academicos periodos_academicos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.periodos_academicos
    ADD CONSTRAINT periodos_academicos_pkey PRIMARY KEY (id);


--
-- Name: plazas plazas_nombre_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plazas
    ADD CONSTRAINT plazas_nombre_key UNIQUE (nombre);


--
-- Name: plazas plazas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plazas
    ADD CONSTRAINT plazas_pkey PRIMARY KEY (id);


--
-- Name: asignaciones_carga unique_asignatura_grupo_periodo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaciones_carga
    ADD CONSTRAINT unique_asignatura_grupo_periodo UNIQUE (periodo_id, asignatura_id, grupo);


--
-- Name: CONSTRAINT unique_asignatura_grupo_periodo ON asignaciones_carga; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT unique_asignatura_grupo_periodo ON public.asignaciones_carga IS 'Asegura que cada materia-grupo solo tenga un maestro asignado por período';


--
-- Name: usuarios usuarios_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_email_key UNIQUE (email);


--
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: subscription pk_subscription; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.subscription
    ADD CONSTRAINT pk_subscription PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: buckets_analytics buckets_analytics_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_analytics
    ADD CONSTRAINT buckets_analytics_pkey PRIMARY KEY (id);


--
-- Name: buckets buckets_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets
    ADD CONSTRAINT buckets_pkey PRIMARY KEY (id);


--
-- Name: buckets_vectors buckets_vectors_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_vectors
    ADD CONSTRAINT buckets_vectors_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_name_key; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_name_key UNIQUE (name);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: objects objects_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT objects_pkey PRIMARY KEY (id);


--
-- Name: prefixes prefixes_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.prefixes
    ADD CONSTRAINT prefixes_pkey PRIMARY KEY (bucket_id, level, name);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_pkey PRIMARY KEY (id);


--
-- Name: vector_indexes vector_indexes_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_pkey PRIMARY KEY (id);


--
-- Name: audit_logs_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX audit_logs_instance_id_idx ON auth.audit_log_entries USING btree (instance_id);


--
-- Name: confirmation_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX confirmation_token_idx ON auth.users USING btree (confirmation_token) WHERE ((confirmation_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: email_change_token_current_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_current_idx ON auth.users USING btree (email_change_token_current) WHERE ((email_change_token_current)::text !~ '^[0-9 ]*$'::text);


--
-- Name: email_change_token_new_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_new_idx ON auth.users USING btree (email_change_token_new) WHERE ((email_change_token_new)::text !~ '^[0-9 ]*$'::text);


--
-- Name: factor_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX factor_id_created_at_idx ON auth.mfa_factors USING btree (user_id, created_at);


--
-- Name: flow_state_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX flow_state_created_at_idx ON auth.flow_state USING btree (created_at DESC);


--
-- Name: identities_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_email_idx ON auth.identities USING btree (email text_pattern_ops);


--
-- Name: INDEX identities_email_idx; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.identities_email_idx IS 'Auth: Ensures indexed queries on the email column';


--
-- Name: identities_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_user_id_idx ON auth.identities USING btree (user_id);


--
-- Name: idx_auth_code; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_auth_code ON auth.flow_state USING btree (auth_code);


--
-- Name: idx_user_id_auth_method; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_user_id_auth_method ON auth.flow_state USING btree (user_id, authentication_method);


--
-- Name: mfa_challenge_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_challenge_created_at_idx ON auth.mfa_challenges USING btree (created_at DESC);


--
-- Name: mfa_factors_user_friendly_name_unique; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX mfa_factors_user_friendly_name_unique ON auth.mfa_factors USING btree (friendly_name, user_id) WHERE (TRIM(BOTH FROM friendly_name) <> ''::text);


--
-- Name: mfa_factors_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_factors_user_id_idx ON auth.mfa_factors USING btree (user_id);


--
-- Name: oauth_auth_pending_exp_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_auth_pending_exp_idx ON auth.oauth_authorizations USING btree (expires_at) WHERE (status = 'pending'::auth.oauth_authorization_status);


--
-- Name: oauth_clients_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_clients_deleted_at_idx ON auth.oauth_clients USING btree (deleted_at);


--
-- Name: oauth_consents_active_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_client_idx ON auth.oauth_consents USING btree (client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_active_user_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_user_client_idx ON auth.oauth_consents USING btree (user_id, client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_user_order_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_user_order_idx ON auth.oauth_consents USING btree (user_id, granted_at DESC);


--
-- Name: one_time_tokens_relates_to_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_relates_to_hash_idx ON auth.one_time_tokens USING hash (relates_to);


--
-- Name: one_time_tokens_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_token_hash_hash_idx ON auth.one_time_tokens USING hash (token_hash);


--
-- Name: one_time_tokens_user_id_token_type_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX one_time_tokens_user_id_token_type_key ON auth.one_time_tokens USING btree (user_id, token_type);


--
-- Name: reauthentication_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX reauthentication_token_idx ON auth.users USING btree (reauthentication_token) WHERE ((reauthentication_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: recovery_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX recovery_token_idx ON auth.users USING btree (recovery_token) WHERE ((recovery_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: refresh_tokens_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_idx ON auth.refresh_tokens USING btree (instance_id);


--
-- Name: refresh_tokens_instance_id_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_user_id_idx ON auth.refresh_tokens USING btree (instance_id, user_id);


--
-- Name: refresh_tokens_parent_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_parent_idx ON auth.refresh_tokens USING btree (parent);


--
-- Name: refresh_tokens_session_id_revoked_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_session_id_revoked_idx ON auth.refresh_tokens USING btree (session_id, revoked);


--
-- Name: refresh_tokens_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_updated_at_idx ON auth.refresh_tokens USING btree (updated_at DESC);


--
-- Name: saml_providers_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_providers_sso_provider_id_idx ON auth.saml_providers USING btree (sso_provider_id);


--
-- Name: saml_relay_states_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_created_at_idx ON auth.saml_relay_states USING btree (created_at DESC);


--
-- Name: saml_relay_states_for_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_for_email_idx ON auth.saml_relay_states USING btree (for_email);


--
-- Name: saml_relay_states_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_sso_provider_id_idx ON auth.saml_relay_states USING btree (sso_provider_id);


--
-- Name: sessions_not_after_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_not_after_idx ON auth.sessions USING btree (not_after DESC);


--
-- Name: sessions_oauth_client_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_oauth_client_id_idx ON auth.sessions USING btree (oauth_client_id);


--
-- Name: sessions_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_user_id_idx ON auth.sessions USING btree (user_id);


--
-- Name: sso_domains_domain_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_domains_domain_idx ON auth.sso_domains USING btree (lower(domain));


--
-- Name: sso_domains_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_domains_sso_provider_id_idx ON auth.sso_domains USING btree (sso_provider_id);


--
-- Name: sso_providers_resource_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_providers_resource_id_idx ON auth.sso_providers USING btree (lower(resource_id));


--
-- Name: sso_providers_resource_id_pattern_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_providers_resource_id_pattern_idx ON auth.sso_providers USING btree (resource_id text_pattern_ops);


--
-- Name: unique_phone_factor_per_user; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX unique_phone_factor_per_user ON auth.mfa_factors USING btree (user_id, phone);


--
-- Name: user_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX user_id_created_at_idx ON auth.sessions USING btree (user_id, created_at);


--
-- Name: users_email_partial_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX users_email_partial_key ON auth.users USING btree (email) WHERE (is_sso_user = false);


--
-- Name: INDEX users_email_partial_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.users_email_partial_key IS 'Auth: A partial unique index that applies only when is_sso_user is false';


--
-- Name: users_instance_id_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_email_idx ON auth.users USING btree (instance_id, lower((email)::text));


--
-- Name: users_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_idx ON auth.users USING btree (instance_id);


--
-- Name: users_is_anonymous_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_is_anonymous_idx ON auth.users USING btree (is_anonymous);


--
-- Name: idx_asignaciones_asignatura; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asignaciones_asignatura ON public.asignaciones_carga USING btree (asignatura_id);


--
-- Name: idx_asignaciones_carrera; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asignaciones_carrera ON public.asignaciones_carga USING btree (carrera_id);


--
-- Name: idx_asignaciones_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asignaciones_estado ON public.asignaciones_carga USING btree (estado);


--
-- Name: idx_asignaciones_maestro; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asignaciones_maestro ON public.asignaciones_carga USING btree (maestro_id);


--
-- Name: idx_asignaciones_periodo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asignaciones_periodo ON public.asignaciones_carga USING btree (periodo_id);


--
-- Name: idx_asignaturas_activa; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asignaturas_activa ON public.asignaturas USING btree (activa);


--
-- Name: idx_asignaturas_carrera; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asignaturas_carrera ON public.asignaturas USING btree (carrera_id);


--
-- Name: idx_asignaturas_semestre; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_asignaturas_semestre ON public.asignaturas USING btree (semestre);


--
-- Name: idx_carreras_activo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_carreras_activo ON public.carreras USING btree (activo);


--
-- Name: idx_carreras_codigo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_carreras_codigo ON public.carreras USING btree (codigo);


--
-- Name: idx_carreras_nivel; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_carreras_nivel ON public.carreras USING btree (nivel_academico);


--
-- Name: idx_historial_activo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_historial_activo ON public.maestros_plazas_historial USING btree (activo);


--
-- Name: idx_historial_fechas; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_historial_fechas ON public.maestros_plazas_historial USING btree (fecha_inicio, fecha_fin);


--
-- Name: idx_historial_maestro; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_historial_maestro ON public.maestros_plazas_historial USING btree (maestro_id);


--
-- Name: idx_historial_plaza; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_historial_plaza ON public.maestros_plazas_historial USING btree (plaza_id);


--
-- Name: idx_horarios_periodo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_horarios_periodo ON public.horarios USING btree (periodo_id);


--
-- Name: idx_maestros_carreras; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_maestros_carreras ON public.maestros USING gin (carreras_asignadas);


--
-- Name: idx_maestros_max_horas; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_maestros_max_horas ON public.maestros USING btree (max_horas_semanales);


--
-- Name: idx_maestros_plaza_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_maestros_plaza_id ON public.maestros USING btree (plaza_id);


--
-- Name: idx_periodos_activo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_periodos_activo ON public.periodos_academicos USING btree (activo);


--
-- Name: idx_plazas_activo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plazas_activo ON public.plazas USING btree (activo);


--
-- Name: idx_plazas_tipo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plazas_tipo ON public.plazas USING btree (tipo);


--
-- Name: idx_un_contrato_activo_por_maestro; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_un_contrato_activo_por_maestro ON public.maestros_plazas_historial USING btree (maestro_id) WHERE (activo = true);


--
-- Name: ix_realtime_subscription_entity; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX ix_realtime_subscription_entity ON realtime.subscription USING btree (entity);


--
-- Name: messages_inserted_at_topic_index; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX messages_inserted_at_topic_index ON ONLY realtime.messages USING btree (inserted_at DESC, topic) WHERE ((extension = 'broadcast'::text) AND (private IS TRUE));


--
-- Name: subscription_subscription_id_entity_filters_key; Type: INDEX; Schema: realtime; Owner: -
--

CREATE UNIQUE INDEX subscription_subscription_id_entity_filters_key ON realtime.subscription USING btree (subscription_id, entity, filters);


--
-- Name: bname; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX bname ON storage.buckets USING btree (name);


--
-- Name: bucketid_objname; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX bucketid_objname ON storage.objects USING btree (bucket_id, name);


--
-- Name: buckets_analytics_unique_name_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX buckets_analytics_unique_name_idx ON storage.buckets_analytics USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: idx_multipart_uploads_list; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_list ON storage.s3_multipart_uploads USING btree (bucket_id, key, created_at);


--
-- Name: idx_name_bucket_level_unique; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_name_bucket_level_unique ON storage.objects USING btree (name COLLATE "C", bucket_id, level);


--
-- Name: idx_objects_bucket_id_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name ON storage.objects USING btree (bucket_id, name COLLATE "C");


--
-- Name: idx_objects_lower_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_lower_name ON storage.objects USING btree ((path_tokens[level]), lower(name) text_pattern_ops, bucket_id, level);


--
-- Name: idx_prefixes_lower_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_prefixes_lower_name ON storage.prefixes USING btree (bucket_id, level, ((string_to_array(name, '/'::text))[level]), lower(name) text_pattern_ops);


--
-- Name: name_prefix_search; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX name_prefix_search ON storage.objects USING btree (name text_pattern_ops);


--
-- Name: objects_bucket_id_level_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_bucket_id_level_idx ON storage.objects USING btree (bucket_id, level, name COLLATE "C");


--
-- Name: vector_indexes_name_bucket_id_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX vector_indexes_name_bucket_id_idx ON storage.vector_indexes USING btree (name, bucket_id);


--
-- Name: users enforce_single_admin; Type: TRIGGER; Schema: auth; Owner: -
--

CREATE TRIGGER enforce_single_admin BEFORE INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.check_single_admin();


--
-- Name: users on_auth_user_created; Type: TRIGGER; Schema: auth; Owner: -
--

CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


--
-- Name: usuarios enforce_single_admin; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER enforce_single_admin BEFORE INSERT ON public.usuarios FOR EACH ROW EXECUTE FUNCTION public.check_single_admin();


--
-- Name: maestros_plazas_historial trigger_historial_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_historial_updated_at BEFORE UPDATE ON public.maestros_plazas_historial FOR EACH ROW EXECUTE FUNCTION public.update_plazas_updated_at();


--
-- Name: usuarios trigger_log_role_change; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_log_role_change AFTER INSERT OR UPDATE ON public.usuarios FOR EACH ROW EXECUTE FUNCTION public.log_role_change();


--
-- Name: plazas trigger_plazas_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_plazas_updated_at BEFORE UPDATE ON public.plazas FOR EACH ROW EXECUTE FUNCTION public.update_plazas_updated_at();


--
-- Name: usuarios trigger_prevent_privilege_escalation; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_prevent_privilege_escalation BEFORE INSERT OR UPDATE ON public.usuarios FOR EACH ROW EXECUTE FUNCTION public.prevent_privilege_escalation();


--
-- Name: periodos_academicos trigger_single_active_periodo; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_single_active_periodo BEFORE INSERT OR UPDATE ON public.periodos_academicos FOR EACH ROW WHEN ((new.activo = true)) EXECUTE FUNCTION public.ensure_single_active_periodo();


--
-- Name: asignaciones_carga trigger_update_asignacion_timestamp; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_update_asignacion_timestamp BEFORE UPDATE ON public.asignaciones_carga FOR EACH ROW EXECUTE FUNCTION public.update_asignacion_updated_at();


--
-- Name: configuracion trigger_update_configuracion_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_update_configuracion_updated_at BEFORE UPDATE ON public.configuracion FOR EACH ROW EXECUTE FUNCTION public.update_configuracion_updated_at();


--
-- Name: periodos_academicos trigger_update_periodo_timestamp; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_update_periodo_timestamp BEFORE UPDATE ON public.periodos_academicos FOR EACH ROW EXECUTE FUNCTION public.update_periodo_updated_at();


--
-- Name: asignaciones_carga trigger_validar_horas_asignatura; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_validar_horas_asignatura BEFORE INSERT OR UPDATE ON public.asignaciones_carga FOR EACH ROW EXECUTE FUNCTION public.validar_horas_asignatura();


--
-- Name: asignaciones_carga trigger_validar_horas_maestro; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trigger_validar_horas_maestro BEFORE INSERT OR UPDATE ON public.asignaciones_carga FOR EACH ROW EXECUTE FUNCTION public.validar_horas_maestro();


--
-- Name: subscription tr_check_filters; Type: TRIGGER; Schema: realtime; Owner: -
--

CREATE TRIGGER tr_check_filters BEFORE INSERT OR UPDATE ON realtime.subscription FOR EACH ROW EXECUTE FUNCTION realtime.subscription_check_filters();


--
-- Name: buckets enforce_bucket_name_length_trigger; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_bucket_name_length_trigger BEFORE INSERT OR UPDATE OF name ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_name_length();


--
-- Name: objects objects_delete_delete_prefix; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER objects_delete_delete_prefix AFTER DELETE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.delete_prefix_hierarchy_trigger();


--
-- Name: objects objects_insert_create_prefix; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER objects_insert_create_prefix BEFORE INSERT ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.objects_insert_prefix_trigger();


--
-- Name: objects objects_update_create_prefix; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER objects_update_create_prefix BEFORE UPDATE ON storage.objects FOR EACH ROW WHEN (((new.name <> old.name) OR (new.bucket_id <> old.bucket_id))) EXECUTE FUNCTION storage.objects_update_prefix_trigger();


--
-- Name: prefixes prefixes_create_hierarchy; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER prefixes_create_hierarchy BEFORE INSERT ON storage.prefixes FOR EACH ROW WHEN ((pg_trigger_depth() < 1)) EXECUTE FUNCTION storage.prefixes_insert_trigger();


--
-- Name: prefixes prefixes_delete_hierarchy; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER prefixes_delete_hierarchy AFTER DELETE ON storage.prefixes FOR EACH ROW EXECUTE FUNCTION storage.delete_prefix_hierarchy_trigger();


--
-- Name: objects update_objects_updated_at; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column();


--
-- Name: identities identities_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: mfa_challenges mfa_challenges_auth_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_auth_factor_id_fkey FOREIGN KEY (factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_factors mfa_factors_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: one_time_tokens one_time_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: saml_providers saml_providers_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_flow_state_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_flow_state_id_fkey FOREIGN KEY (flow_state_id) REFERENCES auth.flow_state(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: sessions sessions_oauth_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_oauth_client_id_fkey FOREIGN KEY (oauth_client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: sessions sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: sso_domains sso_domains_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: asignaciones_carga asignaciones_carga_asignatura_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaciones_carga
    ADD CONSTRAINT asignaciones_carga_asignatura_id_fkey FOREIGN KEY (asignatura_id) REFERENCES public.asignaturas(id) ON DELETE CASCADE;


--
-- Name: asignaciones_carga asignaciones_carga_carrera_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaciones_carga
    ADD CONSTRAINT asignaciones_carga_carrera_id_fkey FOREIGN KEY (carrera_id) REFERENCES public.carreras(id) ON DELETE CASCADE;


--
-- Name: asignaciones_carga asignaciones_carga_maestro_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaciones_carga
    ADD CONSTRAINT asignaciones_carga_maestro_id_fkey FOREIGN KEY (maestro_id) REFERENCES public.maestros(id) ON DELETE CASCADE;


--
-- Name: asignaciones_carga asignaciones_carga_periodo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaciones_carga
    ADD CONSTRAINT asignaciones_carga_periodo_id_fkey FOREIGN KEY (periodo_id) REFERENCES public.periodos_academicos(id) ON DELETE CASCADE;


--
-- Name: asignaturas asignaturas_carrera_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.asignaturas
    ADD CONSTRAINT asignaturas_carrera_id_fkey FOREIGN KEY (carrera_id) REFERENCES public.carreras(id) ON DELETE SET NULL;


--
-- Name: audit_role_changes audit_role_changes_changed_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_role_changes
    ADD CONSTRAINT audit_role_changes_changed_by_fkey FOREIGN KEY (changed_by) REFERENCES auth.users(id);


--
-- Name: horarios fk_horarios_periodo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.horarios
    ADD CONSTRAINT fk_horarios_periodo FOREIGN KEY (periodo_id) REFERENCES public.periodos_academicos(id) ON DELETE SET NULL;


--
-- Name: horarios horarios_asignatura_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.horarios
    ADD CONSTRAINT horarios_asignatura_id_fkey FOREIGN KEY (asignatura_id) REFERENCES public.asignaturas(id) ON DELETE CASCADE;


--
-- Name: horarios horarios_aula_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.horarios
    ADD CONSTRAINT horarios_aula_id_fkey FOREIGN KEY (aula_id) REFERENCES public.aulas(id) ON DELETE SET NULL;


--
-- Name: horarios horarios_maestro_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.horarios
    ADD CONSTRAINT horarios_maestro_id_fkey FOREIGN KEY (maestro_id) REFERENCES public.maestros(id) ON DELETE SET NULL;


--
-- Name: maestros maestros_plaza_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maestros
    ADD CONSTRAINT maestros_plaza_id_fkey FOREIGN KEY (plaza_id) REFERENCES public.plazas(id) ON DELETE SET NULL;


--
-- Name: maestros_plazas_historial maestros_plazas_historial_maestro_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maestros_plazas_historial
    ADD CONSTRAINT maestros_plazas_historial_maestro_id_fkey FOREIGN KEY (maestro_id) REFERENCES public.maestros(id) ON DELETE CASCADE;


--
-- Name: maestros_plazas_historial maestros_plazas_historial_plaza_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maestros_plazas_historial
    ADD CONSTRAINT maestros_plazas_historial_plaza_id_fkey FOREIGN KEY (plaza_id) REFERENCES public.plazas(id) ON DELETE CASCADE;


--
-- Name: usuarios usuarios_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: objects objects_bucketId_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT "objects_bucketId_fkey" FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: prefixes prefixes_bucketId_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.prefixes
    ADD CONSTRAINT "prefixes_bucketId_fkey" FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_upload_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_upload_id_fkey FOREIGN KEY (upload_id) REFERENCES storage.s3_multipart_uploads(id) ON DELETE CASCADE;


--
-- Name: vector_indexes vector_indexes_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets_vectors(id);


--
-- Name: audit_log_entries; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.audit_log_entries ENABLE ROW LEVEL SECURITY;

--
-- Name: flow_state; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.flow_state ENABLE ROW LEVEL SECURITY;

--
-- Name: identities; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.identities ENABLE ROW LEVEL SECURITY;

--
-- Name: instances; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.instances ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_amr_claims; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_amr_claims ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_challenges; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_challenges ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_factors; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_factors ENABLE ROW LEVEL SECURITY;

--
-- Name: one_time_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.one_time_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: refresh_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.refresh_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_relay_states; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_relay_states ENABLE ROW LEVEL SECURITY;

--
-- Name: schema_migrations; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.schema_migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: sessions; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sessions ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_domains; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_domains ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: users; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.users ENABLE ROW LEVEL SECURITY;

--
-- Name: asignaciones_carga Admin y jefe académico pueden actualizar asignaciones; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin y jefe académico pueden actualizar asignaciones" ON public.asignaciones_carga FOR UPDATE TO authenticated USING ((( SELECT usuarios.role
   FROM public.usuarios
  WHERE (usuarios.id = auth.uid())) = ANY (ARRAY['administrador'::text, 'jefe_academico'::text]))) WITH CHECK ((( SELECT usuarios.role
   FROM public.usuarios
  WHERE (usuarios.id = auth.uid())) = ANY (ARRAY['administrador'::text, 'jefe_academico'::text])));


--
-- Name: asignaciones_carga Admin y jefe académico pueden eliminar asignaciones; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin y jefe académico pueden eliminar asignaciones" ON public.asignaciones_carga FOR DELETE TO authenticated USING ((( SELECT usuarios.role
   FROM public.usuarios
  WHERE (usuarios.id = auth.uid())) = ANY (ARRAY['administrador'::text, 'jefe_academico'::text])));


--
-- Name: asignaciones_carga Admin y jefe académico pueden insertar asignaciones; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Admin y jefe académico pueden insertar asignaciones" ON public.asignaciones_carga FOR INSERT TO authenticated WITH CHECK ((( SELECT usuarios.role
   FROM public.usuarios
  WHERE (usuarios.id = auth.uid())) = ANY (ARRAY['administrador'::text, 'jefe_academico'::text])));


--
-- Name: usuarios Permitir actualización de usuarios; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Permitir actualización de usuarios" ON public.usuarios FOR UPDATE TO authenticated USING (true);


--
-- Name: usuarios Permitir eliminación de usuarios; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Permitir eliminación de usuarios" ON public.usuarios FOR DELETE TO authenticated USING (true);


--
-- Name: carreras Permitir lectura a autenticados; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Permitir lectura a autenticados" ON public.carreras FOR SELECT TO authenticated USING (true);


--
-- Name: usuarios Permitir lectura pública solo de role; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Permitir lectura pública solo de role" ON public.usuarios FOR SELECT TO authenticated, anon USING (true);


--
-- Name: periodos_academicos Solo admin y jefe académico pueden modificar períodos; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Solo admin y jefe académico pueden modificar períodos" ON public.periodos_academicos TO authenticated USING ((( SELECT usuarios.role
   FROM public.usuarios
  WHERE (usuarios.id = auth.uid())) = ANY (ARRAY['administrador'::text, 'jefe_academico'::text])));


--
-- Name: carreras Solo admins actualizan; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Solo admins actualizan" ON public.carreras FOR UPDATE TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.usuarios
  WHERE ((usuarios.id = auth.uid()) AND (usuarios.role = 'administrador'::text)))));


--
-- Name: carreras Solo admins eliminan; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Solo admins eliminan" ON public.carreras FOR DELETE TO authenticated USING ((EXISTS ( SELECT 1
   FROM public.usuarios
  WHERE ((usuarios.id = auth.uid()) AND (usuarios.role = 'administrador'::text)))));


--
-- Name: carreras Solo admins insertan; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Solo admins insertan" ON public.carreras FOR INSERT TO authenticated WITH CHECK ((EXISTS ( SELECT 1
   FROM public.usuarios
  WHERE ((usuarios.id = auth.uid()) AND (usuarios.role = 'administrador'::text)))));


--
-- Name: asignaciones_carga Todos pueden ver asignaciones de carga; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Todos pueden ver asignaciones de carga" ON public.asignaciones_carga FOR SELECT TO authenticated USING (true);


--
-- Name: periodos_academicos Todos pueden ver períodos académicos; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Todos pueden ver períodos académicos" ON public.periodos_academicos FOR SELECT TO authenticated USING (true);


--
-- Name: asignaciones_carga; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.asignaciones_carga ENABLE ROW LEVEL SECURITY;

--
-- Name: asignaciones_carga asignaciones_delete_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asignaciones_delete_policy ON public.asignaciones_carga FOR DELETE USING (public.has_permission('carga'::text, 'delete'::text));


--
-- Name: asignaciones_carga asignaciones_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asignaciones_insert_policy ON public.asignaciones_carga FOR INSERT WITH CHECK (public.has_permission('carga'::text, 'create'::text));


--
-- Name: asignaciones_carga asignaciones_select_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asignaciones_select_policy ON public.asignaciones_carga FOR SELECT USING ((public.has_permission('carga'::text, 'view'::text) OR (maestro_id = auth.uid())));


--
-- Name: asignaciones_carga asignaciones_update_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asignaciones_update_policy ON public.asignaciones_carga FOR UPDATE USING (public.has_permission('carga'::text, 'edit'::text)) WITH CHECK (public.has_permission('carga'::text, 'edit'::text));


--
-- Name: asignaturas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.asignaturas ENABLE ROW LEVEL SECURITY;

--
-- Name: asignaturas asignaturas_delete_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asignaturas_delete_policy ON public.asignaturas FOR DELETE USING ((public.get_user_role() = 'administrador'::text));


--
-- Name: asignaturas asignaturas_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asignaturas_insert_policy ON public.asignaturas FOR INSERT WITH CHECK (public.has_permission('reticula'::text, 'create'::text));


--
-- Name: asignaturas asignaturas_select_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asignaturas_select_policy ON public.asignaturas FOR SELECT USING (public.has_permission('reticula'::text, 'view'::text));


--
-- Name: asignaturas asignaturas_update_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asignaturas_update_policy ON public.asignaturas FOR UPDATE USING (public.has_permission('reticula'::text, 'edit'::text)) WITH CHECK (public.has_permission('reticula'::text, 'edit'::text));


--
-- Name: carreras; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.carreras ENABLE ROW LEVEL SECURITY;

--
-- Name: carreras carreras_delete_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY carreras_delete_policy ON public.carreras FOR DELETE USING ((public.get_user_role() = 'administrador'::text));


--
-- Name: carreras carreras_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY carreras_insert_policy ON public.carreras FOR INSERT WITH CHECK (public.has_permission('carreras'::text, 'create'::text));


--
-- Name: carreras carreras_select_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY carreras_select_policy ON public.carreras FOR SELECT USING (public.has_permission('carreras'::text, 'view'::text));


--
-- Name: carreras carreras_update_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY carreras_update_policy ON public.carreras FOR UPDATE USING (public.has_permission('carreras'::text, 'edit'::text)) WITH CHECK (public.has_permission('carreras'::text, 'edit'::text));


--
-- Name: horarios; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.horarios ENABLE ROW LEVEL SECURITY;

--
-- Name: horarios horarios_delete_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY horarios_delete_policy ON public.horarios FOR DELETE USING (public.has_permission('horarios'::text, 'delete'::text));


--
-- Name: horarios horarios_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY horarios_insert_policy ON public.horarios FOR INSERT WITH CHECK (public.has_permission('horarios'::text, 'create'::text));


--
-- Name: horarios horarios_select_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY horarios_select_policy ON public.horarios FOR SELECT USING ((public.has_permission('horarios'::text, 'view'::text) OR (maestro_id = auth.uid())));


--
-- Name: horarios horarios_update_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY horarios_update_policy ON public.horarios FOR UPDATE USING (public.has_permission('horarios'::text, 'edit'::text)) WITH CHECK (public.has_permission('horarios'::text, 'edit'::text));


--
-- Name: maestros; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.maestros ENABLE ROW LEVEL SECURITY;

--
-- Name: maestros maestros_delete_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY maestros_delete_policy ON public.maestros FOR DELETE USING ((public.get_user_role() = 'administrador'::text));


--
-- Name: maestros maestros_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY maestros_insert_policy ON public.maestros FOR INSERT WITH CHECK (((auth.uid() IS NULL) OR (EXISTS ( SELECT 1
   FROM public.usuarios
  WHERE ((usuarios.id = auth.uid()) AND (usuarios.role = ANY (ARRAY['administrador'::text, 'jefe_academico'::text])))))));


--
-- Name: maestros maestros_select_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY maestros_select_policy ON public.maestros FOR SELECT USING (((public.get_user_role() = ANY (ARRAY['administrador'::text, 'jefe_academico'::text, 'supervisor'::text])) OR (id = auth.uid())));


--
-- Name: maestros maestros_update_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY maestros_update_policy ON public.maestros FOR UPDATE USING (((public.get_user_role() = 'administrador'::text) OR ((public.get_user_role() = 'jefe_academico'::text) AND (id = auth.uid())) OR ((public.get_user_role() = 'maestro'::text) AND (id = auth.uid())))) WITH CHECK (((public.get_user_role() = 'administrador'::text) OR ((public.get_user_role() = 'jefe_academico'::text) AND (id = auth.uid())) OR ((public.get_user_role() = 'maestro'::text) AND (id = auth.uid()))));


--
-- Name: periodos_academicos; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.periodos_academicos ENABLE ROW LEVEL SECURITY;

--
-- Name: periodos_academicos periodos_delete_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY periodos_delete_policy ON public.periodos_academicos FOR DELETE USING (public.has_permission('periodos'::text, 'delete'::text));


--
-- Name: periodos_academicos periodos_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY periodos_insert_policy ON public.periodos_academicos FOR INSERT WITH CHECK (public.has_permission('periodos'::text, 'create'::text));


--
-- Name: periodos_academicos periodos_select_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY periodos_select_policy ON public.periodos_academicos FOR SELECT USING (public.has_permission('periodos'::text, 'view'::text));


--
-- Name: periodos_academicos periodos_update_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY periodos_update_policy ON public.periodos_academicos FOR UPDATE USING (public.has_permission('periodos'::text, 'edit'::text)) WITH CHECK (public.has_permission('periodos'::text, 'edit'::text));


--
-- Name: plazas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.plazas ENABLE ROW LEVEL SECURITY;

--
-- Name: plazas plazas_delete_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY plazas_delete_policy ON public.plazas FOR DELETE USING ((public.get_user_role() = 'administrador'::text));


--
-- Name: plazas plazas_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY plazas_insert_policy ON public.plazas FOR INSERT WITH CHECK ((public.get_user_role() = 'administrador'::text));


--
-- Name: plazas plazas_select_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY plazas_select_policy ON public.plazas FOR SELECT USING ((public.get_user_role() = ANY (ARRAY['administrador'::text, 'jefe_academico'::text])));


--
-- Name: plazas plazas_update_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY plazas_update_policy ON public.plazas FOR UPDATE USING ((public.get_user_role() = 'administrador'::text)) WITH CHECK ((public.get_user_role() = 'administrador'::text));


--
-- Name: usuarios; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.usuarios ENABLE ROW LEVEL SECURITY;

--
-- Name: usuarios usuarios_delete_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY usuarios_delete_policy ON public.usuarios FOR DELETE USING (((public.get_user_role() = 'administrador'::text) AND (id <> auth.uid())));


--
-- Name: usuarios usuarios_insert_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY usuarios_insert_policy ON public.usuarios FOR INSERT WITH CHECK (((auth.uid() IS NULL) OR ((auth.uid() IS NOT NULL) AND (( SELECT COALESCE((users.raw_user_meta_data ->> 'role'::text), 'maestro'::text) AS "coalesce"
   FROM auth.users
  WHERE (users.id = auth.uid())) = ANY (ARRAY['administrador'::text, 'jefe_academico'::text])))));


--
-- Name: usuarios usuarios_select_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY usuarios_select_policy ON public.usuarios FOR SELECT USING (((public.get_user_role() = ANY (ARRAY['administrador'::text, 'jefe_academico'::text])) OR (id = auth.uid())));


--
-- Name: usuarios usuarios_update_policy; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY usuarios_update_policy ON public.usuarios FOR UPDATE USING (((public.get_user_role() = 'administrador'::text) OR (id = auth.uid()))) WITH CHECK (((public.get_user_role() = 'administrador'::text) OR (id = auth.uid())));


--
-- Name: messages; Type: ROW SECURITY; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages ENABLE ROW LEVEL SECURITY;

--
-- Name: objects Las fotos de perfil son visibles para usuarios autenticados; Type: POLICY; Schema: storage; Owner: -
--

CREATE POLICY "Las fotos de perfil son visibles para usuarios autenticados" ON storage.objects FOR SELECT TO authenticated USING ((bucket_id = 'profile-photos'::text));


--
-- Name: objects Los usuarios pueden actualizar sus propias fotos; Type: POLICY; Schema: storage; Owner: -
--

CREATE POLICY "Los usuarios pueden actualizar sus propias fotos" ON storage.objects FOR UPDATE TO authenticated USING (((bucket_id = 'profile-photos'::text) AND ((storage.foldername(name))[1] = 'avatars'::text)));


--
-- Name: objects Los usuarios pueden eliminar sus propias fotos; Type: POLICY; Schema: storage; Owner: -
--

CREATE POLICY "Los usuarios pueden eliminar sus propias fotos" ON storage.objects FOR DELETE TO authenticated USING (((bucket_id = 'profile-photos'::text) AND ((storage.foldername(name))[1] = 'avatars'::text)));


--
-- Name: objects Los usuarios pueden subir sus propias fotos; Type: POLICY; Schema: storage; Owner: -
--

CREATE POLICY "Los usuarios pueden subir sus propias fotos" ON storage.objects FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'profile-photos'::text) AND ((storage.foldername(name))[1] = 'avatars'::text)));


--
-- Name: buckets; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_analytics; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_analytics ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_vectors; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_vectors ENABLE ROW LEVEL SECURITY;

--
-- Name: migrations; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: objects; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

--
-- Name: prefixes; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.prefixes ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads_parts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads_parts ENABLE ROW LEVEL SECURITY;

--
-- Name: vector_indexes; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.vector_indexes ENABLE ROW LEVEL SECURITY;

--
-- Name: supabase_realtime; Type: PUBLICATION; Schema: -; Owner: -
--

CREATE PUBLICATION supabase_realtime WITH (publish = 'insert, update, delete, truncate');


--
-- Name: issue_graphql_placeholder; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_graphql_placeholder ON sql_drop
         WHEN TAG IN ('DROP EXTENSION')
   EXECUTE FUNCTION extensions.set_graphql_placeholder();


--
-- Name: issue_pg_cron_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_cron_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_cron_access();


--
-- Name: issue_pg_graphql_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_graphql_access ON ddl_command_end
         WHEN TAG IN ('CREATE FUNCTION')
   EXECUTE FUNCTION extensions.grant_pg_graphql_access();


--
-- Name: issue_pg_net_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_net_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_net_access();


--
-- Name: pgrst_ddl_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_ddl_watch ON ddl_command_end
   EXECUTE FUNCTION extensions.pgrst_ddl_watch();


--
-- Name: pgrst_drop_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_drop_watch ON sql_drop
   EXECUTE FUNCTION extensions.pgrst_drop_watch();


--
-- PostgreSQL database dump complete
--

\unrestrict epbZfMW4c277xfvMrrzwXQQmA5b0DODPW8274N0aeEGQlUJbQfgtWYlfU0OK41E

