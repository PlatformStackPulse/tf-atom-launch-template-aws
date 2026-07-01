# Unit Tests for tf-atom-launch-template-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run a single run: terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# Assertions target plan-KNOWN values only (tf-label id, enabled flag,
# input pass-throughs). Computed attributes such as the launch template
# arn/id are unknown under a mock provider and are NOT asserted on.

mock_provider "aws" {}

variables {
  # tf-label context (drives module.this.id => "eg-test-thing")
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module inputs with valid sample values
  description   = "Unit-test launch template"
  image_id      = "ami-0123456789abcdef0"
  instance_type = "t3.micro"
}

# ---------------------------------------------------------------------------
# Test: module creates the launch template when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "enabled output should be true when the module is enabled"
  }

  assert {
    condition     = length(aws_launch_template.this) == 1
    error_message = "exactly one launch template should be planned when enabled"
  }

  assert {
    condition     = aws_launch_template.this[0].name == "eg-test-thing"
    error_message = "launch template name should equal the tf-label id 'eg-test-thing'"
  }
}

# ---------------------------------------------------------------------------
# Test: input pass-throughs land on the resource
# ---------------------------------------------------------------------------
run "passes_inputs_through" {
  command = plan

  assert {
    condition     = aws_launch_template.this[0].image_id == "ami-0123456789abcdef0"
    error_message = "image_id input should pass through to the launch template"
  }

  assert {
    condition     = aws_launch_template.this[0].instance_type == "t3.micro"
    error_message = "instance_type input should pass through to the launch template"
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_launch_template.this) == 0
    error_message = "no launch template should be planned when enabled = false"
  }

  assert {
    condition     = output.id == null
    error_message = "id output should be null when the module is disabled"
  }
}
