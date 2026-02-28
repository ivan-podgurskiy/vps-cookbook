-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Enable useful extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS pg_trgm;
