USE HotelDW;
GO

SELECT DISTINCT UPPER(TRIM(country)) AS MissingCode, COUNT(*) AS BookingCount
FROM dbo.stg_HotelBookings
WHERE UPPER(TRIM(country)) NOT IN (SELECT UPPER(TRIM(CountryCode)) FROM dbo.stg_CountriesISO)
GROUP BY UPPER(TRIM(country))
ORDER BY BookingCount DESC;

SELECT
    MIN(TRY_CAST(TRIM(reservation_status_date) AS DATE)) AS EarliestStatusDate,
    MAX(TRY_CAST(TRIM(reservation_status_date) AS DATE)) AS LatestStatusDate
FROM dbo.stg_HotelBookings;
