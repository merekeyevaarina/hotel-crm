CREATE TABLE room_categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    capacity INT NOT NULL CHECK (capacity > 0),
    price_per_night INT NOT NULL CHECK (price_per_night >= 0)
);

create table rooms(
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
room_number INT NOT NULL UNIQUE CHECK (room_number>0),
floor INT NOT NULL,
room_category_id BIGINT NOT NULL REFERENCES room_categories(id),
status TEXT NOT NULL,
 CHECK (status IN
('ACTIVE',
 'MAINTENANCE',
'INACTIVE'))
);

create table guests (
                        id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                        first_name TEXT NOT NULL,
                        last_name  TEXT NOT NULL,
                        birth_date  DATE NOT NULL,
                        document_number  TEXT NOT NULL UNIQUE,
                        phone  TEXT NOT NULL UNIQUE,
                        email TEXT NOT NULL UNIQUE,
                        registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
                        CONSTRAINT uq_guests_document_number UNIQUE (document_number),
                        CONSTRAINT uq_guests_phone UNIQUE (phone),
                        CONSTRAINT uq_guests_email UNIQUE (email)


);

CREATE TABLE bookings (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
guest_id BIGINT NOT NULL,
check_in TIMESTAMPTZ NOT NULL,
check_out TIMESTAMPTZ NOT NULL,
status TEXT NOT NULL DEFAULT 'CREATED',
created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

CONSTRAINT fk_bookings_guest FOREIGN KEY (guest_id) REFERENCES guests(id)ON DELETE RESTRICT,
CONSTRAINT chk_bookings_dates CHECK (check_out > check_in),
CONSTRAINT chk_bookings_status CHECK (status IN (
'CREATED',
'CONFIRMED',
'CHECKED_IN',
'CHECKED_OUT',
'CANCELLED'
))
);

create table booking_rooms (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
booking_id BIGINT NOT NULL REFERENCES bookings(id),
room_id BIGINT NOT NULL REFERENCES rooms(id),
price_per_night INT NOT NULL CHECK (price_per_night >= 0),

CONSTRAINT uq_booking_room UNIQUE (booking_id, room_id),
CONSTRAINT fk_booking_id FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE RESTRICT,
CONSTRAINT fk_room_id FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE RESTRICT
);

CREATE TABLE services (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
booking_id BIGINT NOT NULL,
guest_id BIGINT NOT NULL,
service_id BIGINT NOT NULL,
quantity INT NOT NULL CHECK (quantity > 0),
unit_price INT NOT NULL CHECK (unit_price >= 0),
provided_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

FOREIGN KEY (booking_id) REFERENCES bookings(id),
FOREIGN KEY (guest_id) REFERENCES guests(id),
FOREIGN KEY (service_id) REFERENCES services_category(id)
);

CREATE TABLE payments(
                         id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         payment_type TEXT NOT NULL DEFAULT 'CARD',
                         status TEXT NOT NULL DEFAULT 'PENDING',
                         booking_id BIGINT NOT NULL,
                         sum INT NOT NULL DEFAULT 0,
                         created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

                         CONSTRAINT chk_payment_type CHECK ( payment_type IN ('CASH', 'CARD', 'TRANSFER')),
                         CONSTRAINT chk_status CHECK ( status IN ('PENDING', 'SUCCESS', 'FAILED')),
                         CONSTRAINT fk_booking_id FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE RESTRICT,
                         CONSTRAINT chk_sum CHECK ( sum>=0 )
)