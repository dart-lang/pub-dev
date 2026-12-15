-- Create "support_requests" table
CREATE TABLE "support_requests" (
  "id" text NOT NULL,
  "kind" text NOT NULL,
  "subject" text NOT NULL,
  "requested_by_user_id" text NOT NULL,
  "data_json" jsonb NOT NULL,
  "status" text NOT NULL,
  "created_at" timestamptz NOT NULL,
  "resolved_at" timestamptz NULL,
  "resolved_by" text NULL,
  "expires_at" timestamptz NOT NULL,
  PRIMARY KEY ("id")
);

-- Create index "support_requests_idx_expires_at" to table: "support_requests"
CREATE INDEX "support_requests_idx_expires_at" ON "support_requests" ("expires_at");

-- Create index "support_requests_idx_kind_status" to table: "support_requests"
CREATE INDEX "support_requests_idx_kind_status" ON "support_requests" ("kind", "status");

-- Create index "support_requests_idx_requested_by_user_id" to table: "support_requests"
CREATE INDEX "support_requests_idx_requested_by_user_id" ON "support_requests" ("requested_by_user_id");

-- Create index "support_requests_idx_subject_kind_status" to table: "support_requests"
CREATE INDEX "support_requests_idx_subject_kind_status" ON "support_requests" ("subject", "kind", "status");
