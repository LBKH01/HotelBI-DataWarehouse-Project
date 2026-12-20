USE master;
GO

IF DB_ID('HotelDW') IS NOT NULL
BEGIN
    ALTER DATABASE HotelDW SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE HotelDW;
END;
GO

CREATE DATABASE HotelDW;
GO

USE HotelDW;
GO

CREATE TABLE dbo.stg_HotelBookings
(
    hotel                           NVARCHAR(100) NULL,
    is_canceled                     NVARCHAR(20)  NULL,
    lead_time                       NVARCHAR(20)  NULL,
    arrival_date_year               NVARCHAR(20)  NULL,
    arrival_date_month              NVARCHAR(30)  NULL,
    arrival_date_week_number        NVARCHAR(20)  NULL,
    arrival_date_day_of_month       NVARCHAR(20)  NULL,
    stays_in_weekend_nights         NVARCHAR(20)  NULL,
    stays_in_week_nights            NVARCHAR(20)  NULL,
    adults                          NVARCHAR(20)  NULL,
    children                        NVARCHAR(20)  NULL,
    babies                          NVARCHAR(20)  NULL,
    meal                            NVARCHAR(30)  NULL,
    country                         NVARCHAR(20)  NULL,
    market_segment                  NVARCHAR(60)  NULL,
    distribution_channel            NVARCHAR(60)  NULL,
    is_repeated_guest               NVARCHAR(20)  NULL,
    previous_cancellations          NVARCHAR(20)  NULL,
    previous_bookings_not_canceled  NVARCHAR(20)  NULL,
    reserved_room_type              NVARCHAR(20)  NULL,
    assigned_room_type              NVARCHAR(20)  NULL,
    booking_changes                 NVARCHAR(20)  NULL,
    deposit_type                    NVARCHAR(40)  NULL,
    agent                           NVARCHAR(30)  NULL,
    company                         NVARCHAR(30)  NULL,
    days_in_waiting_list            NVARCHAR(20)  NULL,
    customer_type                   NVARCHAR(40)  NULL,
    adr                             NVARCHAR(30)  NULL,
    required_car_parking_spaces     NVARCHAR(20)  NULL,
    total_of_special_requests       NVARCHAR(20)  NULL,
    reservation_status              NVARCHAR(40)  NULL,
    reservation_status_date         NVARCHAR(30)  NULL
);
GO

CREATE TABLE dbo.stg_CountriesISO
(
    CountryCode  NVARCHAR(20)  NULL,
    CountryName  NVARCHAR(120) NULL,
    Region       NVARCHAR(80)  NULL,
    SubRegion    NVARCHAR(80)  NULL
);
GO

CREATE TABLE dbo.stg_MonthlyTargets
(
    HotelName            NVARCHAR(50) NULL,
    [Year]               NVARCHAR(10) NULL,
    MonthNumber          NVARCHAR(10) NULL,
    TargetRevenue        NVARCHAR(30) NULL,
    MaxCancellationRate  NVARCHAR(20) NULL
);
GO

CREATE TABLE dbo.DimDate
(
    DateKey          INT         NOT NULL,   -- YYYYMMDD (-1 Unknown)
    FullDate         DATE        NULL,
    [Year]           INT         NOT NULL,
    [Quarter]        INT         NOT NULL,
    QuarterName      VARCHAR(10) NOT NULL,
    MonthNumber      INT         NOT NULL,
    MonthName        VARCHAR(20) NOT NULL,
    YearMonth        CHAR(7)     NOT NULL,
    [Day]            INT         NOT NULL,
    DayOfWeekNumber  INT         NOT NULL,
    DayName          VARCHAR(20) NOT NULL,
    IsWeekend        BIT         NOT NULL,
    CONSTRAINT PK_DimDate PRIMARY KEY (DateKey)
);
GO

SET DATEFIRST 1; -- Monday = 1, Saturday = 6, Sunday = 7
INSERT INTO dbo.DimDate
    (DateKey, FullDate, [Year], [Quarter], QuarterName, MonthNumber, MonthName, YearMonth, [Day], DayOfWeekNumber, DayName, IsWeekend)
VALUES
    (-1, NULL, 0, 0, 'UNK', 0, 'Unknown', '0000-00', 0, 0, 'Unknown', 0);

