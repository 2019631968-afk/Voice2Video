import json
import os
import subprocess
import sys
import threading
import time
import uuid
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from voice2video_ai.config import settings
from voice2video_ai.schemas import SynthesisJob, VoiceProfile
from voice2video_ai.text import split_text


class SynthesisManager:
    def __init__(self) -> None:
        self._jobs: dict[str, SynthesisJob] = {}
        self._lock = threading.Lock()
        self._executor = ThreadPoolExecutor(max_workers=1)

    def voice(self) -> VoiceProfile:
        profile = self._read_profile()
        return VoiceProfile.model_validate(profile)

    def submit(self, text: str) -> SynthesisJob:
        normalized = " ".join(text.split())
        segments = split_text(normalized)
        job = SynthesisJob(
            id=uuid.uuid4().hex,
            status="queued",
            text_length=len(normalized),
            segment_count=len(segments),
            progress=0,
        )
        with self._lock:
            self._jobs[job.id] = job
        self._executor.submit(self._run, job.id, normalized, segments)
        return job

    def get(self, job_id: str) -> SynthesisJob | None:
        with self._lock:
            job = self._jobs.get(job_id)
            return job.model_copy() if job else None

    def audio_path(self, job_id: str) -> Path | None:
        job = self.get(job_id)
        if not job or job.status != "succeeded" or not job.output_path:
            return None
        path = Path(job.output_path)
        return path if path.is_file() else None

    def _run(self, job_id: str, text: str, segments: list[str]) -> None:
        self._update(job_id, status="running", progress=0.05)
        job_dir = settings.outputs_dir / "jobs" / job_id
        job_dir.mkdir(parents=True, exist_ok=True)
        log_path = job_dir / "generation.log"
        (job_dir / "text.txt").write_text(text, encoding="utf-8")

        try:
            profile = self._read_profile()
            reference_path = settings.voice_dir / profile["reference_audio"]
            if not reference_path.is_file():
                raise FileNotFoundError(f"Reference audio missing: {reference_path}")

            command = [
                sys.executable,
                "-m",
                "voice2video_ai.worker",
                "--job-dir",
                str(job_dir),
            ]
            environment = os.environ.copy()
            environment["HF_HOME"] = str(settings.models_dir / "huggingface")
            environment["HF_HUB_OFFLINE"] = "1"

            with log_path.open("w", encoding="utf-8") as log:
                process = subprocess.Popen(
                    command,
                    stdout=log,
                    stderr=subprocess.STDOUT,
                    text=True,
                    env=environment,
                )
                while process.poll() is None:
                    progress_path = job_dir / "progress.json"
                    if progress_path.is_file():
                        progress = json.loads(progress_path.read_text())
                        self._update(
                            job_id,
                            progress=0.05
                            + 0.9
                            * progress["completed"]
                            / progress["total"],
                        )
                    time.sleep(0.5)

            if process.returncode != 0:
                raise RuntimeError(
                    f"Voice generation exited with code {process.returncode}"
                )

            output_path = job_dir / "speech.wav"
            if not output_path.is_file() or output_path.stat().st_size < 44:
                raise RuntimeError("Voice generation did not create a valid WAV file")

            self._update(
                job_id,
                status="succeeded",
                progress=1,
                output_path=str(output_path),
                audio_url=f"/jobs/{job_id}/audio",
            )
        except Exception as error:
            self._update(
                job_id,
                status="failed",
                progress=1,
                error=str(error),
            )

        final_job = self.get(job_id)
        if final_job:
            (job_dir / "job.json").write_text(
                final_job.model_dump_json(indent=2),
                encoding="utf-8",
            )

    def _read_profile(self) -> dict[str, object]:
        if not settings.profile_path.is_file():
            raise FileNotFoundError(
                f"Authorized voice profile missing: {settings.profile_path}"
            )
        return json.loads(settings.profile_path.read_text(encoding="utf-8"))

    def _update(self, job_id: str, **changes: object) -> None:
        with self._lock:
            job = self._jobs[job_id]
            self._jobs[job_id] = job.model_copy(update=changes)
manager = SynthesisManager()
