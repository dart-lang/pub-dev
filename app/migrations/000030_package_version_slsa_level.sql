-- Modify "package_versions" table
ALTER TABLE "package_versions"
ADD COLUMN "slsa_level" bigint NULL;
