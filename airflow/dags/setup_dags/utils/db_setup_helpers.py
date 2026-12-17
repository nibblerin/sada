from contextlib import closing
from pathlib import Path
from airflow.providers.common.sql.hooks.sql import DbApiHook


def run_sql_file(hook: DbApiHook, file_path: Path, supports_delimiter: bool = False) -> None:
    """Executes a SQL file inside a single transaction with safe resource cleanup."""
    with closing(hook.get_conn()) as conn, closing(conn.cursor()) as cursor:
        try:
            if not supports_delimiter:
                cursor.execute(file_path.read_text(encoding="utf-8"))
            else:
                delimiter = ";"
                statement: list[str] = []

                with file_path.open("r", encoding="utf-8") as f:
                    for line in f:
                        stripped = line.strip()
                        if not stripped or stripped.startswith("--"):
                            continue
                        if stripped.upper().startswith("DELIMITER "):
                            delimiter = stripped.split()[1]
                            continue

                        statement.append(line)
                        if stripped.endswith(delimiter):
                            sql = "".join(statement).strip()[: -len(delimiter)].strip()
                            if sql:
                                cursor.execute(sql)
                            statement = []

                if statement:
                    sql = "".join(statement).strip()
                    if sql.endswith(delimiter):
                        sql = sql[: -len(delimiter)].strip()
                    if sql:
                        cursor.execute(sql)

            conn.commit()
        except Exception:
            conn.rollback()
            raise


def assert_table_not_empty(hook: DbApiHook, schema: str, table: str = "film") -> None:
    """Asserts that the target table contains at least one row."""
    row = hook.get_first(f"SELECT EXISTS (SELECT 1 FROM {schema}.{table});")
    if not row or not row[0]:
        raise ValueError(f"Validation failed: table '{schema}.{table}' is empty.")
