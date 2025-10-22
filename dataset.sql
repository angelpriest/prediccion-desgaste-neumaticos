WITH odometer as (
	SELECT
	MAX(CASE WHEN is_reset = true THEN 1 ELSE 0 END) 
		  OVER (
			PARTITION BY vehicle_id 
			ORDER BY date_charge, supplies_odometer.id 
			ROWS UNBOUNDED PRECEDING
		  ) AS has_previous_reset,
	supplies_odometer.* 
	FROM supplies_odometer
	INNER JOIN supplies_vehicle
		ON supplies_odometer.vehicle_id = supplies_vehicle.id
		AND supplies_vehicle.status = 'ACTIVE'
	WHERE supplies_odometer.status = 'ACTIVE'
	AND supplies_odometer.measure_type_id = 1
),
base AS (
	SELECT 
		wi.tire_id,
		stlc.life,
		stlc.status,
		ctdt.brand_id,
		ctdt.model_id,
		ctdt.size,
		ctdt.profundity_max,
		ctdt.profundity_min,
		wi.vehicle_id,
		sv.segment_id,
		sv.schema_id,
		sv.city_id,
		ac.country_id,
		wi.customer_id,
		wi.profundity_exterior,
		wi.profundity_center,
		wi.profundity_interior,
		least(wi.profundity_exterior,wi.profundity_center,wi.profundity_interior) AS profundity,
		so.measure,
		so.is_reset,
		so.has_previous_reset,
		so.measure_type_id,
		wi.date_inspection,
		wi.tirelifecycle_id,
		sdct.current_lifecycle_id,
		st.status AS tire_status,
		ROW_NUMBER() OVER (
			PARTITION BY wi.tire_id,stlc.life,stlc.status
			ORDER BY wi.date_inspection
		) AS first_inspection,
		ROW_NUMBER() OVER (
			PARTITION BY wi.tire_id,stlc.life,stlc.status
			ORDER BY wi.date_inspection DESC
		) AS last_inspection
	FROM work_inspection wi
	INNER JOIN accounts_customer ac
		ON wi.customer_id = ac.id
		AND ac.status = 'ACTIVE'
	INNER JOIN accounts_accountgeneral acg
		ON ac.account_general_id = acg.id
		AND acg.status = 'ACTIVE'
	INNER JOIN accounts_account aa
		ON acg.account_id = aa.id
		AND aa.status = 'ACTIVE'
	INNER JOIN supplies_tire st
		ON wi.tire_id = st.id
		AND st.status != 'DELETED'
	INNER JOIN supplies_tirelifecycle stlc
		ON wi.tirelifecycle_id = stlc.id
		AND stlc.lifecycle_status = 'ACTIVE'
	LEFT JOIN odometer so
		ON wi.odometer_id = so.id
		AND so.status = 'ACTIVE'
	INNER JOIN supplies_vehicle sv
		ON wi.vehicle_id = sv.id
		AND sv.status != 'DELETED'
	LEFT JOIN config_technicaldatasheettire ctdt
		ON stlc.technical_datasheet_id = ctdt.id
	LEFT JOIN supplies_depthcurrenttire sdct
		ON wi.tire_id = sdct.tire_id
	WHERE wi.status = 'PROCESSED'
),
lag_indicators AS (
	SELECT 
		*,
		LAG(measure,1) 
			OVER (
			  PARTITION BY tire_id,life,status,vehicle_id 
			  ORDER BY date_inspection
			) AS previous_measure,
		LAG(profundity,1)
			OVER (
				PARTITION BY tire_id,life,status
				ORDER BY date_inspection
			) AS previous_profundity,
		CASE
			WHEN tire_status = 'WASTE'
				THEN false
			WHEN tirelifecycle_id = current_lifecycle_id
				THEN false
			ELSE true
		END AS is_actual_state,
		(profundity - profundity_min) / (profundity_max - profundity_min) AS perc_wear
		FROM base
),
final_indicators AS (
	SELECT
		*,
		CASE 
			WHEN is_reset = true 
				THEN 0
			WHEN has_previous_reset = 1 
			AND measure < previous_measure 
				THEN measure
			WHEN measure < previous_measure 
				THEN 0
			WHEN measure IS NULL
				THEN 0
			ELSE measure - previous_measure 
		END AS measure_traveled,
		CASE 
			WHEN previous_profundity < profundity 
				THEN 0
			WHEN previous_profundity IS NULL
				THEN 0
			ELSE previous_profundity - profundity
		END AS profundity_wear
	FROM lag_indicators
),
created_new AS (
	SELECT DISTINCT
		tire_id,
		life,
		status,
		CASE
			WHEN perc_wear = 1
				THEN true
			ELSE false
		END AS created_new
	FROM final_indicators 
	WHERE first_inspection = 1
),
sum_indicators AS (
	SELECT
		tire_id,
		life,
		status,
		brand_id,
		model_id,
		size,
		vehicle_id,
		segment_id,
		schema_id,
		city_id,
		country_id,
		customer_id,
		is_actual_state,
		created_new,
		DATE_TRUNC('month',date_inspection) AS month_inspection,
		SUM(measure_traveled) AS measure_traveled,
		SUM(profundity_wear) AS profundity_wear,
		MIN(profundity) AS remaining_mm,
		MIN(perc_wear) AS min_perc_wear,
		MIN(last_inspection) AS last_inspection
	FROM final_indicators
	LEFT JOIN created_new
		USING(tire_id,life,status)
	GROUP BY tire_id,life,status,brand_id,model_id,size,vehicle_id,segment_id,schema_id,city_id,country_id,
		customer_id,is_actual_state,created_new,DATE_TRUNC('month',date_inspection)
),
accumulated_data AS (
	SELECT
		tire_id,
		life,
		status,
		brand_id,
		model_id,
		size,
		vehicle_id,
		segment_id,
		schema_id,
		city_id,
		country_id,
		customer_id,
		is_actual_state,
		created_new,
		measure_traveled,
		profundity_wear,
		last_inspection,
		month_inspection,
		SUM(coalesce(measure_traveled,0)) OVER (
			PARTITION BY tire_id,life,status
			ORDER BY month_inspection
		) AS accumulated_travel,
		SUM(coalesce(profundity_wear,0)) OVER (
			PARTITION BY tire_id,life,status
			ORDER BY month_inspection
		) AS accumulated_wear,
		remaining_mm,
		min_perc_wear
	FROM sum_indicators
),
dismount_change AS (
	SELECT DISTINCT
		*,
		CASE
			WHEN min_perc_wear <=0.15
				THEN true
			ELSE false
		END AS dismount_change
	FROM accumulated_data 
	WHERE last_inspection = 1
),
percentiles AS (
	SELECT
		life,
		status,
		brand_id,
		model_id,
		size,
		segment_id,
		schema_id,
		city_id,
		country_id,
		percentile_cont(ARRAY[0.25, 0.75]) WITHIN GROUP (ORDER BY accumulated_travel) AS quartiles_measure
	FROM dismount_change
	WHERE accumulated_travel > 0
	AND accumulated_wear > 0
	AND is_actual_state = FALSE
	AND created_new = TRUE
	AND dismount_change = TRUE
	GROUP BY life,status,brand_id,model_id,size,segment_id,schema_id,city_id,country_id
),
percentiles1 AS (
	SELECT
		life,
		status,
		brand_id,
		model_id,
		size,
		segment_id,
		schema_id,
		city_id,
		country_id,
		quartiles_measure[1] AS q1_measure,
		quartiles_measure[2] AS q3_measure
	FROM percentiles
)
SELECT
	ad.*
FROM accumulated_data ad
LEFT JOIN percentiles1 p1
	USING (life,status,brand_id,model_id,size,segment_id,schema_id,city_id,country_id)
LEFT JOIN dismount_change dc
	USING (tire_id,life,status)
WHERE ad.accumulated_travel > 0
	AND ad.accumulated_wear > 0
	AND ad.is_actual_state = FALSE
	AND ad.created_new = TRUE
	AND dc.dismount_change = TRUE
	AND ad.accumulated_travel BETWEEN p1.q1_measure AND p1.q3_measure