import logging
import os
from pathlib import Path
import pendulum
from airflow.sdk import dag, task
from airflow.providers.mysql.hooks.mysql import MySqlHook
from setup_dags.utils.db_setup_helpers import run_sql_file, assert_table_not_empty

logger = logging.getLogger(__name__)

SAKILA_CONN_ID = os.getenv("SAKILA_CONN_ID", "sakila_mysql")
SAKILA_SQL_DIR = Path(os.getenv("SAKILA_SQL_DIR", "/opt/airflow/sql/sakila"))


@dag(
    dag_id="setup_sakila_db",
    start_date=pendulum.datetime(2026, 1, 1, tz="UTC"),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    tags=["setup", "mysql", "sakila"],
)
def setup_sakila_pipeline():

    @task
    def create_sakila_schema() -> None:
        # sakila-schema.sql already executes DROP SCHEMA IF EXISTS sakila; CREATE SCHEMA sakila;
        run_sql_file(
            MySqlHook(mysql_conn_id=SAKILA_CONN_ID),
            SAKILA_SQL_DIR / "sakila-schema.sql",
            supports_delimiter=True,
        )

    @task
    def load_sakila_data() -> None:
        run_sql_file(
            MySqlHook(mysql_conn_id=SAKILA_CONN_ID),
            SAKILA_SQL_DIR / "sakila-data.sql",
            supports_delimiter=True,
        )

    @task
    def verify_sakila_tables() -> None:
        assert_table_not_empty(MySqlHook(mysql_conn_id=SAKILA_CONN_ID), "sakila")
        logger.info("Sakila setup completed successfully.")

    create_sakila_schema() >> load_sakila_data() >> verify_sakila_tables()


setup_sakila_pipeline()
