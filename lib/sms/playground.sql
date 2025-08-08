INSERT INTO
    "tokens" AS t0 (
        "id",
        "inserted_at",
        "updated_at",
        "subject",
        "created_at",
        "expires_at",
        "jti",
        "purpose"
    )
VALUES
    (
        '5131cb2e-9275-475d-b0d8-9901b6602a10',
        '2025-02-04 15:29:28.632478Z',
        '2025-02-04 15:29:28.632478Z',
        'user?id=google-oauth2%7C105890735627819852013',
        '2025-02-04 15:29:28.632458Z',
        '2025-02-18 15:29:28Z',
        '30gglslib6fejv92a40008u1',
        'user'
    ) ON CONFLICT ("id", "jti") DO
UPDATE
SET
    "subject" = EXCLUDED."subject",
    "expires_at" = EXCLUDED."expires_at",
    "purpose" = EXCLUDED."purpose",
    "updated_at" = COALESCE(
        EXCLUDED."updated_at",
        '2025-02-04 15:29:28.632560Z'
    ) RETURNING "updated_at",
    "inserted_at",
    "extra_data",
    "purpose",
    "expires_at",
    "subject",
    "jti",
    "id",
    "created_at";
