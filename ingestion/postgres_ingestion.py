import pandas as pd
import gspread
import psycopg2
import boto3
import os
from botocore.exceptions import ClientError
from dotenv import load_dotenv
import pyarrow
from datetime import datetime
import io


load_dotenv()

username = os.getenv("POSTGRES_USERNAME")
password = os.getenv("POSTGRES_PASSWORD")
host = os.getenv("POSTGRES_HOST")
database_name = os.getenv("POSTGRES_DBNAME")
bucket = os.getenv("S3_BUCKET_NAME")
region = os.getenv("AWS_DEFAULT_REGION")

# define functions to extract data from postgres database and load imto s3 bucket

def get_postgres_connection():
    try:
        conn = psycopg2.connect(dbname=database_name,user=username,
                                    password=password,host=host,port=5432,)
        return conn
    except psycopg2.Error as e:
            print(f"Connection failed: {e}")
            return None


def extract_postgres_table(conn):
    """Read the tables from the postgres database and return as a pandas dataframe"""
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

    return tables

def upload_to_s3(tables, bucket):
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

def main():
    conn = get_postgres_connection()

    if conn is None:
        print("Could not connect to PostgreSQL.")
        return
    print("Connection to PostgreSQL established successfully.")

    try:
        tables = extract_postgres_table(conn)
        upload_to_s3(tables, bucket)
        print("ETL pipeline completed successfully.")

    finally:
        conn.close()
        print("PostgreSQL connection closed.")


if __name__ == "__main__":
    main()