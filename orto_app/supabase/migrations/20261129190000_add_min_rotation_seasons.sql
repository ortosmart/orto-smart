do $registration$
declare
  season_unit public.measurement_units%rowtype;
  rotation_parameter public.agronomic_parameters%rowtype;
begin
  insert into public.measurement_units (
    code, name, symbol, quantity_kind, to_base_factor, to_base_offset
  )
  values ('ANNUAL_SEASON', 'Stagione annuale', 'stag.', 'ANNUAL_SEASON_COUNT', 1, 0)
  on conflict (code) do nothing;

  select * into strict season_unit
  from public.measurement_units
  where code = 'ANNUAL_SEASON'
  for share;

  if not season_unit.is_active
     or season_unit.quantity_kind <> 'ANNUAL_SEASON_COUNT'
     or season_unit.to_base_factor <> 1
     or season_unit.to_base_offset <> 0 then
    raise exception 'Unit ANNUAL_SEASON has incompatible semantics';
  end if;

  insert into public.agronomic_parameters (
    code, name, description, value_schema, knowledge_scope,
    quantity_kind, canonical_unit_id
  )
  values (
    'MIN_ROTATION_SEASONS', 'Stagioni minime di rotazione',
    'Numero minimo di stagioni annuali, misurate come differenza tra anni di calendario.',
    'NUMERIC_SCALAR', 'INTRINSIC', season_unit.quantity_kind, season_unit.id
  )
  on conflict (code) do nothing;

  select * into strict rotation_parameter
  from public.agronomic_parameters
  where code = 'MIN_ROTATION_SEASONS'
  for share;

  if not rotation_parameter.is_active
     or rotation_parameter.value_schema <> 'NUMERIC_SCALAR'
     or rotation_parameter.knowledge_scope <> 'INTRINSIC'
     or rotation_parameter.canonical_unit_id is distinct from season_unit.id
     or not rotation_parameter.allows_crop
     or rotation_parameter.allows_cultivar
     or rotation_parameter.allows_production_context
     or rotation_parameter.allows_protection_context
     or rotation_parameter.allows_training_context
     or rotation_parameter.allows_harvest_purpose then
    raise exception 'Parameter MIN_ROTATION_SEASONS has incompatible semantics';
  end if;

  -- Bind the constraint to the registered identity, including a reused row.
  execute format(
    'alter table public.agronomic_assertions
       add constraint agronomic_assertions_min_rotation_seasons_check
       check (
         parameter_id <> %L::uuid or kind <> ''VALUE'' or (
           numeric_value is not null
           and numeric_value > 0
           and numeric_value < ''Infinity''::numeric
           and numeric_value = trunc(numeric_value)
         )
       )',
    rotation_parameter.id
  );
end;
$registration$;
