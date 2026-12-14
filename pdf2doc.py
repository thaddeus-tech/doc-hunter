#!/usr/bin/env python3
import sys, os, subprocess
from docx import Document

if len(sys.argv) < 2:
    print("Usage: pdf2doc.py <file.pdf> [output.docx]")
    sys.exit(1)

src = sys.argv[1]
out = sys.argv[2] if len(sys.argv) > 2 else os.path.splitext(src)[0] + ".docx"
text = subprocess.check_output(["pdftotext", "-layout", src, "-"], text=True)
doc = Document()
for line in text.splitlines():
    doc.add_paragraph(line)
doc.save(out)
print("✅ Created:", out)
