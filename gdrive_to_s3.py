
import gdown
import boto3

# Step 1: Google Drive File ID
file_id = "1Zi4wcvALu4c8VyM-zq2-SwK55d7lIsH2"

# Step 2: Download file from Google Drive
local_file = "visit-2026-11-04.json"

gdown.download(
    id=file_id,
    output=local_file,
    quiet=False
)

# Step 3: Connect to AWS S3
s3 = boto3.client("s3")

# Step 4: Bucket details
bucket_name = "meditek-snowflake-project"

# Step 5: Upload file into json folder
s3.upload_file(
    local_file,
    bucket_name,
    "json/visit-2026-11-04.json"
)

print("File uploaded successfully!")
print("S3 Location:", 
      "s3://meditek-snowflake-project/json/visit-2026-11-04.json")
