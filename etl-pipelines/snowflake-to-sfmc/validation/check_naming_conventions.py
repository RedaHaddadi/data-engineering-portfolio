"""
Validates that IICS Mapping Task names align with SFMC Data Extension
naming conventions: {ISO3}_{EventType}.

In practice this verification was done manually by cross-referencing
Snowflake stored procedure definitions with Data Extension metadata.
This script automates that check.
"""

COUNTRIES = ["USA", "DEU", "FRA", "BRA", "JPN", "GBR", "ITA", "ESP", "CAN", "AUS"]

EVENT_TYPES = [
    "Email_Open",
    "Email_Sent",
    "Email_Link_Click",
]

EXPECTED_DE_KEYS = {
    f"{country}_{event}" for country in COUNTRIES for event in EVENT_TYPES
}


def validate_mapping_tasks(mapping_task_configs: list[dict]) -> dict:
    """
    Validate a list of IICS mapping task configs against expected
    Data Extension naming conventions.

    Each config should have:
        - "task_name": name of the IICS mapping task
        - "target_de_key": target Data Extension key in SFMC
        - "source_table": source RSV table in Snowflake
    """
    errors = []
    covered = set()

    for config in mapping_task_configs:
        de_key = config["target_de_key"]
        covered.add(de_key)

        if de_key not in EXPECTED_DE_KEYS:
            errors.append(
                f"Unexpected DE key '{de_key}' in task '{config['task_name']}'. "
                f"Expected format: {{ISO3}}_{{EventType}}"
            )

        parts = de_key.split("_", 1)
        if len(parts) == 2:
            country, event = parts[0], parts[1]
            expected_source = f"rsv_engagement.{event.lower()}_{country.lower()}"
            if config["source_table"] != expected_source:
                errors.append(
                    f"Source mismatch for '{de_key}': "
                    f"expected '{expected_source}', got '{config['source_table']}'"
                )

    missing = EXPECTED_DE_KEYS - covered
    if missing:
        errors.append(f"Missing mapping tasks for: {sorted(missing)}")

    return {
        "valid": len(errors) == 0,
        "errors": errors,
        "coverage": f"{len(covered)}/{len(EXPECTED_DE_KEYS)}",
    }


if __name__ == "__main__":
    sample_configs = [
        {
            "task_name": "MT_Email_Open_USA",
            "target_de_key": "USA_Email_Open",
            "source_table": "rsv_engagement.email_open_usa",
        },
        {
            "task_name": "MT_Email_Sent_USA",
            "target_de_key": "USA_Email_Sent",
            "source_table": "rsv_engagement.email_sent_usa",
        },
        {
            "task_name": "MT_Email_Link_Click_DEU",
            "target_de_key": "DEU_Email_Link_Click",
            "source_table": "rsv_engagement.email_link_click_deu",
        },
    ]

    result = validate_mapping_tasks(sample_configs)
    print(f"Valid: {result['valid']}")
    print(f"Coverage: {result['coverage']}")
    for err in result["errors"]:
        print(f"  ERROR: {err}")
