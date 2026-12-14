-- Create "package_deletion_requests" table
CREATE TABLE "package_deletion_requests" (
  "id" text NOT NULL,
  "package" text NOT NULL,
  "requested_by_user_id" text NOT NULL,
  "versions_json" jsonb NULL,
  "snapshot_versions_json" jsonb NOT NULL,
  "reason_category" text NOT NULL,
  "status" text NOT NULL,
  "created_at" timestamptz NOT NULL,
  "resolved_at" timestamptz NULL,
  "resolved_by" text NULL,
  "expires_at" timestamptz NOT NULL,
  PRIMARY KEY ("id")
);

-- Create index "package_deletion_requests_idx_expires_at" to table: "package_deletion_requests"
CREATE INDEX "package_deletion_requests_idx_expires_at" ON "package_deletion_requests" ("expires_at");

-- Create index "package_deletion_requests_idx_package" to table: "package_deletion_requests"
CREATE INDEX "package_deletion_requests_idx_package" ON "package_deletion_requests" ("package");

-- Create index "package_deletion_requests_idx_requested_by_user_id" to table: "package_deletion_requests"
CREATE INDEX "package_deletion_requests_idx_requested_by_user_id" ON "package_deletion_requests" ("requested_by_user_id");

-- Create index "package_deletion_requests_idx_status" to table: "package_deletion_requests"
CREATE INDEX "package_deletion_requests_idx_status" ON "package_deletion_requests" ("status");
