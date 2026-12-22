create or replace function private.restore_invoice_impl(p_invoice_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  changed_count integer;
begin
  if auth.uid() is null
     or not private.is_user_active()
     or lower(coalesce(auth.jwt() ->> 'email', '')) <> 'crazymade558@gmail.com' then
    raise exception 'Only the main administrator can restore deleted invoices';
  end if;

  update public.invoices
     set invoice_data = coalesce(invoice_data, '{}'::jsonb) - 'deleted_at',
         updated_at = clock_timestamp()
   where id = p_invoice_id
     and coalesce(invoice_data, '{}'::jsonb) ? 'deleted_at';

  get diagnostics changed_count = row_count;
  return changed_count = 1;
end;
$function$;

create or replace function private.list_deleted_invoices_impl()
returns table(invoice_id uuid, invoice_data jsonb, updated_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $function$
begin
  if auth.uid() is null
     or not private.is_user_active()
     or lower(coalesce(auth.jwt() ->> 'email', '')) <> 'crazymade558@gmail.com' then
    raise exception 'Only the main administrator can view deleted invoices';
  end if;

  return query
  select i.id, i.invoice_data, i.updated_at
    from public.invoices i
   where coalesce(i.invoice_data, '{}'::jsonb) ? 'deleted_at'
   order by i.updated_at desc;
end;
$function$;

create or replace function public.list_deleted_invoices()
returns table(invoice_id uuid, invoice_data jsonb, updated_at timestamptz)
language sql
stable
set search_path = ''
as $function$
  select * from private.list_deleted_invoices_impl();
$function$;

revoke all on function public.list_deleted_invoices() from public, anon;
grant execute on function public.list_deleted_invoices() to authenticated;
revoke all on function private.list_deleted_invoices_impl() from public, anon;
grant execute on function private.list_deleted_invoices_impl() to authenticated;
