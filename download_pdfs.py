"""
Download PDFs from URLs listed in an Excel spreadsheet.

Usage:
    python download_pdfs.py spreadsheet.xlsx
    python download_pdfs.py spreadsheet.xlsx --output-dir pdfs --url-column url
"""

import argparse
import os
import sys
import time
from pathlib import Path
from urllib.parse import urlparse

import pandas as pd
import requests


def filename_from_url(url: str, index: int) -> str:
    path = urlparse(url).path
    name = Path(path).name
    if name.lower().endswith(".pdf") and name:
        return name
    return f"document_{index + 1}.pdf"


def download_pdfs(spreadsheet: str, output_dir: str, url_column: str) -> None:
    df = pd.read_excel(spreadsheet)

    if url_column not in df.columns:
        print(f"Error: column '{url_column}' not found. Available columns: {list(df.columns)}")
        sys.exit(1)

    urls = df[url_column].dropna().tolist()
    print(f"Found {len(urls)} URLs in '{url_column}'")

    os.makedirs(output_dir, exist_ok=True)

    session = requests.Session()
    session.headers.update({"User-Agent": "Mozilla/5.0 (compatible; pdf-downloader/1.0)"})

    succeeded, failed = 0, 0

    for i, url in enumerate(urls):
        url = str(url).strip()
        if not url:
            continue

        filename = filename_from_url(url, i)
        # Avoid collisions when multiple URLs share the same filename
        dest = Path(output_dir) / filename
        if dest.exists():
            stem = dest.stem
            dest = Path(output_dir) / f"{stem}_{i + 1}.pdf"

        print(f"[{i + 1}/{len(urls)}] {url}")
        try:
            response = session.get(url, timeout=30, stream=True)
            response.raise_for_status()

            with open(dest, "wb") as f:
                for chunk in response.iter_content(chunk_size=8192):
                    f.write(chunk)

            size_kb = dest.stat().st_size // 1024
            print(f"  -> {dest.name} ({size_kb} KB)")
            succeeded += 1
        except requests.RequestException as e:
            print(f"  -> FAILED: {e}")
            failed += 1

        # Be polite — small delay between requests
        if i < len(urls) - 1:
            time.sleep(0.5)

    print(f"\nDone: {succeeded} downloaded, {failed} failed.")
    if failed:
        sys.exit(1)


def main() -> None:
    parser = argparse.ArgumentParser(description="Download PDFs from an Excel spreadsheet.")
    parser.add_argument("spreadsheet", help="Path to the .xlsx file")
    parser.add_argument("--output-dir", default="pdfs", help="Folder to save PDFs (default: pdfs)")
    parser.add_argument("--url-column", default="url", help="Column name containing URLs (default: url)")
    args = parser.parse_args()

    download_pdfs(args.spreadsheet, args.output_dir, args.url_column)


if __name__ == "__main__":
    main()
