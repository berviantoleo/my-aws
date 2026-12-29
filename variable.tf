
variable "bucket_name" {
  type     = string
  nullable = false
}

# variable "supabase_url" {
#   type     = string
#   nullable = false
# }

# variable "supabase_anon_key" {
#   type      = string
#   nullable  = false
#   sensitive = true
# }

# variable "supabase_service_role_key" {
#   type      = string
#   nullable  = false
#   sensitive = true
# }

variable "admin_allowed_emails" {
  type     = list(string)
  nullable = false
}
