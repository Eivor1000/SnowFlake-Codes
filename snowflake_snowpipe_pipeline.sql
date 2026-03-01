-- Snowflake Snowpipe Auto Ingest Project (Safe for GitHub)

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE COMPUTE_WH;
USE SCHEMA MYDB.SCHEMA1;

-- Create target table
CREATE OR REPLACE TABLE event (
    event VARIANT
);

-- Create storage integration
CREATE OR REPLACE STORAGE INTEGRATION s3_snowpipe_int
TYPE = EXTERNAL_STAGE
STORAGE_PROVIDER = 'S3'
ENABLED = TRUE
STORAGE_AWS_ROLE_ARN = '<AWS_ROLE_ARN>'
STORAGE_ALLOWED_LOCATIONS = ('s3://<YOUR_BUCKET>/event/');

DESC INTEGRATION s3_snowpipe_int;

-- Create JSON file format
CREATE OR REPLACE FILE FORMAT my_json_format
TYPE = 'JSON';

-- Create external stage
CREATE OR REPLACE STAGE my_s3_snowpipe_stage
STORAGE_INTEGRATION = s3_snowpipe_int
URL = 's3://<YOUR_BUCKET>/event/'
FILE_FORMAT = my_json_format;

-- Verify access to stage
LIST @my_s3_snowpipe_stage;

-- Create Snowpipe for auto ingest
CREATE OR REPLACE PIPE s3_pipe
AUTO_INGEST = TRUE AS
COPY INTO event
FROM @my_s3_snowpipe_stage
FILE_FORMAT = (FORMAT_NAME = my_json_format);

-- Check pipe status
SELECT SYSTEM$PIPE_STATUS('s3_pipe');

-- Show pipes
SHOW PIPES;

-- Query loaded data
SELECT * FROM event;
