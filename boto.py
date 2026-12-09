
from ftplib import FTP
import boto3
from botocore.exceptions import ClientError
from io import BytesIO

# ftp configuration
ftp_host = "127.0.0.1"
ftp_port = 2121
ftp_user = "anonymous"
ftp_password = ""

# s3 configuration
s3_bucket = "meditek-snowflake-project"
s3_region = "ap-south-1"
s3_prefix = "parquet/"

# create s3 client
s3 = boto3.client("s3", region_name=s3_region)

# connect to ftp
ftp = FTP()
ftp.connect(ftp_host, ftp_port, timeout=30)
ftp.login(ftp_user, ftp_password)

print("ftp connected successfully")

# get all files from ftp
files = ftp.nlst()

# upload files to s3
for filename in files:

    if filename in [".", ".."]:
        continue

    print(f"downloading: {filename}")

    buffer = BytesIO()
    ftp.retrbinary(f"RETR {filename}", buffer.write)
    buffer.seek(0)

    s3_key = s3_prefix + filename

    try:
        s3.upload_fileobj(
            buffer,
            s3_bucket,
            s3_key
        )

        print(f"uploaded successfully: {s3_key}")

    except ClientError as error:
        print(f"upload failed: {filename}")
        print(error)

ftp.quit()

print("ftp to s3 transfer completed")
