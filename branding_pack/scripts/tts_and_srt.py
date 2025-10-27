#!/usr/bin/env python3
import os, json, subprocess, textwrap, wave, contextlib, sys
CONFIG = os.environ.get('CONFIG','/data/brand_config.json')
cfg = {}
if os.path.exists(CONFIG):
  try:
    with open(CONFIG,'r',encoding='utf-8') as f: cfg = json.load(f)
  except Exception:
    cfg = {}
IN = json.loads(os.environ.get('N8N_ITEM_JSON','{}') or '{}')
script = IN.get('script') or "Descubre nuestro producto. Compra ahora."
voice_model = cfg.get('voice_model') or os.environ.get('PIPER_MODEL','/data/models/es-ES-mls_10246-low.onnx')
wav_path, srt_path = '/data/voz_es.wav', '/data/captions.srt'
try:
  subprocess.check_call(["piper","--model",voice_model,"--output_file",wav_path,"--text",script])
except FileNotFoundError:
  sys.stderr.write("ERROR: Piper no está instalado o no está en PATH.\n"); sys.exit(1)
def ts(ms): s,ms=divmod(ms,1000); m,s=divmod(s,60); h,m=divmod(m,60); return f"{h:02}:{m:02}:{s:02},{ms:03}"
with contextlib.closing(wave.open(wav_path,'rb')) as wf:
  frames=wf.getnframes(); rate=wf.getframerate(); dur_ms=int(1000*frames/float(rate))
chunks = textwrap.wrap(script, width=36) or [" "]
slot = max(1200, int(dur_ms/max(1,len(chunks))))
t=0
with open(srt_path,'w',encoding='utf-8') as f:
  for i,line in enumerate(chunks,1):
    f.write(f"{i}\n{ts(t)} --> {ts(min(t+slot,dur_ms))}\n{line}\n\n"); t+=slot
print(json.dumps({"voice_wav": wav_path, "srt": srt_path}))
