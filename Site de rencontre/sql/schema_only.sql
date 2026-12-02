-- Base rencontre_db - Madagascar
-- pgAdmin : CREATE DATABASE rencontre_db; puis executer ce script sur rencontre_db

DROP TABLE IF EXISTS swipes CASCADE;
DROP TABLE IF EXISTS user_interest_prefs CASCADE;
DROP TABLE IF EXISTS user_interests CASCADE;
DROP TABLE IF EXISTS interests CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id              SERIAL PRIMARY KEY,
    email           VARCHAR(100) UNIQUE NOT NULL,
    mot_de_passe    VARCHAR(100) NOT NULL,
    nom             VARCHAR(100) NOT NULL,
    age             INT NOT NULL,
    genre           VARCHAR(20) NOT NULL,
    ville           VARCHAR(100) NOT NULL,
    code_postal     VARCHAR(10) NOT NULL,
    latitude        DOUBLE PRECISION NOT NULL DEFAULT -18.8792,
    longitude       DOUBLE PRECISION NOT NULL DEFAULT 47.5079,
    contact         VARCHAR(150) DEFAULT '',
    bio             VARCHAR(300) DEFAULT '',
    genres_pref     VARCHAR(100) NOT NULL DEFAULT 'homme,femme,autre',
    age_min_pref    INT NOT NULL DEFAULT 18,
    age_max_pref    INT NOT NULL DEFAULT 99,
    profil_complete BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE interests (
    id      SERIAL PRIMARY KEY,
    label   VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE user_interests (
    user_id     INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    interest_id INT NOT NULL REFERENCES interests(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, interest_id)
);

CREATE TABLE user_interest_prefs (
    user_id     INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    interest_id INT NOT NULL REFERENCES interests(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, interest_id)
);

CREATE TABLE swipes (
    id              SERIAL PRIMARY KEY,
    user_id_swiper  INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    user_id_swiped  INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    liked           BOOLEAN NOT NULL,
    swipe_date      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user_id_swiper, user_id_swiped)
);

INSERT INTO interests (label) VALUES
    ('cinema'), ('sport'), ('musique'), ('voyage'),
    ('cuisine'), ('lecture'), ('jeux_video'), ('art'),
    ('nature'), ('technologie'), ('danse'), ('plage');

-- 24 utilisateurs demo (mot de passe : demo123)
INSERT INTO users (email, mot_de_passe, nom, age, genre, ville, code_postal, latitude, longitude,
    contact, bio, genres_pref, age_min_pref, age_max_pref, profil_complete) VALUES

-- Antananarivo
('hasina@demo.mg', 'demo123', 'Hasina', 24, 'femme', 'Antananarivo', '101', -18.8792, 47.5079,
 '+261 34 10 111 01', 'Etudiante en informatique a l''ISCAM. J''aime le cafe au Lac Anosy et les randonnees.', 'homme', 22, 32, TRUE),
('rivo@demo.mg', 'demo123', 'Rivo', 27, 'homme', 'Antananarivo', '101', -18.8700, 47.5200,
 '+261 32 20 222 02', 'Developpeur web freelance. Rugby le samedi, kabary et bonne cuisine le dimanche.', 'femme', 21, 30, TRUE),
('hery@demo.mg', 'demo123', 'Hery', 28, 'homme', 'Antananarivo', '102', -18.9000, 47.5300,
 '+261 33 90 999 09', 'Entrepreneur dans le numerique. Toujours partant pour un projet ou un bon film.', 'femme', 22, 32, TRUE),
('fanja@demo.mg', 'demo123', 'Fanja', 26, 'femme', 'Antananarivo', '103', -18.8650, 47.5100,
 '+261 34 11 222 33', 'Commercante au marche Analakely. Passionnee de cuisine malgache et de danse.', 'homme', 24, 35, TRUE),
('toky@demo.mg', 'demo123', 'Toky', 30, 'homme', 'Antananarivo', '101', -18.8880, 47.5250,
 '+261 32 44 555 66', 'Chauffeur VTC et guide le week-end. Je connais tous les bons plans a Tana.', 'femme', 23, 34, TRUE),
('mialy@demo.mg', 'demo123', 'Mialy', 22, 'femme', 'Antananarivo', '102', -18.8920, 47.5180,
 '+261 33 77 888 99', 'Etudiante en medecine. Lecture, nature et concerts de jazz.', 'homme', 21, 28, TRUE),

