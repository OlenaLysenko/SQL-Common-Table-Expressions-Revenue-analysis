WITH revenue_usd AS (
    SELECT
        sp.continent AS continent,
        SUM(p.price) AS revenue,
        SUM(CASE WHEN sp.device = 'mobile' THEN p.price END) AS revenue_from_mobile,
        SUM(CASE WHEN sp.device = 'desktop' THEN p.price END) AS revenue_from_desktop
    FROM
        data-analytics-mate.DA.session_params sp
    JOIN
        data-analytics-mate.DA.order o
        ON sp.ga_session_id = o.ga_session_id
    JOIN
        data-analytics-mate.DA.product p
        ON o.item_id = p.item_id
    GROUP BY
        continent
),
percent_from_total AS (
    SELECT
        continent,
        revenue,
        revenue_from_mobile,
        revenue_from_desktop,
        SUM(revenue) OVER() AS total_revenue,
        revenue / SUM(revenue) OVER() * 100 AS percent_revenue_from_total
    FROM
        revenue_usd
),
account_information AS (
    SELECT
        sp.continent AS continent,
        COUNT(DISTINCT acs.account_id) AS account_count,
        COUNT(CASE WHEN ac.is_verified = 1 THEN ac.id END) AS verified_account
    FROM
        data-analytics-mate.DA.account_session acs
    JOIN
        data-analytics-mate.DA.session_params sp
        ON acs.ga_session_id = sp.ga_session_id
    JOIN
        data-analytics-mate.DA.account ac
        ON acs.account_id = ac.id
    GROUP BY
        continent
),
session_information AS (
    SELECT
        sp.continent AS continent,
        COUNT(sp.ga_session_id) AS session_count
    FROM
        data-analytics-mate.DA.session_params sp
    GROUP BY
        continent
)
SELECT
    DISTINCT account_information.continent,
    revenue_usd.revenue,
    revenue_usd.revenue_from_mobile,
    revenue_usd.revenue_from_desktop,
    percent_from_total.percent_revenue_from_total,
    account_information.account_count,
    account_information.verified_account,
    session_information.session_count
FROM
    session_information
LEFT JOIN
    revenue_usd
    ON session_information.continent = revenue_usd.continent
JOIN
    account_information
    ON revenue_usd.continent = account_information.continent
JOIN
    percent_from_total
    ON account_information.continent = percent_from_total.continent;
