import os

from mssql_python import connect


def get_connection():
    server = os.environ["SQL_SERVER"]
    database = os.environ["SQL_DATABASE"]

    connection_string = (
        f"Server={server},1433;"
        f"Database={database};"
        "Authentication=ActiveDirectoryMSI;"
        "Encrypt=yes;"
        "TrustServerCertificate=no;"
    )

    return connect(connection_string)