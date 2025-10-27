## Pasos
1) Copia `.env.example` a `.env` y rellena tus valores.
2) `docker compose up -d` para levantar n8n con `/data` persistente.
3) Importa `n8n_workflow.json` en n8n.
4) Crea webhooks en Shopify a `POST https://TU_N8N/webhook/shopify_ingest` para `products/update` y `orders/create`.
5) Instala **Piper** + modelo `es-*` y asegúrate de que `piper` está en PATH.
6) Configura OAuth **YouTube Data API** en n8n.
7) Pega los webhooks de **Make**/**Zapier** en los nodos `HTTP: Make log` y `HTTP: Zapier notify`.
