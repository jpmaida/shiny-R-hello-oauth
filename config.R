
# Application configuration

APP_NAME <- "Shiny Hello OAuth"

OAUTH_ENABLED <- identical(
  tolower(Sys.getenv("OAUTH_ENABLED", "false")),
  "true"
)

# OAuth / OIDC configuration

OAUTH_ISSUER <- Sys.getenv("OAUTH_ISSUER")

OAUTH_CLIENT_ID <- Sys.getenv("OAUTH_CLIENT_ID")

OAUTH_CLIENT_SECRET <- Sys.getenv("OAUTH_CLIENT_SECRET")

OAUTH_REDIRECT_URI <- Sys.getenv("OAUTH_REDIRECT_URI")

OAUTH_SCOPES <- c("openid", "profile", "email")
