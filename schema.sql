CREATE TABLE businesses (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('salon', 'clinic')),
  wa_phone_number_id TEXT UNIQUE,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE services (
  id SERIAL PRIMARY KEY,
  business_id INT NOT NULL REFERENCES businesses(id),
  name TEXT NOT NULL,
  price NUMERIC(10,2),
  duration_minutes INT NOT NULL
);

CREATE TABLE customers (
  id SERIAL PRIMARY KEY,
  business_id INT NOT NULL REFERENCES businesses(id),
  phone TEXT NOT NULL,
  name TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE (business_id, phone)
);

CREATE TABLE appointments (
  id SERIAL PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES customers(id),
  service_id INT NOT NULL REFERENCES services(id),
  starts_at TIMESTAMPTZ NOT NULL,
  status TEXT NOT NULL DEFAULT 'booked'
    CHECK (status IN ('booked', 'cancelled', 'completed', 'no_show')),
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE messages (
  id SERIAL PRIMARY KEY,
  customer_id INT NOT NULL REFERENCES customers(id),
  wa_message_id TEXT UNIQUE,
  direction TEXT NOT NULL CHECK (direction IN ('in', 'out')),
  body TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

INSERT INTO businesses (name, type) VALUES ('Demo Salon', 'salon');

INSERT INTO services (business_id, name, price, duration_minutes) VALUES
  (1, 'Haircut', 300, 30),
  (1, 'Hair colour', 1500, 90),
  (1, 'Facial', 800, 60);