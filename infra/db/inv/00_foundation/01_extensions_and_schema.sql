-- Stage: foundation
-- Run before all other inv schema scripts.

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "citext";

-- gen_random_uuid() is available in recent PostgreSQL without an extra extension; uuid-ossp adds uuid_generate_v1(), uuid_generate_v4(), etc.
CREATE SCHEMA IF NOT EXISTS inv;
