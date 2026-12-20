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
filename= os.getenv("GOOGLE_SERVICE_ACCOUNT_FILE")

spreadsheet_names = ["support_refunds_disputes", "restuarant_commission_contracts",
                     "marketing_campaigns_promos", "courier_shifts_incentives",]

gc = gspread.service_account(filename)
tables = {}

for spreadsheet_name in spreadsheet_names:
    spreadsheet = gc.open(spreadsheet_name)
    worksheet = spreadsheet.sheet1
    tables[spreadsheet_name] = pd.DataFrame(worksheet.get_all_records())

def upload_to_s3(tables, bucket):
    s3_connection = boto3.client("s3",region_name=region)
    
    load_time = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    for table_name, df in tables.items():

        df["load_time"] = load_time

        # Create an in-memory Parquet file
        parquet_buffer = io.BytesIO()

        df.to_parquet(parquet_buffer,index=False,engine="pyarrow")
        parquet_buffer.seek(0)

        object_name = f"raw_data/google_sheets/{table_name}.parquet"

        try:
            s3_connection.upload_fileobj(parquet_buffer, bucket, object_name)
            print(f"{table_name} uploaded successfully.")

        except ClientError as e:
            print(f"Upload failed for {table_name}: {e}")

        finally:
            parquet_buffer.close()

upload_to_s3(tables, bucket)