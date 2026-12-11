-- ============================================================
-- Проект: Анализ данных о фондах и инвестициях (Startup Investments)
-- База данных: стартапы, венчурные фонды, раунды финансирования,
-- инвестиции, приобретения, сотрудники и их образование.
-- ============================================================

-- 1. Посчитайте, сколько компаний закрылось.
SELECT COUNT(*)
FROM company
WHERE status = 'closed';


-- 2. Отобразите количество привлечённых средств для новостных компаний США.
--    Используйте таблицу company. Отсортируйте по убыванию funding_total.
SELECT funding_total
FROM company
WHERE country_code = 'USA'
  AND category_code = 'news'
ORDER BY funding_total DESC;


-- 3. Найдите общую сумму сделок по покупке одних компаний другими в долларах.
--    Отберите сделки, которые осуществлялись только за наличные (cash)
--    с 2011 по 2013 год включительно.
SELECT SUM(price_amount)
FROM acquisition
WHERE term_code = 'cash'
  AND EXTRACT(YEAR FROM acquired_at) BETWEEN 2011 AND 2013;


-- 4. Отобразите имя, фамилию и названия аккаунтов людей в поле network_username,
--    у которых названия аккаунтов начинаются на 'Silver'.
SELECT first_name,
       last_name,
       network_username
FROM people
WHERE network_username LIKE 'Silver%';


-- 5. Выведите на экран всю информацию о людях, у которых названия аккаунтов
--    в поле network_username содержат подстроку 'money', а фамилия начинается на 'K'.
SELECT *
FROM people
WHERE network_username LIKE '%money%'
  AND last_name LIKE 'K%';


-- 6. Для каждой страны отобразите общую сумму привлечённых инвестиций,
--    которые получили компании, зарегистрированные в этой стране.
--    Страну, в которой зарегистрирована компания, можно определить по коду страны.
--    Отсортируйте данные по убыванию суммы.
SELECT country_code,
       SUM(funding_total) AS total_funding
FROM company
GROUP BY country_code
ORDER BY total_funding DESC;


-- 7. Составьте таблицу, в которую войдёт дата проведения раунда,
--    а также минимальное и максимальное значения суммы инвестиций, привлечённых в эту дату.
--    Оставьте в итоговой таблице только те записи, в которых минимальное значение
--    суммы инвестиций не равно нулю и не равно максимальному значению.
SELECT funded_at,
       MIN(raised_amount) AS min_raised,
       MAX(raised_amount) AS max_raised
FROM funding_round
GROUP BY funded_at
HAVING MIN(raised_amount) <> 0
   AND MIN(raised_amount) <> MAX(raised_amount);


-- 8. Создайте поле с категориями:
--    Для фондов, которые инвестируют в 100 и более компаний, назначьте категорию high_activity.
--    Для фондов, которые инвестируют в 20 и более компаний до 100, назначьте категорию middle_activity.
--    Если количество инвестируемых компаний фонда не достигает 20, назначьте категорию low_activity.
--    Отобразите все поля таблицы fund и новое поле с категориями.
SELECT *,
       CASE
           WHEN invested_companies >= 100 THEN 'high_activity'
           WHEN invested_companies >= 20  THEN 'middle_activity'
           ELSE 'low_activity'
       END AS activity_category
FROM fund;


-- 9. Для каждой из категорий, назначенных в предыдущем задании, посчитайте округлённое
--    до ближайшего целого числа среднее количество инвестиционных раундов, в которых фонд принимал участие.
--    Выведите на экран категории и среднее число инвестиционных раундов.
--    Отсортируйте таблицу по возрастанию среднего.
SELECT CASE
           WHEN invested_companies >= 100 THEN 'high_activity'
           WHEN invested_companies >= 20  THEN 'middle_activity'
           ELSE 'low_activity'
       END AS activity_category,
       ROUND(AVG(investment_rounds)) AS avg_rounds
FROM fund
GROUP BY activity_category
ORDER BY avg_rounds;


-- 10. Проанализируйте, в каких странах находятся фонды, которые чаще всего инвестируют в стартапы.
--     Для каждой страны посчитайте минимальное, максимальное и среднее число компаний,
--     в которые инвестировали фонды, основанные с 2010 по 2012 год включительно.
--     Исключите страны с фондами, у которых минимальное число компаний, получивших инвестиции, равно нулю.
--     Выгрузите десять самых активных стран-инвесторов: отсортируйте по среднему количеству компаний
--     по убыванию, затем добавьте сортировку по коду страны в лексикографическом порядке.
SELECT country_code AS country,
       MIN(invested_companies) AS min_invested,
       MAX(invested_companies) AS max_invested,
       AVG(invested_companies) AS avg_invested
FROM fund
WHERE EXTRACT(YEAR FROM founded_at) BETWEEN 2010 AND 2012
GROUP BY country_code
HAVING MIN(invested_companies) <> 0
ORDER BY avg_invested DESC,
         country_code
LIMIT 10;


-- 11. Отобразите имя и фамилию всех сотрудников стартапов.
--     Добавьте поле с названием учебного заведения, которое окончил сотрудник,
--     если эта информация известна.
SELECT p.first_name,
       p.last_name,
       e.instituition
