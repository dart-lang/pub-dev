-- Create index "task_dependencies_idx_dependent_packages" to table: "task_dependencies"
CREATE INDEX "task_dependencies_idx_dependent_packages" ON "task_dependencies" ("dependency", "runtime_version", "package");

-- Drop index "task_dependencies_idx_current_dependency" from table: "task_dependencies"
DROP INDEX "task_dependencies_idx_current_dependency";
