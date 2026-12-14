USE fleet_logistics;

CREATE OR REPLACE VIEW vw_route_toll_analysis AS

SELECT
    origin_city,
    destination_city,

    COUNT(DISTINCT shipment_id) AS total_trips,

    ROUND(
        SUM(CAST(toll_charges AS DECIMAL(12,2))), 2
    ) AS total_toll_expense,

    ROUND(
        AVG(CAST(toll_charges AS DECIMAL(12,2))), 2
    ) AS avg_toll,

    ROUND(
        SUM(CAST(distance_km AS DECIMAL(12,2))), 2
    ) AS total_distance,

    ROUND(
        SUM(CAST(toll_charges AS DECIMAL(12,2))) /
        NULLIF(
            SUM(CAST(distance_km AS DECIMAL(12,2))), 0
        ), 2
    ) AS toll_per_km

FROM routes_staging

GROUP BY
    origin_city,
    destination_city;
    
    SELECT *
FROM vw_route_toll_analysis;

SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';

CREATE OR REPLACE VIEW vw_monthly_revenue AS

WITH shipment_level AS
(
    SELECT
        shipment_id,

        MIN(
            STR_TO_DATE(
                dispatch_date,
                '%d-%m-%Y %H:%i'
            )
        ) AS dispatch_datetime,

        MAX(
            CAST(
                NULLIF(TRIM(freight_revenue), '')
                AS DECIMAL(12,2)
            )
        ) AS freight_revenue

    FROM shipments_staging

    WHERE shipment_id IS NOT NULL
      AND TRIM(shipment_id) <> ''

    GROUP BY shipment_id
)

SELECT
    DATE_FORMAT(dispatch_datetime, '%Y-%m')
        AS shipment_month,

    COUNT(*) AS total_shipments,

    ROUND(SUM(freight_revenue), 2)
        AS total_freight_revenue,

    ROUND(AVG(freight_revenue), 2)
        AS avg_freight_revenue

FROM shipment_level

WHERE dispatch_datetime IS NOT NULL

GROUP BY DATE_FORMAT(dispatch_datetime, '%Y-%m');

select * from vw_monthly_revenue;


CREATE OR REPLACE VIEW vw_route_revenue_analysis AS

SELECT
    R.ORIGIN_CITY,
    R.DESTINATION_CITY,

    SUM(S.FREIGHT_REVENUE) AS TOTAL_REVENUE,

    COUNT(S.SHIPMENT_ID) AS TOTAL_ORDERS

FROM ROUTES_STAGING R

LEFT JOIN SHIPMENTS_STAGING S
    ON TRIM(S.SHIPMENT_ID) = TRIM(R.SHIPMENT_ID)
    AND S.SHIPMENT_STATUS = 'DELIVERED'

GROUP BY
    R.ORIGIN_CITY,
    R.DESTINATION_CITY;
    
    select *
    from vw_route_revenue_analysis;
   
  
    
    CREATE OR REPLACE VIEW vw_vehicle_performance AS

SELECT
    vehicle_id,
    vehicle_type,
    total_distance,
    total_fuel_consumption,
    km_per_liter,

    DENSE_RANK() OVER (
        PARTITION BY vehicle_type
        ORDER BY km_per_liter DESC
    ) AS efficiency_rank

FROM
(
    SELECT
        v.vehicle_id,
        v.vehicle_type,

        ROUND(
            SUM(
                CAST(NULLIF(TRIM(s.distance_km), '') AS DECIMAL(12,2))
            ), 2
        ) AS total_distance,

        ROUND(
            SUM(
                CAST(NULLIF(TRIM(s.fuel_consumed_liters), '') AS DECIMAL(12,2))
            ), 2
        ) AS total_fuel_consumption,

        ROUND(
            SUM(
                CAST(NULLIF(TRIM(s.distance_km), '') AS DECIMAL(12,2))
            )
            /
            NULLIF(
                SUM(
                    CAST(NULLIF(TRIM(s.fuel_consumed_liters), '') AS DECIMAL(12,2))
                ), 0
            ),
            2
        ) AS km_per_liter

    FROM vehicles_staging v

    LEFT JOIN shipments_staging r
        ON TRIM(v.vehicle_id) = TRIM(r.vehicle_id)

    LEFT JOIN routes_staging s
        ON TRIM(s.shipment_id) = TRIM(r.shipment_id)

    GROUP BY
        v.vehicle_id,
        v.vehicle_type

) AS vehicle_metrics;

SELECT *
FROM vw_vehicle_performance;


select * from vw_route_toll_analysis
order by total_toll_expense desc;

SELECT *
FROM vw_vehicle_performance
ORDER BY vehicle_type, efficiency_rank;