;WITH DateSeq AS
(
    SELECT CAST('2014-01-01' AS DATE) AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM DateSeq WHERE d < '2018-12-31'
)
INSERT INTO dbo.DimDate
    (DateKey, FullDate, [Year], [Quarter], QuarterName, MonthNumber, MonthName, YearMonth, [Day], DayOfWeekNumber, DayName, IsWeekend)
SELECT
    YEAR(d) * 10000 + MONTH(d) * 100 + DAY(d),
    d,
    YEAR(d),
    DATEPART(QUARTER, d),
    'Q' + CAST(DATEPART(QUARTER, d) AS VARCHAR(1)),
    MONTH(d),
    DATENAME(MONTH, d),
    CONVERT(CHAR(7), d, 126),
    DAY(d),
    DATEPART(WEEKDAY, d),
    DATENAME(WEEKDAY, d),
    CASE WHEN DATEPART(WEEKDAY, d) IN (6, 7) THEN 1 ELSE 0 END
FROM DateSeq
OPTION (MAXRECURSION 0);
GO

CREATE TABLE dbo.DimHotel
(
    HotelKey   INT          IDENTITY(1,1) NOT NULL,
    HotelName  VARCHAR(50)  NOT NULL,
    HotelType  VARCHAR(20)  NOT NULL,
    City       VARCHAR(50)  NOT NULL,
    Region     VARCHAR(50)  NOT NULL,
    Country    VARCHAR(50)  NOT NULL,
    CONSTRAINT PK_DimHotel PRIMARY KEY (HotelKey),
    CONSTRAINT UQ_DimHotel_Name UNIQUE (HotelName)
);
GO

CREATE TABLE dbo.DimGeography
(
    GeographyKey  INT           IDENTITY(1,1) NOT NULL,
    CountryCode   VARCHAR(10)   NOT NULL,
    CountryName   VARCHAR(100)  NOT NULL,
    Region        VARCHAR(60)   NOT NULL,
    SubRegion     VARCHAR(60)   NOT NULL,
    CONSTRAINT PK_DimGeography PRIMARY KEY (GeographyKey),
    CONSTRAINT UQ_DimGeography_Code UNIQUE (CountryCode)
);
GO

CREATE TABLE dbo.DimBookingChannel
(
    ChannelKey           INT          IDENTITY(1,1) NOT NULL,
    MarketSegment        VARCHAR(50)  NOT NULL,
    DistributionChannel  VARCHAR(50)  NOT NULL,
    DepositType          VARCHAR(30)  NOT NULL,
    CustomerType         VARCHAR(30)  NOT NULL,
    CONSTRAINT PK_DimBookingChannel PRIMARY KEY (ChannelKey),
    CONSTRAINT UQ_DimBookingChannel UNIQUE (MarketSegment, DistributionChannel, DepositType, CustomerType)
);
GO

CREATE TABLE dbo.DimAccommodation
(
    AccommodationKey  INT          IDENTITY(1,1) NOT NULL,
    ReservedRoomType  VARCHAR(10)  NOT NULL,
    AssignedRoomType  VARCHAR(10)  NOT NULL,
    MealCode          VARCHAR(20)  NOT NULL,
    MealDescription   VARCHAR(50)  NOT NULL,
    IsRoomMismatch    BIT          NOT NULL,
    CONSTRAINT PK_DimAccommodation PRIMARY KEY (AccommodationKey),
    CONSTRAINT UQ_DimAccommodation UNIQUE (ReservedRoomType, AssignedRoomType, MealCode)
);
GO


