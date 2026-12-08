-- Si ya ejecutaste schema.sql antes: pega esto en Supabase > SQL Editor > Run.
alter table tickets add column if not exists paid boolean not null default false;

drop function if exists admin_tickets(text);
create function admin_tickets(p_pin text) returns setof tickets
language plpgsql security definer set search_path=public as $$
begin
  if not exists(select 1 from config where pin = p_pin) then raise exception 'PIN incorrecto'; end if;
  return query select * from tickets;
end $$;

create function admin_set_paid(p_pin text, p_number text, p_paid boolean) returns void
language plpgsql security definer set search_path=public as $$
begin
  if not exists(select 1 from config where pin = p_pin) then raise exception 'PIN incorrecto'; end if;
  update tickets set paid = p_paid where number = p_number;
end $$;
