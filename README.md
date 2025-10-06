# 📊 Stock Market Analysis

## 🧭 Project Overview
This project presents an in-depth analysis of stock market data using SQL to answer critical investment and trading questions. The goal is to uncover meaningful patterns related to volatility, macroeconomic influences, sentiment effects, technical indicators, and stock correlations. Through this analysis, we aim to provide actionable insights for investors and traders seeking data-driven strategies in financial markets.

---

## ❓ Business Questions
1. Which stocks show the highest daily volatility?  
2. How do macroeconomic indicators influence stock returns?  
3. Can sentiment scores predict short-term price movements?  
4. Which technical indicators are most predictive of future returns?  
5. How are different tech stocks correlated?

---

## 📊 Data Source  
The dataset used for this analysis was sourced from [Kaggle – Stock Market Dataset for Financial Analysis](https://www.kaggle.com/datasets/s3programmer/stock-market-dataset-for-financial-analysis).  
It contains historical price data, including open, high, low, close values, and trading volumes for major tech stocks. The data provided the foundation for all volatility, macroeconomic, sentiment, technical, and correlation analyses conducted in this project.

---

## 📈 Key Findings & Analysis

### 1. Volatility Analysis
This section identifies the stocks with the highest daily volatility, indicating potential for larger price movements — a key consideration for short-term traders and risk-tolerant investors.

| Stock | Avg Daily Volatility | Max Daily Volatility | Avg Daily Volatility % | Trading Days | Volatility Rank |
|-------|-----------------------|----------------------|------------------------|---------------|------------------|
| AAPL  | 14.4285              | 44.6229             | 5.04%                 | 814           | 1                |
| GOOG  | 13.6785              | 44.5718             | 4.99%                 | 804           | 2                |
| AMZN  | 13.6140              | 47.5780             | 4.98%                 | 838           | 3                |
| MSFT  | 13.5549              | 45.4220             | 4.96%                 | 810           | 4                |
| TSLA  | 13.2514              | 44.9137             | 4.88%                 | 768           | 5                |

🔍 **Insight:**  
- All major tech stocks exhibit similar volatility levels, with AAPL leading slightly.  
- Higher volatility may offer more opportunities for active traders but also involves higher risk.

---

### 2. Macroeconomic Impact on Stock Returns

| Stock | GDP Correlation | Inflation Correlation | Interest Rate Correlation |
|-------|------------------|------------------------|----------------------------|
| AMZN  | -0.0076         | -0.0015               | 0.0010                    |
| GOOG  | -0.0126         | 0.0005                | -0.0029                   |
| AAPL  | 0.0045          | 0.0164                | -0.0052                   |
| MSFT  | -0.0009         | 0.0213                | -0.0053                   |
| TSLA  | 0.0004          | -0.0014               | 0.0041                    |

🔍 **Insight:**  
- Correlations are near zero, suggesting that daily stock returns are largely unaffected by macroeconomic data releases.  
- MSFT shows the strongest (though still weak) sensitivity to inflation.

---

### 3. Sentiment-Driven Price Movements

| Sentiment Bucket | Number of Days | Avg Next-Day Return | Volatility of Returns |
|------------------|----------------|----------------------|------------------------|
| High             | 1378           | -0.000040           | 0.011747              |
| Neutral          | 1247           | 0.000411            | 0.011511              |
| Low              | 1409           | 0.000130            | 0.011399              |

🔍 **Insight:**  
- Neutral sentiment periods generate the highest returns, while high sentiment days lead to slight negative returns.  
- Markets appear to price in sentiment rapidly, diminishing predictive power.

---

### 4. Technical Indicator Effectiveness

| Indicator          | Avg Bullish Return | Avg Bearish Return | Bullish Win Rate | Bearish Win Rate | Bullish Signals | Bearish Signals | Effectiveness Score |
|--------------------|--------------------|--------------------|------------------|------------------|------------------|------------------|----------------------|
| SMA_10            | 0.000061           | 0.000051           | 0.5037           | 0.4998           | 25173            | 25176            | 0.000112            |
| MACD             | 0.000014           | 0.000098           | 0.5003           | 0.4964           | 25227            | 25122            | 0.000112            |
| Bollinger Bands  | 0.000021           | 0.000078           | 0.5012           | 0.4957           | 32420            | 34641            | 0.000099            |
| RSI              | -0.000025          | 0.000094           | 0.4989           | 0.4972           | 12680            | 12494            | 0.000068            |

🔍 **Insight:**  
- All indicators hover around a 50% win rate — similar to random chance.  
- SMA_10 and MACD are the most effective but still offer minimal predictive advantage.

---

### 5. Correlation Analysis

| Stock Pair       | Correlation |
|------------------|-------------|
| AMZN vs TSLA     | 0.0180      |
| AAPL vs GOOG     | 0.0123      |
| GOOG vs TSLA     | 0.0079      |
| AMZN vs GOOG     | 0.0061      |
| AAPL vs TSLA     | 0.0011      |
| AAPL vs AMZN     | -0.0005     |

🔍 **Insight:**  
- Correlations between major tech stocks are surprisingly low, indicating significant diversification benefits.  
- AMZN and TSLA exhibit the highest (though still weak) positive correlation.

---

## 💡 Recommendations

### For Investors:
- **Diversify across tech stocks** – low correlations significantly reduce portfolio risk.  
- **Focus on long-term fundamentals** – short-term signals offer limited predictive power.  
- **Do not rely on macroeconomic headlines** for daily trading decisions.  
- **Be cautious around high-sentiment events** – they often precede negative short-term returns.

### For Traders:
- **Avoid simplistic technical strategies** – most have been arbitraged away.  
- **Do not chase momentum based on news** – sentiment often marks reversals.  
- **Monitor volatility clustering** – tech stocks tend to move with similar risk patterns.

---

## 🛠️ SQL Skills Demonstrated
- **Advanced Window Functions** (rolling averages, volatility calculations)  
- **Statistical Functions** (`CORR`, `STDDEV`, `AVG`)  
- **CTEs and Complex Joins**  
- **CASE Statements** for signal generation  
- **Data Aggregation and Grouping**

---

## 📊 Sample SQL Query

Below is an example query used to calculate average and maximum daily volatility.  
📁 You can find this and more queries in [`Stock_market_analysis.sql`](./Stock_market_analysis.sql).

```sql
-- Volatility Analysis
WITH stock_volatility AS (
    SELECT
        Stock,
        ROUND(AVG(High - Low), 4) AS Avg_Daily_Volatility,
        ROUND(MAX(High - Low), 4) AS Max_Daily_Volatility,
        ROUND(AVG((High - Low) / Close * 100), 2) AS Avg_Daily_Volatility_Pct
    FROM stock_market
    WHERE Date <= CURRENT_DATE
    GROUP BY Stock
)
SELECT *
FROM stock_volatility
ORDER BY Avg_Daily_Volatility DESC;
