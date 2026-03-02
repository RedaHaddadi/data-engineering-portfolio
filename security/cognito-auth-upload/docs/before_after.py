"""
Side-by-side comparison of the security fix.
This file is for documentation purposes only — not executable.
"""


# ============================================================
# BEFORE (Vulnerable): email passed as query string parameter
# ============================================================
#
# Frontend sent:
#   POST /upload?filename=data.csv&country=US&email=user@company.com
#
# Lambda read it directly from the URL:

def handler_BEFORE(event, _):
    email = event["queryStringParameters"]["email"]  # INSECURE: spoofable
    # ... any authenticated user could set email=someone.else@company.com


# ============================================================
# ITERATION 1: Manual JWT decoding in Lambda
# ============================================================
#
# Removed email from query params, decoded the Bearer token manually.
# Better, but doesn't verify the token's cryptographic signature.

import base64
import json

def extract_email_from_token(event):
    auth_header = event["headers"].get("Authorization", "")
    if not auth_header.startswith("Bearer "):
        return None

    token = auth_header.split(" ")[1]
    payload_b64 = token.split(".")[1]

    padding = 4 - len(payload_b64) % 4
    if padding != 4:
        payload_b64 += "=" * padding

    payload = json.loads(base64.b64decode(payload_b64))
    return payload.get("email")
    # RISK: a crafted JWT with a fake payload would pass this check


# ============================================================
# AFTER (Secure): API Gateway Cognito Authorizer
# ============================================================
#
# API Gateway validates the JWT signature against the Cognito
# User Pool BEFORE the Lambda is invoked. Validated claims are
# injected into the event context — no manual decoding needed.

def handler_AFTER(event, _):
    email = event["requestContext"]["authorizer"]["claims"]["email"]  # SECURE
    # Token was already verified by API Gateway — cannot be spoofed
