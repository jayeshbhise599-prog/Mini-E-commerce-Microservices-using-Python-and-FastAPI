# E-commerce Microservices (Python + FastAPI)

A small backend that shows the core microservice ideas: service boundaries, database per service,
an API gateway, JWT auth, and a distributed order flow with compensation (Saga pattern).

## Architecture

```
                 Client
                   |
             Gateway :8000
          /        |         \
   Users :8001  Products :8002  Orders :8003
       |           |   ^          |
   users_db   products_db \----- calls
                                  |
                            Payments :8004
                                  |
                             payments_db
```

## Run it

**With Docker (PostgreSQL)**
```bash
docker compose up --build
```

**Without Docker (SQLite, macOS/Linux/WSL, Python 3.11 or 3.12)**
```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
bash run_local.sh
```

Then, in a second terminal (venv active):
```bash
python scripts/smoke_test.py
```

API docs per service when running locally: `http://localhost:8001/docs` to `8004/docs`.
(In Docker only the gateway is exposed.)

## API (through the gateway)

| Method | Path | Auth | Purpose |
|---|---|---|---|
| POST | /users/register | - | Create account |
| POST | /users/login | - | Get JWT |
| GET | /users/me | JWT | Profile |
| POST | /products | X-Admin-Key: dev-admin-key | Add product |
| GET | /products | - | List products |
| GET | /products/{id} | - | Product detail |
| POST | /orders | JWT | Place order |
| GET | /orders | JWT | My orders |
| GET | /orders/{id} | JWT | Order detail |

Prices are integers in paise (249900 = Rs 2,499). Never use floats for money.

## Order flow (Saga)

1. Order service fetches the real price and saves the order as `pending`.
2. Product service atomically reserves stock. Not enough: `out_of_stock`.
3. Payment service charges. Success: `confirmed`.
4. Declined: order service releases the stock and marks it `payment_failed`.
5. Timeout or unexpected error: `needs_reconciliation`, because the outcome is unknown.

Send `"payment_method": "fail"` to trigger a declined payment.

## Where to read the code

1. `services/users/main.py` - simplest service; auth basics
2. `services/products/main.py` - race-safe stock updates, idempotency
3. `services/payments/main.py` - idempotent charge
4. `services/orders/main.py` - the Saga; the most important file
5. `services/gateway/main.py` - routing and header allowlist

## Interview questions this project prepares you for

- Why a database per service? What do you lose (joins, transactions)?
- What if the order service crashes after payment succeeds but before saving `confirmed`?
- How do you stop two users buying the last item?
- Why is idempotency needed when retrying requests?
- Saga vs two-phase commit?
- Orchestration (used here) vs choreography?

## Deliberate simplifications

This is for learning and portfolios, not production as is:
- Payments are mocked
- One product per order
- Dev secrets are hardcoded; JWT secret is shared (production: RS256 + secret manager)
- Tables are auto-created (production: Alembic migrations)
- No worker yet for `needs_reconciliation` orders

## Exercises to extend it

1. Add a cart service with Redis
2. Support multiple items per order
3. Build the reconciliation worker
4. Publish `order.confirmed` to RabbitMQ and add a notification service
5. Add OpenTelemetry tracing across services
6. Add rate limiting at the gateway
