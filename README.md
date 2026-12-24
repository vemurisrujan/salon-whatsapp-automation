# Salon & Clinic WhatsApp Assistant

A WhatsApp bot for small salons and clinics. It answers questions, books, cancels and reschedules appointments, alerts the owner and sends reminders.

## Stack

| Part | Tool |
|---|---|
| Workflow | n8n (workflow `salon-whatsapp-inbound`) |
| Database | PostgreSQL (service `db`, database `salon`, user `salon`) |
| Messaging | WhatsApp Cloud API |
| AI | Groq, `openai/gpt-oss-20b` |
| Runtime | Docker Compose on Windows |
| Public HTTPS | Cloudflare quick tunnel (development only) |

## Workflow

Booking flow:

```
WhatsApp Trigger → Skip status events → Save message → Stop duplicates
→ Get context → AI reply → Book appointment → Send message → Save reply
                                   └→ New booking? → Alert owner
```

Reminder flow (same canvas, every 15 minutes):

```
Schedule Trigger → Find due → Due? → Send reminder → Mark sent
```

## Database

| Table | Holds |
|---|---|
| `businesses` | Salon or clinic, WhatsApp Phone Number ID |
| `services` | Name, price, duration |
| `customers` | Phone and name, per business |
| `appointments` | Start time, status, `reminder_sent_at` |
| `messages` | Incoming and outgoing chat |

## Setup

1. Start the services: `docker compose up -d`
2. Load the tables (first time only):
   ```
   docker compose cp schema.sql db:/tmp/schema.sql
   docker compose exec db psql -U salon -d salon -v ON_ERROR_STOP=1 -1 -f /tmp/schema.sql
   docker compose exec db psql -U salon -d salon -c "ALTER TABLE appointments ADD COLUMN reminder_sent_at TIMESTAMPTZ;"
   ```
3. Set the salon's Phone Number ID:
   ```
   docker compose exec db psql -U salon -d salon -c "UPDATE businesses SET wa_phone_number_id='YOUR_PHONE_NUMBER_ID' WHERE id=1;"
   ```
4. Start the tunnel: `cloudflared tunnel --url http://localhost:5678`
5. Set `WEBHOOK_URL` in `docker-compose.yml` to the tunnel address, then run `docker compose up -d`.
6. In n8n, add credentials for WhatsApp (trigger and send), Postgres (host `db`) and Groq.
7. In Meta, add test recipient numbers and subscribe the app to the WhatsApp Business Account.
8. Publish the workflow.

The tunnel address changes on restart. Update `WEBHOOK_URL`, restart, then unpublish and publish again.

## Booking rules

- Hours are 10:00 to 20:00, India time.
- One chair: appointments cannot overlap.
- The customer must confirm before anything is booked, cancelled or moved.

## Test

1. Ask `How much is a haircut?`
2. Book a slot and reply `Yes`.
3. Move it, then cancel it.
4. Check the database:
   ```
   docker compose exec db psql -U salon -d salon -c "SELECT * FROM appointments ORDER BY id;"
   ```

## Security

- Never commit `.env`, access tokens, API keys or real customer numbers.
- Keep `N8N_ENCRYPTION_KEY` safe. Saved credentials need it.
- Use a strong n8n password while the tunnel is open.

## Known limits

- Two confirmations at the same instant could double-book a slot.
- Plain messages only work within 24 hours of the person's last message. Reminders need an approved template. Owner alerts will need one too.
- Groq's free tier suits testing only.

## Next

- Switch reminders to the approved template and a 2-hour window.
- Move per-salon settings into the database, for SaaS use.
- Deploy to a server with a fixed domain, HTTPS and daily backups.
