DROP DATABASE IF EXISTS AnimalShelterDB1;
CREATE DATABASE AnimalShelterDB1;
USE AnimalShelterDB1;

# создание таблиц и связей
# таблица видов животных
CREATE TABLE Species (
    id_species INT AUTO_INCREMENT PRIMARY KEY,
    species_name VARCHAR(50) NOT NULL UNIQUE
);

# таблица полов
CREATE TABLE Gender (
    id_gender INT AUTO_INCREMENT PRIMARY KEY,
    gender_name VARCHAR(20) NOT NULL UNIQUE
);

# таблица размеров
CREATE TABLE Size (
    id_size INT AUTO_INCREMENT PRIMARY KEY,
    size_name VARCHAR(20) NOT NULL UNIQUE
);

# таблица статусов
CREATE TABLE Statuses (
    id_status INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE
);

# таблица ролей сотрудников
CREATE TABLE Roles (
    id_role INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

# таблица пользователей
CREATE TABLE Users (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    login VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    user_name VARCHAR(100) NOT NULL,
    id_role INT NOT NULL,
    FOREIGN KEY (id_role) REFERENCES Roles(id_role)
);

# таблица карточки питомцев
CREATE TABLE Animals (
    id_animal INT AUTO_INCREMENT PRIMARY KEY,
    animal_name VARCHAR(50) NOT NULL,
    id_species INT NOT NULL,
    breed VARCHAR(100) DEFAULT 'Метис',
    id_gender INT NOT NULL,
    age VARCHAR(50) NOT NULL,
    id_size INT NULL,
    color VARCHAR(100),
    distinctive_features TEXT,
    description TEXT,
    special_needs TEXT,
    arrival_date DATE NOT NULL,
    transfer_date DATE NULL, 
    id_status INT NOT NULL,
    id_main_photo INT NULL,
    
    # связи с родительскими таблицами
    FOREIGN KEY (id_species) REFERENCES Species(id_species),
    FOREIGN KEY (id_gender) REFERENCES Gender(id_gender),
    FOREIGN KEY (id_size) REFERENCES Size(id_size),
    FOREIGN KEY (id_status) REFERENCES Statuses(id_status)
);

# таблица фотографий питомцев
CREATE TABLE AnimalPhotos (
    id_photo INT AUTO_INCREMENT PRIMARY KEY,
    id_animal INT NOT NULL,
    file_path VARCHAR(255) NOT NULL,
    is_main BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (id_animal) REFERENCES Animals(id_animal) ON DELETE CASCADE
);

# таблица договоров
CREATE TABLE Contract (
    id_contract INT AUTO_INCREMENT PRIMARY KEY,
    id_animal INT NOT NULL UNIQUE, 
    owner_name VARCHAR(150) NOT NULL,
    passport VARCHAR(20) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address VARCHAR(255) NOT NULL,
    document_number INT NOT NULL,
    transfer_date DATE NOT NULL,
    FOREIGN KEY (id_animal) REFERENCES Animals(id_animal)
);

#  изменение структуры таблиц
ALTER TABLE Animals 
ADD FOREIGN KEY (id_main_photo) REFERENCES AnimalPhotos(id_photo) ON DELETE SET NULL; # дополнительно создаем связь для главного фото 

SHOW TABLES;

# вставка записей
# заполняем справочники
INSERT INTO Species (species_name) VALUES ('Собака'), ('Кошка');
INSERT INTO Gender (gender_name) VALUES ('Мальчик'), ('Девочка');
INSERT INTO Size (size_name) VALUES ('Маленький'), ('Средний'), ('Большой');
INSERT INTO Statuses (status_name) VALUES ('Ищет дом'), ('Пристроен');
INSERT INTO Roles (role_name) VALUES ('Волонтер'), ('Куратор'), ('Администратор');

# заполняем сотрудников
INSERT INTO Users (login, password, user_name, id_role) 
VALUES 
('aa', '123', 'Иванов И.А.', 1),
('ss', '456', 'Иванов П.В.', 2),
('dd', '789', 'Иванов А.Г.', 3);

# заполняем карточки животных
INSERT INTO Animals (animal_name, id_species, breed, id_gender, age, id_size, color, description, arrival_date, transfer_date, id_status) 
VALUES 
('Понка', 1, 'Метис', 2, '1 год', 3, 'Серый', 'Понка - из тех собак, которые готовы дарить ласку каждому...', '2025-11-24', NULL, 1),
('Спайк', 1, 'Метис', 1, '5 лет', 3, 'Серый', 'Спайк - пёс, полный энергии...', '2026-02-11', NULL, 1),
('Амира', 2, 'Метис', 2, '8 лет', NULL, 'Коричневый', 'Спокойный характер', '2026-09-24', NULL, 1),
('Бланка', 1, 'Метис', 2, '1 год', 2, 'Бежевый', 'Бланка - это сочетание скромности...', '2025-10-03', '2026-07-01', 2),
('Нильс', 1, 'Метис', 1, '3 года', 2, 'Серый', 'Небольшой бывшедомашний песик...', '2026-04-02', '2026-10-03', 2),
('Перса', 1, 'Метис', 2, '2 года', 3, 'Рыжий', 'Отличная охраница, игривая...', '2025-11-22', '2026-08-08', 2);

# заполняем фотографии
INSERT INTO AnimalPhotos (id_animal, file_path, is_main) 
VALUES 
(1, '/img/ponka_1.jpg', TRUE), 
(1, '/img/ponka_2.jpg', FALSE),
(2, '/img/spaik_1.jpg', TRUE),
(3, '/img/amira_1.jpg', TRUE),
(4, '/img/blanka_1.jpg', TRUE);

# назначаем главные фото в карточках животных (обновляем поле id_main_photo)
UPDATE Animals SET id_main_photo = 1 WHERE id_animal = 1;
UPDATE Animals SET id_main_photo = 3 WHERE id_animal = 2;
UPDATE Animals SET id_main_photo = 4 WHERE id_animal = 3;
UPDATE Animals SET id_main_photo = 5 WHERE id_animal = 4;

# заполняем договоры
INSERT INTO Contract (id_animal, owner_name, passport, phone, address, document_number, transfer_date) 
VALUES 
(4, 'Петров И.А.', '11', '44', 'Адрес 1', 1, '2026-07-01'),
(5, 'Петров П.В.', '22', '55', 'Адрес 2', 2, '2026-10-03'),
(6, 'Петров А.Г.', '33', '66', 'Адрес 3', 3, '2026-08-08');

# обновление записей
UPDATE Animals 
SET description = 'Спокойный характер. Любит играть с мячиком.' 
WHERE id_animal = 3;

# удаление записей
DELETE FROM AnimalPhotos 
WHERE id_photo = 2;

# создание пользователей и наделение их правами
# права волонтеров
CREATE USER IF NOT EXISTS 'volunteer_user'@'localhost' IDENTIFIED BY 'volunteer_pass';
GRANT SELECT, INSERT, UPDATE ON AnimalShelterDB.Animals TO 'volunteer_user'@'localhost';
GRANT SELECT, INSERT ON AnimalShelterDB.AnimalPhotos TO 'volunteer_user'@'localhost';
GRANT SELECT ON AnimalShelterDB.Species TO 'volunteer_user'@'localhost';
GRANT SELECT ON AnimalShelterDB.Gender TO 'volunteer_user'@'localhost';
GRANT SELECT ON AnimalShelterDB.Size TO 'volunteer_user'@'localhost';
GRANT SELECT ON AnimalShelterDB.Statuses TO 'volunteer_user'@'localhost';
# у администратора права на любые действия
CREATE USER IF NOT EXISTS 'admin_user'@'localhost' IDENTIFIED BY 'admin_pass';
GRANT ALL PRIVILEGES ON AnimalShelterDB.* TO 'admin_user'@'localhost';
FLUSH PRIVILEGES;

DESCRIBE Species;
DESCRIBE Gender;
DESCRIBE Size;
DESCRIBE Statuses;
DESCRIBE Roles;
DESCRIBE Users;
DESCRIBE Animals;
DESCRIBE AnimalPhotos;
DESCRIBE Contract;


# Часть 3. Процедурные расширения SQL
# хранимые процедуры
# передача животного владельцу
DROP PROCEDURE IF EXISTS RegisterAdoption;

DELIMITER //
CREATE PROCEDURE RegisterAdoption(
    IN p_animal_id INT,
    IN p_owner_name VARCHAR(150),
    IN p_phone VARCHAR(20),
    IN p_document_number INT
)
BEGIN
    DECLARE v_status INT;

    # Сначала сохраняем статус в переменную
    SELECT id_status INTO v_status FROM Animals WHERE id_animal = p_animal_id;

    # Теперь проверяем переменную
    IF v_status = 2 THEN
        SELECT 'Ошибка: Животное уже пристроено!' AS 'Результат';
    ELSEIF v_status IS NULL THEN
        SELECT 'Ошибка: Животное с таким ID не найдено!' AS 'Результат';
    ELSE
        # вставляем договор
        INSERT INTO Contract (id_animal, owner_name, passport, phone, address, document_number, transfer_date) 
        VALUES (p_animal_id, p_owner_name, 'Не указан', p_phone, 'Не указан', p_document_number, CURDATE());
        
        # обновляем статус животного и дату передачи
        UPDATE Animals 
        SET id_status = 2, transfer_date = CURDATE() 
        WHERE id_animal = p_animal_id;
        
        SELECT CONCAT('Животное с ID ', p_animal_id, ' успешно передано владельцу ', p_owner_name) AS 'Результат';
    END IF;
END //
DELIMITER ;

CALL RegisterAdoption(2, 'Сидоров С.С.', '999-888-77-66', 101);


# отчет за период
DROP PROCEDURE IF EXISTS GetShelterReport;

DELIMITER //
CREATE PROCEDURE GetShelterReport(
    IN p_date_from    DATE,
    IN p_date_to      DATE,
    IN p_status_id    INT,     
    IN p_species_id   INT     
)
BEGIN
    SELECT
        s.species_name AS 'Вид',
        COUNT(a.id_animal) AS 'Всего',
        SUM(CASE WHEN a.id_status = 2 THEN 1 ELSE 0 END) AS 'Пристроено',
        SUM(CASE WHEN a.id_status = 1 THEN 1 ELSE 0 END) AS 'Осталось в приюте',
        ROUND(AVG(DATEDIFF(IFNULL(a.transfer_date, CURDATE()), a.arrival_date)), 1) AS 'Ср. срок пребывания (дней)'
    FROM Animals a
    JOIN Species s ON a.id_species = s.id_species
    WHERE a.arrival_date BETWEEN p_date_from AND p_date_to
      AND (p_status_id  IS NULL OR a.id_status  = p_status_id)
      AND (p_species_id IS NULL OR a.id_species = p_species_id)
    GROUP BY s.species_name
    ORDER BY s.species_name;
END //
DELIMITER ;

CALL GetShelterReport('2025-01-01', '2026-12-31', NULL, NULL);


# просмотр каталога животных
DROP PROCEDURE IF EXISTS GetAnimalsCatalog;

DELIMITER //
CREATE PROCEDURE GetAnimalsCatalog(
    IN p_species_id INT,  
    IN p_gender_id  INT,  
    IN p_size_id    INT,  
    IN p_status_id  INT   
)
BEGIN
    SELECT
        a.id_animal        AS 'Код',
        a.animal_name      AS 'Кличка',
        s.species_name     AS 'Вид',
        g.gender_name      AS 'Пол',
        sz.size_name       AS 'Размер',
        st.status_name     AS 'Статус',
        a.age              AS 'Возраст'
    FROM Animals a
    JOIN Species s  ON a.id_species = s.id_species
    JOIN Gender g ON a.id_gender = g.id_gender
    JOIN Statuses st ON a.id_status = st.id_status
    LEFT JOIN Size sz ON a.id_size = sz.id_size
    WHERE (p_species_id IS NULL OR a.id_species = p_species_id)
      AND (p_gender_id IS NULL OR a.id_gender = p_gender_id)
      AND (p_size_id IS NULL OR a.id_size = p_size_id)
      AND (p_status_id  IS NULL OR a.id_status = p_status_id)
    ORDER BY a.animal_name;
END //
DELIMITER ;

CALL GetAnimalsCatalog(NULL, NULL, NULL, 2); # только пристроенные


# функции
# количество животных в приюте
DROP FUNCTION IF EXISTS CountAnimals;

DELIMITER //
CREATE FUNCTION CountAnimals() 
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_count INT;
    # животных со статусом "Ищет дом" (id_status = 1)
    SELECT COUNT(*) INTO v_count 
    FROM Animals 
    WHERE id_status = 1;
    
    RETURN v_count;
END //
DELIMITER ;

SELECT CountAnimals() AS 'Животных в приюте (ищут дом)';


# сколько дней животные в приюте
DROP FUNCTION IF EXISTS GetDaysInShelter;

DELIMITER //
CREATE FUNCTION GetDaysInShelter(p_animal_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_arrival  DATE;
    DECLARE v_transfer DATE;
    DECLARE v_days     INT;

    SELECT arrival_date, transfer_date
    INTO v_arrival, v_transfer
    FROM Animals
    WHERE id_animal = p_animal_id;

    # если ещё животное не пристроено, считаем по сегодняшний день
    SET v_days = DATEDIFF(IFNULL(v_transfer, CURDATE()), v_arrival);

    RETURN v_days;
END //
DELIMITER ;

SELECT GetDaysInShelter(1) AS 'Дней в приюте';


# доля пристроенных животных
DROP FUNCTION IF EXISTS GetAdoptionRate;

DELIMITER //
CREATE FUNCTION GetAdoptionRate()
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_total    INT;
    DECLARE v_adopted  INT;
    DECLARE v_rate     INT;

    SELECT COUNT(*) INTO v_total FROM Animals;
    # пристроенные (id_status = 2)
    SELECT COUNT(*) INTO v_adopted FROM Animals WHERE id_status = 2;
    
    IF v_total = 0 THEN RETURN 0; END IF;
    
    SET v_rate = (v_adopted / v_total) * 100;

    RETURN v_rate;
END //
DELIMITER ;

SELECT GetAdoptionRate() AS 'Доля пристроенных, %';


# триггеры
# автоматическая коррекция дат при заполнении
DROP TRIGGER IF EXISTS trg_animals_bi;

DELIMITER //
CREATE TRIGGER trg_animals_bi
BEFORE INSERT ON Animals
FOR EACH ROW
BEGIN
    IF NEW.arrival_date > CURDATE() THEN
        SET NEW.arrival_date = CURDATE();
    END IF;

    IF NEW.transfer_date IS NOT NULL AND NEW.transfer_date > CURDATE() THEN
        SET NEW.transfer_date = CURDATE();
    END IF;

    IF NEW.transfer_date IS NOT NULL AND NEW.transfer_date < NEW.arrival_date THEN
        SET NEW.transfer_date = NEW.arrival_date;
    END IF;
END //
DELIMITER ;

# автоматическая дата передачи со сменой статуса
# если дата передачи пустая, подставляем текущую и если статус вернули в «Ищет дом» (id = 1), то очищаем дату передачи
DROP TRIGGER IF EXISTS trg_animals_bu_status;

DELIMITER //
CREATE TRIGGER trg_animals_bu_status
BEFORE UPDATE ON Animals
FOR EACH ROW
BEGIN
    IF NEW.id_status = 2 AND NEW.transfer_date IS NULL THEN
        SET NEW.transfer_date = CURDATE();
    END IF;

    IF NEW.id_status = 1 THEN
        SET NEW.transfer_date = NULL;
    END IF;
END //
DELIMITER ;

# синхронизация статуса животного при вставке договора
DROP TRIGGER IF EXISTS trg_contract_ai;

DELIMITER //
CREATE TRIGGER trg_contract_ai
AFTER INSERT ON Contract
FOR EACH ROW
BEGIN
    UPDATE Animals
    SET id_status = 2,
        transfer_date = NEW.transfer_date
    WHERE id_animal = NEW.id_animal
      AND id_status <> 2;
END //
DELIMITER ;


# перебор животных заданного вида
DROP PROCEDURE IF EXISTS Cursor_AnimalsBySpecies;

DELIMITER //
CREATE PROCEDURE Cursor_AnimalsBySpecies(IN p_species_id INT)  
BEGIN
    DECLARE v_done   BOOLEAN DEFAULT FALSE;
    DECLARE v_name   VARCHAR(50);
    DECLARE v_status INT;

    DECLARE cur_animals CURSOR FOR
        SELECT animal_name, id_status FROM Animals WHERE id_species = p_species_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    OPEN cur_animals;

    read_loop: LOOP
        FETCH cur_animals INTO v_name, v_status;
        IF v_done THEN
            LEAVE read_loop;
        END IF;
        
        SELECT v_name, v_status;
    END LOOP;

    CLOSE cur_animals;
END //
DELIMITER ;

CALL Cursor_AnimalsBySpecies(1);


# перебор договоров и вывод владельцев
DROP PROCEDURE IF EXISTS Cursor_AdoptedOwners;

DELIMITER //
CREATE PROCEDURE Cursor_AdoptedOwners()
BEGIN
    DECLARE v_done    BOOLEAN DEFAULT FALSE;
    DECLARE v_owner   VARCHAR(150);
    DECLARE v_animal  VARCHAR(50);

    DECLARE cur_contracts CURSOR FOR
        SELECT c.owner_name, a.animal_name
        FROM Contract c
        JOIN Animals a ON c.id_animal = a.id_animal;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    OPEN cur_contracts;

    read_loop: LOOP
        FETCH cur_contracts INTO v_owner, v_animal;
        IF v_done THEN
            LEAVE read_loop;
        END IF;
        
        SELECT v_owner AS 'Владелец', v_animal AS 'Животное';
    END LOOP;

    CLOSE cur_contracts;
END //
DELIMITER ;

CALL Cursor_AdoptedOwners();


# перебор всех животных и расчет срока пребывания
DROP PROCEDURE IF EXISTS Cursor_ShelterDays;

DELIMITER //
CREATE PROCEDURE Cursor_ShelterDays()
BEGIN
    DECLARE v_done     BOOLEAN DEFAULT FALSE;
    DECLARE v_id       INT;
    DECLARE v_name     VARCHAR(50);
    DECLARE v_arrival  DATE;
    DECLARE v_transfer DATE;

    DECLARE cur_days CURSOR FOR
        SELECT id_animal, animal_name, arrival_date, transfer_date
        FROM Animals;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    OPEN cur_days;

    read_loop: LOOP
        FETCH cur_days INTO v_id, v_name, v_arrival, v_transfer;
        IF v_done THEN
            LEAVE read_loop;
        END IF;
        
        SELECT v_name AS 'Кличка',
               DATEDIFF(IFNULL(v_transfer, CURDATE()), v_arrival) AS 'Дней в приюте';
    END LOOP;

    CLOSE cur_days;
END //
DELIMITER ;

CALL Cursor_ShelterDays();