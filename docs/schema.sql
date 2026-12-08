-- Pegar completo en Supabase > SQL Editor > Run. Cambia PIN_1 y PIN_2 por los PIN de administrador.
create table tickets(
  number text primary key check (number ~ '^\d{2}$'),
  name text not null, phone text not null, seller text not null, paid boolean not null default false,
  created_at timestamptz default now());
create table config(pin text not null);
insert into config values ('PIN_1'), ('PIN_2');
-- Sin políticas: nadie accede a las tablas directo; solo por las funciones de abajo.
alter table tickets enable row level security;
alter table config enable row level security;

create function get_tickets() returns table(number text, name text, seller text, paid boolean)
language sql security definer set search_path=public as
$$ select number, name, seller, paid from tickets $$;

create function set_paid(p_number text, p_paid boolean) returns void
language sql security definer set search_path=public as
$$ update tickets set paid = p_paid where number = p_number $$;

create function reserve(p_numbers text[], p_seller text, p_name text, p_phone text)
returns text[] language plpgsql security definer set search_path=public as $$
declare taken text[];
begin
  if p_seller <> all (array['Paula','Javier','Camilo','Andres','Carlos','Diana','Katy']) then raise exception 'Vendedor inválido'; end if;
  if length(trim(p_name))=0 or length(trim(p_phone))=0 then raise exception 'Faltan datos'; end if;
  if exists(select 1 from unnest(p_numbers) n where n !~ '^\d{2}$') then raise exception 'Número inválido'; end if;
  select array_agg(number) into taken from tickets where number = any(p_numbers);
  if taken is not null then return taken; end if;
  insert into tickets(number,name,phone,seller)
    select distinct n, left(trim(p_name),60), left(trim(p_phone),20), p_seller from unnest(p_numbers) n;
  return '{}';
end $$;

create function admin_tickets(p_pin text) returns setof tickets
language plpgsql security definer set search_path=public as $$
begin
  if not exists(select 1 from config where pin = p_pin) then raise exception 'PIN incorrecto'; end if;
  return query select * from tickets;
end $$;

create function admin_release(p_pin text, p_number text) returns void
language plpgsql security definer set search_path=public as $$
begin
  if not exists(select 1 from config where pin = p_pin) then raise exception 'PIN incorrecto'; end if;
  delete from tickets where number = p_number;
end $$;

create function admin_set_paid(p_pin text, p_number text, p_paid boolean) returns void
language plpgsql security definer set search_path=public as $$
begin
  if not exists(select 1 from config where pin = p_pin) then raise exception 'PIN incorrecto'; end if;
  update tickets set paid = p_paid where number = p_number;
end $$;