FROM people AS p
LEFT JOIN education AS e ON e.person_id = p.id;


-- 12. Для каждой компании найдите количество учебных заведений, которые окончили её сотрудники.
--     Выведите название компании и число уникальных названий учебных заведений.
--     Составьте топ-5 компаний по количеству университетов.
SELECT c.name,
       COUNT(DISTINCT e.instituition) AS institutions_count
FROM company AS c
JOIN people AS p ON c.id = p.company_id
JOIN education AS e ON p.id = e.person_id
GROUP BY c.id, c.name
ORDER BY institutions_count DESC
LIMIT 5;


-- 13. Составьте список с уникальными названиями закрытых компаний,
--     для которых первый раунд финансирования оказался последним.
SELECT DISTINCT c.name
FROM company AS c
JOIN funding_round AS fr ON c.id = fr.company_id
WHERE c.status = 'closed'
  AND fr.is_first_round = 1
  AND fr.is_last_round = 1;


-- 14. Составьте список уникальных номеров сотрудников, которые работают
--     в компаниях, отобранных в предыдущем задании.
SELECT DISTINCT p.id
FROM people AS p
WHERE p.company_id IN (
    SELECT c.id
    FROM company AS c
    JOIN funding_round AS fr ON c.id = fr.company_id
    WHERE c.status = 'closed'
      AND fr.is_first_round = 1
      AND fr.is_last_round = 1
);


-- 15. Составьте таблицу, куда войдут уникальные пары: идентификатор сотрудника
--     из предыдущей задачи и учебное заведение, которое окончил сотрудник.
SELECT DISTINCT p.id,
       e.instituition
FROM people AS p
JOIN education AS e ON p.id = e.person_id
WHERE p.company_id IN (
    SELECT c.id
    FROM company AS c
    JOIN funding_round AS fr ON c.id = fr.company_id
    WHERE c.status = 'closed'
      AND fr.is_first_round = 1
      AND fr.is_last_round = 1
);


-- 16. Посчитайте количество учебных заведений для каждого сотрудника из предыдущего задания.
--     При подсчёте учитывайте, что некоторые сотрудники могли окончить одно и то же заведение дважды.
WITH closed_one_round_companies AS (
    SELECT c.id
    FROM company AS c
    JOIN funding_round AS fr ON c.id = fr.company_id
    WHERE c.status = 'closed'
      AND fr.is_first_round = 1
      AND fr.is_last_round = 1
),
target_employees AS (
    SELECT DISTINCT p.id
    FROM people AS p
    WHERE p.company_id IN (SELECT id FROM closed_one_round_companies)
)
SELECT te.id,
       COUNT(DISTINCT e.instituition) AS institutions_count
FROM target_employees AS te
LEFT JOIN education AS e ON te.id = e.person_id
GROUP BY te.id;


-- 17. Дополните предыдущий запрос и выведите среднее число учебных заведений
--     (все, не только уникальные) для сотрудников разных компаний.
--     Нужно вывести только одну запись, группировка по сотрудникам — в подзапросе.
WITH closed_one_round_companies AS (
    SELECT c.id
    FROM company AS c
    JOIN funding_round AS fr ON c.id = fr.company_id
    WHERE c.status = 'closed'
      AND fr.is_first_round = 1
      AND fr.is_last_round = 1
),
employee_institutions AS (
    SELECT p.id,
           COUNT(e.instituition) AS institutions_count
    FROM people AS p
    LEFT JOIN education AS e ON p.id = e.person_id
    WHERE p.company_id IN (SELECT id FROM closed_one_round_companies)
    GROUP BY p.id
)
SELECT AVG(institutions_count) AS avg_institutions
FROM employee_institutions;


-- 18. Напишите похожий запрос: выведите среднее число учебных заведений
--     (все, не только уникальные), которые окончили сотрудники Facebook*.
--     *(сервис, запрещённый на территории РФ)
WITH employee_institutions AS (
    SELECT p.id,
           COUNT(e.instituition) AS institutions_count
    FROM people AS p
    JOIN company AS c ON p.company_id = c.id
    LEFT JOIN education AS e ON p.id = e.person_id
    WHERE c.name = 'Facebook'
    GROUP BY p.id
)
SELECT AVG(institutions_count) AS avg_institutions
FROM employee_institutions;


-- 19. Составьте таблицу из полей:
--     name_of_fund — название фонда;
--     name_of_company — название компании;
--     amount — сумма инвестиций, которую привлекла компания в раунде.
--     В таблицу войдут данные о компаниях, в истории которых было больше шести важных этапов,
--     а раунды финансирования проходили с 2012 по 2013 год включительно.
SELECT f.name AS name_of_fund,
       c.name AS name_of_company,
       fr.raised_amount AS amount
FROM investment AS i
JOIN company AS c ON c.id = i.company_id
JOIN fund AS f ON f.id = i.fund_id
JOIN funding_round AS fr ON fr.id = i.funding_round_id
WHERE c.milestones > 6
  AND EXTRACT(YEAR FROM fr.funded_at) BETWEEN 2012 AND 2013;


