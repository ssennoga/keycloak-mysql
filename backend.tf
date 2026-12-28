terraform {

  # to submit remote states via commandline
  # example:
  # terraform init \
  # -backend-config="bucket=ssen-tfstate" \
  # -backend-config="prefix=env/dev/your-isolated-state"
  # ---------------------------------------------------
  # see readme for more details
  backend "gcs" {}
}

# To put everything in one state by default - not recommended:
# backend "gcs" {
#   bucket  = "tf-state-sse-dev"
#   prefix  = "cluster/state"
# }
