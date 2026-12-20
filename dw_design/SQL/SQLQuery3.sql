SELECT
    COUNT(*) AS TotalRawRows,
    SUM(CASE WHEN hotel = 'City Hotel' THEN 1 ELSE 0 END) AS CityHotelRows,
    SUM(CASE WHEN hotel = 'Resort Hotel' THEN 1 ELSE 0 END) AS ResortHotelRows,
    SUM(CASE WHEN children IN ('', 'NA', 'NULL') OR children IS NULL THEN 1 ELSE 0 END) AS MissingChildren,
    SUM(CASE WHEN country  IN ('', 'NA', 'NULL') OR country  IS NULL THEN 1 ELSE 0 END) AS MissingCountry,
    SUM(CASE WHEN agent    IN ('', 'NA', 'NULL') OR agent    IS NULL THEN 1 ELSE 0 END) AS MissingAgent,
    SUM(CASE WHEN company  IN ('', 'NA', 'NULL') OR company  IS NULL THEN 1 ELSE 0 END) AS MissingCompany,
    SUM(CASE WHEN meal = 'Undefined' THEN 1 ELSE 0 END) AS UndefinedMeal,
    SUM(CASE WHEN market_segment = 'Undefined' THEN 1 ELSE 0 END) AS UndefinedSegment,
    SUM(CASE WHEN distribution_channel = 'Undefined' THEN 1 ELSE 0 END) AS UndefinedChannel,
    SUM(CASE WHEN TRY_CAST(adr AS DECIMAL(10,2)) < 0 THEN 1 ELSE 0 END) AS NegativeADR,
    SUM(CASE WHEN TRY_CAST(adr AS DECIMAL(10,2)) = 0 THEN 1 ELSE 0 END) AS ZeroADR,
    SUM(CASE WHEN TRY_CAST(adr AS DECIMAL(10,2)) > 5000 THEN 1 ELSE 0 END) AS OutlierADR_Over5000,
    SUM(CASE WHEN TRY_CAST(adults AS INT) + COALESCE(TRY_CAST(NULLIF(NULLIF(TRIM(children),'NA'),'NULL') AS INT),0) + TRY_CAST(babies AS INT) = 0 THEN 1 ELSE 0 END) AS ZeroGuests,
    SUM(CASE WHEN TRY_CAST(stays_in_week_nights AS INT) + TRY_CAST(stays_in_weekend_nights AS INT) = 0 THEN 1 ELSE 0 END) AS ZeroNights
FROM dbo.stg_HotelBookings;