#!/usr/bin/env python3
# Thompson Sampling para elegir la próxima plantilla ganadora.
import sqlite3, os, json
import numpy as np

DB = os.environ.get("METRICS_DB","/data/metrics.db")
os.makedirs(os.path.dirname(DB), exist_ok=True)
con = sqlite3.connect(DB)
cur = con.cursor()
cur.execute("""CREATE TABLE IF NOT EXISTS video_metrics(
  variation TEXT PRIMARY KEY,
  views INTEGER DEFAULT 0,
  clicks INTEGER DEFAULT 0,
  orders INTEGER DEFAULT 0
)""")
con.commit()

rows = list(cur.execute("SELECT variation, views, clicks, orders FROM video_metrics"))
if not rows:
    print(json.dumps({"next_variation":"template_A"})); raise SystemExit

scores=[]
for v,views,clicks,orders in rows:
    alpha = 1 + orders*3 + clicks
    beta  = 1 + max(0, views - clicks)
    sample = np.random.beta(alpha, beta)
    scores.append((sample, v))

scores.sort(reverse=True)
winner = scores[0][1]
print(json.dumps({"next_variation": winner}))
