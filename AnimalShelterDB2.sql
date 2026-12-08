USE AnimalShelterDB;

DROP TABLE IF EXISTS AnimalDatasetRaw;
CREATE TABLE AnimalDatasetRaw (
    source_id VARCHAR(50),
    animal_name VARCHAR(50),
    id_species INT,
    breed VARCHAR(100),
    id_gender INT,
    age_raw VARCHAR(50),
    id_size INT,
    color VARCHAR(100),
    distinctive_features TEXT,
    description TEXT,
    special_needs TEXT,
    arrival_date_raw VARCHAR(50),
    transfer_date_raw VARCHAR(50),
    id_status INT
);


LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/AnimalShelterDB_dataset.csv'
IGNORE INTO TABLE AnimalDatasetRaw
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(source_id, animal_name, id_species, breed, id_gender, age_raw, id_size, color, distinctive_features, description, special_needs, arrival_date_raw, transfer_date_raw, id_status)
# пустые строки записываем как NULL
SET id_size = NULLIF(id_size, ''),
    transfer_date_raw = NULLIF(transfer_date_raw, '');

SELECT * FROM AnimalDatasetRaw;


# проверка данных на пропуски (ISNULL, COALESCE)
SELECT
    COUNT(*) AS 'Всего записей',
    SUM(ISNULL(animal_name)) AS 'Пропуски клички',
    SUM(ISNULL(age_raw) OR age_raw = '')
        AS 'Пропуски возраста',
    SUM(ISNULL(color) OR color = '')
        AS 'Пропуски окраса',
    SUM(ISNULL(description) OR description = '')
        AS 'Пропуски описания',
    SUM(ISNULL(transfer_date_raw) OR transfer_date_raw = '')
        AS 'Пропуски даты передачи',
    SUM(COALESCE(special_needs, '') = '')
        AS 'Пропуски особых потребностей'
FROM AnimalDatasetRaw;

# дубликаты
SELECT
    animal_name,
    id_species,
    breed,
    id_gender,
    age_raw,
    id_size,
    color,
    arrival_date_raw,
    transfer_date_raw,
    id_status,
    COUNT(*) AS duplicate_count

FROM AnimalDatasetRaw

GROUP BY
    animal_name,
    id_species,
    breed,
    id_gender,
    age_raw,
    id_size,
    color,
    arrival_date_raw,
    transfer_date_raw,
    id_status

HAVING COUNT(*) > 1;

#  унификация справочных данных
DROP TABLE IF EXISTS animal_dataset_clean;
CREATE TABLE animal_dataset_clean AS
SELECT

    # унификация вида животного
    CASE
        WHEN TRIM(id_species) = '1' THEN 'Собака'
        WHEN TRIM(id_species) = '2' THEN 'Кошка'
        ELSE NULL
    END AS species,

    # унификация пола
    CASE
        WHEN TRIM(id_gender) = '1' THEN 'Мальчик'
        WHEN TRIM(id_gender) = '2' THEN 'Девочка'
        ELSE NULL
    END AS gender,

    # преобразование возраста в месяцы
    CASE
        WHEN age_raw IS NULL OR TRIM(age_raw) = '' THEN NULL

        WHEN LOWER(age_raw) LIKE '%месяц%' THEN
            CAST(REGEXP_SUBSTR(age_raw, '[0-9]+') AS UNSIGNED)

        WHEN LOWER(age_raw) LIKE '%год%' THEN
            CAST(REGEXP_SUBSTR(age_raw, '[0-9]+') AS UNSIGNED) * 12

        WHEN LOWER(age_raw) LIKE '%лет%' THEN
            CAST(REGEXP_SUBSTR(age_raw, '[0-9]+') AS UNSIGNED) * 12

        ELSE NULL
    END AS age_months,

    # унификация размера
    CASE
        WHEN TRIM(id_size) = '1' THEN 'Маленький'
        WHEN TRIM(id_size) = '2' THEN 'Средний'
        WHEN TRIM(id_size) = '3' THEN 'Большой'
        ELSE NULL
    END AS animal_size,

    # унификация статуса животного
    CASE
        WHEN TRIM(id_status) = '1' THEN 'Ищет дом'
        WHEN TRIM(id_status) = '2' THEN 'Пристроен'
        ELSE NULL
    END AS status

FROM AnimalDatasetRaw;

SELECT *
FROM animal_dataset_clean;

# проверка выбросов по возрасту
SELECT *
FROM animal_dataset_clean
WHERE age_months > 240; # больше 20 лет

# преобразование типов данных
DROP TABLE IF EXISTS AnimalDatasetClean;
CREATE TABLE AnimalDatasetClean (
    id_row INT PRIMARY KEY,
    animal_name VARCHAR(50),
    id_species INT,
    breed VARCHAR(100),
    id_gender INT,
    age_months INT,
    id_size INT,
    color VARCHAR(100),
    arrival_date DATE,
    transfer_date DATE,
    id_status INT
);

