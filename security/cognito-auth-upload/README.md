# Securing File Upload API with Cognito Authorizer

## Problem

A file upload Lambda accepted the user's email as a **query string parameter** to track who uploaded each file. Any authenticated user could spoof another user's identity by changing the `email` param in the URL.

## Solution

Replaced the query param with server-side identity extraction via **API Gateway Cognito Authorizer**. The authorizer validates the JWT signature against the Cognito User Pool before the Lambda runs, then injects verified claims into the event context:

```python
# Before (insecure): email = event["queryStringParameters"]["email"]
# After  (secure):
email = event["requestContext"]["authorizer"]["claims"]["email"]
```

Changes across 3 layers:
- **Terraform**: removed `email` from required query string parameters
- **Lambda**: reads email from pre-validated authorizer claims
- **Frontend**: stopped sending email in the URL; token is sent via `Authorization` header as before

## Tech Stack

Python, AWS Lambda, AWS API Gateway (Cognito Authorizer), Terraform, React + TypeScript

## Structure

```
├── backend/handler.py          # Lambda with secure email extraction
├── backend/sample_event.json   # Test event with Cognito authorizer claims
├── terraform/api_gateway.tf    # API Gateway + Cognito Authorizer config
├── frontend/FileUpload.tsx     # React upload component
└── docs/before_after.py        # Side-by-side vulnerability comparison
```
