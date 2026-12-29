# Hotel Booking Demand and Revenue Intelligence

A data warehouse and BI project on two Portuguese hotels, a City Hotel in Lisbon and a Resort Hotel in the Algarve. We built it for the Data Warehouse and BI course at Tunis Business School.

The question: how much booked revenue is lost to cancellations, and where does it come from?

## What's inside

Raw CSV files are loaded into SQL Server with SSIS, modeled as a star schema, and reported in Power BI.

| Folder | Contents |
|---|---|
| `data_raw/` | Original source files |
| `dw_design/` | Star schema, SQL scripts, data dictionary, measure definitions |
| `etl/` | SSIS solution, database backup, ETL report |
| `dashboard/` | Power BI file, PDF export, DAX measures |
| `report/` | Proposal and insights report |
| `presentation/` | Presentation material |

## Model

- `FactBookings`: one row per booking
- `FactMonthlyTarget`: one row per hotel and month
- Dimensions: `DimDate`, `DimHotel`, `DimGeography`, `DimBookingChannel`, `DimAccommodation`

## Load results

| Rows read | Loaded | Rejected |
|---|---|---|
| 119,390 | 118,563 | 827 |

Rejected rows: 645 with zero nights, 180 with no guests, 2 with an invalid daily rate.

## Some findings

- 37% of bookings are canceled or no-shows (City 42%, Resort 28%).
- Bookings made within a week cancel 9.7% of the time. Past 180 days it is 57%.
- Online travel agencies bring 53% of realized revenue and 61% of lost revenue.
- Direct bookings cancel 15.5% of the time.

## How to run it

You need SQL Server, SSMS, Visual Studio with the SSIS extension, and Power BI Desktop.

1. Run the SQL script in `dw_design/` to create `HotelDW`, or restore the backup in `etl/`.
2. Open the SSIS solution in `etl/`. Point the connection managers to your server and to your copy of `data_raw/`.
3. Run the package.
4. Open the `.pbix` file in `dashboard/`, change the data source to your server and refresh.

## Data

[Hotel Booking Demand](https://www.kaggle.com/datasets/jessemostipak/hotel-booking-demand) by Antonio, Almeida and Nunes (Data in Brief, vol. 22, 2019), licensed under CC BY 4.0.

The monthly targets are simulated by us. Lusitania Hospitality Group is a fictional name.

## Team

Louay Khessib and Trifi Rayen
