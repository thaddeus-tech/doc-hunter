# doc-hunter

A lightweight Termux document toolkit: list, search, convert, archive, and inspect files on Android.

## Features
- List and search documents (PDF, TXT, MD, CSV, JSON, DOC/XLS)
- Extract PDF text
- DOCX <-> PDF conversion
- Zip / Unzip
- APK / XAPK tools: info, extract, apk2xapk, xapk2apk
- Stats and SHA-256 dedupe

## Requirements
    pkg install zip unzip poppler
    uv pip install --system python-docx fpdf2

## Usage
    chmod +x doc-hunter.sh
    ./doc-hunter.sh list
    ./doc-hunter.sh search invoice
    ./doc-hunter.sh doc2pdf report.docx
    ./doc-hunter.sh pdf2doc invoice.pdf
    ./doc-hunter.sh zip ~/Documents
    ./doc-hunter.sh unzip archive.zip
    ./doc-hunter.sh apkinfo app.apk
    ./doc-hunter.sh apk2xapk app.apk
    ./doc-hunter.sh xapk2apk app.xapk
