from urllib import response

import pandas as pd
import gspread
import boto3
import os
from botocore.exceptions import ClientError
from dotenv import load_dotenv
import pyarrow
from datetime import datetime
import io

load_dotenv()

bucket = os.getenv("S3_BUCKET_NAME")
region = os.getenv("AWS_DEFAULT_REGION")
source_bucket = os.getenv("SOURCE_BUCKET_NAME")

s3_connection = boto3.client("s3", region_name=region)

def extract_from_s3(source_bucket):

    tables = {}

    source_objects = {
        "app_events": "cdebite/app_events/",
        "driver_gps_pings": "cdebite/driver_gps_pings/"
    }

    paginator = s3_connection.get_paginator("list_objects_v2")

    for table_name, prefix in source_objects.items():

        try:
            tables[table_name] = []

            for page in paginator.paginate(Bucket=source_bucket, Prefix=prefix):
                for obj in page.get("Contents", []):
                    file_key = obj["Key"]

                    if not file_key.endswith(".parquet"):
                        continue

                    response = s3_connection.get_object(Bucket=source_bucket, Key=file_key)
                    df = pd.read_parquet(io.BytesIO(response["Body"].read()), engine="pyarrow")

                    # Preserve the original file path
                    tables[table_name].append({"df": df, "file_key": file_key, "prefix": prefix})
                    print(f"Extracted: {file_key}")

        except ClientError as e:
            print(f"Extraction failed for {table_name}: {e}")
            raise

    return tables




def upload_to_s3(tables, bucket):

    load_time = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    for table_name, files in tables.items():
        for file in files:
            df = file["df"]

            # Add load time metadata
            df["load_time"] = load_time

            # Create in-memory Parquet file
            parquet_buffer = io.BytesIO()

            df.to_parquet(parquet_buffer, index=False, engine="pyarrow")
            parquet_buffer.seek(0)

            # Preserve original partition structure
            relative_key = file["file_key"][len(file["prefix"]):]

            object_name = (f"raw_data/events_streams/{table_name}/{relative_key}")

            try:
                s3_connection.upload_fileobj(parquet_buffer, bucket, object_name)
                print(f"{object_name} uploaded successfully.")

            except ClientError as e:
                print(f"Upload failed for {object_name}: {e}")
                raise

            finally:
                parquet_buffer.close()



# Execute extraction and upload
tables = extract_from_s3(source_bucket)

upload_to_s3(tables, bucket)