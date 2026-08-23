create extension if not exists pgcrypto;

create type public.community_visibility as enum ('PUBLIC', 'PRIVATE');
create type public.community_lifecycle as enum (
  'ACTIVE', 'ADMIN_TRANSFER_PENDING', 'ADMIN_SUCCESSION_PENDING',
  'ADMIN_RECOVERY_PENDING', 'DELETION_PENDING', 'PERMANENTLY_DELETED'
);
create type public.membership_role as enum ('ADMIN', 'MODERATOR', 'MEMBER');
create type public.membership_status as enum ('UNAPPROVED', 'APPROVED', 'REMOVED', 'BANNED', 'LEFT');
create type public.invitation_status as enum ('ACTIVE', 'REVOKED', 'EXPIRED');
create type public.billing_state as enum ('FREE', 'ACTIVE_PAID', 'OVERAGE_UNPAID');
create type public.report_status as enum ('PENDING_REVIEW', 'REVIEWED');
create type public.report_target as enum ('COMMUNITY', 'POST', 'MEMBER', 'OTHER');
create type public.offense_severity as enum ('NORMAL', 'SERIOUS', 'CRITICAL');
create type public.appeal_status as enum ('NONE', 'REQUESTED', 'UPHELD', 'OVERTURNED');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique,
  display_name text,
  avatar_url text,
  primary_community_id uuid,
  created_at timestamptz not null default now()
);

create table public.communities (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 120),
  logo_url text,
  description text not null default '',
  address text not null default '',
  category text,
  visibility public.community_visibility not null default 'PRIVATE',
  terms_file_url text,
  admin_user_id uuid references public.profiles(id),
  moderator_user_id uuid references public.profiles(id),
  join_code_current text not null unique,
  join_code_current_created_at timestamptz not null default now(),
  join_code_previous text unique,
  join_code_previous_expires_at timestamptz,
  join_code_changes_today integer not null default 0 check (join_code_changes_today between 0 and 2),
  join_code_counter_reset_at date not null default current_date,
  lifecycle_state public.community_lifecycle not null default 'ACTIVE',
  approved_member_count integer not null default 0 check (approved_member_count >= 0),
  billing_state public.billing_state not null default 'FREE',
  created_at timestamptz not null default now()
);

alter table public.profiles
  add constraint profiles_primary_community_fk
  foreign key (primary_community_id) references public.communities(id) on delete set null;

create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  community_id uuid not null references public.communities(id) on delete cascade,
  role public.membership_role not null default 'MEMBER',
  nickname text,
  status public.membership_status not null default 'UNAPPROVED',
  permissions jsonb not null default '{}'::jsonb,
  joined_at timestamptz not null default now(),
  approved_at timestamptz,
  status_changed_at timestamptz not null default now(),
  status_changed_by uuid references public.profiles(id),
  unique (user_id, community_id)
);

create unique index one_admin_per_community
  on public.memberships (community_id) where role = 'ADMIN';
create unique index one_moderator_per_community
  on public.memberships (community_id) where role = 'MODERATOR';
create index memberships_user_idx on public.memberships (user_id);
create index memberships_community_status_idx on public.memberships (community_id, status);

create table public.primary_switch_log (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  community_id uuid not null references public.communities(id) on delete cascade,
  switched_at timestamptz not null default now()
);

create table public.invitations (
  id uuid primary key default gen_random_uuid(),
  community_id uuid not null references public.communities(id) on delete cascade,
  created_by uuid not null references public.profiles(id),
  token text not null unique default encode(gen_random_bytes(24), 'hex'),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '1 month'),
  max_uses integer not null check (max_uses > 0),
  current_uses integer not null default 0 check (current_uses >= 0 and current_uses <= max_uses),
  status public.invitation_status not null default 'ACTIVE'
);

create table public.invitation_uses (
  id uuid primary key default gen_random_uuid(),
  invitation_id uuid not null references public.invitations(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  used_at timestamptz not null default now(),
  unique (invitation_id, user_id)
);

create table public.posts (
  id uuid primary key default gen_random_uuid(),
  community_id uuid not null references public.communities(id) on delete cascade,
  created_by uuid not null references public.profiles(id),
  body text not null check (length(trim(body)) > 0),
  media_urls jsonb not null default '[]'::jsonb,
  is_announcement boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.events (
  id uuid primary key default gen_random_uuid(),
  community_id uuid not null references public.communities(id) on delete cascade,
  created_by uuid not null references public.profiles(id),
  title text not null,
  description text not null default '',
  starts_at timestamptz not null,
  ends_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.polls (
  id uuid primary key default gen_random_uuid(),
  community_id uuid not null references public.communities(id) on delete cascade,
  created_by uuid not null references public.profiles(id),
  question text not null,
  closes_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.poll_options (
  id uuid primary key default gen_random_uuid(),
  poll_id uuid not null references public.polls(id) on delete cascade,
  label text not null,
  unique (poll_id, label)
);

create table public.poll_votes (
  id uuid primary key default gen_random_uuid(),
  poll_id uuid not null references public.polls(id) on delete cascade,
  option_id uuid not null references public.poll_options(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (poll_id, user_id)
);

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_user_id uuid not null references public.profiles(id),
  target_type public.report_target not null,
  target_id uuid not null,
  community_id uuid references public.communities(id) on delete cascade,
  created_at timestamptz not null default now(),
  status public.report_status not null default 'PENDING_REVIEW'
);

create table public.offenses (
  id uuid primary key default gen_random_uuid(),
  community_id uuid references public.communities(id) on delete set null,
  source_report_id uuid references public.reports(id) on delete set null,
  severity public.offense_severity not null,
  reviewed_by uuid not null references public.profiles(id),
  evidence jsonb not null default '[]'::jsonb,
  reviewed_at timestamptz not null default now(),
  appeal_status public.appeal_status not null default 'NONE'
);

create or replace function public.is_super_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from auth.users
    where id = auth.uid()
      and coalesce(raw_app_meta_data ->> 'is_super_admin', 'false') = 'true'
  );
$$;

create or replace function public.is_community_member(target_community uuid, allowed_statuses public.membership_status[])
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.memberships
    where user_id = auth.uid()
      and community_id = target_community
      and status = any(allowed_statuses)
  );
$$;

create or replace function public.has_community_role(target_community uuid, allowed_roles public.membership_role[])
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.memberships
    where user_id = auth.uid()
      and community_id = target_community
      and role = any(allowed_roles)
      and status = 'APPROVED'
  );
$$;

create or replace function public.create_profile_on_signup()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, username)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'username', split_part(new.email, '@', 1)));
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.create_profile_on_signup();

