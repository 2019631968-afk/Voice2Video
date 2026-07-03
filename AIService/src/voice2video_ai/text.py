import re


def split_text(text: str, max_chars: int = 120) -> list[str]:
    sentences = [
        part.strip()
        for part in re.findall(r"[^。！？!?；;]+[。！？!?；;]?", text)
        if part.strip()
    ]
    segments: list[str] = []
    current = ""
    for sentence in sentences:
        if len(sentence) > max_chars:
            if current:
                segments.append(current)
                current = ""
            segments.extend(
                sentence[index : index + max_chars]
                for index in range(0, len(sentence), max_chars)
            )
        elif len(current) + len(sentence) <= max_chars:
            current += sentence
        else:
            segments.append(current)
            current = sentence
    if current:
        segments.append(current)
    return segments or [text]
