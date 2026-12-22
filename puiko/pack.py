"""Reproducible release contents. Run from the puiko folder."""
from pathlib import Path
import hashlib,shutil,zipfile
v=Path('VERSION').read_text().strip()
items=Path('artifacts')
items.mkdir(exist_ok=True)
if list(items.iterdir()):raise SystemExit('Utiliser un dossier artifacts vide')
for edition in ('Classique','Plus'):
 name='Puiko-'+edition
 src=Path('web')/(name+'.html')
 assert ' · '+v+'</p>' in src.read_text()
 assert 'const current=['+v.replace('.',',')+']' in src.read_text()
 assert src.read_bytes()==(Path('windows')/name/'piko.html').read_bytes()
 shutil.copy(src,items/src.name)
shutil.copy('web/Puiko-Classique.html',items/'piko.html')
(items/'piko.html.sha256').write_text(hashlib.sha256((items/'piko.html').read_bytes()).hexdigest()+'  piko.html\n')
with zipfile.ZipFile(items/('Puiko-Famille-'+v+'.zip'),'w',zipfile.ZIP_DEFLATED) as z:
 for fp in sorted(Path('.').rglob('*')):
  if fp.is_file() and not set(fp.parts)&{'artifacts','.git','__pycache__','.github'} and fp.name!='local.html':
   z.write(fp,Path('Puiko')/fp)
