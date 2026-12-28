-- ICEBERG · Supabase 初始化脚本（在 SQL Editor 里整段执行）
create extension if not exists pgcrypto;

-- 1. 用户档案（角色）
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text,
  role text not null default 'member' check (role in ('member','senior','admin')),
  created_at timestamptz not null default now()
);

-- 2. 内容表
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  excerpt text,
  body text,
  tags text[] default '{}',
  level int not null default 1 check (level between 1 and 4),
  published boolean not null default true,
  author_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.resources (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  url text not null,
  "desc" text,
  icon text default '🔗',
  category text default '资源',
  level int not null default 1 check (level between 1 and 4),
  created_at timestamptz not null default now()
);

-- 3. 权限辅助函数
create or replace function public.my_role() returns text
language sql stable security definer set search_path = public as $$
  select coalesce((select role from public.profiles where id = auth.uid()), 'member');
$$;

create or replace function public.role_level(r text) returns int
language sql immutable as $$
  select case r when 'admin' then 4 when 'senior' then 3 else 2 end;
$$;

create or replace function public.my_level() returns int
language sql stable security definer set search_path = public as $$
  select public.role_level(public.my_role());
$$;

-- 4. 注册时自动建档案；第一个注册的人自动成为管理员
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, username, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'username', split_part(new.email,'@',1)),
    case when (select count(*) from public.profiles) = 0 then 'admin' else 'member' end
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 5. RLS
alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.resources enable row level security;

drop policy if exists "profile self" on public.profiles;
create policy "profile self" on public.profiles for select
  using (id = auth.uid() or public.my_role() = 'admin');

drop policy if exists "profile admin update" on public.profiles;
create policy "profile admin update" on public.profiles for update
  using (public.my_role() = 'admin') with check (public.my_role() = 'admin');

-- 文章：按层级读，管理员写
drop policy if exists "posts read by level" on public.posts;
create policy "posts read by level" on public.posts for select
  using (published = true and level <= (case when auth.uid() is null then 1 else public.my_level() end));

drop policy if exists "posts admin write" on public.posts;
create policy "posts admin write" on public.posts for all
  using (public.my_role() = 'admin') with check (public.my_role() = 'admin');

-- 资源：同上
drop policy if exists "res read by level" on public.resources;
create policy "res read by level" on public.resources for select
  using (level <= (case when auth.uid() is null then 1 else public.my_level() end));

drop policy if exists "res admin write" on public.resources;
create policy "res admin write" on public.resources for all
  using (public.my_role() = 'admin') with check (public.my_role() = 'admin');

-- 6. 示例内容
insert into public.posts (slug,title,excerpt,body,tags,level)
values ('why-iceberg','为什么把网站做成一座冰山','露在水面的只是十分之一。',
'大部分个人网站把一切都摊在首页。\n\n我想反过来：水面之上只放最该被看见的一点点。',
array['建站','设计'],1)
on conflict (slug) do nothing;