-- Toamasina
('noro@demo.mg', 'demo123', 'Noro', 29, 'femme', 'Toamasina', '201', -18.1492, 49.4023,
 '+261 33 30 333 03', 'Employee portuaire. Plage le matin, romboaza le soir, musique malagasy.', 'homme', 25, 38, TRUE),
('andry@demo.mg', 'demo123', 'Andry', 32, 'homme', 'Toamasina', '201', -18.1550, 49.4100,
 '+261 34 22 111 44', 'Pecheur et restaurateur. Je prepare le meilleur poisson grille de la cote est.', 'femme', 26, 40, TRUE),
('claudine@demo.mg', 'demo123', 'Claudine', 27, 'femme', 'Toamasina', '202', -18.1400, 49.3950,
 '+261 32 55 666 77', 'Infirmiere a CHUT. Sport, voyage et sorties entre amis.', 'homme', 24, 33, TRUE),

-- Mahajanga
('tiana@demo.mg', 'demo123', 'Tiana', 26, 'homme', 'Mahajanga', '401', -15.7167, 46.3167,
 '+261 34 40 444 04', 'Guide touristique baobabs et tsingy. Amoureux de la cote ouest et du coucher de soleil.', 'femme', 22, 33, TRUE),
('hanta@demo.mg', 'demo123', 'Hanta', 25, 'femme', 'Mahajanga', '401', -15.7200, 46.3200,
 '+261 33 66 333 22', 'Vendeuse au marche de bord de mer. Plage, cuisine et danse.', 'homme', 23, 32, TRUE),

-- Fianarantsoa
('lala@demo.mg', 'demo123', 'Lala', 23, 'femme', 'Fianarantsoa', '301', -21.4536, 47.0858,
 '+261 32 50 555 05', 'Artiste peintre au quartier haute ville. Cinema, art et danse traditionnelle.', 'homme,autre', 22, 35, TRUE),
('jean.luc@demo.mg', 'demo123', 'Jean-Luc', 29, 'homme', 'Fianarantsoa', '301', -21.4600, 47.0900,
 '+261 34 88 111 00', 'Prof de francais. Lecture, theatre et randonnee dans les Hautes Terres.', 'femme', 24, 36, TRUE),

-- Antsirabe
('miora@demo.mg', 'demo123', 'Miora', 31, 'femme', 'Antsirabe', '701', -19.8333, 48.4167,
 '+261 33 60 666 06', 'Infirmiere. Thermes le week-end, nature et promenades en pousse-pousse.', 'homme', 28, 40, TRUE),
('patrick@demo.mg', 'demo123', 'Patrick', 34, 'homme', 'Antsirabe', '701', -19.8400, 48.4200,
 '+261 32 12 345 67', 'Mecanicien et fan de sport. VTT dans les collines autour d''Antsirabe.', 'femme', 26, 38, TRUE),

-- Toliara / sud
('fidy@demo.mg', 'demo123', 'Fidy', 25, 'homme', 'Toliara', '501', -23.3516, 43.6855,
 '+261 34 70 777 07', 'Surfeur et moniteur plongee. Musique reggae et couchers de soleil a Ifaty.', 'femme', 20, 30, TRUE),
('voahangy@demo.mg', 'demo123', 'Voahangy', 24, 'femme', 'Toliara', '501', -23.3600, 43.6900,
 '+261 33 45 678 90', 'Etudiante en environnement. Plage, nature et protection des coraux.', 'homme', 22, 31, TRUE),

-- Antsiranana / nord
('sarah@demo.mg', 'demo123', 'Sarah', 22, 'femme', 'Antsiranana', '601', -12.2806, 49.2917,
 '+261 32 80 888 08', 'Etudiante en tourisme. Plongee, voyage et decouverte du nord.', 'homme', 21, 28, TRUE),
('richard@demo.mg', 'demo123', 'Richard', 27, 'homme', 'Antsiranana', '601', -12.2900, 49.3000,
 '+261 34 99 000 11', 'Skipper et pecheur. Mer, sport et bons restos de fruits de mer.', 'femme', 22, 32, TRUE),

-- Autres villes
('rasoa@demo.mg', 'demo123', 'Rasoa', 28, 'femme', 'Morondava', '801', -20.2906, 44.2998,
 '+261 33 21 432 10', 'Hoteliere pres des baobabs. Voyage, photo et cuisine du Menabe.', 'homme', 25, 36, TRUE),
