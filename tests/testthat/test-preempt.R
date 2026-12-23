context("Preempts")

test_that("preempts work", {
  r <- pr(test_path("files/preempt.R"))
  expect_equal(length(r$endpoints), 3)

  expect_length(r$endpoints[["testFun"]], 1)
  expect_length(r$endpoints[["testFun2"]], 1)
  expect_length(r$endpoints[["testFun3"]], 1)
})

test_that("Redundant preempts fail", {
  expect_error(pr(test_path("files/preempt-redundant.R")), regexp="Multiple @preempts")
})

test_that("Empty preempts fail", {
  expect_error(pr(test_path("files/preempt-empty.R")), regexp="No @preempt specified")
})

test_that("Non-existant preempts fail", {
  expect_error(pr(test_path("files/preempt-nonexistent.R")), regexp="The given @preempt")
})

test_that("Invalid preempt argument types fail with informative error", {
  expect_preempt_type_error <- function(expr) {
    expect_error(expr, regexp = "must be a non-empty character string")
  }

  expect_preempt_type_error(
    pr() %>% pr_get("/hi", function() "hello world", preempt = function(req, res) {})
  )
  expect_preempt_type_error(
    pr() %>% pr_handle("GET", "/hi", function() "hello world", preempt = 123)
  )
  expect_preempt_type_error(
    pr() %>% pr_get("/hi", function() "hello world", preempt = c("a", "b"))
  )
  expect_preempt_type_error(
    pr() %>% pr_get("/hi", function() "hello world", preempt = character(0))
  )
  expect_preempt_type_error(
    pr() %>% pr_get("/hi", function() "hello world", preempt = NA_character_)
  )
  expect_preempt_type_error(
    pr() %>% pr_get("/hi", function() "hello world", preempt = "")
  )

  p <- pr() %>%
    pr_filter("auth", function(req) forward()) %>%
    pr_get("/hi", function() "hello", preempt = "auth")
  expect_length(p$endpoints[["auth"]], 1)

  expect_preempt_type_error(p$removeHandle("GET", "/hi", preempt = function() {}))
  expect_preempt_type_error(p$removeHandle("GET", "/hi", preempt = ""))
  expect_invisible(p$removeHandle("GET", "/hi", preempt = "auth"))
  expect_length(p$endpoints[["auth"]], 0)

  p_null <- pr() %>%
    pr_get("/hi", function() "hello", preempt = NULL)
  expect_length(p_null$endpoints[["__no-preempt__"]], 1)
})
