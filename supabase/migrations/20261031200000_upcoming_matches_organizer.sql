-- 022 · Upcoming matches know who organizes them
-- The standing page and the feed banner both offer Leave on the next game.
-- An organizer cannot leave their own game — the server asks them to cancel
-- instead — so the view now reports whether the caller created the match.

create or replace view public.my_upcoming_matches
with (security_invoker = true) as
select
  m.id,
  m.pitch_id,
  p.name                          as pitch_name,
  sc.name_en                      as sub_city_name,
  m.starts_at,
  m.starts_at + m.duration_minutes * interval '1 minute' as ends_at,
  mp.team,
  (m.organizer_id = auth.uid())   as am_organizer
from public.match_players mp
join public.matches m     on m.id = mp.match_id
join public.pitches p     on p.id = m.pitch_id
join public.sub_cities sc on sc.id = p.sub_city_id
where mp.user_id = auth.uid()
  and mp.member_status = 'confirmed'
  and m.status = 'scheduled'
  and m.starts_at > now();

comment on view public.my_upcoming_matches is
  'Scheduled matches where the signed-in player still holds a confirmed spot; '
  'am_organizer is true when the caller created the match.';

revoke all on public.my_upcoming_matches from anon;
revoke all on public.my_upcoming_matches from authenticated;
grant select on public.my_upcoming_matches to authenticated;
