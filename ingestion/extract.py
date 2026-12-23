import pandas as pd
import gspread
import boto3
import os
from botocore.exceptions import ClientError
from dotenv import load_dotenv
import psycopg2
import psycopg2
import pyarrow
from datetime import datetime
import io


# Load environment variables
load_dotenv()

username = os.getenv("POSTGRES_USERNAME")
password = os.getenv("POSTGRES_PASSWORD")
host = os.getenv("POSTGRES_HOST")
database_name = os.getenv("POSTGRES_DBNAME")
bucket = os.getenv("S3_BUCKET_NAME")
region = os.getenv("AWS_DEFAULT_REGION")
source_bucket = os.getenv("SOURCE_BUCKET_NAME")
filename= os.getenv("GOOGLE_SERVICE_ACCOUNT_FILE")

# set up S3 connection
s3_connection = boto3.client("s3", region_name=region)

def postgres_s3_extraction():
    try:
        conn = psycopg2.connect(dbname=database_name,user=username,
                                        password=password,host=host,port=5432,)
    except psycopg2.Error as e:
        print(f"Connection failed: {e}")
        return 
    
    try:
        query = """
                  SELECT table_schema, table_name
                  FROM information_schema.tables
                  WHERE table_type = 'BASE TABLE'
                  AND table_schema NOT IN ('information_schema', 'pg_catalog')
                  AND table_schema NOT LIKE 'pg_toast%'
              """
          
        table_list = pd.read_sql_query(query, conn)
        tables = {}
          
        for _, row in table_list.iterrows():
          
            schema = row["table_schema"]
            table = row["table_name"]
          
            query = f'SELECT * FROM "{schema}"."{table}"'
          
            df = pd.read_sql_query(query, conn)
          
            tables[table] = df
          
            print(f"Extracted {schema}.{table} successfully.")

        s3_connection = boto3.client("s3",region_name=region)
        
        load_time = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    
        for table_name, df in tables.items():
    
            df["load_time"] = load_time
    
            # Create an in-memory Parquet file
            parquet_buffer = io.BytesIO()
    
            df.to_parquet(parquet_buffer,index=False,engine="pyarrow")
            parquet_buffer.seek(0)
    
            object_name = f"raw_data/postgres/{table_name}.parquet"
    
            try:
                s3_connection.upload_fileobj(parquet_buffer, bucket, object_name)
                print(f"{table_name} uploaded successfully.")
    
            except ClientError as e:
                print(f"Upload failed for {table_name}: {e}")
    
            finally:
                parquet_buffer.close()
        
    finally:
        if conn:
            conn.close()


def events_s3_extraction():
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


def googlesheets_extraction():
    spreadsheet_names = ["support_refunds_disputes", "restuarant_commission_contracts",
                     "marketing_campaigns_promos", "courier_shifts_incentives",]

    gc = gspread.service_account(filename)
    tables = {}

    for spreadsheet_name in spreadsheet_names:
        spreadsheet = gc.open(spreadsheet_name)
        worksheet = spreadsheet.sheet1
        tables[spreadsheet_name] = pd.DataFrame(worksheet.get_all_records())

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

postgres_s3_extraction()
events_s3_extraction()
googlesheets_extraction()