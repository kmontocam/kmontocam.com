include "cloudflare" {
  path           = find_in_parent_folders("terragrunt.cloudflare.hcl")
  expose         = true
  merge_strategy = "no_merge"
}

terraform {
  source = "."
}

remote_state = merge(include.cloudflare.remote_state, {
  config = merge(include.cloudflare.remote_state.config, {
    use_lockfile = true
  })
})

inputs = {
  account_id = get_env("CLOUDFLARE_ACCOUNT_ID", "")
}
