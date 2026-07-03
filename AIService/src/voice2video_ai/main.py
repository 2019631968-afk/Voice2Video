import platform
from contextlib import asynccontextmanager

import mlx.core as mx
import uvicorn
from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse

from voice2video_ai import __version__
from voice2video_ai.config import settings
from voice2video_ai.model_store import model_store
from voice2video_ai.schemas import (
    ModelStatus,
    SynthesisJob,
    SynthesisRequest,
    VoiceProfile,
)
from voice2video_ai.synthesis import manager


@asynccontextmanager
async def lifespan(_: FastAPI):
    settings.ensure_directories()
    yield


app = FastAPI(
    title="Voice2Video AI Service",
    version=__version__,
    lifespan=lifespan,
)


@app.get("/health")
def health() -> dict[str, str]:
    return {
        "status": "ok",
        "service": "voice2video-ai",
        "version": __version__,
    }


@app.get("/runtime")
def runtime() -> dict[str, object]:
    device = mx.device_info()
    return {
        "python": platform.python_version(),
        "machine": platform.machine(),
        "mlx": mx.__version__,
        "metal_available": mx.metal.is_available(),
        "device": device.get("device_name", "unknown"),
        "memory_bytes": device.get("memory_size"),
        "recommended_working_set_bytes": device.get(
            "max_recommended_working_set_size"
        ),
        "data_dir": str(settings.data_dir),
    }


@app.get("/voices", response_model=list[VoiceProfile])
def voices() -> list[VoiceProfile]:
    try:
        return [manager.voice()]
    except (FileNotFoundError, ValueError) as error:
        raise HTTPException(status_code=503, detail=str(error)) from error


@app.get("/model", response_model=ModelStatus)
def model_status() -> ModelStatus:
    return model_store.status()


@app.post("/model/prepare", response_model=ModelStatus, status_code=202)
def prepare_model() -> ModelStatus:
    return model_store.prepare()


@app.post("/synthesize", response_model=SynthesisJob, status_code=202)
def synthesize(request: SynthesisRequest) -> SynthesisJob:
    if model_store.status().status != "ready":
        raise HTTPException(
            status_code=409,
            detail="Local model is not ready",
        )
    return manager.submit(request.text)


@app.get("/jobs/{job_id}", response_model=SynthesisJob)
def job(job_id: str) -> SynthesisJob:
    result = manager.get(job_id)
    if not result:
        raise HTTPException(status_code=404, detail="Job not found")
    return result


@app.get("/jobs/{job_id}/audio")
def job_audio(job_id: str) -> FileResponse:
    path = manager.audio_path(job_id)
    if not path:
        raise HTTPException(status_code=404, detail="Audio is not ready")
    return FileResponse(path, media_type="audio/wav", filename="speech.wav")


def run() -> None:
    uvicorn.run(
        "voice2video_ai.main:app",
        host=settings.host,
        port=settings.port,
        reload=False,
    )


if __name__ == "__main__":
    run()
