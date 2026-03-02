use role customer_platform_${env}_secadmin;

-- ============================================================================
-- Grants for staging_ext and standardized_ext schemas (parallel run isolation)
-- ============================================================================

-- ETL roles: full access (INSERT, UPDATE, DELETE) on staging layer
grant role _customer_platform_${env}_staging_ext_sfull to role customer_platform_${env}_load_proc;
grant role _customer_platform_${env}_staging_ext_sfull to role customer_platform_${env}_transform_proc;

-- ETL roles: full access on standardized layer
grant role _customer_platform_${env}_standardized_ext_sfull to role customer_platform_${env}_load_proc;
grant role _customer_platform_${env}_standardized_ext_sfull to role customer_platform_${env}_transform_proc;

-- ETL roles: read access on staging (for staging->standardized transformations)
grant role _customer_platform_${env}_staging_ext_sr to role customer_platform_${env}_load_proc;
grant role _customer_platform_${env}_staging_ext_sr to role customer_platform_${env}_transform_proc;

-- External team: SELECT access on standardized layer for validation
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env}_developer;
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env}_key_developer;
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env}_sysadmin;

-- External team: ETL roles read on standardized layer
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env}_load_proc;
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env}_transform_proc;

-- Grant to lower env (e.g. uat → dev) for cross-env validation
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env_lower}_developer;
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env_lower}_key_developer;
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env_lower}_sysadmin;
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env_lower}_load_proc;
grant role _customer_platform_${env}_standardized_ext_sr to role ext_hub_${env_lower}_transform_proc;
