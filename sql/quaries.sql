-- Базовая статистика по мошенническим и нормальным транзакциям
SELECT 
  Class,
  COUNT(*) AS transactions,
  ROUND(AVG(Amount), 2) AS avg_amount,
  ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM creditcard), 4) AS pct_of_total
FROM creditcard
GROUP BY Class;

-- CTE: поиск транзакций-выбросов (сумма в 5+ раз выше среднего для своего класса)
WITH stats AS (
  SELECT Class, AVG(Amount) AS avg_amt, 
         (SELECT AVG((Amount - sub.avg_amt) * (Amount - sub.avg_amt)) 
          FROM creditcard c2, (SELECT AVG(Amount) AS avg_amt FROM creditcard) sub 
          WHERE c2.Class = creditcard.Class) AS variance
  FROM creditcard
  GROUP BY Class
)
SELECT c.*
FROM creditcard c
JOIN stats s ON c.Class = s.Class
WHERE c.Amount > s.avg_amt * 5
ORDER BY c.Amount DESC
LIMIT 50;

--Window function — ранжирование транзакций по сумме внутри каждого класса:
SELECT 
  Class,
  Amount,
  Time,
  RANK() OVER (PARTITION BY Class ORDER BY Amount DESC) AS rank_in_class,
  AVG(Amount) OVER (PARTITION BY Class) AS avg_amount_class
FROM creditcard
WHERE Class = 1
ORDER BY rank_in_class
LIMIT 20;

--Window function: скользящее среднее суммы транзакций по времени (поиск всплесков мошенничества)
SELECT
  Time,
  Amount,
  Class,
  AVG(Amount) OVER (ORDER BY Time ROWS BETWEEN 100 PRECEDING AND CURRENT ROW) AS rolling_avg_amount
FROM creditcard
WHERE Class = 1
ORDER BY Time;