import argparse
import json
from pathlib import Path

import mlx.core as mx
import numpy as np
from mlx_audio.audio_io import write as audio_write
from mlx_audio.tts.utils import load_model
from scipy.io import wavfile

from voice2video_ai.config import settings
from voice2video_ai.text import split_text


def generate(job_dir: Path) -> None:
    profile = json.loads(settings.profile_path.read_text(encoding="utf-8"))
    reference_path = settings.voice_dir / profile["reference_audio"]
    text = (job_dir / "text.txt").read_text(encoding="utf-8")
    segments = split_text(text)
    model = load_model(settings.model_id)
    part_paths: list[Path] = []

    for index, segment in enumerate(segments):
        results = list(
            model.generate(
                text=segment,
                ref_audio=str(reference_path),
                ref_text=profile["reference_text"],
                lang_code="Chinese",
                max_tokens=1200,
                temperature=0.7,
                verbose=False,
            )
        )
        if not results:
            raise RuntimeError(f"Segment {index + 1} produced no audio")

        audio = mx.concatenate([result.audio for result in results], axis=0)
        part_path = job_dir / f"part_{index:03d}.wav"
        audio_write(
            str(part_path),
            np.array(audio),
            results[0].sample_rate,
            format="wav",
        )
        part_paths.append(part_path)
        (job_dir / "progress.json").write_text(
            json.dumps(
                {
                    "completed": index + 1,
                    "total": len(segments),
                }
            ),
            encoding="utf-8",
        )

    join_parts(part_paths, job_dir / "speech.wav")


def join_parts(part_paths: list[Path], output_path: Path) -> None:
    if not part_paths:
        raise RuntimeError("No audio segments were generated")

    sample_rate: int | None = None
    parts: list[np.ndarray] = []
    for part_path in part_paths:
        current_rate, audio = wavfile.read(part_path)
        if sample_rate is None:
            sample_rate = current_rate
        elif current_rate != sample_rate:
            raise RuntimeError("Generated segments use different sample rates")
        parts.append(audio)

    assert sample_rate is not None
    pause = np.zeros(round(sample_rate * 0.08), dtype=parts[0].dtype)
    joined: list[np.ndarray] = []
    for index, part in enumerate(parts):
        if index:
            joined.append(pause)
        joined.append(part)
    wavfile.write(output_path, sample_rate, np.concatenate(joined))


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--job-dir", type=Path, required=True)
    arguments = parser.parse_args()
    generate(arguments.job_dir)


if __name__ == "__main__":
    main()