INSERT INTO AnimalDatasetClean (
    id_row, animal_name, id_species, breed, id_gender, age_months, id_size, color, arrival_date, transfer_date, id_status
)
SELECT 
    source_id,
    animal_name,
    id_species,
    breed,
    id_gender,
    # конвертация возраста в месяцы
    CASE 
        WHEN age_raw LIKE '%год%' OR age_raw LIKE '%лет%' 
            THEN CAST(SUBSTRING_INDEX(age_raw, ' ', 1) AS UNSIGNED) * 12
        WHEN age_raw LIKE '%мес%' 
            THEN CAST(SUBSTRING_INDEX(age_raw, ' ', 1) AS UNSIGNED)
        ELSE NULL 
    END AS age_months,
    id_size,
    color,
    # конвертация дат (исправление опечатки в '2026-24-09')
    CASE 
        WHEN arrival_date_raw = '2026-24-09' THEN STR_TO_DATE('2026-09-24', '%Y-%m-%d')
        WHEN arrival_date_raw = '' OR arrival_date_raw IS NULL THEN NULL
        ELSE STR_TO_DATE(arrival_date_raw, '%Y-%m-%d')
    END AS arrival_date,
    # конвертация даты передачи 
    CASE 
        WHEN transfer_date_raw = '' OR transfer_date_raw IS NULL THEN NULL
        ELSE STR_TO_DATE(transfer_date_raw, '%Y-%m-%d')
    END AS transfer_date,
    id_status
FROM AnimalDatasetRaw;

# удаление выброса
DELETE FROM AnimalDatasetClean
WHERE age_months > 240;

SELECT *
FROM AnimalDatasetClean;


# вычисление описательных статистик
SELECT 
    COUNT(age_months) AS 'Количество животных',
    SUM(age_months) AS 'Сумма возраста в месяцах',
    ROUND(AVG(age_months), 1) AS 'Средний возраст в месяцах',
    ROUND(AVG(age_months) / 12, 2) AS 'Средний возраст в годах',
    ROUND(STDDEV_POP(age_months), 2) AS 'Стандартное отклонение',
    MIN(age_months) AS 'Минимальный возраст в месяцах',
    MAX(age_months) AS 'Максимальный возраст в месяцах'
FROM AnimalDatasetClean;

# мода 
SELECT 
    age_months AS 'Возраст в месяцах',
    COUNT(*) AS 'Количество'
FROM AnimalDatasetClean
WHERE age_months IS NOT NULL
GROUP BY age_months
ORDER BY COUNT(*) DESC
LIMIT 1;

# медиана и квартили
WITH age_ordered AS (
    SELECT
        age_months,
        ROW_NUMBER() OVER (ORDER BY age_months) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM AnimalDatasetClean
)

SELECT
    AVG(
        CASE
            WHEN row_num IN (
                FLOOR((total_rows + 1) / 2),
                CEIL((total_rows + 1) / 2)
            )
            THEN age_months
        END
    ) AS 'Медиана',
    MIN(
        CASE
            WHEN row_num >= CEIL(total_rows * 0.25)
            THEN age_months
        END
    ) AS 'Первый квартиль',
    MIN(
        CASE
            WHEN row_num >= CEIL(total_rows * 0.75)
            THEN age_months
        END
    ) AS 'Третий квартиль'
FROM age_ordered;

# ранжирование данных средствами оконных функций (DENSE_RANK)
SELECT
    DENSE_RANK() OVER w AS 'rank',
    species_name,
    count
FROM (
    SELECT s.species_name, COUNT(*) AS count
    FROM AnimalDatasetClean a
    JOIN Species s ON a.id_species = s.id_species
    WHERE s.species_name IS NOT NULL
    GROUP BY s.species_name
) AS species_counts
WINDOW w AS (ORDER BY count DESC)
ORDER BY 'rank';

# разбивка данных на группы группы (NTILE) по возрасту
SELECT
    animal_name,
    age_months,
    NTILE(4) OVER w AS 'age_group'
FROM AnimalDatasetClean
WINDOW w AS (ORDER BY age_months);

# смещение (LAG)
SELECT
    arrival_date AS created_at, 
    count,
    count - LAG(count, 1) OVER w AS diff
FROM (
    SELECT
        arrival_date,
        COUNT(*) AS count
    FROM AnimalDatasetClean
    WHERE arrival_date IS NOT NULL
    GROUP BY arrival_date
) AS daily
WINDOW w AS (ORDER BY arrival_date)
ORDER BY arrival_date;


# фреймы и расчет скользящего среднего
SELECT
    arrival_date AS created_at, 
    count,
    ROUND(AVG(count) OVER w, 2) AS 'скользящее среднее'
FROM (
    SELECT
        arrival_date,
        COUNT(*) AS count
    FROM AnimalDatasetClean
    WHERE arrival_date IS NOT NULL
    GROUP BY arrival_date
) AS daily
WINDOW w AS (
    ORDER BY arrival_date
    ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING
)
ORDER BY arrival_date;