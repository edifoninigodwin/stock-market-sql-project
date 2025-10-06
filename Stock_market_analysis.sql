CREATE TABLE stock_market (
    Stock VARCHAR(10),
    Date DATE,
    Open DECIMAL(12,4),
    High DECIMAL(12,4),
    Low DECIMAL(12,4),
    Close DECIMAL(12,4),
    Volume BIGINT,
    SMA_10 DECIMAL(12,4),
    RSI DECIMAL(8,4),
    MACD DECIMAL(10,4),
    Bollinger_Upper DECIMAL(12,4),
    Bollinger_Lower DECIMAL(12,4),
    GDP_Growth DECIMAL(6,3),
    Inflation_Rate DECIMAL(6,3),
    Interest_Rate DECIMAL(6,3),
    Sentiment_Score DECIMAL(8,4),
    Next_Close DECIMAL(12,4),
    Target INT
);

COPY stock_market
FROM 'C:\tmp\stock_market.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

SELECT *
FROM stock_market;

-- 1.	Which stocks show the highest daily volatility?

WITH stock_volatility AS (
    SELECT
        Stock,
        ROUND(AVG(High - Low), 4) AS Avg_Daily_Volatility,
        ROUND(MAX(High - Low), 4) AS Max_Daily_Volatility,
        COUNT(*) AS Trading_Days,
        ROUND(AVG((High - Low) / Close * 100), 2) AS Avg_Daily_Volatility_Pct
    FROM stock_market
    WHERE Date <= CURRENT_DATE
    GROUP BY Stock
)
SELECT
    Stock,
    Avg_Daily_Volatility,
    Max_Daily_Volatility,
    Avg_Daily_Volatility_Pct || '%' AS Avg_Daily_Volatility_Pct,
    Trading_Days,
    RANK() OVER (ORDER BY Avg_Daily_Volatility DESC) AS Volatility_Rank
FROM stock_volatility
ORDER BY Avg_Daily_Volatility DESC;

---2. Macro Impact on Stock Returns

SELECT
    Stock,
    ROUND(CORR(GDP_Growth, (Next_Close - Close))::NUMERIC, 4) AS GDP_Correlation,
    ROUND(CORR(Inflation_Rate, (Next_Close - Close))::NUMERIC, 4) AS Inflation_Correlation,
    ROUND(CORR(Interest_Rate, (Next_Close - Close))::NUMERIC, 4) AS Interest_Rate_Correlation
FROM stock_market
GROUP BY Stock


---3. Sentiment-Driven Price Movement Analysis

--range and distribution of the Sentiment_Score values.
SELECT
    ROUND(MIN(Sentiment_Score), 3) AS Min_Score,
    ROUND(MAX(Sentiment_Score), 3) AS Max_Score,
    ROUND(AVG(Sentiment_Score), 3) AS Avg_Score,
    COUNT(*) AS Total_Records
FROM stock_market
WHERE Sentiment_Score IS NOT NULL;


WITH Sentiment_bin AS (
 SELECT
    Stock,
    Date,
CASE 
    WHEN Sentiment_Score > 0.3 THEN 'High'
    WHEN Sentiment_Score < -0.3 THEN 'Low'
    ELSE 'Neutral'
 END AS Sentiment_Bucket,
    (Next_Close - Close) / Close AS Next_Day_Return
FROM stock_market
WHERE Date <= CURRENT_DATE
)
SELECT
    Sentiment_Bucket,
    COUNT(*) AS Number_of_Days,
    ROUND(AVG(Next_Day_Return)::NUMERIC, 6) AS Avg_Next_Day_Return,
    ROUND(STDDEV(Next_Day_Return)::NUMERIC, 6) AS Volatility_of_Returns
FROM Sentiment_bin
GROUP BY Sentiment_Bucket
ORDER BY 
    CASE Sentiment_Bucket 
        WHEN 'High' THEN 1 
        WHEN 'Neutral' THEN 2 
        WHEN 'Low' THEN 3 
    END;


 --4. Technical Indicator Effectiveness


