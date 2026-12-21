from fastapi import APIRouter, Query

from app.services.ollama_client import generate_response

router = APIRouter()

@router.get("/health")
async def health():
    return {"status": "ok"}


@router.get("/health/model")
async def model_health(prompt: str = Query(default="ping", max_length=8000)):
    """Deep health check for the uptime monitor: confirm the model answers."""
    reply = await generate_response(prompt)
    return {"status": "ok", "reply": reply}
