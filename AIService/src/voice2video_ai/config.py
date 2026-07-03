from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    host: str = "127.0.0.1"
    port: int = 8765
    data_dir: Path = Path.home() / "Library/Application Support/Voice2VideoAI"
    model_id: str = "mlx-community/Qwen3-TTS-12Hz-0.6B-Base-4bit"
    voice_id: str = "wangkun-authorized"

    model_config = SettingsConfigDict(
        env_prefix="VOICE2VIDEO_AI_",
        case_sensitive=False,
    )

    @property
    def models_dir(self) -> Path:
        return self.data_dir / "models"

    @property
    def voices_dir(self) -> Path:
        return self.data_dir / "voices"

    @property
    def outputs_dir(self) -> Path:
        return self.data_dir / "outputs"

    @property
    def voice_dir(self) -> Path:
        return self.voices_dir / self.voice_id

    @property
    def profile_path(self) -> Path:
        return self.voice_dir / "profile.json"

    def ensure_directories(self) -> None:
        for directory in (
            self.data_dir,
            self.models_dir,
            self.voices_dir,
            self.outputs_dir,
        ):
            directory.mkdir(parents=True, exist_ok=True)


settings = Settings()
