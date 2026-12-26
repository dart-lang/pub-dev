-- Modify "package_versions" table
ALTER TABLE "package_versions"
ADD COLUMN "provenance_json" jsonb NULL;
