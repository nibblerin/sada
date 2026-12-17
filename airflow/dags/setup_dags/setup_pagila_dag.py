import logging
import os
from pathlib import Path
import pendulum
from airflow.sdk import dag, task
from airflow.providers.postgres.hooks.postgres import PostgresHook
from setup_dags.utils.db_setup_helpers import run_sql_file, assert_table_not_empty

logger = logging.getLogger(__name__)

PAGILA_CONN_ID = os.getenv("PAGILA_CONN_ID", "pagila_postgres")
PAGILA_SQL_DIR = Path(os.getenv("PAGILA_SQL_DIR", "/opt/airflow/sql/pagila"))


@dag(
    dag_id="setup_pagila_db",
    start_date=pendulum.datetime(2026, 1, 1, tz="UTC"),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    tags=["setup", "postgres", "pagila"],
)
def setup_pagila_pipeline():

    @task.sql(conn_id=PAGILA_CONN_ID, split_statements=True)
    def drop_and_recreate_schema() -> str:
        return """
            DROP SCHEMA IF EXISTS public CASCADE;
            CREATE SCHEMA public;
            GRANT ALL ON SCHEMA public TO public;
        """

    @task
    def create_pagila_schema() -> None:
        run_sql_file(
            PostgresHook(postgres_conn_id=PAGILA_CONN_ID),
            PAGILA_SQL_DIR / "pagila-schema.sql",
        )

    @task
    def load_pagila_data() -> None:
        run_sql_file(
            PostgresHook(postgres_conn_id=PAGILA_CONN_ID),
            PAGILA_SQL_DIR / "pagila-insert-data.sql",
        )

    @task
    def verify_pagila_tables() -> None:
        assert_table_not_empty(PostgresHook(postgres_conn_id=PAGILA_CONN_ID), "public")
        logger.info("Pagila setup completed successfully.")

    drop_and_recreate_schema() >> create_pagila_schema() >> load_pagila_data() >> verify_pagila_tables()


setup_pagila_pipeline()