-- 20. Выгрузите таблицу, в которой будут такие поля:
--     - название компании-покупателя;
--     - сумма сделки;
--     - название компании, которую купили;
--     - сумма инвестиций, вложенных в купленную компанию;
--     - доля: во сколько раз сумма покупки превысила сумму вложенных в компанию инвестиций,
--       округлённая до ближайшего целого числа.
--     Не учитывайте сделки, в которых сумма покупки равна нулю.
--     Если сумма инвестиций в компанию равна нулю, исключите такую компанию из таблицы.
--     Отсортируйте таблицу по сумме сделки по убыванию, а затем по названию купленной компании
--     в лексикографическом порядке. Ограничьте таблицу первыми десятью записями.
SELECT c_acquiring.name AS acquiring_company,
       a.price_amount,
       c_acquired.name AS acquired_company,
       c_acquired.funding_total,
       ROUND(a.price_amount / c_acquired.funding_total) AS price_to_funding_ratio
FROM acquisition AS a
JOIN company AS c_acquiring ON a.acquiring_company_id = c_acquiring.id
JOIN company AS c_acquired  ON a.acquired_company_id = c_acquired.id
WHERE a.price_amount > 0
  AND c_acquired.funding_total > 0
ORDER BY a.price_amount DESC,
         c_acquired.name
LIMIT 10;


-- 21. Выгрузите таблицу, в которую войдут названия компаний из категории 'social',
--     получившие финансирование с 2010 по 2013 год включительно.
--     Проверьте, что сумма инвестиций не равна нулю.
--     Выведите также номер месяца, в котором проходил раунд финансирования.
SELECT c.name,
       EXTRACT(MONTH FROM fr.funded_at) AS funding_month
FROM company AS c
JOIN funding_round AS fr ON c.id = fr.company_id
WHERE c.category_code = 'social'
  AND fr.raised_amount <> 0
  AND EXTRACT(YEAR FROM fr.funded_at) BETWEEN 2010 AND 2013;


-- 22. Отберите данные по месяцам с 2010 по 2013 год, когда проходили инвестиционные раунды.
--     Сгруппируйте данные по номеру месяца и получите таблицу, в которой будут поля:
--     - номер месяца, в котором проходили раунды;
--     - количество уникальных названий фондов из США, которые инвестировали в этом месяце;
--     - количество компаний, купленных за этот месяц;
--     - общая сумма сделок по покупкам в этом месяце.
WITH funding_by_month AS (
    SELECT EXTRACT(MONTH FROM fr.funded_at) AS month,
           COUNT(DISTINCT f.name) AS us_funds_count
    FROM funding_round AS fr
    JOIN investment AS i ON i.funding_round_id = fr.id
    JOIN fund AS f ON f.id = i.fund_id
    WHERE EXTRACT(YEAR FROM fr.funded_at) BETWEEN 2010 AND 2013
      AND f.country_code = 'USA'
    GROUP BY EXTRACT(MONTH FROM fr.funded_at)
),
acquisitions_by_month AS (
    SELECT EXTRACT(MONTH FROM acquired_at) AS month,
           COUNT(*) AS acquired_companies_count,
           SUM(price_amount) AS total_deal_amount
    FROM acquisition
    WHERE EXTRACT(YEAR FROM acquired_at) BETWEEN 2010 AND 2013
    GROUP BY EXTRACT(MONTH FROM acquired_at)
)
SELECT f.month,
       f.us_funds_count,
       a.acquired_companies_count,
       a.total_deal_amount
FROM funding_by_month AS f
JOIN acquisitions_by_month AS a ON f.month = a.month;


-- 23. Составьте сводную таблицу и выведите среднюю сумму инвестиций для стран,
--     в которых есть стартапы, зарегистрированные в 2011, 2012 и 2013 годах.
--     Данные за каждый год должны быть в отдельном поле.
--     Отсортируйте таблицу по среднему значению инвестиций за 2011 год от большего к меньшему.
WITH y2011 AS (
    SELECT country_code,
           AVG(funding_total) AS avg_funding
    FROM company
    WHERE EXTRACT(YEAR FROM founded_at) = 2011
    GROUP BY country_code
),
y2012 AS (
    SELECT country_code,
           AVG(funding_total) AS avg_funding
    FROM company
    WHERE EXTRACT(YEAR FROM founded_at) = 2012
    GROUP BY country_code
),
y2013 AS (
    SELECT country_code,
           AVG(funding_total) AS avg_funding
    FROM company
    WHERE EXTRACT(YEAR FROM founded_at) = 2013
    GROUP BY country_code
)
SELECT y2011.country_code,
       y2011.avg_funding AS avg_funding_2011,
       y2012.avg_funding AS avg_funding_2012,
       y2013.avg_funding AS avg_funding_2013
FROM y2011
JOIN y2012 ON y2011.country_code = y2012.country_code
JOIN y2013 ON y2012.country_code = y2013.country_code
ORDER BY y2011.avg_funding DESC;