WITH indicator_stats AS (
    -- 1. MACD Analysis
    SELECT 
        'MACD' AS Indicator,
        AVG(CASE WHEN MACD > 0 THEN (Next_Close - Close) / Close END) AS Bullish_Return,
        AVG(CASE WHEN MACD < 0 THEN (Next_Close - Close) / Close END) AS Bearish_Return,
        CASE WHEN COUNT(CASE WHEN MACD > 0 THEN 1 END) > 0 
             THEN COUNT(CASE WHEN MACD > 0 AND (Next_Close - Close) > 0 THEN 1 END)::FLOAT / 
                  COUNT(CASE WHEN MACD > 0 THEN 1 END)
             ELSE 0 END AS Bullish_Win_Rate,
        CASE WHEN COUNT(CASE WHEN MACD < 0 THEN 1 END) > 0 
             THEN COUNT(CASE WHEN MACD < 0 AND (Next_Close - Close) < 0 THEN 1 END)::FLOAT / 
                  COUNT(CASE WHEN MACD < 0 THEN 1 END)
             ELSE 0 END AS Bearish_Win_Rate,
        COUNT(CASE WHEN MACD > 0 THEN 1 END) AS Bullish_Signals,
        COUNT(CASE WHEN MACD < 0 THEN 1 END) AS Bearish_Signals
    FROM stock_market 
    WHERE MACD IS NOT NULL AND Next_Close IS NOT NULL
    
    UNION ALL
    
    -- 2. RSI Analysis
    SELECT 
        'RSI' AS Indicator,
        AVG(CASE WHEN RSI < 30 THEN (Next_Close - Close) / Close END) AS Bullish_Return,
        AVG(CASE WHEN RSI > 70 THEN (Next_Close - Close) / Close END) AS Bearish_Return,
        CASE WHEN COUNT(CASE WHEN RSI < 30 THEN 1 END) > 0 
             THEN COUNT(CASE WHEN RSI < 30 AND (Next_Close - Close) > 0 THEN 1 END)::FLOAT / 
                  COUNT(CASE WHEN RSI < 30 THEN 1 END)
             ELSE 0 END AS Bullish_Win_Rate,
        CASE WHEN COUNT(CASE WHEN RSI > 70 THEN 1 END) > 0 
             THEN COUNT(CASE WHEN RSI > 70 AND (Next_Close - Close) < 0 THEN 1 END)::FLOAT / 
                  COUNT(CASE WHEN RSI > 70 THEN 1 END)
             ELSE 0 END AS Bearish_Win_Rate,
        COUNT(CASE WHEN RSI < 30 THEN 1 END) AS Bullish_Signals,
        COUNT(CASE WHEN RSI > 70 THEN 1 END) AS Bearish_Signals
    FROM stock_market 
    WHERE RSI IS NOT NULL AND Next_Close IS NOT NULL
    
    UNION ALL
    
    -- 3. SMA_10 Analysis
    SELECT 
        'SMA_10' AS Indicator,
        AVG(CASE WHEN Close > SMA_10 THEN (Next_Close - Close) / Close END) AS Bullish_Return,
        AVG(CASE WHEN Close < SMA_10 THEN (Next_Close - Close) / Close END) AS Bearish_Return,
        CASE WHEN COUNT(CASE WHEN Close > SMA_10 THEN 1 END) > 0 
             THEN COUNT(CASE WHEN Close > SMA_10 AND (Next_Close - Close) > 0 THEN 1 END)::FLOAT / 
                  COUNT(CASE WHEN Close > SMA_10 THEN 1 END)
             ELSE 0 END AS Bullish_Win_Rate,
        CASE WHEN COUNT(CASE WHEN Close < SMA_10 THEN 1 END) > 0 
             THEN COUNT(CASE WHEN Close < SMA_10 AND (Next_Close - Close) < 0 THEN 1 END)::FLOAT / 
                  COUNT(CASE WHEN Close < SMA_10 THEN 1 END)
             ELSE 0 END AS Bearish_Win_Rate,
        COUNT(CASE WHEN Close > SMA_10 THEN 1 END) AS Bullish_Signals,
        COUNT(CASE WHEN Close < SMA_10 THEN 1 END) AS Bearish_Signals
    FROM stock_market 
    WHERE SMA_10 IS NOT NULL AND Next_Close IS NOT NULL
    
    UNION ALL
    
    -- 4. Bollinger Bands Analysis 
    SELECT 
        'Bollinger Bands' AS Indicator,
        AVG(CASE WHEN Close <= Bollinger_Lower * 1.05 THEN (Next_Close - Close) / Close END) AS Bullish_Return,
        AVG(CASE WHEN Close >= Bollinger_Upper * 0.95 THEN (Next_Close - Close) / Close END) AS Bearish_Return,
        CASE WHEN COUNT(CASE WHEN Close <= Bollinger_Lower * 1.05 THEN 1 END) > 0 
             THEN COUNT(CASE WHEN Close <= Bollinger_Lower * 1.05 AND (Next_Close - Close) > 0 THEN 1 END)::FLOAT / 
              COUNT(CASE WHEN Close <= Bollinger_Lower * 1.05 THEN 1 END)
         ELSE 0 END AS Bullish_Win_Rate,
        CASE WHEN COUNT(CASE WHEN Close >= Bollinger_Upper * 0.95 THEN 1 END) > 0 
             THEN COUNT(CASE WHEN Close >= Bollinger_Upper * 0.95 AND (Next_Close - Close) < 0 THEN 1 END)::FLOAT / 
              COUNT(CASE WHEN Close >= Bollinger_Upper * 0.95 THEN 1 END)
         ELSE 0 END AS Bearish_Win_Rate,
        COUNT(CASE WHEN Close <= Bollinger_Lower * 1.05 THEN 1 END) AS Bullish_Signals,
        COUNT(CASE WHEN Close >= Bollinger_Upper * 0.95 THEN 1 END) AS Bearish_Signals
    FROM stock_market 
    WHERE Bollinger_Lower IS NOT NULL AND Bollinger_Upper IS NOT NULL AND Next_Close IS NOT NULL
)
SELECT
    Indicator,
    ROUND(COALESCE(Bullish_Return, 0)::NUMERIC, 6) AS Avg_Bullish_Return,
    ROUND(COALESCE(Bearish_Return, 0)::NUMERIC, 6) AS Avg_Bearish_Return,
    ROUND(Bullish_Win_Rate::NUMERIC, 4) AS Bullish_Win_Rate,
    ROUND(Bearish_Win_Rate::NUMERIC, 4) AS Bearish_Win_Rate,
    Bullish_Signals,
    Bearish_Signals,
    ROUND((COALESCE(Bullish_Return, 0) + ABS(COALESCE(Bearish_Return, 0)))::NUMERIC, 6) AS Effectiveness_Score
