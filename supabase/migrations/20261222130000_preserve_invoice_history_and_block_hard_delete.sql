-- Preserve invoice history and prevent physical invoice deletion.
create table if not exists private.invoice_history_archive (
  archive_id bigint generated always as identity primary key,
  invoice_id uuid not null,
  operation text not null check (operation in ('UPDATE','DELETE')),
  archived_at timestamptz not null default clock_timestamp(),
  changed_by uuid,
  row_snapshot jsonb not null
);

create index if not exists invoice_history_archive_invoice_id_idx
  on private.invoice_history_archive (invoice_id, archived_at desc);

alter table private.invoice_history_archive enable row level security;
revoke all on table private.invoice_history_archive from public, anon, authenticated;
revoke all on sequence private.invoice_history_archive_archive_id_seq from public, anon, authenticated;

create or replace function private.archive_invoice_version_and_block_delete()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if tg_op = 'DELETE' then
    insert into private.invoice_history_archive
      (invoice_id, operation, changed_by, row_snapshot)
    values
      (old.id, 'DELETE', auth.uid(), to_jsonb(old));
    -- Cancel physical deletion. The original invoice row remains in public.invoices.
    return null;
  end if;

  if to_jsonb(old) is distinct from to_jsonb(new) then
    insert into private.invoice_history_archive
      (invoice_id, operation, changed_by, row_snapshot)
    values
      (old.id, 'UPDATE', auth.uid(), to_jsonb(old));
  end if;

  return new;
end;
$function$;

revoke all on function private.archive_invoice_version_and_block_delete() from public, anon, authenticated;

drop trigger if exists invoices_preserve_history_before_update on public.invoices;
create trigger invoices_preserve_history_before_update
before update on public.invoices
for each row execute function private.archive_invoice_version_and_block_delete();

drop trigger if exists invoices_block_physical_delete on public.invoices;
create trigger invoices_block_physical_delete
before delete on public.invoices
for each row execute function private.archive_invoice_version_and_block_delete();
