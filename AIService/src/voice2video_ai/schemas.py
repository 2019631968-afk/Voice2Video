from typing import Literal

from pydantic import BaseModel, Field


class VoiceProfile(BaseModel):
    id: str
    name: str
    language: str
    authorization_confirmed: bool


class SynthesisRequest(BaseModel):
    text: str = Field(min_length=1, max_length=5000)


class SynthesisJob(BaseModel):
    id: str
    status: Literal["queued", "running", "succeeded", "failed"]
    text_length: int
    segment_count: int
    progress: float = Field(ge=0, le=1)
    output_path: str | None = None
    audio_url: str | None = None
    error: str | None = None


class ModelStatus(BaseModel):
    status: Literal["missing", "downloading", "ready", "failed"]
    model_id: str
    message: str