FROM indicator_stats
ORDER BY Effectiveness_Score DESC;


--- 5. Which stocks are most correlated with each other?

WITH daily_returns AS (
    SELECT
        Date,
        AVG(CASE WHEN Stock = 'AAPL' THEN (Next_Close - Close) / Close END) AS AAPL_Return,
        AVG(CASE WHEN Stock = 'AMZN' THEN (Next_Close - Close) / Close END) AS AMZN_Return,
        AVG(CASE WHEN Stock = 'GOOG' THEN (Next_Close - Close) / Close END) AS GOOG_Return,
        AVG(CASE WHEN Stock = 'TSLA' THEN (Next_Close - Close) / Close END) AS TSLA_Return
    FROM stock_market
    WHERE Stock IN ('AAPL', 'AMZN', 'GOOG', 'TSLA')
    AND Next_Close IS NOT NULL
    GROUP BY Date
)

SELECT
    'AAPL vs AMZN' AS Stock_Pair,
    ROUND(CORR(AAPL_Return, AMZN_Return)::NUMERIC, 4) AS Correlation
FROM daily_returns
WHERE AAPL_Return IS NOT NULL AND AMZN_Return IS NOT NULL

UNION ALL

SELECT
    'AAPL vs GOOG' AS Stock_Pair,
    ROUND(CORR(AAPL_Return, GOOG_Return)::NUMERIC, 4)
FROM daily_returns
WHERE AAPL_Return IS NOT NULL AND GOOG_Return IS NOT NULL

UNION ALL

SELECT
    'AAPL vs TSLA' AS Stock_Pair,
    ROUND(CORR(AAPL_Return, TSLA_Return)::NUMERIC, 4)
FROM daily_returns
WHERE AAPL_Return IS NOT NULL AND TSLA_Return IS NOT NULL

UNION ALL

SELECT
    'AMZN vs GOOG' AS Stock_Pair,
    ROUND(CORR(AMZN_Return, GOOG_Return)::NUMERIC, 4)
FROM daily_returns
WHERE AMZN_Return IS NOT NULL AND GOOG_Return IS NOT NULL

UNION ALL

SELECT
    'AMZN vs TSLA' AS Stock_Pair,
    ROUND(CORR(AMZN_Return, TSLA_Return)::NUMERIC, 4)
FROM daily_returns
WHERE AMZN_Return IS NOT NULL AND TSLA_Return IS NOT NULL

UNION ALL

SELECT
    'GOOG vs TSLA' AS Stock_Pair,
    ROUND(CORR(GOOG_Return, TSLA_Return)::NUMERIC, 4)
FROM daily_returns
WHERE GOOG_Return IS NOT NULL AND TSLA_Return IS NOT NULL

ORDER BY Correlation DESC;





