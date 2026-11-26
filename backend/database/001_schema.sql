CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE organizations (
    siren CHAR(9) PRIMARY KEY CHECK (siren ~ '^[0-9]{9}$'),
    name TEXT NOT NULL,
    address TEXT NOT NULL DEFAULT '',
    city TEXT NOT NULL DEFAULT '',
    postal_code TEXT NOT NULL DEFAULT '',
    is_association BOOLEAN NOT NULL DEFAULT FALSE,
    source TEXT NOT NULL DEFAULT 'recherche-entreprises-api',
    source_url TEXT NOT NULL,
    last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE shelters (
    id TEXT PRIMARY KEY,
    siren CHAR(9) REFERENCES organizations(siren) ON DELETE SET NULL,
    name TEXT NOT NULL,
    city TEXT NOT NULL,
    rating NUMERIC(2, 1) NOT NULL DEFAULT 0 CHECK (rating BETWEEN 0 AND 5),
    review_count INTEGER NOT NULL DEFAULT 0 CHECK (review_count >= 0),
    staff_note TEXT NOT NULL DEFAULT '',
    response_time TEXT NOT NULL DEFAULT '',
    is_demo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE animals (
    id TEXT PRIMARY KEY,
    shelter_id TEXT NOT NULL REFERENCES shelters(id) ON DELETE RESTRICT,
    name TEXT NOT NULL,
    species TEXT NOT NULL CHECK (species IN ('chien', 'chat', 'lapin', 'rongeur', 'autre')),
    breed TEXT NOT NULL,
    age_months SMALLINT NOT NULL CHECK (age_months BETWEEN 0 AND 360),
    sex TEXT NOT NULL CHECK (sex IN ('femelle', 'mâle', 'inconnu')),
    size_category TEXT NOT NULL CHECK (size_category IN ('petit', 'moyen', 'grand')),
    color TEXT NOT NULL DEFAULT '',
    weight_kg NUMERIC(5, 2) CHECK (weight_kg IS NULL OR weight_kg > 0),
    distance_km INTEGER NOT NULL DEFAULT 0 CHECK (distance_km >= 0),
    arrival_date DATE NOT NULL,
    adoption_status TEXT NOT NULL DEFAULT 'à adopter'
        CHECK (adoption_status IN ('à adopter', 'en cours', 'adopté')),
    sterilized BOOLEAN NOT NULL DEFAULT FALSE,
    vaccinated BOOLEAN NOT NULL DEFAULT FALSE,
    identified BOOLEAN NOT NULL DEFAULT FALSE,
    temperament TEXT NOT NULL,
    history TEXT NOT NULL,
    health_notes TEXT NOT NULL,
    special_needs TEXT NOT NULL DEFAULT '',
    good_with_children BOOLEAN,
    good_with_dogs BOOLEAN,
    good_with_cats BOOLEAN,
    compatibility JSONB NOT NULL DEFAULT '[]'::JSONB,
    traits JSONB NOT NULL DEFAULT '[]'::JSONB,
    photo_asset TEXT NOT NULL DEFAULT '',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX animals_status_species_idx ON animals (adoption_status, species);
CREATE INDEX animals_shelter_id_idx ON animals (shelter_id);

CREATE TABLE app_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name TEXT NOT NULL CHECK (length(full_name) BETWEEN 2 AND 100),
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE adoption_questionnaires (
    user_id UUID PRIMARY KEY REFERENCES app_users(id) ON DELETE CASCADE,
    housing_type TEXT NOT NULL CHECK (housing_type IN ('appartement', 'maison', 'autre')),
    has_garden BOOLEAN NOT NULL,
    children_at_home BOOLEAN NOT NULL,
    other_animals TEXT NOT NULL DEFAULT '',
    hours_alone SMALLINT NOT NULL CHECK (hours_alone BETWEEN 0 AND 16),
    desired_species JSONB NOT NULL CHECK (jsonb_typeof(desired_species) = 'array'),
    experience TEXT NOT NULL DEFAULT '',
    privacy_consent_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE auth_sessions (
    token_hash CHAR(64) PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES app_users(id) ON DELETE CASCADE,
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX auth_sessions_expiry_idx ON auth_sessions (expires_at);
