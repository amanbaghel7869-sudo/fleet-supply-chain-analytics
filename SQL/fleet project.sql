USE FLEET_LOGISTICS;
CREATE TABLE customers (
    customer_id VARCHAR(20),
    company_name VARCHAR(100),
    industry_sector VARCHAR(50),
    contract_type VARCHAR(30),
    credit_limit DECIMAL(12,2),
    billing_city VARCHAR(50),
    PRIMARY KEY (customer_id)
);
select count(customer_id)
from customers
group by customer_id
having count(customer_id)>1;

select  *
from customers
where credit_limit = 0;
select count(*)
from customers;

CREATE TABLE customers_staging (
    customer_id VARCHAR(100),
    company_name VARCHAR(200),
    industry_sector VARCHAR(100),
    contract_type VARCHAR(100),
    credit_limit VARCHAR(100),
    billing_city VARCHAR(100)
);

select count(*)
from customers_staging;

select * from
customers_staging;
select *
from customers_staging
where customer_id ="customer_id";

select customer_id, count(*)
from customers_staging
group by customer_id
having count(*) >1;

select s.customer_id,
      s.company_name,
      s.industry_sector,
      s.contract_type,
      s.credit_limit,
      s.billing_city
      from customers_staging s
      left join customers c
      on trim(s.customer_id) = trim(c.customer_id)
      where c.customer_id is null;
      
      
CREATE TABLE vehicles_staging (
    vehicle_id VARCHAR(100),
    vehicle_type VARCHAR(100),
    fuel_type VARCHAR(100),
    registration_city VARCHAR(100),
    maintenance_cost VARCHAR(100),
    capacity_tons VARCHAR(100)
);
select count(*)
from vehicles_staging;

CREATE TABLE drivers_staging (
    driver_id VARCHAR(100),
    driver_name VARCHAR(100),
    hub_city VARCHAR(100),
    experience_years VARCHAR(100),
    driver_rating VARCHAR(100)
);
alter table drivers_staging
add column monthly_salary varchar(100);

select *
from drivers_staging;

CREATE TABLE routes_staging (
    route_id VARCHAR(100),
    shipment_id VARCHAR(100),
    origin_city VARCHAR(100),
    destination_city VARCHAR(100),
    distance_km VARCHAR(100),
    toll_charges VARCHAR(100),
    fuel_consumed_liters VARCHAR(100)
);
select *
from fleet_logistics.routes_staging;

select route_id,count(*)
from routes_staging
group by route_id
having count(*) >1;

CREATE TABLE shipments_staging (
    shipment_id VARCHAR(100),
    customer_id VARCHAR(100),
    vehicle_id VARCHAR(100),
    driver_id VARCHAR(100),
    dispatch_date VARCHAR(100),
    delivery_date VARCHAR(100),
    shipment_status VARCHAR(100),
    freight_revenue VARCHAR(100)
);

select *
from shipments_staging;

SELECT 'Customers' AS dataset,
       COUNT(*) AS total_records
FROM customers_staging

UNION ALL

SELECT 'Vehicles',
       COUNT(*)
FROM vehicles_staging

UNION ALL

SELECT 'Drivers',
       COUNT(*)
FROM drivers_staging

UNION ALL

SELECT 'Routes',
       COUNT(*)
FROM routes_staging

UNION ALL

SELECT 'Shipments',
       COUNT(*)
FROM shipments_staging;

select customer_id, count(*)
from customers_staging
group by customer_id
having count(*) > 1;

select route_id,
count(*)
from routes_staging
group by route_id
having count(*) > 1;

select vehicle_id,
count(*)
from vehicles_staging
group by vehicle_id
having count(*) > 1;

select driver_id,
count(*)
from drivers_staging
group by driver_id
having count(*) > 1;

select shipment_id,
count(*)
from shipments_staging
group by shipment_id
having count(*) > 1;

select *
from customers_staging
where customer_id = "c01011";

select *
from shipments_staging
where shipment_id in ('shp000671' , 'shp001481');

select *
from drivers_staging
where driver_id = "d00939" ;

select *
from shipments_staging
where shipment_id = 'shp001481';

select shipment_id,
count(*) as total_ship,
count( distinct shipment_status) as distinct_status
from shipments_staging
where shipment_id = "shp001481"
group by shipment_id;

select *
from shipments_staging
where shipment_id = 'shp000671';

select * from customers_staging;

