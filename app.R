
library(shiny)
library(shinyOAuth)

source("config.R")
source("R/authentication.R")

# Allow insecure HTTP for local OIDC development only
options(
  shinyOAuth.allow_insecure_oidc_loopback = TRUE
)

# Create OAuth client outside server
oauth_client <- create_oauth_client()

# Application UI
base_ui <- fluidPage(

  tags$head(
    tags$link(
      rel = "stylesheet",
      type = "text/css",
      href = "styles.css"
    )
  ),

  div(
    class = "main-container",

    h1("Hello World!"),

    p("Welcome to my Shiny application."),

    uiOutput("authentication_status"),

    actionButton(
      inputId = "logout",
      label = "Logout",
      icon = icon("sign-out-alt"),
      class = "btn-danger"
    ),

    hr(),

    uiOutput("user_information")
  )
)

# Wrap UI with OAuth callback handler when enabled
ui <- if (OAUTH_ENABLED) {

  oauth_ui(
    base_ui,
    id = "auth",
    client = oauth_client
  )

} else {
  base_ui
}

# Application server
server <- function(input, output, session) {

  auth <- if (OAUTH_ENABLED) {
    oauth_module_server("auth", oauth_client)
  } else {
    NULL
  }

  observeEvent(input$logout, {
    auth[["logout"]]()
  })

  output$authentication_status <- renderUI({

    if (!OAUTH_ENABLED) {
      return(
        div(
          class = "status info",
          "Development mode - authentication disabled"
        )
      )
    }

    if (isTRUE(auth[["authenticated"]])) {

      div(
        class = "status success",
        "Authenticated successfully!"
      )

    } else {

      div(
        class = "status warning",
        "Waiting for authentication..."
      )
    }
  })

  output$user_information <- renderUI({

    if (!OAUTH_ENABLED) {
      return(
        p("Application running in development mode.")
      )
    }

    if (isTRUE(auth[["authenticated"]])) {

      tagList(
        h3("Authenticated user"),
        verbatimTextOutput("user_details")
      )

    } else {
      NULL
    }
  })

  output$user_details <- renderPrint({

    req(auth[["authenticated"]])

    auth[["token"]]@userinfo
  })
}

shinyApp(ui = ui, server = server)
