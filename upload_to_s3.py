
import os
import csv
import boto3
import mysql.connector
from botocore.exceptions import ClientError, BotoCoreError

# ==========================================
# 1. AWS CONFIGURATION
# ==========================================

BUCKET_NAME = "meditek-snowflake-project"
REGION = "ap-south-1"

# Uses AWS CLI configured credentials automatically
# No Access Key or Secret Key stored in this code


# ==========================================
# 2. MYSQL CONFIGURATION
# ==========================================

MYSQL_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": os.getenv("MYSQL_PASSWORD"),
    "database": "MEDITEK_DB"
}


# ==========================================
# 3. LOCAL EXPORT FOLDER
# ==========================================

EXPORT_FOLDER = "exports"

os.makedirs(EXPORT_FOLDER, exist_ok=True)


# ==========================================
# 4. TABLES TO EXPORT
# ==========================================

TABLES = [
    "departments",
    "doctors",
    "patients_2026-11-01",
    "patients_2026-11-02",
    "patients_2026-11-03"
]


# ==========================================
# 5. CONNECT TO MYSQL
# ==========================================

def connect_mysql():

    try:
        connection = mysql.connector.connect(**MYSQL_CONFIG)

        if connection.is_connected():
            print("\nMySQL Connected Successfully!")
            return connection

    except mysql.connector.Error as error:
        print("\nMySQL Connection Error:", error)

    return None


# ==========================================
# 6. EXPORT MYSQL TABLE TO CSV
# ==========================================

def export_table_to_csv(connection, table_name):

    cursor = connection.cursor()

    try:
        cursor.execute(f"SELECT * FROM `{table_name}`")

        columns = [column[0] for column in cursor.description]

        file_path = os.path.join(
            EXPORT_FOLDER,
            f"{table_name}.csv"
        )

        with open(file_path, "w", newline="", encoding="utf-8") as file:

            writer = csv.writer(file)

            writer.writerow(columns)

            rows = cursor.fetchall()
            writer.writerows(rows)

        print(f"\nExported: {table_name}.csv")
        print(f"Total Rows: {len(rows)}")

        return file_path

    except mysql.connector.Error as error:
        print(f"Export Error ({table_name}):", error)
        return None

    finally:
        cursor.close()


# ==========================================
# 7. CHECK AWS AUTHENTICATION
# ==========================================

def check_aws_identity():

    try:
        sts = boto3.client(
            "sts",
            region_name=REGION
        )

        identity = sts.get_caller_identity()

        print("\nAWS Authentication Successful!")
        print("AWS Account:", identity["Account"])
        print("IAM User:", identity["Arn"])

        return True

    except (ClientError, BotoCoreError) as error:
        print("\nAWS Authentication Failed:", error)
        return False


# ==========================================
# 8. CONNECT TO AWS S3
# ==========================================

def connect_s3():

    try:
        s3 = boto3.client(
            "s3",
            region_name=REGION
        )

        s3.head_bucket(Bucket=BUCKET_NAME)

        print("\nS3 Bucket Connected Successfully!")
        print("Bucket:", BUCKET_NAME)

        return s3

    except (ClientError, BotoCoreError) as error:
        print("\nS3 Connection Error:", error)
        return None


# ==========================================
# 9. UPLOAD CSV FILE TO S3
# ==========================================

def upload_to_s3(s3, file_path):

    file_name = os.path.basename(file_path)

    s3_key = f"csv/{file_name}"

    try:
        s3.upload_file(
            file_path,
            BUCKET_NAME,
            s3_key
        )

        print("\nUploaded Successfully!")
        print(f"s3://{BUCKET_NAME}/{s3_key}")

        return True

    except (ClientError, BotoCoreError) as error:
        print(f"\nUpload Failed: {file_name}")
        print(error)

        return False


# ==========================================
# 10. MAIN FUNCTION
# ==========================================

def main():

    print("\n================================")
    print("MEDITEK DATA EXPORT PROJECT")
    print("================================")

    # STEP 1: Check AWS credentials

    if not check_aws_identity():
        print("Check AWS credentials first.")
        return

    # STEP 2: Connect to MySQL

    connection = connect_mysql()

    if connection is None:
        return

    exported_files = []

    try:

        # STEP 3: Export all five tables

        print("\n========== CSV EXPORT ==========")

        for table in TABLES:

            file_path = export_table_to_csv(
                connection,
                table
            )

            if file_path:
                exported_files.append(file_path)

    finally:
        connection.close()
        print("\nMySQL Connection Closed.")

    # STEP 4: Verify all five exports

    if len(exported_files) != len(TABLES):
        print("\nExport incomplete. Check failed tables.")
        return

    # STEP 5: Connect to S3

    s3 = connect_s3()

    if s3 is None:
        return

    # STEP 6: Upload all CSV files

    print("\n========== S3 UPLOAD ==========")

    successful_uploads = 0

    for file_path in exported_files:

        if upload_to_s3(s3, file_path):
            successful_uploads += 1

    # STEP 7: Final result

    print("\n================================")
    print("MEDITEK PROJECT SUMMARY")
    print("================================")

    print("Total Tables:", len(TABLES))
    print("CSV Files Exported:", len(exported_files))
    print("Files Uploaded:", successful_uploads)

    print("S3 Bucket:", BUCKET_NAME)

    if successful_uploads == len(TABLES):
        print("\nALL FIVE FILES UPLOADED SUCCESSFULLY!")
    else:
        print("\nSOME FILES FAILED TO UPLOAD.")

    print("\nPROCESS COMPLETED!")


# ==========================================
# 11. PROGRAM START
# ==========================================

if __name__ == "__main__":
    main()