select count(*) as total_records,
sum(case
       when customer_id is null 
       or trim(customer_id) = '' 
       then 1 else 0 end) as missing_customer_id,
       sum(case 
            when company_name is null 
            or trim(company_name) = ''
            then 1 else 0 end) as missing_company_name,
            sum(case
                   when industry_sector is null or trim(industry_sector) = '' 
                   then 1 else 0 end) as missinng_industry_sector,
			sum(case 
                    when contract_type is null or trim(contract_type) = ''
                    then 1 else 0 end) as missing_contract_type,
           sum(case 
                   when credit_limit is null or trim(credit_limit) = ''
                   then 1 else 0 end) as missing_credit_limit,
		  sum(case 
                 when billing_city is null or trim(billing_city) = '' 
                  then 1 else 0 end) as missing_billing_city
                  from customers_staging;
                  
		select customer_id,
               company_name,
               industry_sector,
               contract_type,
               credit_limit,
               billing_city
               from customers_staging
               where customer_id is null 
               or trim(customer_id) 
               or company_name is null
               or trim(company_name) =''
               or industry_sector is null
               or trim(industry_Sector) = ''
               or contract_type is null
               or trim(contract_type) = ''
               or credit_limit is null
               or trim(credit_limit) = ''
               or billing_city is null
               or trim(billing_city) ='';
               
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

    ROUND(
        SUM(freight_revenue), 2
    ) AS total_freight_revenue,

    ROUND(
        AVG(freight_revenue), 2
    ) AS avg_freight_revenue

FROM shipment_level

WHERE dispatch_datetime IS NOT NULL

GROUP BY DATE_FORMAT(dispatch_datetime, '%Y-%m')

ORDER BY shipment_month;

SELECT * FROM CUSTOMERS_STAGING;
SELECT * FROM SHIPMENTS_STAGING;
SELECT * FROM ROUTES_STAGING ;

SELECT C.CUSTOMER_ID,
      ROUND(SUM(S.FREIGHT_REVENUE),2) AS TOTAL_REVENUE
      FROM CUSTOMERS_STAGING c
      LEFT JOIN SHIPMENTS_STAGING S 
      ON TRIM(C.CUSTOMER_ID) = TRIM(S.CUSTOMER_ID) 
      AND SHIPMENT_STATUS ="DELIVERED"
      GROUP BY C.CUSTOMER_ID 
      ORDER BY TOTAL_REVENUE DESC 
      LIMIT 10;
      
      SELECT R.ORIGIN_CITY,
             R.DESTINATION_CITY,
             SUM(S.FREIGHT_REVENUE) AS TOTAL_REVENUE,
             COUNT(S.SHIPMENT_ID) AS TOTAL_ORDERS 
             FROM ROUTES_STAGING R 
             LEFT JOIN SHIPMENTS_STAGING S 
             ON TRIM(S.SHIPMENT_ID) = TRIM(R.SHIPMENT_ID) 
             AND S.SHIPMENT_STATUS ="DELIVERED"
             GROUP BY R.ORIGIN_CITY,
             R.DESTINATION_CITY
             ORDER BY TOTAL_REVENUE DESC
             LIMIT 10 ;
             
             SELECT ORIGIN_CITY,
                     DESTINATION_CITY,
                     COUNT(DISTINCT SHIPMENT_ID) AS TOTAL_TRIPS,
                     SUM(TOLL_CHARGES) AS TOTAL_TOLL_EXPENSE ,
                     ROUND(AVG(TOLL_CHARGES),2) AS AVG_TOLL,
                     SUM(DISTANCE_KM) AS TOTAL_DISTANCE ,
                     ROUND(SUM(TOLL_CHARGES) / SUM(DISTANCE_KM) ,2) AS TOLL_PER_KM
                     FROM ROUTES_STAGING 
                     GROUP BY ORIGIN_CITY,
                             DESTINATION_CITY
                             ORDER BY TOTAL_TOLL_EXPENSE DESC
                             LIMIT 10;
			select * from vehicles_staging;
                             
			WITH VEHICLE_RANKED AS(select v.vehicle_id,
                                        v.vehicle_type,
                                        sum(s.distance_km) as total_distance,
                                        sum(s.fuel_consumed_liters) as total_consumption,
                                        round(sum(s.distance_km)/ sum(s.fuel_consumed_liters),2) as km_per_liter
                                        from vehicles_staging v 
                                        left join shipments_staging r 
                                        on trim(v.vehicle_id) = trim(r.vehicle_id) 
                                        left join routes_staging s 
                                        on trim(s.shipment_id) = trim(r.shipment_id) 
                                        group by v.vehicle_id,
                                                v.vehicle_type)
									select * from
                                                  (select *,
                                    dense_rank() over (  order by km_per_liter desc) as rn
                                    from vehicle_ranked) as t
                                    where rn <=10;
                                    
						SELECT
    COUNT(DISTINCT v.vehicle_id) AS total_vehicles,
    COUNT(DISTINCT r.shipment_id) AS matched_shipments
FROM vehicles_staging v
LEFT JOIN shipments_staging r
    ON TRIM(v.vehicle_id) = TRIM(r.vehicle_id);
    
    SELECT
    COUNT(DISTINCT r.shipment_id) AS shipment_records,
    COUNT(DISTINCT s.shipment_id) AS matched_routes
