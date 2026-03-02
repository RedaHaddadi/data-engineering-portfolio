import csv
import datetime
import os
import re

import boto3
from botocore.exceptions import ClientError

cognito_client = boto3.client("cognito-idp")
s3_client = boto3.client("s3")
bucket_name = os.environ.get("UPLOAD_BUCKET")
user_pool_id = os.environ.get("USER_POOL_ID")

CORS_HEADERS = {"Access-Control-Allow-Origin": "*"}


def handler(event, _):
    file_content = event["body"]
    file_name = event["queryStringParameters"]["filename"]
    country = event["queryStringParameters"]["country"]

    # Secure: email is extracted from the JWT token claims,
    # pre-validated by API Gateway's Cognito Authorizer
    email = event["requestContext"]["authorizer"]["claims"]["email"]

    new_file_name = _generate_file_name(file_name)
    file_key = f"UPLOAD/{country}/{new_file_name}"

    if not _validate_user_country_access(email, country):
        return {
            "statusCode": 401,
            "body": "Unauthorized email for the specified country.",
            "headers": CORS_HEADERS,
        }

    if not _validate_filename(file_name, country):
        return {
            "statusCode": 400,
            "body": "Invalid file name format.",
            "headers": CORS_HEADERS,
        }

    if not _validate_file_content(file_content):
        return {
            "statusCode": 400,
            "body": "Invalid file format or column names.",
            "headers": CORS_HEADERS,
        }

    if _file_already_exists(file_name, country):
        return {
            "statusCode": 400,
            "body": "File with the same original filename already exists.",
            "headers": CORS_HEADERS,
        }

    s3_client.put_object(
        Bucket=bucket_name,
        Key=file_key,
        Body=file_content,
        Metadata={"email": email, "original_filename": file_name},
    )

    return {
        "statusCode": 200,
        "body": "File uploaded successfully.",
        "headers": CORS_HEADERS,
    }


def _validate_user_country_access(email: str, country: str) -> bool:
    """Check if the user has upload permissions for the given country."""
    try:
        response = cognito_client.admin_get_user(
            UserPoolId=user_pool_id, Username=email
        )
        attrs = {a["Name"]: a["Value"] for a in response["UserAttributes"]}

        if attrs.get("custom:role") == "admin":
            return True

        user_countries = attrs.get("custom:country", "")
        return country in [c.strip() for c in user_countries.split(",")]
    except ClientError:
        return False


def _validate_filename(filename: str, country: str) -> bool:
    """Enforce naming convention: {country}_platform_upload_{ddmmyyyy}_{id}.csv"""
    pattern = rf"^{country.lower()}_platform_upload_[0-9]{{8}}_.*\.csv$"
    if not re.match(pattern, filename):
        return False

    date_str = filename.split("_")[3].split(".")[0]
    try:
        file_date = datetime.datetime.strptime(date_str, "%d%m%Y").date()
    except ValueError:
        return False

    return file_date == datetime.date.today()


def _validate_file_content(file_content: str) -> bool:
    """Validate CSV structure: pipe-delimited with required columns."""
    if not file_content:
        return False

    dialect = csv.Sniffer().sniff(file_content)
    if dialect.delimiter != "|":
        return False

    required_columns = {"record_id", "campaign_code", "country"}
    first_line = file_content.splitlines()[0]
    columns = set(next(csv.reader([first_line], delimiter=dialect.delimiter)))

    return required_columns.issubset(columns)


def _file_already_exists(file_name: str, country: str) -> bool:
    """Check S3 for duplicate uploads based on original_filename metadata."""
    response = s3_client.list_objects_v2(
        Bucket=bucket_name, Prefix=f"UPLOAD/{country}/"
    )
    for obj in response.get("Contents", []):
        metadata = s3_client.head_object(Bucket=bucket_name, Key=obj["Key"])[
            "Metadata"
        ]
        if metadata.get("original_filename") == file_name:
            return True
    return False


def _generate_file_name(file_name: str) -> str:
    """Generate a timestamped filename for S3 storage."""
    timestamp = datetime.datetime.now().strftime("%Y%m%d%H%M%S")
    last_underscore = file_name.rfind("_")
    extension_idx = file_name.find(".csv")

    if last_underscore == -1 or extension_idx == -1:
        raise ValueError("Invalid file name format.")

    identifier = file_name[last_underscore + 1 : extension_idx]
    return f"ingest_{timestamp}_upload_{identifier}.csv"
