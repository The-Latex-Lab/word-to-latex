"""Builds sample.docx from sample.md with Pandoc, then numbers the captions the way Word does
(Insert Caption: "Table " + a SEQ field + ": "). Run: python3 make-sample.py"""
import re
import shutil
import subprocess
import zipfile

subprocess.run(['pandoc', 'sample.md', '-o', 'sample.pandoc.docx'], check=True)


def numbered(kind):
    def add(m):
        add.n += 1
        field = (f'<w:r><w:t xml:space="preserve">{kind} </w:t></w:r>'
                 '<w:r><w:fldChar w:fldCharType="begin"/></w:r>'
                 f'<w:r><w:instrText xml:space="preserve"> SEQ {kind} \\* ARABIC </w:instrText></w:r>'
                 '<w:r><w:fldChar w:fldCharType="separate"/></w:r>'
                 f'<w:r><w:t>{add.n}</w:t></w:r>'
                 '<w:r><w:fldChar w:fldCharType="end"/></w:r>'
                 '<w:r><w:t xml:space="preserve">: </w:t></w:r>')
        return m.group(1) + field + m.group(2)
    add.n = 0
    return add


with zipfile.ZipFile('sample.pandoc.docx') as src, zipfile.ZipFile('sample.docx', 'w', zipfile.ZIP_DEFLATED) as out:
    for item in src.infolist():
        data = src.read(item.filename)
        if item.filename == 'word/document.xml':
            xml = data.decode('utf-8')
            xml = re.sub(r'(<w:pStyle w:val="TableCaption" /></w:pPr>)(<w:r>)', numbered('Table'), xml)
            xml = re.sub(r'(<w:pStyle w:val="ImageCaption" /></w:pPr>)(<w:r>)', numbered('Figure'), xml)
            data = xml.encode('utf-8')
        out.writestr(item, data)
shutil.os.remove('sample.pandoc.docx')
print('wrote sample.docx')