FROM shipments_staging r
LEFT JOIN routes_staging s
    ON TRIM(r.shipment_id) = TRIM(s.shipment_id);
    
    SELECT
    v.vehicle_id,
    r.shipment_id,
    s.shipment_id AS route_shipment_id,
    s.distance_km,
    s.fuel_consumed_liters
FROM vehicles_staging v
LEFT JOIN shipments_staging r
    ON TRIM(v.vehicle_id) = TRIM(r.vehicle_id)
LEFT JOIN routes_staging s
    ON TRIM(r.shipment_id) = TRIM(s.shipment_id)
WHERE s.shipment_id IS NOT NULL
LIMIT 10;

		WITH VEHICLE_type_RANKED AS(select v.vehicle_id,
                                        v.vehicle_type,
                                        sum(s.distance_km) as total_distance,
                                        sum(s.fuel_consumed_liters) as total_consumption,
                                        round(sum(s.distance_km)/ sum(s.fuel_consumed_liters),2) as km_per_liter
                                        from vehicles_staging v 
                                        left join shipments_staging r 
                                        on trim(v.vehicle_id) = trim(r.vehicle_id) 
                                        left join routes_staging s 
                                        on trim(s.shipment_id) = trim(r.shipment_id) 
                                        group by v.vehicle_id,
                                                v.vehicle_type)
									select * from
                                                  (select *,
                                    dense_rank() over ( partition by vehicle_type order by km_per_liter desc) as rn
                                    from vehicle_type_ranked) as t
                                    where rn <=3;
                                    
                                    select vehicle_type,
                                          round(sum(maintenance_cost),2) as total_cost,
                                          round(avg(maintenance_cost),2) as avg_maintenance,
                                          count(distinct vehicle_id) as total_vehicle
                                          from vehicles_staging
                                          group by vehicle_type
                                          order by total_cost desc;
                                          
                                          select d.driver_id,d.driver_name,
                                          count( distinct s.shipment_id) as total_shipments,
                                          count(distinct case
                                               when s.shipment_status = "delivered"
                                                then s.shipment_id end) as delivered_shipment
                                          from drivers_staging d
                                          left join shipments_staging s 
                                          on trim(s.driver_id) = trim(d.driver_id)
                                          
                                          group by d.driver_id,d.driver_name 
                                          order by total_shipments desc
                                          limit 10;
                                          
  select count( distinct driver_id) as total_drivers,
 round(avg(driver_rating),1) as rating,
 case 
   when experience_years between 0 and 5 then "beginner"
  when experience_years between 6 and 10 then  "intermediate"
 else "experienced" end as experience_group
  from drivers_staging
  group by experience_group;
  
  select d.driver_id,
         d.driver_name,
	count(distinct s.shipment_id) as total_orders,
    count(case 
              when s.shipment_status ="delivered"
                   then s.shipment_id end) as delivered_status,
	case 
         when d.experience_years between 0 and 5 then "beginner"
  when d.experience_years between 6 and 10 then  "intermediate"
 else "experienced" end as experience_group
 from drivers_staging d 
 left join shipments_staging s 
 on trim(s.driver_id) = trim(d.driver_Id)
 group by d.driver_id,d.driver_name,experience_group
 ;
 
 select count(distinct d.driver_id) as total_diver,
    count( distinct s.shipment_id) as total_shipment,
    count(distinct case
              when s.shipment_status ="delivered"
                 then s.shipment_id end ) as delivered_shipment,
	case  when d.experience_years between 0 and 5 then "beginner"
  when d.experience_years between 6 and 10 then  "intermediate"
 else "experienced" end as experience_group,
    count(case
              when s.shipment_status ="delivered"
                 then s.shipment_id end ) * 100/nullif(count(s.shipment_id),0) as deliver_perc
                 
                 from drivers_staging d 
                 left join shipments_staging s 
                 on trim(s.driver_id) = trim(d.driver_id) 
                 group by experience_group;
                 
                 select count(*) as total_rows,
                 count( distinct shipment_id) as shipment,
                 count(distinct driver_id) as driver
                 from shipments_staging;
                 
                 SELECT
    shipment_id,
    COUNT(DISTINCT driver_id) AS driver_count,
    GROUP_CONCAT(DISTINCT driver_id) AS drivers
FROM shipments_staging
GROUP BY shipment_id
HAVING COUNT(DISTINCT driver_id) > 1;

SELECT
    shipment_id,
    driver_id,
    COUNT(*) AS occurrences
FROM shipments_staging
GROUP BY shipment_id, driver_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

SELECT *
FROM shipments_staging
WHERE shipment_id IN (
    'Shp000671',
    'Shp001461'
)
ORDER BY shipment_id;
                 
              
                 
 
         
          
  
  
  
                                          
                                          
                                    
                                    
                                        
      
      
               
                  
