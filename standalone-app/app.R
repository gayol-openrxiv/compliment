library(shiny)
source("compliment.R", local = TRUE)

ui <- fluidPage(
  tags$head(
    tags$link(rel = "preconnect", href = "https://fonts.googleapis.com"),
    tags$link(
      rel = "preconnect",
      href = "https://fonts.gstatic.com",
      crossorigin = NA
    ),
    tags$link(
      rel = "stylesheet",
      href = "https://fonts.googleapis.com/css2?family=Geist:wght@100..900&display=swap"
    ),
    tags$style(HTML(
      "
      body {
        background: #C8C5E1;
        font-family: 'Geist', sans-serif;
      }
      .compliment-card {
        max-width: 720px;
        margin: 6vh auto;
        padding: 4rem;
        background: #ffffff;
        border-radius: 24px;
        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        text-align: center;
      }
      .compliment-title {
        font-size: 2.6rem;
        font-weight: 700;
        margin-bottom: 0.5rem;
      }
      .compliment-subtitle {
        color: #777;
        font-size: 1.6rem;
        margin-bottom: 2rem;
      }
      .compliment-card p {
        font-size: 1.8rem;
      }
      #name {
        text-align: center;
        font-size: 1.3rem;
        height: auto;
        padding: 0.6rem 1rem;
      }
      div.shiny-input-container:has(#name) {
        width: 100%;
        max-width: 320px;
        margin-left: auto;
        margin-right: auto;
      }
      .mood-group {
        display: flex;
        justify-content: center;
        gap: 1.5rem;
        margin: 2rem 0;
      }
      .mood-group .shiny-options-group {
        display: flex;
        justify-content: center;
        gap: 1.5rem;
      }
      .mood-group .radio-inline {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        gap: 0.5rem;
        width: 180px;
        height: 180px;
        margin: 0;
        padding: 1rem;
        border: 3px solid #e8e8e8;
        border-radius: 20px;
        background: #fafafa;
        cursor: pointer;
        transition: transform 0.15s ease, border-color 0.15s ease, box-shadow 0.15s ease;
      }
      .mood-group .radio-inline:hover {
        transform: translateY(-3px);
        border-color: #cfcfcf;
      }
      .mood-group .radio-inline:has(input:checked) {
        border-color: #2e7d32;
        background: #eaf7ea;
        box-shadow: 0 6px 18px rgba(46, 125, 50, 0.25);
      }
      .mood-group .radio-inline input[type='radio'] {
        position: absolute;
        opacity: 0;
        width: 0;
        height: 0;
      }
      .mood-emoji {
        display: block;
        font-size: 8rem;
        line-height: 1;
        opacity: 0.45;
        transition: opacity 0.15s ease;
      }
      .mood-text {
        display: block;
        margin-top: 0.5rem;
        font-size: 2rem;
        font-weight: 600;
        color: #444;
        opacity: 0.45;
        transition: opacity 0.15s ease;
      }
      .mood-group .radio-inline:has(input:checked) .mood-emoji,
      .mood-group .radio-inline:has(input:checked) .mood-text {
        opacity: 1;
      }
      #go {
        display: block;
        width: calc(180px * 2 + 1.5rem);
        margin: 0 auto;
        font-size: 1.8rem;
        font-weight: 600;
        padding: 0.9rem;
        background-color: #023a65;
        border-color: #023a65;
      }
      #go:hover,
      #go:focus,
      #go:active {
        background-color: #012744;
        border-color: #012744;
      }
      #result {
        margin-top: 2rem;
        min-height: 3rem;
      }
      .result-row {
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 0.75rem;
        font-size: 1.6rem;
      }
      .copy-btn {
        flex: none;
        border: none;
        background: transparent;
        color: #555;
        font-size: 1.5rem;
        line-height: 1;
        cursor: pointer;
        padding: 0.25rem 0.5rem;
        border-radius: 8px;
        transition: background 0.15s ease, color 0.15s ease;
      }
      .copy-btn:hover {
        background: #f0ead8;
        color: #222;
      }
      .github-link {
        position: fixed;
        right: 1.5rem;
        bottom: 1.5rem;
        display: flex;
        align-items: center;
        gap: 0.5rem;
        color: #555;
        font-size: 1.8rem;
        text-decoration: none;
        transition: color 0.15s ease;
      }
      .github-link:hover,
      .github-link:focus {
        color: #222;
        text-decoration: none;
      }
    "
    ))
  ),

  tags$a(
    class = "github-link",
    href = "https://github.com/gayol-openrxiv/compliment",
    target = "_blank",
    rel = "noopener noreferrer",
    title = "View source on GitHub",
    icon("github")
  ),

  div(
    class = "compliment-card",
    div(class = "compliment-title", "Compliment Generator"),
    div(
      class = "compliment-subtitle",
      "This compliment generator should help you find the right words for any occassion. No more remaining silent when you don't have anything nice to say!"
    ),

    tags$p(tags$strong("Who is this addressed to?")),

    textInput("name", NULL, placeholder = "Name (optional)"),

    tags$p(tags$strong("How are you feeling today?")),
    div(
      class = "mood-group",
      radioButtons(
        "mood",
        NULL,
        choiceNames = list(
          tagList(
            tags$span(class = "mood-emoji", "\U0001F490"),
            tags$span(class = "mood-text", "Nice")
          ),
          tagList(
            tags$span(class = "mood-emoji", "\U0001F52A"),
            tags$span(class = "mood-text", "Passive-aggressive")
          )
        ),
        choiceValues = list("kind", "stab"),
        selected = "kind",
        inline = TRUE
      )
    ),

    actionButton("go", "Get compliment", class = "btn-primary btn-lg"),

    uiOutput("result")
  )
)

server <- function(input, output, session) {
  observeEvent(input$go, {
    name <- trimws(input$name)
    if (identical(name, "")) {
      name <- NULL
    }

    msg <- compliment(name = name, mood = input$mood)

    output$result <- renderUI({
      tags$div(
        class = "result-row",
        tags$span(id = "result-text", msg),
        tags$button(
          type = "button",
          class = "copy-btn",
          title = "Copy to clipboard",
          onclick = "
            var btn = this;
            var iconCopy = '<i class=\"far fa-copy\" role=\"presentation\" aria-label=\"copy icon\"></i>';
            var iconCheck = '<i class=\"fas fa-check\" role=\"presentation\" aria-label=\"check icon\"></i>';
            var iconWarn = '<i class=\"fas fa-triangle-exclamation\" role=\"presentation\" aria-label=\"triangle-exclamation icon\"></i>';
            navigator.clipboard.writeText(document.getElementById('result-text').innerText)
              .then(function() { btn.innerHTML = iconCheck; })
              .catch(function() { btn.innerHTML = iconWarn; })
              .finally(function() { setTimeout(function() { btn.innerHTML = iconCopy; }, 1500); });
          ",
          icon("copy")
        )
      )
    })
  })
}

shinyApp(ui, server)
