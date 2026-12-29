create or replace function public.student_portal_set_password(p_student_code text, p_password text)
returns jsonb
language plpgsql
security definer
set search_path to ''
as $function$
declare
  v_student_id uuid;
  v_inserted integer;
begin
  if auth.uid() is null or not exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  ) then
    raise exception 'Only a school administrator can set student passwords';
  end if;

  if p_password is null or length(p_password) < 8 or length(p_password) > 72 then
    raise exception 'Password must be between 8 and 72 characters';
  end if;

  select s.id into v_student_id
  from public.students s
  where lower(btrim(s.student_code)) = lower(btrim(p_student_code))
  limit 1;

  if v_student_id is null then
    raise exception 'Student ID was not found';
  end if;

  -- Never replace an existing student portal password during initial setup.
  insert into public.student_portal_pins(
    student_id, password_hash, failed_attempts, locked_until, must_change_password, updated_at
  )
  values (
    v_student_id, extensions.crypt(p_password, extensions.gen_salt('bf')), 0, null, true, now()
  )
  on conflict (student_id) do nothing;

  get diagnostics v_inserted = row_count;

  if v_inserted = 0 then
    return jsonb_build_object(
      'ok', true,
      'skipped', true,
      'message', 'Student already has a portal password; existing password was kept.'
    );
  end if;

  return jsonb_build_object(
    'ok', true,
    'skipped', false,
    'message', 'Initial student password saved.'
  );
end;
$function$;