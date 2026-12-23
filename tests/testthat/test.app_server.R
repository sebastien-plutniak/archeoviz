run_archeoviz_server <- function(df, reverse.square.names, expr) {
  old_opts <- shiny::shinyOptions()
  on.exit({
    added <- setdiff(names(shiny::shinyOptions()), names(old_opts))
    if (length(added) > 0) {
      do.call(shiny::shinyOptions, stats::setNames(vector("list", length(added)), added))
    }
    if (length(old_opts) > 0) {
      do.call(shiny::shinyOptions, old_opts)
    }
  }, add = TRUE)

  app <- archeoViz(objects.df = df, reverse.square.names = reverse.square.names)
  sess <- shiny::MockShinySession$new()
  sess$options <- shiny::shinyOptions()

  suppressMessages(
    do.call(shiny::testServer, list(app = app, expr = expr, session = sess))
  )
}

test_that("axis.labels handles reverse.square.names when y labels cannot be displayed", {
  df <- data.frame(
    id = 1:3,
    square_x = c("1", "2", "3"),
    square_y = c("B", "B", "C"),
    xmin = c(50, 150, 250),
    ymin = c(50, 150, 250),
    zmin = c(10, 20, 30),
    layer = c("L1", "L1", "L2"),
    object_type = c("flint", "bone", "flint")
  )

  run_archeoviz_server(df, "y", quote({
    labels <- axis.labels()
    expect_equal(labels$xaxis$labels, c("1", "2", "3"))
    expect_null(labels$yaxis$labels)
    expect_no_error(ggplot2::ggplot_build(site.map()))
  }))
})

test_that("axis.labels handles reverse.square.names when x labels cannot be displayed", {
  df <- data.frame(
    id = 1:3,
    square_x = c("1", "1", "2"),
    square_y = c("A", "B", "C"),
    xmin = c(50, 150, 250),
    ymin = c(50, 150, 250),
    zmin = c(10, 20, 30),
    layer = c("L1", "L1", "L2"),
    object_type = c("flint", "bone", "flint")
  )

  run_archeoviz_server(df, "x", quote({
    labels <- axis.labels()
    expect_null(labels$xaxis$labels)
    expect_equal(labels$yaxis$labels, c("A", "B", "C"))
    expect_no_error(ggplot2::ggplot_build(site.map()))
  }))

  run_archeoviz_server(df, "y", quote({
    labels <- axis.labels()
    expect_null(labels$xaxis$labels)
    expect_equal(as.character(labels$yaxis$labels), c("C", "B", "A"))
    expect_no_error(ggplot2::ggplot_build(site.map()))
  }))
})
