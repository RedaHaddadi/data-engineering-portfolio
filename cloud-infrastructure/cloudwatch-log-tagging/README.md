# Fixing Missing Tags on CloudWatch Log Groups

## Problem

AWS Lambda functions auto-create their CloudWatch log groups on first invocation. These auto-created log groups bypass Terraform and don't inherit the provider's `default_tags` — making them invisible to cost tracking, compliance audits, and tag-based IAM policies.

## Solution

1. **Declare log groups explicitly in Terraform** with standardized retention (365 days) so they inherit `default_tags`.
2. **Import pre-existing log groups** into Terraform state using `import` blocks, rather than deleting and recreating them.
3. **Add `depends_on`** from each Lambda module to its log group, ensuring Terraform creates the log group _before_ the Lambda runs.

## Tech Stack

Terraform, AWS CloudWatch, AWS Lambda
