WITH sessions_info AS (
    SELECT TIMESTAMP_MICROS(event_timestamp) AS session_start_timestamp
      ,user_pseudo_id
      ,e.value.int_value AS ga_session_id
      ,CONCAT(user_pseudo_id, '-', CAST (e.value.int_value as string)) AS user_session_id
      ,(SELECT REGEXP_EXTRACT(
          p.value.string_value, r'^https?://[^/?#]+/([^?#]*)')
        FROM UNNEST(event_params) AS p
        WHERE p.key = 'page_location') AS landing_page
      ,traffic_source.name AS first_user_campaign
      ,traffic_source.medium AS first_user_medium
      ,traffic_source.source AS first_user_source
      ,device.category AS device_category
      ,SPLIT(LOWER(device.language), '-')[SAFE_OFFSET(0)] AS device_language
      ,device.operating_system AS device_operating_system
      ,geo.country
      ,geo.region
      ,geo.city
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,
      UNNEST(event_params) AS e
    WHERE e.key = 'ga_session_id'
      AND event_name = 'session_start'
      AND user_pseudo_id IS NOT NULL
      AND e.value.int_value IS NOT NULL
    QUALIFY ROW_NUMBER() OVER (
      PARTITION BY user_pseudo_id, e.value.int_value
      ORDER BY event_timestamp
    ) = 1
  )

,events AS (
    SELECT TIMESTAMP_MICROS(event_timestamp) AS event_timestamp
      ,CONCAT(user_pseudo_id, '-', CAST (e.value.int_value as string)) AS user_session_id
      ,event_name
      ,ecommerce.purchase_revenue_in_usd AS revenue
      ,TRIM(ecommerce.transaction_id) AS transaction_id
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`,
      UNNEST(event_params) AS e
    WHERE e.key = 'ga_session_id'
      AND user_pseudo_id IS NOT NULL
      AND e.value.int_value IS NOT NULL
      AND event_name IN (
        'session_start'
        ,'view_item'
        ,'add_to_cart'
        ,'begin_checkout'
        ,'add_shipping_info'
        ,'add_payment_info'
        ,'purchase'
      )
    QUALIFY
      event_name != 'purchase'
      OR transaction_id IS NULL
      OR transaction_id = '(not set)'
      OR ROW_NUMBER() OVER (
        PARTITION BY event_name
                    ,user_pseudo_id
                    ,e.value.int_value
                    ,transaction_id
        ORDER BY event_timestamp
      ) = 1
  )

SELECT s.* REPLACE(
    IF(s.landing_page = '', 'Homepage', s.landing_page)
    AS landing_page
  )
  ,ev.* EXCEPT(user_session_id)
  ,MAX(IF(ev.event_name = 'view_item', 1, 0)) OVER w AS has_view
  ,MAX(IF(ev.event_name = 'add_to_cart', 1, 0)) OVER w AS has_cart
  ,MAX(IF(ev.event_name = 'begin_checkout', 1, 0)) OVER w AS has_checkout
  ,MAX(IF(ev.event_name = 'add_shipping_info', 1, 0)) OVER w AS has_shipping
  ,MAX(IF(ev.event_name = 'add_payment_info', 1, 0)) OVER w AS has_payment
  ,MAX(IF(ev.event_name = 'purchase', 1, 0)) OVER w AS has_purchase
FROM sessions_info AS s
LEFT JOIN events AS ev
  ON s.user_session_id = ev.user_session_id
WINDOW w AS (PARTITION BY s.user_session_id)