use role customer_platform_${env}_admin;
use database customer_platform_${env};

-- Staging (PSA) schemas — one per data source
call tech.create_schema('${env}', 'customer_platform_${env}', 'staging_crm', true);
call tech.create_schema('${env}', 'customer_platform_${env}', 'staging_marketing', true);
call tech.create_schema('${env}', 'customer_platform_${env}', 'staging_ext', true);      -- NEW

-- Standardized (RSV) schemas — cleansed & deduplicated
call tech.create_schema('${env}', 'customer_platform_${env}', 'standardized_crm', true);
call tech.create_schema('${env}', 'customer_platform_${env}', 'standardized_ext', true); -- NEW

-- Data Warehouse layer
call tech.create_schema('${env}', 'customer_platform_${env}', 'dwh', true);
