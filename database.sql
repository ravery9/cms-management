DROP DATABASE IF EXISTS cms_management;
CREATE DATABASE cms_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cms_management;

CREATE TABLE roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL
);

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    last_name VARCHAR(100) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role_id INT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(120) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL
);

CREATE TABLE tags (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE media_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    extension VARCHAR(20) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    is_image BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE materials (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    slug VARCHAR(220) NOT NULL UNIQUE,
    summary TEXT NOT NULL,
    content TEXT NOT NULL,
    image LONGBLOB NOT NULL,
    author_id INT NOT NULL,
    editor_id INT,
    category_id INT NOT NULL,
    status ENUM('draft', 'review', 'scheduled', 'published', 'archived') NOT NULL DEFAULT 'draft',
    seo_title VARCHAR(255) NOT NULL,
    seo_description VARCHAR(255) NOT NULL,
    publication_date DATETIME,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_materials_author FOREIGN KEY (author_id) REFERENCES users(id),
    CONSTRAINT fk_materials_editor FOREIGN KEY (editor_id) REFERENCES users(id),
    CONSTRAINT fk_materials_category FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE media_files (
    id INT AUTO_INCREMENT PRIMARY KEY,
    file_name VARCHAR(200) NOT NULL,
    file_path VARCHAR(255) NOT NULL UNIQUE,
    media_type_id INT NOT NULL,
    uploaded_by INT NOT NULL,
    material_id INT,
    file_size_kb INT NOT NULL,
    alt_text VARCHAR(255),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_media_type FOREIGN KEY (media_type_id) REFERENCES media_types(id),
    CONSTRAINT fk_media_user FOREIGN KEY (uploaded_by) REFERENCES users(id),
    CONSTRAINT fk_media_material FOREIGN KEY (material_id) REFERENCES materials(id)
);

CREATE TABLE material_tags (
    material_id INT NOT NULL,
    tag_id INT NOT NULL,
    PRIMARY KEY (material_id, tag_id),
    CONSTRAINT fk_material_tags_material FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE CASCADE,
    CONSTRAINT fk_material_tags_tag FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);

CREATE TABLE comments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    material_id INT NOT NULL,
    user_id INT NOT NULL,
    parent_comment_id INT,
    comment_text TEXT NOT NULL,
    status ENUM('pending', 'approved', 'rejected', 'spam') NOT NULL DEFAULT 'pending',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comments_material FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE CASCADE,
    CONSTRAINT fk_comments_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_comments_parent FOREIGN KEY (parent_comment_id) REFERENCES comments(id) ON DELETE SET NULL
);

CREATE TABLE material_views (
    id INT AUTO_INCREMENT PRIMARY KEY,
    material_id INT NOT NULL,
    view_date DATE NOT NULL,
    views_count INT NOT NULL,
    unique_visitors INT NOT NULL,
    CONSTRAINT fk_views_material FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE CASCADE
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_materials_status ON materials(status);
CREATE INDEX idx_materials_category ON materials(category_id);
CREATE INDEX idx_materials_author ON materials(author_id);
CREATE INDEX idx_materials_publication_date ON materials(publication_date);
CREATE INDEX idx_comments_status ON comments(status);
CREATE INDEX idx_comments_material ON comments(material_id);
CREATE INDEX idx_media_files_material ON media_files(material_id);
CREATE INDEX idx_material_views_material_date ON material_views(material_id, view_date);

INSERT INTO roles (name, description) VALUES
('Пользователь', 'Обычный пользователь сайта: просмотр опубликованных материалов и добавление комментариев'),
('Менеджер', 'Редактор или контент-менеджер: создание и изменение материалов, работа с медиа и комментариями'),
('Администратор', 'Полный доступ ко всем данным и настройкам системы');

INSERT INTO categories (name, slug, description) VALUES
('Новости', 'news', 'Оперативные новости сайта и компании'),
('Статьи', 'articles', 'Полноценные текстовые материалы и обзоры'),
('Интервью', 'interviews', 'Беседы с экспертами и представителями отрасли'),
('Обзоры', 'reviews', 'Аналитические обзоры сервисов и продуктов'),
('Инструкции', 'guides', 'Пошаговые руководства и инструкции'),
('Анонсы', 'announcements', 'Сообщения о будущих событиях и релизах'),
('События', 'events', 'Материалы о мероприятиях и конференциях'),
('Технологии', 'technologies', 'Контент о технологиях и инструментах'),
('Маркетинг', 'marketing', 'Публикации о маркетинге и продвижении'),
('Бизнес', 'business', 'Материалы о бизнес-процессах и стратегии'),
('Образование', 'education', 'Обучающие и методические материалы'),
('Кейсы', 'cases', 'Практические кейсы и разборы ситуаций'),
('Поддержка', 'support', 'Материалы для помощи пользователям'),
('FAQ', 'faq', 'Ответы на часто задаваемые вопросы'),
('Политики', 'policies', 'Внутренние и внешние правила сайта'),
('Документация', 'documentation', 'Техническая и проектная документация'),
('Мультимедиа', 'multimedia', 'Видео, аудио и галереи'),
('Блог', 'blog', 'Авторские записи и колонки'),
('Партнеры', 'partners', 'Новости и публикации о партнерах'),
('SEO', 'seo', 'Материалы по поисковой оптимизации');

INSERT INTO tags (name, slug) VALUES
('CMS', 'cms'),
('Контент', 'content'),
('Редактор', 'editor'),
('Публикация', 'publication'),
('Модерация', 'moderation'),
('SEO', 'seo-tag'),
('Аналитика', 'analytics'),
('Новости', 'news-tag'),
('Статья', 'article-tag'),
('Интервью', 'interview-tag'),
('Обзор', 'review-tag'),
('Инструкция', 'guide-tag'),
('Медиа', 'media'),
('Комментарии', 'comments-tag'),
('Сайт', 'website'),
('Трафик', 'traffic'),
('Рубрика', 'rubric'),
('Автор', 'author'),
('Редактирование', 'editing'),
('Статистика', 'statistics');

INSERT INTO media_types (name, extension, mime_type, is_image) VALUES
('JPEG изображение', 'jpg', 'image/jpeg', TRUE),
('PNG изображение', 'png', 'image/png', TRUE),
('WEBP изображение', 'webp', 'image/webp', TRUE),
('SVG иллюстрация', 'svg', 'image/svg+xml', TRUE),
('GIF анимация', 'gif', 'image/gif', TRUE),
('MP4 видео', 'mp4', 'video/mp4', FALSE),
('WEBM видео', 'webm', 'video/webm', FALSE),
('MP3 аудио', 'mp3', 'audio/mpeg', FALSE),
('WAV аудио', 'wav', 'audio/wav', FALSE),
('PDF документ', 'pdf', 'application/pdf', FALSE),
('DOCX документ', 'docx', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', FALSE),
('XLSX таблица', 'xlsx', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', FALSE),
('PPTX презентация', 'pptx', 'application/vnd.openxmlformats-officedocument.presentationml.presentation', FALSE),
('TXT файл', 'txt', 'text/plain', FALSE),
('CSV файл', 'csv', 'text/csv', FALSE),
('JSON файл', 'json', 'application/json', FALSE),
('XML файл', 'xml', 'application/xml', FALSE),
('ICO иконка', 'ico', 'image/x-icon', TRUE),
('ZIP архив', 'zip', 'application/zip', FALSE),
('MOV видео', 'mov', 'video/quicktime', FALSE);

INSERT INTO users (last_name, first_name, middle_name, email, password_hash, role_id) VALUES
('Иванов', 'Алексей', 'Сергеевич', 'ivanov.a@cms.local', 'hash_001', 1),
('Петров', 'Дмитрий', 'Андреевич', 'petrov.d@cms.local', 'hash_002', 1),
('Сидорова', 'Мария', 'Игоревна', 'sidorova.m@cms.local', 'hash_003', 1),
('Кузнецов', 'Илья', 'Павлович', 'kuznetsov.i@cms.local', 'hash_004', 1),
('Смирнова', 'Екатерина', 'Олеговна', 'smirnova.e@cms.local', 'hash_005', 1),
('Васильев', 'Никита', 'Романович', 'vasilev.n@cms.local', 'hash_006', 1),
('Попова', 'Анна', 'Викторовна', 'popova.a@cms.local', 'hash_007', 1),
('Соколов', 'Максим', 'Денисович', 'sokolov.m@cms.local', 'hash_008', 1),
('Лебедева', 'Юлия', 'Александровна', 'lebedeva.y@cms.local', 'hash_009', 1),
('Козлов', 'Артем', 'Валерьевич', 'kozlov.a@cms.local', 'hash_010', 1),
('Новикова', 'Дарья', 'Петровна', 'novikova.d@cms.local', 'hash_011', 1),
('Морозов', 'Кирилл', 'Ильич', 'morozov.k@cms.local', 'hash_012', 1),
('Волкова', 'Полина', 'Евгеньевна', 'volkova.p@cms.local', 'hash_013', 1),
('Федоров', 'Егор', 'Алексеевич', 'fedorov.e@cms.local', 'hash_014', 1),
('Орлова', 'Виктория', 'Дмитриевна', 'orlova.v@cms.local', 'hash_015', 1),
('Николаев', 'Роман', 'Игоревич', 'nikolaev.r@cms.local', 'hash_016', 1),
('Павлова', 'София', 'Михайловна', 'pavlova.s@cms.local', 'hash_017', 1),
('Семенов', 'Тимур', 'Владимирович', 'semenov.t@cms.local', 'hash_018', 1),
('Громова', 'Елена', 'Станиславовна', 'gromova.e@cms.local', 'hash_019', 2),
('Тарасов', 'Олег', 'Николаевич', 'tarasov.o@cms.local', 'hash_020', 2),
('Жукова', 'Ксения', 'Артемовна', 'zhukova.k@cms.local', 'hash_021', 2),
('Белов', 'Павел', 'Юрьевич', 'belov.p@cms.local', 'hash_022', 2),
('Комарова', 'Наталья', 'Ивановна', 'komarova.n@cms.local', 'hash_023', 3),
('Мельников', 'Сергей', 'Олегович', 'melnikov.s@cms.local', 'hash_024', 3);

DELIMITER //

DROP PROCEDURE IF EXISTS fill_materials //
CREATE PROCEDURE fill_materials()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE material_status VARCHAR(20);
    DECLARE content_type VARCHAR(30);

    WHILE i <= 120 DO
        SET content_type = CASE MOD(i, 6)
            WHEN 0 THEN 'Статья'
            WHEN 1 THEN 'Новость'
            WHEN 2 THEN 'Обзор'
            WHEN 3 THEN 'Инструкция'
            WHEN 4 THEN 'Интервью'
            ELSE 'Анонс'
        END;

        SET material_status = CASE MOD(i, 5)
            WHEN 0 THEN 'draft'
            WHEN 1 THEN 'review'
            WHEN 2 THEN 'scheduled'
            WHEN 3 THEN 'published'
            ELSE 'archived'
        END;

        INSERT INTO materials (
            title,
            slug,
            summary,
            content,
            image,
            author_id,
            editor_id,
            category_id,
            status,
            seo_title,
            seo_description,
            publication_date
        )
        VALUES (
            CONCAT(content_type, ' №', i),
            CONCAT('material-', i),
            CONCAT('Краткое описание для ', LOWER(content_type), ' №', i, '. Материал создан для проверки работы CMS.'),
            CONCAT(
                'Основной текст ', LOWER(content_type), ' №', i,
                '. Здесь хранится содержимое публикации для учебной системы управления контентом. ',
                'Материал используется для проверки поиска, фильтрации, публикации, SEO и связей между таблицами.'
            ),
            CONCAT(
                UNHEX('89504E470D0A1A0A'),
                UNHEX(SHA2(CONCAT('cms_main_image_', i), 256))
            ),
            ((i - 1) MOD 18) + 1,
            CASE
                WHEN material_status = 'draft' THEN NULL
                ELSE 19 + ((i - 1) MOD 6)
            END,
            ((i - 1) MOD 20) + 1,
            material_status,
            CONCAT(content_type, ' №', i, ' | CMS Demo'),
            CONCAT('SEO-описание для материала №', i, ' в учебной системе управления контентом.'),
            CASE
                WHEN material_status IN ('published', 'scheduled') THEN DATE_ADD('2025-01-01 09:00:00', INTERVAL i DAY)
                ELSE NULL
            END
        );

        SET i = i + 1;
    END WHILE;
END //

CALL fill_materials() //
DROP PROCEDURE IF EXISTS fill_materials //

DROP PROCEDURE IF EXISTS fill_material_tags //
CREATE PROCEDURE fill_material_tags()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 120 DO
        INSERT IGNORE INTO material_tags (material_id, tag_id) VALUES
        (i, ((i - 1) MOD 20) + 1),
        (i, ((i + 6) MOD 20) + 1),
        (i, ((i + 12) MOD 20) + 1);

        SET i = i + 1;
    END WHILE;
END //

CALL fill_material_tags() //
DROP PROCEDURE IF EXISTS fill_material_tags //

DROP PROCEDURE IF EXISTS fill_media_files //
CREATE PROCEDURE fill_media_files()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE media_type_value INT;
    DECLARE file_extension VARCHAR(20);

    WHILE i <= 60 DO
        SET media_type_value = ((i - 1) MOD 20) + 1;
        SELECT extension INTO file_extension
        FROM media_types
        WHERE id = media_type_value;

        INSERT INTO media_files (
            file_name,
            file_path,
            media_type_id,
            uploaded_by,
            material_id,
            file_size_kb,
            alt_text
        )
        VALUES (
            CONCAT('media_', i, '.', file_extension),
            CONCAT('/uploads/2025/', LPAD(i, 3, '0'), '_file.', file_extension),
            media_type_value,
            19 + ((i - 1) MOD 6),
            ((i - 1) MOD 60) + 1,
            120 + i * 8,
            CONCAT('Описание медиафайла №', i)
        );

        SET i = i + 1;
    END WHILE;
END //

CALL fill_media_files() //
DROP PROCEDURE IF EXISTS fill_media_files //

DROP PROCEDURE IF EXISTS fill_comments //
CREATE PROCEDURE fill_comments()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE comment_status VARCHAR(20);

    WHILE i <= 180 DO
        SET comment_status = CASE MOD(i, 4)
            WHEN 0 THEN 'approved'
            WHEN 1 THEN 'pending'
            WHEN 2 THEN 'rejected'
            ELSE 'spam'
        END;

        INSERT INTO comments (
            material_id,
            user_id,
            parent_comment_id,
            comment_text,
            status,
            created_at
        )
        VALUES (
            ((i - 1) MOD 120) + 1,
            ((i - 1) MOD 24) + 1,
            NULL,
            CONCAT('Комментарий №', i, '. Текст имитирует обратную связь читателя о качестве публикации, структуре страницы и полезности материала.'),
            comment_status,
            DATE_ADD('2025-02-01 10:00:00', INTERVAL i HOUR)
        );

        SET i = i + 1;
    END WHILE;
END //

CALL fill_comments() //
DROP PROCEDURE IF EXISTS fill_comments //

DROP PROCEDURE IF EXISTS fill_material_views //
CREATE PROCEDURE fill_material_views()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 150 DO
        INSERT INTO material_views (
            material_id,
            view_date,
            views_count,
            unique_visitors
        )
        VALUES (
            ((i - 1) MOD 120) + 1,
            DATE_ADD('2025-03-01', INTERVAL i DAY),
            50 + i * 3,
            20 + i * 2
        );

        SET i = i + 1;
    END WHILE;
END //

CALL fill_material_views() //
DROP PROCEDURE IF EXISTS fill_material_views //

DELIMITER ;

CREATE OR REPLACE VIEW published_materials AS
SELECT
    m.id,
    m.title,
    m.slug,
    m.summary,
    c.name AS category_name,
    CONCAT(u.last_name, ' ', u.first_name) AS author_name,
    m.publication_date,
    m.created_at,
    m.updated_at
FROM materials m
JOIN categories c ON c.id = m.category_id
JOIN users u ON u.id = m.author_id
WHERE m.status = 'published';

CREATE OR REPLACE VIEW approved_comments AS
SELECT
    c.id,
    c.material_id,
    CONCAT(u.last_name, ' ', u.first_name) AS user_name,
    c.comment_text,
    c.created_at
FROM comments c
JOIN users u ON u.id = c.user_id
WHERE c.status = 'approved';

CREATE ROLE IF NOT EXISTS 'cms_user_role', 'cms_manager_role', 'cms_admin_role';

GRANT SELECT ON cms_management.categories TO 'cms_user_role';
GRANT SELECT ON cms_management.tags TO 'cms_user_role';
GRANT SELECT ON cms_management.media_types TO 'cms_user_role';
GRANT SELECT ON cms_management.published_materials TO 'cms_user_role';
GRANT SELECT ON cms_management.approved_comments TO 'cms_user_role';
GRANT INSERT ON cms_management.comments TO 'cms_user_role';

GRANT SELECT ON cms_management.users TO 'cms_manager_role';
GRANT SELECT, INSERT, UPDATE ON cms_management.materials TO 'cms_manager_role';
GRANT SELECT, INSERT, UPDATE ON cms_management.media_files TO 'cms_manager_role';
GRANT SELECT, INSERT, UPDATE ON cms_management.comments TO 'cms_manager_role';
GRANT SELECT, INSERT, UPDATE ON cms_management.material_tags TO 'cms_manager_role';
GRANT SELECT ON cms_management.categories TO 'cms_manager_role';
GRANT SELECT ON cms_management.tags TO 'cms_manager_role';
GRANT SELECT ON cms_management.media_types TO 'cms_manager_role';
GRANT SELECT ON cms_management.material_views TO 'cms_manager_role';

GRANT ALL PRIVILEGES ON cms_management.* TO 'cms_admin_role';

CREATE USER IF NOT EXISTS 'cms_user'@'localhost' IDENTIFIED BY 'User123!';
CREATE USER IF NOT EXISTS 'cms_manager'@'localhost' IDENTIFIED BY 'Manager123!';
CREATE USER IF NOT EXISTS 'cms_admin'@'localhost' IDENTIFIED BY 'Admin123!';

GRANT 'cms_user_role' TO 'cms_user'@'localhost';
GRANT 'cms_manager_role' TO 'cms_manager'@'localhost';
GRANT 'cms_admin_role' TO 'cms_admin'@'localhost';

SET DEFAULT ROLE 'cms_user_role' TO 'cms_user'@'localhost';
SET DEFAULT ROLE 'cms_manager_role' TO 'cms_manager'@'localhost';
SET DEFAULT ROLE 'cms_admin_role' TO 'cms_admin'@'localhost';

FLUSH PRIVILEGES;
