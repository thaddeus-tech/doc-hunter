#!/usr/bin/env python3
import sys, os
from docx import Document
from fpdf import FPDF

if len(sys.argv) < 2:
    print("Usage: doc2pdf.py <file.docx> [output.pdf]")
    sys.exit(1)

src = sys.argv[1]
out = sys.argv[2] if len(sys.argv) > 2 else os.path.splitext(src)[0] + ".pdf"
doc = Document(src)
pdf = FPDF()
pdf.set_auto_page_break(auto=True, margin=15)
pdf.add_page()
pdf.set_font("Helvetica", size=11)
for p in doc.paragraphs:
    t = p.text.strip()
    if t:
        pdf.multi_cell(0, 6, t)
    else:
        pdf.ln(3)
pdf.output(out)
print("✅ Created:", out)
