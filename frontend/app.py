import os
import requests

from flask import Flask, render_template, request, redirect

app = Flask(__name__)

API_URL = os.getenv("API_URL", "http://127.0.0.1:8000")


@app.get("/")
def index():
    try:
        response = requests.get(f"{API_URL}/assets", timeout=5)
        response.raise_for_status()

        assets = response.json()

        return render_template("index.html", assets=assets)

    except requests.RequestException:
        return render_template(
            "index.html",
            assets=[],
            error="Backend is unavailable"
        ), 503


@app.post("/add")
def add_asset():
    asset = {
        "name": request.form["name"],
        "category": request.form["category"],
        "status": request.form["status"]
    }

    try:
        response = requests.post(
            f"{API_URL}/assets",
            json=asset,
            timeout=5
        )

        response.raise_for_status()

    except requests.RequestException:
        return "Unable to create asset", 502

    return redirect("/")


@app.get("/health")
def health():
    return {"status": "healthy"}


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000)