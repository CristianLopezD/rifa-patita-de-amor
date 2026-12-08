-- Cualquiera puede marcar pagado; el teléfono sigue oculto (solo con PIN). Pegar en SQL Editor > Run.
drop function if exists get_tickets();
create function get_tickets() returns table(number text, name text, seller text, paid boolean)
language sql security definer set search_path=public as
$$ select number, name, seller, paid from tickets $$;

create function set_paid(p_number text, p_paid boolean) returns void
language sql security definer set search_path=public as
$$ update tickets set paid = p_paid where number = p_number $$;
