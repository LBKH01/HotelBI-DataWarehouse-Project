USE HotelDW;
GO

SELECT
    (SELECT COUNT(*) FROM dbo.stg_HotelBookings)      AS RowsRead_Staging,
    (SELECT COUNT(*) FROM dbo.FactBookings)           AS RowsLoaded_Fact,
    (SELECT COUNT(*) FROM dbo.FactBookings_Rejected)  AS RowsRejected,
    (SELECT COUNT(*) FROM dbo.stg_HotelBookings)
      - (SELECT COUNT(*) FROM dbo.FactBookings)
      - (SELECT COUNT(*) FROM dbo.FactBookings_Rejected) AS Difference_MustBeZero;

SELECT RejectReason, COUNT(*) AS RejectedCount
FROM dbo.FactBookings_Rejected
GROUP BY RejectReason;

SELECT 'DimDate' AS TableName, COUNT(*) AS [RowCount] FROM dbo.DimDate
UNION ALL SELECT 'DimHotel', COUNT(*) FROM dbo.DimHotel
UNION ALL SELECT 'DimGeography', COUNT(*) FROM dbo.DimGeography
UNION ALL SELECT 'DimBookingChannel', COUNT(*) FROM dbo.DimBookingChannel
UNION ALL SELECT 'DimAccommodation', COUNT(*) FROM dbo.DimAccommodation
UNION ALL SELECT 'FactBookings', COUNT(*) FROM dbo.FactBookings
UNION ALL SELECT 'FactMonthlyTarget', COUNT(*) FROM dbo.FactMonthlyTarget
UNION ALL SELECT 'FactBookings_Rejected', COUNT(*) FROM dbo.FactBookings_Rejected;

BACKUP DATABASE HotelDW
TO DISK = 'C:\Users\Public\HotelDW.bak'
WITH INIT, COMPRESSION;