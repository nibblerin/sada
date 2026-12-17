from datetime import timedelta

import pendulum
from airflow.providers.airbyte.operators.airbyte import AirbyteTriggerSyncOperator
from airflow.sdk import dag

AIRBYTE_CONN_ID = "airbyte_local"


@dag(
    dag_id="extract_pagila_sakila_to_snowflake",
    start_date=pendulum.datetime(2026, 12, 17, tz="UTC"),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    default_args={
        "owner": "data_engineer",
        "retries": 2,
        "retry_delay": timedelta(minutes=2),
    },
    tags=["airbyte", "snowflake", "pagila", "sakila"],
)
def extract_pagila_sakila_dag():
    # Connection UUIDs come from Airflow Variables 
    sync_pagila = AirbyteTriggerSyncOperator(
            task_id="sync_pagila_postgres",
            airbyte_conn_id=AIRBYTE_CONN_ID,
            connection_id="{{ var.value.airbyte_pagila_connection_id }}",
            deferrable=True,
            execution_timeout=timedelta(hours=1),
        )

    sync_sakila = AirbyteTriggerSyncOperator(
            task_id="sync_sakila_mysql",
            airbyte_conn_id=AIRBYTE_CONN_ID,
            connection_id="{{ var.value.airbyte_sakila_connection_id }}",
            deferrable=True,
            execution_timeout=timedelta(hours=1),
        )
    sync_pagila >> sync_sakila


extract_pagila_sakila_dag()