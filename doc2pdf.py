import sys, os
from docx import Document
from fpdf import FPDF
src = sys.argv[1]
out = sys.argv[2] if len(sys.argv) > 2 else os.path.splitext(src)[0] + ".pdf"
doc = Document(src)
pdf = FPDF()
pdf.set_margins(15, 15, 15)
pdf.set_auto_page_break(True, margin=15)
pdf.add_page()
pdf.set_font("Helvetica", size=10)
for p in doc.paragraphs:
    t = p.text.strip().replace("\t", "    ").replace("\r", "").encode("latin-1", "replace").decode("latin-1")
    pdf.set_x(pdf.l_margin)
    pdf.multi_cell(0, 5, t, wrapmode="CHAR") if t else pdf.ln(2)
pdf.output(out)
print("Created:", out)
