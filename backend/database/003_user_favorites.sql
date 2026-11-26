CREATE TABLE IF NOT EXISTS user_favorites (
    user_id UUID NOT NULL REFERENCES app_users(id) ON DELETE CASCADE,
    animal_id TEXT NOT NULL REFERENCES animals(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (user_id, animal_id)
);

CREATE INDEX IF NOT EXISTS user_favorites_animal_id_idx
    ON user_favorites (animal_id);
