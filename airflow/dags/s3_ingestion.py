from datetime import timedelta
from airflow import DAG
from airflow.sdk import DAG
from pendulum import DateTime
from airflow.providers.standard.operators.python import PythonOperator
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from include.s3_ingestion_utils import postgres_s3_extraction, events_s3_extraction, googlesheets_extraction


default_args = {
    'owner': 'cdebite_data_team',
    'retries': 1,
    'retry_delay': timedelta(minutes=5)
}


with DAG(
    dag_id="data_ingestion_dag",
    start_date=DateTime(2026, 12, 18),
    schedule=None
):
    postgres_s3_ingestion_task = PythonOperator(
        task_id="data_ingestion_task",
        python_callable=postgres_s3_extraction
    )

    events_s3_ingestion_task = PythonOperator(
        task_id="events_s3_ingestion_task",
        python_callable=events_s3_extraction
    )

    googlesheets_s3_ingestion_task = PythonOperator(
        task_id="googlesheets_s3_ingestion_task",
        python_callable=googlesheets_extraction
    )

    s3_to_snowflake_ingestion_task = SQLExecuteQueryOperator(
        task_id="s3_to_snowflake_ingestion_task",
        sql="sql/s3_sf.sql",
        conn_id="snowflake_conn"
    )

    postgres_s3_ingestion_task >> events_s3_ingestion_task >> googlesheets_s3_ingestion_task >> s3_to_snowflake_ingestion_task