alter table public.profiles enable row level security;
alter table public.communities enable row level security;
alter table public.memberships enable row level security;
alter table public.primary_switch_log enable row level security;
alter table public.invitations enable row level security;
alter table public.invitation_uses enable row level security;
alter table public.posts enable row level security;
alter table public.events enable row level security;
alter table public.polls enable row level security;
alter table public.poll_options enable row level security;
alter table public.poll_votes enable row level security;
alter table public.reports enable row level security;
alter table public.offenses enable row level security;

create policy profiles_self_select on public.profiles for select to authenticated
  using (id = auth.uid());
create policy profiles_self_update on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

create policy communities_member_select on public.communities for select to authenticated
  using (
    public.is_community_member(id, array['APPROVED', 'UNAPPROVED']::public.membership_status[])
    or (visibility = 'PUBLIC' and lifecycle_state = 'ACTIVE')
    or public.is_super_admin()
  );
create policy communities_admin_insert on public.communities for insert to authenticated
  with check (admin_user_id = auth.uid() and public.is_super_admin() = false);
create policy communities_admin_update on public.communities for update to authenticated
  using (public.has_community_role(id, array['ADMIN']::public.membership_role[]) or public.is_super_admin())
  with check (public.has_community_role(id, array['ADMIN']::public.membership_role[]) or public.is_super_admin());

create policy memberships_self_or_admin_select on public.memberships for select to authenticated
  using (user_id = auth.uid() or public.has_community_role(community_id, array['ADMIN', 'MODERATOR']::public.membership_role[]) or public.is_super_admin());
create policy memberships_self_join on public.memberships for insert to authenticated
  with check (user_id = auth.uid() and role = 'MEMBER' and status = 'UNAPPROVED');
create policy memberships_admin_update on public.memberships for update to authenticated
  using (public.has_community_role(community_id, array['ADMIN', 'MODERATOR']::public.membership_role[]) or public.is_super_admin());

create policy posts_member_read on public.posts for select to authenticated
  using (public.is_community_member(community_id, array['APPROVED', 'UNAPPROVED']::public.membership_status[]));
create policy posts_approved_write on public.posts for insert to authenticated
  with check (created_by = auth.uid() and public.is_community_member(community_id, array['APPROVED']::public.membership_status[]));

create policy events_member_read on public.events for select to authenticated
  using (public.is_community_member(community_id, array['APPROVED', 'UNAPPROVED']::public.membership_status[]));
create policy polls_member_read on public.polls for select to authenticated
  using (public.is_community_member(community_id, array['APPROVED', 'UNAPPROVED']::public.membership_status[]));
create policy reports_self_insert on public.reports for insert to authenticated
  with check (reporter_user_id = auth.uid());

create or replace function public.set_primary_community(target_community uuid)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  recent_switches integer;
begin
  if not public.is_community_member(target_community, array['APPROVED', 'UNAPPROVED']::public.membership_status[]) then
    raise exception 'community_inaccessible';
  end if;
  select count(*) into recent_switches from public.primary_switch_log
    where user_id = auth.uid() and switched_at > now() - interval '24 hours';
  if recent_switches >= 5 then raise exception 'primary_switch_limit_reached'; end if;
  update public.profiles set primary_community_id = target_community where id = auth.uid();
  insert into public.primary_switch_log (user_id, community_id) values (auth.uid(), target_community);
end;
$$;

grant execute on function public.set_primary_community(uuid) to authenticated;

insert into storage.buckets (id, name, public)
values
  ('community-logos', 'community-logos', false),
  ('community-terms', 'community-terms', false),
  ('community-files', 'community-files', false),
  ('post-media', 'post-media', false)
on conflict (id) do nothing;

create policy storage_member_read on storage.objects for select to authenticated
  using (
    bucket_id in ('community-logos', 'community-terms', 'community-files', 'post-media')
    and public.is_community_member((storage.foldername(name))[1]::uuid,
      array['APPROVED', 'UNAPPROVED']::public.membership_status[])
  );

create policy storage_admin_write on storage.objects for insert to authenticated
  with check (
    bucket_id in ('community-logos', 'community-terms', 'community-files', 'post-media')
    and public.has_community_role((storage.foldername(name))[1]::uuid,
      array['ADMIN', 'MODERATOR']::public.membership_role[])
  );
