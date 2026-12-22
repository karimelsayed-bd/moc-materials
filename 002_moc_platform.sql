-- Dedicated MOC Materials Test project only. No records imported and no new user access.
begin;
create schema moc_platform;
revoke all on schema moc_platform from public, anon, authenticated;
set local search_path = moc_platform, public, pg_catalog;

create type company_state as enum ('imported','needs review','verified','invited','claimed','registered','inactive','suppressed');
create type verification_level as enum ('website checked','company identity checked','contact checked','self-confirmed');
create type specialisation as enum ('residential','commercial','hospitality','healthcare','workplace','education','landscape','interiors','other');
create type review_state as enum ('draft','pending','approved','rejected','archived');
create table data_sources (
 id uuid primary key default gen_random_uuid(), source_name text not null,
 reference text, acquired_on date, permitted_purpose text not null, last_review_on date
);
create table architecture_companies (
 id uuid primary key default gen_random_uuid(), name text not null, website text,
 country text, region text, city text, address text, languages text[] not null default '{}', markets_served text[] not null default '{}',
 specialisations specialisation[] not null default '{}', size_band text, status company_state not null default 'needs review',
 verification verification_level, source_id uuid references data_sources(id), last_review_on date
);
create table professional_contacts (
 id uuid primary key default gen_random_uuid(), company_id uuid not null references architecture_companies(id),
 name text not null, role text, business_email text, phone text, source_id uuid references data_sources(id), status company_state not null default 'needs review'
);
create table architect_users (
 user_id uuid primary key references auth.users(id) on delete cascade, contact_id uuid unique references professional_contacts(id),
 verification_status review_state not null default 'pending', preferences jsonb not null default '{}', created_at timestamptz not null default now()
);
create table categories (
 id uuid primary key default gen_random_uuid(), parent_id uuid references categories(id), name text not null, taxonomy_code text not null unique
);
insert into categories (name,taxonomy_code) values ('Ceramics','ceramics'),('Tiles','tiles'),('Stone','stone'),('Sanitaryware','sanitaryware'),('Flooring','flooring'),('Lighting','lighting'),('Furniture','furniture'),('Doors and windows','doors-windows'),('Facade systems','facade-systems'),('Other','other');
create table company_product_interests (
 company_id uuid not null references architecture_companies(id) on delete cascade,
 category_id uuid not null references categories(id), primary key (company_id,category_id)
);
create table brands (
 id uuid primary key default gen_random_uuid(), legal_name text not null, trading_name text, country text, website text,
 target_markets text[] not null default '{}', status review_state not null default 'draft'
);
create table brand_categories (
 brand_id uuid not null references brands(id) on delete cascade, category_id uuid not null references categories(id), primary key (brand_id,category_id)
);
create table brand_users (
 user_id uuid not null references auth.users(id) on delete cascade, brand_id uuid not null references brands(id) on delete cascade,
 role text not null check (role in ('owner','marketing','sales')), login_status review_state not null default 'pending', primary key (user_id,brand_id)
);
create table products (
 id uuid primary key default gen_random_uuid(), brand_id uuid not null references brands(id), category_id uuid not null references categories(id),
 name text not null, sku text not null, material text, dimensions jsonb, finish text, applications text[] not null default '{}',
 markets_served text[] not null default '{}', status review_state not null default 'draft', unique (brand_id,sku), unique (id,brand_id)
);
create table assets (
 id uuid primary key default gen_random_uuid(), brand_id uuid not null references brands(id), product_id uuid,
 file_type text not null, storage_key text not null, access_level text not null default 'restricted' check (access_level in ('restricted','approved public')),
 version integer not null default 1 check (version>0), unique (storage_key,version), foreign key (product_id,brand_id) references products(id,brand_id)
);
create table project_needs (
 id uuid primary key default gen_random_uuid(), architect_user_id uuid not null references architect_users(user_id),
 geography text, project_type text, category_id uuid references categories(id), specification text, timeline text, status review_state not null default 'draft'
);
create table workspaces (
 id uuid primary key default gen_random_uuid(), name text not null check(length(btrim(name)) between 2 and 180),
 created_at timestamptz not null default now()
);
create table workspace_members (
 workspace_id uuid not null references workspaces(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 role text not null check (role in ('owner','admin','member')),
 primary key(workspace_id,user_id)
);
create index workspace_members_by_user on workspace_members(user_id, workspace_id);
create table public_intake_config (
 singleton boolean primary key default true check (singleton), enabled boolean not null default false,
 controller_name text, privacy_email text, retention_days smallint, notice_version text,
 check (not enabled or (coalesce(length(btrim(controller_name)),0)>0 and coalesce(privacy_email ~ '^[^ @]+@[^ @]+\.[^ @]+$',false)
 and coalesce(retention_days between 1 and 3650,false) and coalesce(length(btrim(notice_version)),0)>0))
);
insert into public_intake_config default values;
create table inquiries (
 id uuid primary key default gen_random_uuid(), requester_id uuid references auth.users(id), product_id uuid,
 brand_id uuid references brands(id), inquiry_type text not null check (inquiry_type in ('question','quotation','sample','brand-pilot')),
 status text not null default 'new' check (status in ('new','reviewing','responded','closed')),
 company_name text, work_email text, product_category text, target_market text, details text,
 notice_version text, idempotency_key uuid unique, expires_at timestamptz, synthetic boolean not null default false, created_at timestamptz not null default now(),
 foreign key (product_id,brand_id) references products(id,brand_id), check (product_id is null or brand_id is not null)
);
create index inquiries_admin_order on inquiries (created_at desc,id desc);
create index inquiries_expiry on inquiries (expires_at) where expires_at is not null;
create table matches (
 id uuid primary key default gen_random_uuid(), brand_id uuid not null references brands(id), company_id uuid references architecture_companies(id),
 architect_user_id uuid references architect_users(user_id), match_reason text not null, score smallint check (score between 0 and 100),
 review_status review_state not null default 'pending', check (num_nonnulls(company_id,architect_user_id)=1)
);
create table introductions (
 id uuid primary key default gen_random_uuid(), brand_id uuid not null references brands(id), contact_id uuid references professional_contacts(id),
 architect_user_id uuid references architect_users(user_id), permission_basis text not null check (length(btrim(permission_basis))>0),
 status review_state not null default 'pending', outcome text, check (num_nonnulls(contact_id,architect_user_id)=1)
);
create table campaigns (
 id uuid primary key default gen_random_uuid(), brand_id uuid not null references brands(id), objective text not null, geography text, segment text,
 start_date date, end_date date, budget numeric(12,2) check (budget>=0), currency char(3), status review_state not null default 'draft',
 check (start_date is null or end_date is null or start_date<=end_date), check (budget is null or currency is not null)
);
create table interactions (
 id uuid primary key default gen_random_uuid(), entity_type text not null, entity_id uuid not null, channel text not null, activity text not null,
 owner_id uuid references auth.users(id), occurred_at timestamptz not null default now(), outcome text
);
create table privacy_records (
 id uuid primary key default gen_random_uuid(), contact_id uuid references professional_contacts(id), architect_user_id uuid references architect_users(user_id),
 source_id uuid references data_sources(id), purpose text not null, legal_basis text not null, notice_date date, status text not null default 'review',
 retention_review date, check (num_nonnulls(contact_id,architect_user_id)=1)
);
create table suppressions (
 id uuid primary key default gen_random_uuid(), contact_id uuid references professional_contacts(id), contact_point text,
 reason text not null, scope text not null, recorded_at timestamptz not null default now(), check (num_nonnulls(contact_id,contact_point)>=1)
);
create table audit_events (
 id bigint generated always as identity primary key, actor_id uuid, action text not null, target_id uuid,
 created_at timestamptz not null default now()
);
create index architecture_companies_by_country_city on architecture_companies(country,city,status);
create index architecture_companies_by_source on architecture_companies(source_id);
create index architecture_companies_by_specialisation on architecture_companies using gin(specialisations);
create index professional_contacts_company_status on professional_contacts(company_id,status);
create index professional_contacts_source on professional_contacts(source_id);
create index categories_by_parent on categories(parent_id);
create index company_product_interests_by_category on company_product_interests(category_id,company_id);
create index brand_categories_by_category on brand_categories(category_id,brand_id);
create index brand_users_by_brand on brand_users(brand_id,login_status,user_id);
create index products_by_category_status on products(category_id,status,id);
create index assets_by_brand_product on assets(brand_id,product_id);
create index needs_by_architect on project_needs(architect_user_id,status);
create index needs_by_category on project_needs(category_id);
create index inquiries_by_requester on inquiries(requester_id,created_at desc);
create index inquiries_by_brand on inquiries(brand_id,status,created_at desc);
create index inquiries_by_product on inquiries(product_id,brand_id);
create index matches_by_brand on matches(brand_id,review_status);
create index matches_company on matches(company_id);
create index matches_user on matches(architect_user_id);
create index introductions_by_brand on introductions(brand_id,status);
create index introductions_contact on introductions(contact_id);
create index introductions_user on introductions(architect_user_id);
create index campaigns_by_brand on campaigns(brand_id,status,start_date);
create index interactions_by_entity on interactions(entity_type,entity_id,occurred_at desc);
create index interactions_by_owner on interactions(owner_id);
create index privacy_records_by_contact on privacy_records(contact_id);
create index privacy_records_by_user on privacy_records(architect_user_id);
create index privacy_records_by_source on privacy_records(source_id);
create index privacy_records_by_review on privacy_records(retention_review,status);
create index suppressions_by_contact on suppressions(contact_id);
create index audit_events_by_actor on audit_events(actor_id,created_at desc);
create index audit_events_by_time on audit_events(created_at desc);
do $$ declare name text; begin
 for name in select tablename from pg_tables where schemaname='moc_platform' loop
  execute format('alter table moc_platform.%I enable row level security',name);
 end loop;
end $$;
revoke all on all tables in schema moc_platform from public, anon, authenticated;
revoke all on all sequences in schema moc_platform from public, anon, authenticated;

-- The relay is server-only. This function cannot be invoked by anonymous browser users.
-- It must not be switched on until notice, spam control and retention cleanup are operational.
create function public.moc_platform_submit_pilot(
 company text, email text, category text, market text, goals text, accepted_notice text, test_only boolean default false, idempotency uuid default null
) returns boolean language plpgsql security definer set search_path='' as $$
declare cfg moc_platform.public_intake_config; item uuid;
begin
  if test_only then
    if not moc_private.is_workspace_owner() then raise insufficient_privilege; end if;
    if coalesce(email,'') !~* '^[^ @]+@example\.invalid$' then raise invalid_parameter_value; end if;
  else
    if coalesce(auth.role(),'') <> 'service_role' then raise insufficient_privilege; end if;
    select * into strict cfg from moc_platform.public_intake_config where singleton;
    if not cfg.enabled or accepted_notice is distinct from cfg.notice_version then return false; end if;
    if idempotency is null then raise invalid_parameter_value; end if;
  end if;
  if not coalesce(length(btrim(company)) between 2 and 180,false)
     or not coalesce(length(btrim(email)) between 3 and 254 and btrim(email) ~ '^[^ @]+@[^ @]+\.[^ @]+$',false)
     or not coalesce(length(btrim(category)) between 2 and 180,false)
     or coalesce(length(btrim(market)),0)>180
     or not coalesce(length(btrim(goals)) between 2 and 400,false) then raise invalid_parameter_value; end if;
  insert into moc_platform.inquiries (inquiry_type,company_name,work_email,product_category,target_market,details,notice_version,expires_at,synthetic,idempotency_key)
  values ('brand-pilot',btrim(company),lower(btrim(email)),btrim(category),nullif(btrim(market),''),btrim(goals),
   case when test_only then 'synthetic-only' else cfg.notice_version end,
   case when test_only then now()+interval '1 day' else now()+pg_catalog.make_interval(days=>cfg.retention_days) end,test_only,idempotency)
  on conflict (idempotency_key) do nothing returning id into item;
  if item is not null then insert into moc_platform.audit_events(actor_id,action,target_id) values (auth.uid(),'pilot inquiry received',item); end if;
  return true;
end $$;
revoke all on function public.moc_platform_submit_pilot(text,text,text,text,text,text,boolean,uuid) from public,anon,authenticated;
grant execute on function public.moc_platform_submit_pilot(text,text,text,text,text,text,boolean,uuid) to authenticated,service_role;

create function public.moc_platform_owner_intake(before_time timestamptz default null, before_id uuid default null)
returns table(id uuid, company_name text, work_email text, product_category text, target_market text, details text, status text, synthetic boolean, created_at timestamptz)
language plpgsql security definer set search_path='' as $$
begin
 if not moc_private.is_workspace_owner() then raise insufficient_privilege; end if;
 insert into moc_platform.audit_events(actor_id,action) values (auth.uid(),'owner opened pilot inbox');
 return query select i.id,i.company_name,i.work_email,i.product_category,i.target_market,i.details,i.status,i.synthetic,i.created_at
 from moc_platform.inquiries i where i.inquiry_type='brand-pilot' and (i.expires_at is null or i.expires_at>now())
 and (before_time is null or (i.created_at,i.id)<(before_time,before_id)) order by i.created_at desc,i.id desc limit 50;
end $$;
revoke all on function public.moc_platform_owner_intake(timestamptz,uuid) from public,anon,authenticated;
grant execute on function public.moc_platform_owner_intake(timestamptz,uuid) to authenticated;
commit;
