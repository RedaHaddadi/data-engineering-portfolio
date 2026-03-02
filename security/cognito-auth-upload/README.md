# Securing File Upload API with Cognito Authorizer

## Context

A file upload API allowed users to manually upload CSV data files to an S3 data lake through a web interface. The user's email was passed as a **query string parameter** to identify who uploaded each file — making it trivially spoofable by any authenticated user.

The goal was to securely extract the uploader's identity from the authentication token itself, making impersonation impossible.

## The Problem

```
# BEFORE: email passed as query param — any user could change it
POST /upload?filename=data.csv&country=US&email=someone.else@company.com
Authorization: Bearer <valid_token>
```

A malicious user could upload files under someone else's identity simply by changing the `email` parameter in the URL.

## Approach

### Iteration 1 — Manual JWT Decoding in Lambda

First attempt: decode the JWT token directly inside the Lambda function to extract the email from the token payload.

```python
def extract_email_from_token(event):
    auth_header = event["headers"].get("Authorization")
    token = auth_header.split(" ")[1]
    payload_b64 = token.split(".")[1]
    payload = json.loads(base64.b64decode(payload_b64))
    return payload.get("email")
```

**Problem**: This approach doesn't verify the token signature — it only decodes the payload. An attacker with a crafted JWT could still inject a fake email.

### Iteration 2 — API Gateway Cognito Authorizer (Final Solution)

Better approach: delegate token validation entirely to API Gateway's built-in Cognito User Pool Authorizer. When configured:

1. API Gateway **validates the JWT signature** against the Cognito User Pool before the Lambda even runs.
2. The validated claims (including `email`) are injected into `event.requestContext.authorizer.claims`.
3. The Lambda simply reads the pre-validated email — no decoding needed.

```python
email = event["requestContext"]["authorizer"]["claims"]["email"]
```

This is both simpler and more secure.

## Changes Made

| Layer | What Changed |
|-------|-------------|
| **Terraform** | Removed `email` from required query string parameters |
| **Lambda** | Replaced query param extraction with `requestContext.authorizer.claims` lookup |
| **Frontend** | Removed `email` from API URL; stopped fetching/storing email in component state |

## Tech Stack

- **Backend**: Python 3.12, AWS Lambda, Boto3
- **Frontend**: React + TypeScript
- **Auth**: AWS Cognito User Pools
- **API**: AWS API Gateway (REST) with Cognito Authorizer
- **IaC**: Terraform
- **Storage**: AWS S3

## What I Learned

- Query string parameters should **never** carry identity claims — always extract identity server-side from a validated token.
- API Gateway Cognito Authorizer is the cleanest solution for AWS-native auth: zero custom validation code, token verification handled at the infrastructure level.
- Iterating from a "quick fix" (manual decode) to the proper architectural solution (Cognito Authorizer) is a common and valuable pattern in production systems.

## Project Structure

```
cognito-auth-upload/
├── backend/
│   └── handler.py              # Lambda function with secure email extraction
├── terraform/
│   └── api_gateway.tf          # API Gateway + Cognito Authorizer config
├── frontend/
│   └── FileUpload.tsx          # React upload component
├── docs/
│   └── before_after.py         # Side-by-side comparison of the vulnerability fix
└── README.md
```

## How to Run

This project is a reference implementation. To deploy:

1. Create a Cognito User Pool with `email` as a required attribute
2. Configure the Terraform variables in `terraform/api_gateway.tf`
3. Deploy the Lambda and API Gateway via `terraform apply`
4. Point the frontend's `VITE_API_UPLOAD_URL` to the deployed API
