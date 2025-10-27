## Uso (pack con branding)
1) Edita `brand_config.json` (colores, logo, voz, UTMs).
2) Coloca tu logo en `branding_pack/assets/logo.png` (PNG con transparencia).
3) Monta esta carpeta como `/data` en n8n (docker) o ajusta rutas si usas otra.
4) En el workflow de n8n, los nodos "Exec" deben llamar:
   - `python3 /data/scripts/tts_and_srt.py`
   - `bash /data/scripts/render_vertical.sh`
5) Crea webhooks en Shopify → `POST https://TU_N8N/webhook/shopify_ingest` (topics `products/update` y `orders/create`).
6) Instala **Piper** y un modelo `es-*` (ajusta `voice_model` en brand_config si quieres otra voz).
7) Conecta OAuth de **YouTube Data API** en n8n.
8) Pega webhooks de **Make**/**Zapier** en los nodos de HTTP.

> Tip: Mantén binarios en n8n/YouTube; en Make/Zapier pasa solo URLs/IDs para no chocar con límites free.
