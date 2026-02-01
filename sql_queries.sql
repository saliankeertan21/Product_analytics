create database ravenstack;

use ravenstack;


//How is revenue distributed across different subscription plan tiers, excluding trial users?//

select plan_tier,
count(account_id) as total_accounts,
sum(mrr_amount) as total_mrr,
avg(arr_amount) as arpu
from subscriptions
where is_trial='False'
group by plan_tier
order by total_mrr desc;

/*which core product features are most adopted _and how deeply d_o users engage wi_th them?*/

select feature_name,
count(distinct usage_id) as no_of_user,
avg(`usage_duration_secs`) as avg_usage_sec
from feature_usage
where is_beta_feature='False'
group by feature_name
;

/* do churned user use featuer less?*/

SELECT 
    churn_flag,
    COUNT(DISTINCT subscription_id) AS users,
    AVG(total_feature_usage) AS avg_feature_usage,
    AVG(total_usage_time) AS avg_usage_time
FROM (
    SELECT
        fu.subscription_id,
        s.churn_flag,
        SUM(fu.usage_count) AS total_feature_usage,
        SUM(fu.usage_duration_secs) AS total_usage_time
    FROM feature_usage fu
    JOIN subscriptions s
        ON fu.subscription_id = s.subscription_id
    WHERE fu.is_beta_feature = 0
    GROUP BY fu.subscription_id, s.churn_flag
) t
GROUP BY churn_flag;

/*Segment Churn vs Feature Usage by Plan Tier */

select
	s.plan_tier,
    s.churn_flag,
    count(distinct s.subscription_id) as user_id,
    avg(t.total_feature_usage) as avg_feature_usage,
    avg(t.total_usage_time) as avg_usage_time
from(
	select
		fu.subscription_id,
        sum(fu.usage_count) as total_feature_usage,
        sum(fu.usage_duration_secs) as total_usage_time
	from feature_usage fu
	where fu.is_beta_feature = 0
	group by fu.subscription_id
)  t
join subscriptions s
	on t.subscription_id = s.subscription_id
group by s.plan_tier, s.churn_flag
order by s.plan_tier, s.churn_flag;

/* feature wise churn impact*/

select 
	fu.feature_name,
    s.churn_flag,
    count(distinct fu.subscription_id) as users,
    avg(fu.usage_count) as avg_usage,
    avg(fu.usage_duration_secs) as avg_usage_time
from feature_usage fu
join subscriptions s
	on fu.subscription_id = s.subscription_id
where fu.is_beta_feature=0
group by fu.feature_name,s.churn_flag
order by fu.feature_name,s.churn_flag;
