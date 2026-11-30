-- Run this entire script in Supabase Dashboard > SQL Editor > New query.
create extension if not exists pgcrypto;
create table if not exists public.expenses (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 title text not null, amount numeric(12,2) not null check (amount > 0), category text not null default 'Other',
 expense_date date not null default current_date, created_at timestamptz not null default now()
);
create table if not exists public.khata_people (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 name text not null, note text, created_at timestamptz not null default now()
);
create table if not exists public.khata_transactions (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 person_id uuid not null references public.khata_people(id) on delete cascade,
 type text not null check(type in ('gave','got')), amount numeric(12,2) not null check(amount > 0),
 note text, tx_date date not null default current_date, created_at timestamptz not null default now()
);
alter table public.expenses enable row level security;
alter table public.khata_people enable row level security;
alter table public.khata_transactions enable row level security;
drop policy if exists "users manage own expenses" on public.expenses;
create policy "users manage own expenses" on public.expenses for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "users manage own people" on public.khata_people;
create policy "users manage own people" on public.khata_people for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "users manage own khata transactions" on public.khata_transactions;
create policy "users manage own khata transactions" on public.khata_transactions for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
-- Ensure a transaction can only reference a person belonging to the same user.
create or replace function public.check_transaction_person_owner() returns trigger language plpgsql security definer set search_path=public as $$
begin
 if not exists(select 1 from public.khata_people p where p.id=new.person_id and p.user_id=auth.uid()) then raise exception 'Invalid person for this account'; end if;
 new.user_id := auth.uid(); return new;
end; $$;
drop trigger if exists validate_transaction_person_owner on public.khata_transactions;
create trigger validate_transaction_person_owner before insert or update on public.khata_transactions for each row execute function public.check_transaction_person_owner();
