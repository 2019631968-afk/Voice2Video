import os
import threading
from concurrent.futures import ThreadPoolExecutor

from huggingface_hub import snapshot_download

from voice2video_ai.config import settings
from voice2video_ai.schemas import ModelStatus


class ModelStore:
    def __init__(self) -> None:
        self._lock = threading.Lock()
        self._executor = ThreadPoolExecutor(max_workers=1)
        self._status = self._initial_status()

    def status(self) -> ModelStatus:
        with self._lock:
            return self._status.model_copy()

    def prepare(self) -> ModelStatus:
        with self._lock:
            if self._status.status in {"ready", "downloading"}:
                return self._status.model_copy()
            self._status = ModelStatus(
                status="downloading",
                model_id=settings.model_id,
                message="首次使用正在下载本地模型，约 1.7 GB。",
            )
        self._executor.submit(self._download)
        return self.status()

    def _initial_status(self) -> ModelStatus:
        if self._cached_model_path() is not None:
            return ModelStatus(
                status="ready",
                model_id=settings.model_id,
                message="本地模型已就绪。",
            )
        return ModelStatus(
            status="missing",
            model_id=settings.model_id,
            message="首次使用需要下载约 1.7 GB 本地模型。",
        )

    def _cached_model_path(self) -> str | None:
        try:
            return snapshot_download(
                repo_id=settings.model_id,
                cache_dir=settings.models_dir / "huggingface" / "hub",
                local_files_only=True,
            )
        except Exception:
            return None

    def _download(self) -> None:
        try:
            os.environ["HF_HOME"] = str(settings.models_dir / "huggingface")
            snapshot_download(
                repo_id=settings.model_id,
                cache_dir=settings.models_dir / "huggingface" / "hub",
            )
            status = ModelStatus(
                status="ready",
                model_id=settings.model_id,
                message="本地模型已就绪。",
            )
        except Exception as error:
            status = ModelStatus(
                status="failed",
                model_id=settings.model_id,
                message=f"模型下载失败：{error}",
            )
        with self._lock:
            self._status = status


model_store = ModelStore()
