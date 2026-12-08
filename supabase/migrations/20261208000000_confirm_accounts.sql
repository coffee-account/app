-- Confirming accounts by hand: when someone never receives the sign-up confirmation e-mail, an admin can
-- confirm their address on the Accounts page instead. Only admins see who is unconfirmed and can confirm.
-- Run once in the Supabase SQL editor after the earlier migrations.

-- Accounts whose e-mail address is not confirmed yet (empty for anyone but admins).
create function public.unconfirmed_accounts() returns setof uuid
language sql stable security definer set search_path = public, auth as $$
  select u.id from auth.users u
   where public.is_admin() and u.email_confirmed_at is null
$$;

create function public.confirm_account(profile uuid) returns void
language plpgsql security definer set search_path = public, auth as $$
begin
  if not public.is_admin() then raise exception 'Only admins can confirm accounts'; end if;
  if not exists (select 1 from auth.users where id = profile) then raise exception 'Account not found'; end if;
  update auth.users set email_confirmed_at = now()
   where id = profile and email_confirmed_at is null;
end;
$$;

revoke execute on function public.unconfirmed_accounts(), public.confirm_account(uuid) from public, anon;
grant execute on function public.unconfirmed_accounts(), public.confirm_account(uuid) to authenticated;
