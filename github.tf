# ─────────────────────────────────────────────────────────────
#  GitHub : environnement staging, secrets et variables
#  Le jeton est lu dans la variable d'environnement GITHUB_TOKEN
# ─────────────────────────────────────────────────────────────

variable "github_owner" {
  type    = string
  default = "deperkenne"
}

variable "vm_user" {
     type    = string     
     default = "userkenne" 
}    

variable "github_repo" {
  type    = string
  default = "smoobu-backend"
}

variable "deploy_dir" {
  type    = string
  default = "/home/userkenne/app"
}

variable "github_token" {
  type      = string
  sensitive = true
}

provider "github" {
  owner = var.github_owner
  token = var.github_token
}

# ---------- Niveau dépôt : identique pour tous les environnements ----------
resource "github_actions_variable" "backend_image" {
  repository    = var.github_repo
  variable_name = "BACKEND_IMAGE"
  value         = "ghcr.io/${lower(var.github_owner)}/${lower(var.github_repo)}"
}

# ---------- L'environnement staging ----------
resource "github_repository_environment" "staging" {
  repository  = var.github_repo
  environment = "staging"
}

# ---------- Secrets de staging ----------

resource "github_actions_environment_secret" "ssh_host" {
  repository      = var.github_repo
  environment     = github_repository_environment.staging.environment
  secret_name     = "SSH_HOST"
  plaintext_value = azurerm_public_ip.this.fqdn
}

resource "github_actions_environment_secret" "ssh_private_key" {
  repository      = var.github_repo
  environment     = github_repository_environment.staging.environment
  secret_name     = "SSH_PRIVATE_KEY"
  plaintext_value = tls_private_key.ssh.private_key_openssh
}

resource "github_actions_environment_secret" "ssh_known_hosts" {
  repository      = var.github_repo
  environment     = github_repository_environment.staging.environment
  secret_name     = "SSH_KNOWN_HOSTS"
  plaintext_value = local.ssh_known_hosts
}

# ---------- Variables de staging ----------

resource "github_actions_environment_variable" "ssh_user" {
  repository    = var.github_repo
  environment   = github_repository_environment.staging.environment
  variable_name = "SSH_USER"
  value         = var.vm_user
}

resource "github_actions_environment_variable" "deploy_dir" {
  repository    = var.github_repo
  environment   = github_repository_environment.staging.environment
  variable_name = "DEPLOY_DIR"
  value         = var.deploy_dir
}