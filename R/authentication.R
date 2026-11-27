
create_oauth_client <- function() {

  if (!OAUTH_ENABLED) {
    return(NULL)
  }

  provider <- oauth_provider_oidc_discover(
    issuer = OAUTH_ISSUER
  )

  client <- oauth_client(
    provider = provider,
    client_id = OAUTH_CLIENT_ID,
    client_secret = OAUTH_CLIENT_SECRET,
    redirect_uri = OAUTH_REDIRECT_URI,
    scopes = OAUTH_SCOPES
  )

  client
}
