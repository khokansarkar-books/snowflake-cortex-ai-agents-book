-- Snowflake Cortex AI & Agents (Jan 2027 Edition) · Chapter 3 · Section 3.4 Databases, schemas and warehouses
-- Listing as printed in the book. See ERRATA.md for any corrections.

USE ROLE SYSADMIN;

CREATE DATABASE IF NOT EXISTS AI_DB COMMENT = 'Cortex search services, semantic views, agents and evaluation';

CREATE SCHEMA IF NOT EXISTS AI_DB.CONFIG;     -- model choices, prompts, thresholds
CREATE SCHEMA IF NOT EXISTS AI_DB.SEARCH;     -- Cortex Search services
CREATE SCHEMA IF NOT EXISTS AI_DB.SEMANTIC;   -- semantic views
CREATE SCHEMA IF NOT EXISTS AI_DB.AGENTS;     -- Cortex Agents and custom tools
CREATE SCHEMA IF NOT EXISTS AI_DB.EVAL;       -- labelled samples and evaluation results

-- A small warehouse is enough to drive AI Functions; model work does not run on it
CREATE WAREHOUSE IF NOT EXISTS AI_WH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  COMMENT = 'Drives AI Functions, search refresh and agent SQL';

GRANT USAGE ON DATABASE AI_DB TO ROLE AI_DEVELOPER;
GRANT USAGE ON ALL SCHEMAS IN DATABASE AI_DB TO ROLE AI_DEVELOPER;
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE AI_DEVELOPER;
GRANT USAGE ON WAREHOUSE AI_WH TO ROLE AI_PIPELINE_SVC;

-- Builders create AI objects in their schemas
GRANT CREATE CORTEX SEARCH SERVICE ON SCHEMA AI_DB.SEARCH   TO ROLE AI_DEVELOPER;
GRANT CREATE SEMANTIC VIEW         ON SCHEMA AI_DB.SEMANTIC TO ROLE AI_DEVELOPER;
GRANT CREATE AGENT                 ON SCHEMA AI_DB.AGENTS   TO ROLE AI_DEVELOPER;
GRANT CREATE TABLE                 ON SCHEMA AI_DB.EVAL     TO ROLE AI_DEVELOPER;
GRANT CREATE TABLE                 ON SCHEMA AI_DB.CONFIG   TO ROLE AI_DEVELOPER;
