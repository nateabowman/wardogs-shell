"""Load checksum-pinned WARDOGS gallery originals from disk or the publisher."""
from hashlib import sha256
from pathlib import Path
from tempfile import NamedTemporaryFile
from urllib.request import urlopen

ASSETS = Path(__file__).resolve().parents[1] / "shell/assets"


def sources():
    for line in (ASSETS / "official-wallpapers.txt").read_text().splitlines():
        if line and not line.startswith("#"):
            yield line.split()


def fetch(name, checksum, url, installed=None):
    for directory in (ASSETS, installed):
        if directory and (directory / name).is_file():
            data = (directory / name).read_bytes()
            if sha256(data).hexdigest() == checksum:
                return data
    with urlopen(url, timeout=20) as response:
        data = response.read(16 * 1024 * 1024 + 1)
    if sha256(data).hexdigest() != checksum:
        raise ValueError(f"Publisher image changed: {name}")
    return data


if __name__ == "__main__":
    for name, checksum, url in sources():
        data = fetch(name, checksum, url)
        with NamedTemporaryFile(dir=ASSETS, delete=False) as temp:
            temp.write(data)
        Path(temp.name).replace(ASSETS / name)
        (ASSETS / name).chmod(0o644)
        print(name)