('sitraka@demo.mg', 'demo123', 'Sitraka', 26, 'homme', 'Sambava', '801', -14.2667, 50.1667,
 '+261 32 98 765 43', 'Plantateur vanille. Nature, randonnee et vanille de la cote nord-est.', 'femme', 23, 33, TRUE),
('nirina@demo.mg', 'demo123', 'Nirina', 21, 'femme', 'Antananarivo', '101', -18.8750, 47.5150,
 '+261 34 56 789 01', 'Stagiaire en communication. Danse, cinema et reseaux sociaux.', 'homme', 20, 27, TRUE),
('mamitiana@demo.mg', 'demo123', 'Mamitiana', 33, 'homme', 'Mahajanga', '402', -15.7100, 46.3100,
 '+261 33 14 258 36', 'Comptable. Technologie, jeux video et football avec les copains.', 'femme', 25, 38, TRUE),
('zo@demo.mg', 'demo123', 'Zo', 20, 'autre', 'Antananarivo', '103', -18.8680, 47.5050,
 '+261 32 67 890 12', 'Artiste digital et DJ. Musique, technologie et soirees a Tana.', 'homme,femme,autre', 19, 28, TRUE),
('haja@demo.mg', 'demo123', 'Haja', 35, 'femme', 'Toamasina', '201', -18.1520, 49.4050,
 '+261 34 33 221 98', 'Directrice d''ecole. Lecture, cuisine et promenades en famille.', 'homme', 30, 45, TRUE);

-- Interets de chaque utilisateur (1=cinema 2=sport 3=musique 4=voyage 5=cuisine 6=lecture 7=jeux 8=art 9=nature 10=tech 11=danse 12=plage)
INSERT INTO user_interests (user_id, interest_id) VALUES
(1,2),(1,4),(1,9),(1,10),
(2,2),(2,3),(2,7),(2,5),
(3,10),(3,7),(3,1),(3,3),
(4,5),(4,11),(4,3),(4,12),
(5,4),(5,9),(5,2),(5,12),
(6,6),(6,9),(6,3),(6,1),
(7,12),(7,5),(7,3),(7,9),
(8,5),(8,12),(8,2),(8,4),
(9,2),(9,4),(9,12),(9,3),
(10,4),(10,9),(10,1),(10,12),
(11,12),(11,5),(11,11),(11,3),
(12,8),(12,1),(12,11),(12,6),
(13,6),(13,9),(13,4),(13,1),
(14,2),(14,9),(14,4),(14,6),
(15,2),(15,12),(15,3),(15,4),
(16,12),(16,9),(16,5),(16,4),
(17,12),(17,4),(17,1),(17,9),
(18,12),(18,2),(18,5),(18,4),
(19,4),(19,8),(19,5),(19,9),
(20,9),(20,4),(20,5),(20,2),
(21,11),(21,1),(21,10),(21,3),
(22,10),(22,7),(22,2),(22,3),
(23,3),(23,10),(23,11),(23,7),
(24,6),(24,5),(24,9),(24,4);

-- Preferences d'interets chez l'autre
INSERT INTO user_interest_prefs (user_id, interest_id) VALUES
(1,2),(1,4),(1,9),
(2,3),(2,5),(2,11),
(3,10),(3,1),(3,3),
(4,5),(4,11),(4,3),
(5,4),(5,12),(5,2),
(6,3),(6,6),(6,9),
(7,12),(7,5),(7,3),
(8,5),(8,12),(8,2),
(9,2),(9,4),(9,12),
(10,4),(10,9),(10,12),
(11,12),(11,5),(11,11),
(12,8),(12,1),(12,11),
(13,9),(13,6),(13,4),
(14,2),(14,9),(14,4),
(15,3),(15,12),(15,2),
(16,9),(16,12),(16,4),
(17,4),(17,12),(17,3),
(18,12),(18,2),(18,5),
(19,4),(19,5),(19,9),
(20,9),(20,4),(20,5),
(21,1),(21,11),(21,3),
(22,10),(22,7),(22,2),
(23,3),(23,10),(23,11),
(24,5),(24,6),(24,9);

-- Quelques swipes demo (likes croises = match entre hasina et rivo)
INSERT INTO swipes (user_id_swiper, user_id_swiped, liked) VALUES
(1, 2, TRUE),
(2, 1, TRUE),
(1, 7, TRUE),
(7, 1, FALSE),
(3, 4, TRUE),
(4, 3, FALSE);
