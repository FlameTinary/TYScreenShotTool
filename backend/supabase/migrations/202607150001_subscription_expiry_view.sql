-- =============================================
-- 修复 user_ai_access 视图中的订阅到期实时判断
-- 当订阅记录仍为 active 但 expires_at 已过期时，实时视为 expired，
-- 避免 webhook 延迟或缺失时继续放行已过期订阅。
-- =============================================

create or replace view public.user_ai_access as
select
  s.token_hash,
  u.id,
  u.country_code,
  u.storefront,
  case
    when sub.status = 'active' and sub.expires_at is not null and sub.expires_at <= now() then 'expired'
    else coalesce(sub.status, 'inactive')
  end as subscription_status,
  coalesce(usage.monthly_used_count, 0) as monthly_used_count,
  coalesce(usage.daily_used_count, 0) as daily_used_count
from public.app_sessions s
join public.users u on u.id = s.user_id
left join lateral (
  select status, expires_at
  from public.subscriptions latest
  where latest.user_id = u.id
  order by latest.updated_at desc
  limit 1
) sub on true
left join public.usage_current usage on usage.user_id = u.id
where s.revoked_at is null
  and (s.expires_at is null or s.expires_at > now());

grant select on public.user_ai_access to service_role;