CREATE TABLE dbo.FactBookings
(
    BookingKey                    INT            IDENTITY(1,1) NOT NULL,
    ArrivalDateKey                INT            NOT NULL,
    ReservationStatusDateKey      INT            NOT NULL,
    HotelKey                      INT            NOT NULL,
    GeographyKey                  INT            NOT NULL,
    ChannelKey                    INT            NOT NULL,
    AccommodationKey              INT            NOT NULL,
    Nights                        INT            NOT NULL,
    WeekNights                    INT            NOT NULL,
    WeekendNights                 INT            NOT NULL,
    TotalGuests                   INT            NOT NULL,
    Adults                        INT            NOT NULL,
    Children                      INT            NOT NULL,
    Babies                        INT            NOT NULL,
    ADR                           DECIMAL(10,2)  NOT NULL,
    BookedValue                   DECIMAL(12,2)  NOT NULL,
    RealizedRevenue               DECIMAL(12,2)  NOT NULL,
    LostRevenue                   DECIMAL(12,2)  NOT NULL,
    LeadTimeDays                  INT            NOT NULL,
    DaysBeforeArrivalWhenCanceled INT            NULL,
    ParkingSpaces                 INT            NOT NULL,
    SpecialRequests               INT            NOT NULL,
    PreviousCancellations         INT            NOT NULL,
    BookingChanges                INT            NOT NULL,
    DaysInWaitingList             INT            NOT NULL,
    ReservationStatus             VARCHAR(20)    NOT NULL,
    AgentCode                     VARCHAR(20)    NOT NULL,
    CompanyCode                   VARCHAR(20)    NOT NULL,
    IsCanceled                    BIT            NOT NULL,
    IsRepeatedGuest               BIT            NOT NULL,
    RoomMismatch                  BIT            NOT NULL,
    IsZeroRate                    BIT            NOT NULL,
    CONSTRAINT PK_FactBookings PRIMARY KEY (BookingKey),
    CONSTRAINT FK_Fact_ArrivalDate     FOREIGN KEY (ArrivalDateKey)           REFERENCES dbo.DimDate(DateKey),
    CONSTRAINT FK_Fact_ResStatusDate   FOREIGN KEY (ReservationStatusDateKey) REFERENCES dbo.DimDate(DateKey),
    CONSTRAINT FK_Fact_Hotel           FOREIGN KEY (HotelKey)                 REFERENCES dbo.DimHotel(HotelKey),
    CONSTRAINT FK_Fact_Geography       FOREIGN KEY (GeographyKey)             REFERENCES dbo.DimGeography(GeographyKey),
    CONSTRAINT FK_Fact_Channel         FOREIGN KEY (ChannelKey)               REFERENCES dbo.DimBookingChannel(ChannelKey),
    CONSTRAINT FK_Fact_Accommodation   FOREIGN KEY (AccommodationKey)         REFERENCES dbo.DimAccommodation(AccommodationKey)
);
GO

CREATE TABLE dbo.FactMonthlyTarget
(
    TargetKey            INT            IDENTITY(1,1) NOT NULL,
    HotelKey             INT            NOT NULL,
    MonthStartDateKey    INT            NOT NULL,
    TargetRevenue        DECIMAL(12,2)  NOT NULL,
    MaxCancellationRate  DECIMAL(5,2)   NOT NULL,
    CONSTRAINT PK_FactMonthlyTarget PRIMARY KEY (TargetKey),
    CONSTRAINT UQ_FactMonthlyTarget UNIQUE (HotelKey, MonthStartDateKey),
    CONSTRAINT FK_Target_Hotel FOREIGN KEY (HotelKey)          REFERENCES dbo.DimHotel(HotelKey),
    CONSTRAINT FK_Target_Date  FOREIGN KEY (MonthStartDateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactBookings_Rejected
(
    RejectID                 INT            IDENTITY(1,1) NOT NULL,
    hotel                    NVARCHAR(100)  NULL,
    arrival_date_year        NVARCHAR(20)   NULL,
    arrival_date_month       NVARCHAR(30)   NULL,
    arrival_date_day_of_month NVARCHAR(20)  NULL,
    adults                   NVARCHAR(20)   NULL,
    children                 NVARCHAR(20)   NULL,
    babies                   NVARCHAR(20)   NULL,
    stays_in_week_nights     NVARCHAR(20)   NULL,
    stays_in_weekend_nights  NVARCHAR(20)   NULL,
    adr                      NVARCHAR(30)   NULL,
    country                  NVARCHAR(20)   NULL,
    RejectReason             VARCHAR(255)   NOT NULL,
    RejectedAt               DATETIME2      NOT NULL CONSTRAINT DF_RejectedAt DEFAULT SYSDATETIME(),
    CONSTRAINT PK_FactBookings_Rejected PRIMARY KEY (RejectID)
);
GO
