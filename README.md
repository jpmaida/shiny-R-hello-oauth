# Shiny Hello OAuth

This repository contains a small R/Shiny application that demonstrates OpenID
Connect (OIDC) authentication with Keycloak by using the `shinyOAuth` package.
The app can also run without authentication for local development.

## Verified test environment

The setup was tested with:

- Fedora Linux 44
- R 4.6.2
- Podman 5.8.9
- Keycloak 26.8
- Google Chrome or Firefox (any current version)

The following local ports must be available:

- `127.0.0.1:8080` for Keycloak
- `127.0.0.1:8100` for the Shiny application

## Prerequisites

Install R and the system libraries required to build R packages:

```bash
sudo dnf update -y
sudo dnf install -y R R-core-devel gcc gcc-c++ make \
  libcurl-devel openssl-devel libxml2-devel libuv-devel podman
sudo dnf clean all
```

Install the R packages used by the application:

```bash
R -e 'install.packages(c("shiny", "shinyOAuth"), repos="https://cloud.r-project.org")'
```

Confirm that Podman works:

```bash
podman --version
podman run --rm quay.io/libpod/hello
```

## 1. Start Keycloak

Run Keycloak in development mode. The container publishes Keycloak only on the
local loopback interface.

```bash
podman run --name mykeycloak \
  -p 127.0.0.1:8080:8080 \
  -e KC_BOOTSTRAP_ADMIN_USERNAME=admin \
  -e KC_BOOTSTRAP_ADMIN_PASSWORD=admin \
  quay.io/keycloak/keycloak:26.8 \
  start-dev
```

Keycloak is available at:

```text
http://127.0.0.1:8080
```

Open the URL in a browser and sign in with:

- Username: `admin`
- Password: `admin`

To stop and restart the container:

```bash
podman stop mykeycloak
podman start mykeycloak
```

Stopping the container does not remove it. To remove it and start over:

```bash
podman rm -f mykeycloak
```

## 2. Configure a Keycloak client

The instructions below use Keycloak's default `master` realm.

1. In the Keycloak administration console, select **Clients**.
2. Click **Create client**.
3. On **General settings**, configure:
   - **Client type:** `OpenID Connect`
   - **Client ID:** `app_r`
4. Click **Next**.
5. On **Capability config**, configure:
   - **Client authentication:** `On`
   - **Authorization:** `On`
   - **Authentication flow:** enable **Standard flow**
6. On **Login settings**, configure:
   - **Root URL:** `http://127.0.0.1:8100/`
   - **Home URL:** `http://127.0.0.1:8100/`
   - **Valid redirect URIs:** `http://127.0.0.1:8100/*`
   - **Valid post logout redirect URIs:** `http://127.0.0.1:8100/*`
7. Click **Save**.
8. Open the client, go to **Credentials**, and copy the generated
   **Client secret**.
9. Create a user in the same realm which the client was created and choose a password of your liking. This user will be used to log in the application.

If you create a user instead of using the existing `admin` account, assign that
user to the `master` realm and give it a password in Keycloak.

## 3. Configure the Shiny application

From the repository root, create the local environment file:

```bash
cp .Renviron.example .Renviron
```

Edit `.Renviron` and replace the placeholder values:

```
OAUTH_ENABLED=true
OAUTH_ISSUER=http://127.0.0.1:8080/realms/master
OAUTH_CLIENT_ID=app_r
OAUTH_CLIENT_SECRET=<the secret copied from Keycloak>
OAUTH_REDIRECT_URI=http://127.0.0.1:8100/
```

The `.Renviron` file is ignored by Git, so the client secret is kept out of
source control.

The configuration values have these purposes:

| Variable | Purpose |
|---|---|
| `OAUTH_ENABLED` | Enables or disables authentication |
| `OAUTH_ISSUER` | Keycloak realm OIDC issuer |
| `OAUTH_CLIENT_ID` | Keycloak client ID |
| `OAUTH_CLIENT_SECRET` | Secret from the Keycloak client credentials |
| `OAUTH_REDIRECT_URI` | Local callback URL, which must match Keycloak |

To run the app without authentication, set `OAUTH_ENABLED=false` and leave the
other variables blank or omit them.

## 4. Run the application

From the repository root, start Shiny:

```bash
R -e "shiny::runApp('.', host='127.0.0.1', port=8100)"
```

Open:

```text
http://127.0.0.1:8100/
```

The app will redirect to Keycloak. After successful login, Keycloak redirects
back to the Shiny application and displays the authenticated user's OIDC
claims.

## Application structure

- `app.R` creates the Shiny UI and server, starts the OAuth module, and renders
  authentication status and user information.
- `config.R` reads the environment variables from `.Renviron`.
- `R/authentication.R` discovers the OIDC provider and creates the OAuth client.
- `www/styles.css` contains the application styles.
- `.Renviron.example` documents the required environment variables.