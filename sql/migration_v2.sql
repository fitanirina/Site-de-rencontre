-- Migration pour base existante (pgAdmin sur rencontre_db)
ALTER TABLE users ADD COLUMN IF NOT EXISTS contact VARCHAR(150) DEFAULT '';
ALTER TABLE users ADD COLUMN IF NOT EXISTS bio VARCHAR(300) DEFAULT '';

UPDATE users SET ville = 'Antananarivo', code_postal = '101',
    latitude = -18.8792, longitude = 47.5079
WHERE ville IN ('Paris', 'Lyon', 'Marseille');
