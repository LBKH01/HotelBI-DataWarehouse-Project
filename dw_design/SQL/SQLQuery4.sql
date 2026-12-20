SELECT
    h.HotelName,
    d.[Year],
    d.MonthNumber,
    CAST(ROUND(
        SUM(f.RealizedRevenue) *
        CASE
            WHEN d.MonthNumber IN (7, 8) THEN 1.05
            WHEN d.MonthNumber IN (11, 12, 1, 2) THEN 0.95
            ELSE 1.02
        END
    , -2) AS DECIMAL(12,2)) AS TargetRevenue,
    CAST(CASE WHEN h.HotelType = 'City' THEN 28.00 ELSE 22.00 END AS DECIMAL(5,2)) AS MaxCancellationRate
FROM dbo.FactBookings AS f
JOIN dbo.DimHotel AS h ON f.HotelKey = h.HotelKey
JOIN dbo.DimDate  AS d ON f.ArrivalDateKey = d.DateKey
GROUP BY h.HotelName, h.HotelType, d.[Year], d.MonthNumber
ORDER BY h.HotelName, d.[Year], d.MonthNumber;