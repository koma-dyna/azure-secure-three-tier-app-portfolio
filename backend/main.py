from contextlib import closing

import os
import fastapi

from fastapi import HTTPException
from azure.monitor.opentelemetry import configure_azure_monitor

from pydantic import BaseModel

from database import get_connection


if os.getenv("APPLICATIONINSIGHTS_CONNECTION_STRING"):
    configure_azure_monitor()

app = fastapi.FastAPI(title="AlpenTech Asset Management")


class Asset(BaseModel):
    name: str
    category: str
    status: str


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/assets")
def get_assets():
    with closing(get_connection()) as conn:
        with closing(conn.cursor()) as cursor:
            cursor.execute("""
                SELECT id, name, category, status
                FROM dbo.assets
                ORDER BY id
            """)

            return [
                {
                    "id": row[0],
                    "name": row[1],
                    "category": row[2],
                    "status": row[3]
                }
                for row in cursor.fetchall()
            ]


@app.get("/assets/{asset_id}")
def get_asset(asset_id: int):
    with closing(get_connection()) as conn:
        with closing(conn.cursor()) as cursor:
            cursor.execute("""
                SELECT id, name, category, status
                FROM dbo.assets
                WHERE id = ?
            """, (asset_id,))

            row = cursor.fetchone()

            if row is None:
                raise HTTPException(
                    status_code=404,
                    detail="Asset not found"
                )

            return {
                "id": row[0],
                "name": row[1],
                "category": row[2],
                "status": row[3]
            }


@app.post("/assets", status_code=201)
def create_asset(asset: Asset):
    with closing(get_connection()) as conn:
        with closing(conn.cursor()) as cursor:
            cursor.execute("""
                INSERT INTO dbo.assets (name, category, status)
                OUTPUT INSERTED.id
                VALUES (?, ?, ?)
            """, (asset.name, asset.category, asset.status))

            asset_id = cursor.fetchone()[0]
            conn.commit()

            return {
                "id": asset_id,
                **asset.model_dump()
            }


@app.get("/ready")
def readiness():
    try:
        with closing(get_connection()) as conn:
            with closing(conn.cursor()) as cursor:
                cursor.execute("SELECT 1")
                cursor.fetchone()

        return {
            "status": "ready",
            "database": "connected"
        }

    except Exception:
        raise HTTPException(
            status_code=503,
            detail="Database unavailable"
        )